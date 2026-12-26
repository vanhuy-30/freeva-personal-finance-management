// Every PIN or password check runs the real 600k-round KDF, which can pass the
// default 30s timeout on a busy CI runner.
@Timeout(Duration(minutes: 2))
library;

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/sync/domain/sync_item.dart';
import 'package:mobile/features/sync/domain/sync_repository.dart';
import 'package:mobile/features/sync/domain/sync_use_cases.dart';
import 'package:mobile/features/sync/presentation/viewmodels/sync_view_model.dart';
import 'package:mobile/features/transactions/domain/transaction.dart';

import '../../support/server_config_fixture.dart';
import '../auth/fakes.dart';
import '../transactions/transaction_view_model_test.dart';

/// Unsent changes outlive a session that simply ran out, for the same account
/// only; every other way out of the app still drops them.
void main() {
  late FakeApi api;
  late MemoryVault vault;
  late DateTime now;
  late AuthRepositoryImpl repository;
  late DefaultAuthViewModel auth;
  late _Repo queue;
  late DefaultSyncViewModel model;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> signIn(String email) async {
    expect(
      (await repository.submit(AuthAction.login, {
        'email': email,
        'password': 'password long enough',
      })).isRight(),
      true,
    );
  }

  /// The app comes back unlocked (what the auth gate does after a sign-in).
  Future<void> unlocked() async {
    auth.stage = AuthStage.unlocked;
    auth.clearMessage();
    await settle();
    await settle();
  }

  setUp(() async {
    api = FakeApi();
    vault = MemoryVault();
    now = DateTime.now();
    repository = AuthRepositoryImpl(
      api,
      vault,
      FakeBiometrics(),
      testServerConfigModel(),
      clock: () => now,
    );
    auth =
        DefaultAuthViewModel(
            DefaultAuthUseCases(repository, testServerConfigModel()),
          )
          ..ready = true
          ..hasPin = true;
    queue = _Repo([_item('one')]);
    await signIn('user@example.com');
    auth.stage = AuthStage.unlocked;
    model = DefaultSyncViewModel(
      DefaultSyncUseCases(queue),
      auth,
      RecordingAnalytics(),
    );
    await settle();
    await settle();
  });

  tearDown(() {
    model.dispose();
    auth.dispose();
  });

  Future<void> endNaturally() async {
    now = now.add(const Duration(days: 8));
    await repository.request('GET', 'profile'); // the app finds it ran out
    auth.sessionExpired();
    await settle();
  }

  test('the account is recorded once, however often the app unlocks', () async {
    expect(queue.retention.owner, 'user@example.com');
    final writes = queue.retentionWrites;
    for (var i = 0; i < 3; i++) {
      auth.lock();
      await unlocked();
    }
    expect(queue.retentionWrites, writes);
  });

  test(
    'a session that ran out keeps the queue, waiting for that account',
    () async {
      await endNaturally();
      expect(auth.keepsSyncQueue, isTrue);
      expect(queue.items, hasLength(1));
      expect(queue.retention.waiting, isTrue);
    },
  );

  test('signing in again as the same account sends the queue', () async {
    await endNaturally();
    queue.online = true;
    await signIn('  USER@example.com ');
    await unlocked();
    expect(queue.retention.waiting, isFalse);
    expect(queue.batches, hasLength(1));
    expect(model.items, isEmpty);
  });

  test('a different account never receives it', () async {
    await endNaturally();
    await signIn('other@example.com');
    await unlocked();
    expect(queue.items, isEmpty);
    expect(queue.batches, isEmpty);
    expect(queue.retention.waiting, isFalse);
  });

  test('a session the server ended early drops the queue', () async {
    api.failure = const AuthFailure(AuthError.expired);
    await repository.request('GET', 'profile');
    auth.sessionExpired();
    await settle();
    expect(auth.keepsSyncQueue, isFalse);
    expect(queue.items, isEmpty);
  });

  test('forgetting the device drops the queue', () async {
    await auth.forgetDevice();
    await settle();
    expect(auth.keepsSyncQueue, isFalse);
    expect(queue.items, isEmpty);
  });

  test('five wrong PINs (device wiped) drop the queue', () async {
    await repository.setupPin('123456', false, 'unlock');
    for (var i = 0; i < 5; i++) {
      await repository.unlockPin('000000');
    }
    auth.sessionExpired();
    await settle();
    expect(auth.keepsSyncQueue, isFalse);
    expect(queue.items, isEmpty);
  });

  test(
    'the session ran out while the app was closed: the queue is kept',
    () async {
      // Closed with a change waiting; eight days later the app starts again.
      now = now.add(const Duration(days: 8));
      final cold = DefaultAuthViewModel(
        DefaultAuthUseCases(
          AuthRepositoryImpl(
            api,
            vault,
            FakeBiometrics(),
            testServerConfigModel(),
            clock: () => now,
          ),
          testServerConfigModel(),
        ),
      );
      final next = DefaultSyncViewModel(
        DefaultSyncUseCases(queue),
        cold,
        RecordingAnalytics(),
      );
      await cold.initialize();
      await settle();
      await settle();
      expect(cold.stage, AuthStage.signedOut);
      expect(cold.keepsSyncQueue, isTrue);
      expect(queue.items, hasLength(1));
      expect(queue.retention.waiting, isTrue);
      expect(next.retainedCount, 1);
      next.dispose();
      cold.dispose();
    },
  );

  test('app killed while signed out: kept only if it was waiting', () async {
    for (final waiting in [true, false]) {
      final left = _Repo(
        [_item('one')],
      )..retention = SyncRetention(owner: 'user@example.com', waiting: waiting);
      final cold = DefaultAuthViewModel(
        DefaultAuthUseCases(repository, testServerConfigModel()),
      );
      final next = DefaultSyncViewModel(
        DefaultSyncUseCases(left),
        cold,
        RecordingAnalytics(),
      );
      cold
        ..ready = true
        ..clearMessage();
      await settle();
      await settle();
      expect(left.items, waiting ? hasLength(1) : isEmpty);
      next.dispose();
      cold.dispose();
    }
  });
}

class _Repo implements SyncRepository {
  _Repo(this.items);
  List<SyncQueueItem> items;
  SyncRetention retention = const SyncRetention();
  int retentionWrites = 0;
  final batches = <List<SyncQueueItem>>[];
  DateTime? stamp;

  /// Offline until a test says otherwise, so nothing is sent by accident.
  bool online = false;

  @override
  Future<List<SyncQueueItem>> read() async => items;
  @override
  Future<void> write(List<SyncQueueItem> value) async => items = value;
  @override
  Future<DateTime?> lastSyncedAt() async => stamp;
  @override
  Future<void> markSynced(DateTime at) async => stamp = at;
  @override
  Future<SyncRetention> readRetention() async => retention;
  @override
  Future<void> writeRetention(SyncRetention value) async {
    retentionWrites++;
    retention = value;
  }

  @override
  Future<void> clear() async {
    items = const [];
    stamp = null;
    retention = const SyncRetention();
  }

  @override
  Future<Either<AuthFailure, List<SyncItemResult>>> submit(
    List<SyncQueueItem> batch,
  ) async {
    if (!online) return left(const AuthFailure(AuthError.network));
    batches.add(batch);
    return right([
      for (final item in batch)
        SyncItemResult(
          opId: item.opId,
          status: 'applied',
          review: false,
          duplicateHint: false,
        ),
    ]);
  }
}

SyncQueueItem _item(String opId) => SyncQueueItem(
  opId: opId,
  clientId: '11111111-1111-4111-8111-111111111111',
  action: SyncAction.create,
  type: TransactionType.expense,
  occurredOn: '2026-01-15',
  legs: const [
    SyncLeg(
      clientId: '11111111-1111-4111-8111-111111111111',
      accountId: 'card',
      currencyCode: 'VND',
      amountMinor: '-150000',
    ),
  ],
  createdAt: DateTime.utc(2026, 1, 15),
  retryCount: 0,
  status: SyncItemStatus.pending,
  review: false,
);
