import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics_event.dart';
import '../../../../core/analytics/analytics_service.dart';
import '../../../../core/network/retry_timer.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../domain/sync_item.dart';
import '../../domain/sync_repository.dart';
import '../../domain/sync_use_cases.dart';

/// How the last attempt to reach the server went.
enum SyncLink { ok, offline, unavailable }

abstract class SyncViewModel extends ChangeNotifier {
  List<SyncQueueItem> get items;

  /// Changes that need the person (conflict or error), then the ones that
  /// are only waiting to be sent.
  List<SyncQueueItem> get attention;
  List<SyncQueueItem> get waiting;
  SyncLink get link;

  /// Changes kept after the session ran out, waiting for the same account to
  /// sign in again; 0 when none.
  int get retainedCount => 0;

  /// Last time the server accepted changes; null until the first time.
  DateTime? get lastSyncedAt;
  bool get syncing;
  bool get schemaMismatch;

  /// A just-synced transaction that looks like an earlier one; the screen asks
  /// once, then calls [dismissDuplicate].
  SyncDuplicate? get duplicate;
  void dismissDuplicate();
  int get appliedEpoch;
  Future<void> enqueue(SyncMutation mutation);
  Future<void> discard(String opId);

  /// Sends a failed change again.
  Future<void> retry(String opId);

  /// Keeps the person's version of a conflict and sends it again.
  Future<void> keepLocal(String opId);
  Future<void> acknowledge({String? clientId, String? serverId});
  Future<void> flush();
  Future<void> clear();
  void onResume();
}

@LazySingleton(as: SyncViewModel)
class DefaultSyncViewModel extends SyncViewModel {
  DefaultSyncViewModel(this._cases, this._auth, this._analytics) {
    _stage = _auth.stage;
    _auth.addListener(_authChanged);
    _bootChecked = _auth.ready && _stage != AuthStage.signedOut;
    if (_stage == AuthStage.unlocked) {
      Future.microtask(() async {
        await _signedIn();
        if (!_disposed) await flush();
      });
    }
  }

  final SyncUseCases _cases;
  final AuthViewModel _auth;
  final AnalyticsService _analytics;
  late AuthStage _stage;
  bool _bootChecked = false;
  bool _disposed = false;
  bool _retained = false;
  int _applied = 0;
  final _again = RetryTimer();

  @override
  int get retainedCount => _retained ? items.length : 0;

  // Work started by a sign-in can finish after the screen is gone.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _again.reset();
    _auth.removeListener(_authChanged);
    super.dispose();
  }

  @override
  List<SyncQueueItem> items = const [];
  @override
  List<SyncQueueItem> get attention => [
    for (final item in items)
      if (item.status != SyncItemStatus.pending) item,
  ];
  @override
  List<SyncQueueItem> get waiting => [
    for (final item in items)
      if (item.status == SyncItemStatus.pending) item,
  ];
  @override
  SyncLink link = SyncLink.ok;
  @override
  DateTime? lastSyncedAt;
  @override
  bool syncing = false;
  @override
  bool schemaMismatch = false;
  @override
  SyncDuplicate? duplicate;
  final List<SyncDuplicate> _duplicates = [];
  @override
  int get appliedEpoch => _applied;

  void _authChanged() {
    // A queue left on disk while signed out (app killed mid sign-out) must not
    // be sent into the next account. Wait until auth has read the session. One
    // that was kept for the same account to sign in again stays.
    if (!_bootChecked && _auth.ready) {
      _bootChecked = true;
      if (_auth.stage == AuthStage.signedOut) unawaited(_signedOut(boot: true));
    }
    if (_auth.stage == _stage) return;
    final previous = _stage;
    _stage = _auth.stage;
    _again.reset();
    if (_stage == AuthStage.signedOut && previous != AuthStage.signedOut) {
      unawaited(_signedOut());
      return;
    }
    if (_stage == AuthStage.unlocked) {
      unawaited(
        _signedIn().then((_) {
          if (!_disposed) return flush();
        }),
      );
    }
  }

  /// The session ended. Natural expiry keeps what is unsent for that account;
  /// every other way out (sign-out, revoked, PIN lockout, forget, delete)
  /// drops it. At start-up ([boot]) a queue already marked as waiting also
  /// stays, and so does one whose session ran out while the app was closed.
  Future<void> _signedOut({bool boot = false}) async {
    final retention = await _cases.retention();
    final queued = await _cases.load();
    final keep = _auth.keepsSyncQueue || (boot && retention.waiting);
    if (queued.isNotEmpty && keep && retention.owner != null) {
      if (!retention.waiting) {
        await _cases.setRetention(retention.copyWith(waiting: true));
      }
      // After a restart nothing was loaded yet: the sign-in note needs it.
      items = queued;
      _retained = true;
      notifyListeners();
      return;
    }
    await clear();
  }

  /// Signed in again (or first time): a kept queue goes on only for the
  /// account that made it, anyone else's is dropped; the account is recorded
  /// once, so unlocking never writes.
  Future<void> _signedIn() async {
    _retained = false;
    final email = _normalise(await _auth.accountEmail());
    final retention = await _cases.retention();
    if (retention.owner != null && retention.owner != email) {
      await clear();
    } else if (retention.waiting) {
      await _cases.setRetention(SyncRetention(owner: email));
      return;
    }
    if (email != null && (await _cases.retention()).owner != email) {
      await _cases.setRetention(SyncRetention(owner: email));
    }
  }

  static String? _normalise(String? email) {
    final value = email?.trim().toLowerCase();
    return value == null || value.isEmpty ? null : value;
  }

  void _replaced(List<SyncQueueItem> next) {
    final removed = items.length - next.length;
    items = next;
    if (removed > 0) _applied++;
    notifyListeners();
  }

  @override
  Future<void> enqueue(SyncMutation mutation) async {
    _replaced(await _cases.enqueue(mutation));
    _planNext();
  }

  @override
  Future<void> discard(String opId) async {
    items = await _cases.discard(opId);
    notifyListeners();
  }

  @override
  Future<void> retry(String opId) async {
    items = await _cases.retry(opId);
    notifyListeners();
    await flush();
  }

  @override
  void dismissDuplicate() {
    duplicate = _duplicates.isEmpty ? null : _duplicates.removeAt(0);
    notifyListeners();
  }

  @override
  Future<void> keepLocal(String opId) async {
    items = await _cases.keepLocal(opId);
    notifyListeners();
    await flush();
  }

  @override
  Future<void> acknowledge({String? clientId, String? serverId}) async {
    items = await _cases.acknowledge(clientId: clientId, serverId: serverId);
    notifyListeners();
  }

  @override
  Future<void> flush() => _flush();

  /// While the app stays open nothing else would send what is waiting.
  void _planNext() {
    if (_disposed || _stage != AuthStage.unlocked || schemaMismatch) return;
    if (waiting.isEmpty) {
      _again.reset();
    } else {
      _again.schedule(() => _flush(automatic: true));
    }
  }

  Future<void> _flush({bool automatic = false}) async {
    if (syncing || _stage != AuthStage.unlocked) return;
    syncing = true;
    notifyListeners();
    final before = items.length;
    final outcome = await _cases.flush();
    items = outcome.items;
    schemaMismatch = outcome.schemaMismatch;
    _duplicates.addAll(outcome.duplicates);
    duplicate ??= _duplicates.isEmpty ? null : _duplicates.removeAt(0);
    lastSyncedAt = outcome.lastSyncedAt ?? lastSyncedAt;
    link = switch (outcome.authError) {
      AuthError.network => SyncLink.offline,
      AuthError.unavailable => SyncLink.unavailable,
      _ => SyncLink.ok,
    };
    // Still no network on an automatic try is the same failure, not a new one.
    if (outcome.syncFailed && !(automatic && link != SyncLink.ok)) {
      _analytics.track(AnalyticsEvent.syncFailed);
    }
    if (outcome.authError == AuthError.expired) _auth.sessionExpired();
    syncing = false;
    if (outcome.items.length < before) _applied++;
    notifyListeners();
    _planNext();
  }

  @override
  Future<void> clear() async {
    _again.reset();
    await _cases.clear();
    _retained = false;
    items = const [];
    lastSyncedAt = null;
    link = SyncLink.ok;
    schemaMismatch = false;
    duplicate = null;
    _duplicates.clear();
    syncing = false;
    notifyListeners();
  }

  @override
  void onResume() {
    if (_stage == AuthStage.unlocked) flush();
  }
}
