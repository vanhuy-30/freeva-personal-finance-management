import 'dart:async';

import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics_event.dart';
import '../../../../core/analytics/analytics_service.dart';
import '../../../../core/money/display_converted.dart';
import '../../../../core/time/calendar_date.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../categories/domain/category_use_cases.dart';
import '../../../categories/domain/finance_category.dart';
import '../../../fx_rates/domain/fx_rate_use_cases.dart';
import '../../../profile/domain/profile_use_cases.dart';
import '../../../tags/domain/tag.dart';
import '../../../tags/domain/tag_use_cases.dart';
import '../../../wallets/domain/wallet.dart';
import '../../../wallets/domain/wallet_use_cases.dart';
import '../../../wallets/presentation/viewmodels/wallet_view_model.dart';
import '../../../sync/domain/queued_transaction.dart';
import '../../../sync/domain/sync_item.dart';
import '../../../sync/presentation/viewmodels/sync_view_model.dart';
import '../../domain/transaction.dart';
import '../../domain/transaction_filter.dart';
import '../../domain/transaction_rules.dart';
import '../../domain/transaction_use_cases.dart';
import '../transaction_sync.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../../../core/money/currency_catalog.dart';

abstract class TransactionViewModel extends ChangeNotifier {
  /// The amount shown in the detail sheet in the profile currency, with the
  /// typed rate. Null when there is no exact conversion. Display only.
  Future<DisplayConverted?> convertedFor(TransactionBundle bundle);

  List<TransactionBundle> get rows;
  List<Wallet> get wallets;
  List<WalletCurrency> get currencies;
  List<FinanceCategory> get categories;
  List<FinanceCategory> get recentCategories;
  List<Tag> get tags;
  String? get timeZone;
  bool get busy;
  bool get composerReady;
  bool get canWrite;
  bool get hasMore;
  bool get needsReload;

  /// What the list shows; [summary] covers the whole filtered result.
  TransactionFilter get filter;
  TransactionSummary get summary;

  /// Total rows in the list for [filter] (legs, for paging).
  int get total;

  /// True while the list itself reloads (filter change, refresh).
  bool get listLoading;

  /// Profile day the month starts on (1–28).
  int get fiscalDay;

  /// Profile currency: totals lead with it; rows in it omit the code.
  String get profileCurrency;
  AuthFailure? get failure;
  String newClientId();
  String? today();

  /// Local clock `HH:mm` in the profile timezone (`MOB-P2-E09`).
  String? nowTime();
  String? preferredAccountId();
  String? preferredCategoryId();
  Future<void> load();
  Future<void> loadMore();
  Future<void> setFilter(TransactionFilter value);

  /// API query for [value] with this user's dates and category tree.
  TransactionQuery queryFor(
    TransactionFilter value, {
    int page = 1,
    int pageSize = 50,
    bool deleted = false,
  });

  /// How many transactions [value] would show, for "Xem 24 giao dịch".
  Future<int?> countFor(TransactionFilter value);

  /// Number of deleted transactions, for the "Đã xoá · N" row.
  Future<int?> deletedCount();

  /// Undo of [remove]: reads the deleted copy and restores it.
  Future<bool> undoRemove(TransactionBundle bundle);

  /// Last transaction saved online (null when queued offline). The list
  /// marks its row briefly and "Hoàn tác" deletes it again.
  TransactionBundle? get lastSaved;

  /// When [lastSaved] was stored; rows are marked only shortly after.
  DateTime? get lastSavedAt;
  Future<TransactionBundle?> open(String id);
  Future<Tag?> createTag(String name, {required String clientId});
  Future<bool> save(TransactionDraft draft, {TransactionBundle? existing});

  /// Replaces a failed queued create or update with the edited [draft]
  /// (Đồng bộ → "Sửa"). Never asks the server first: the item goes back in
  /// line in place, keeping its place and ids, and is sent right away.
  Future<bool> saveQueued(TransactionDraft draft, SyncQueueItem item);

  /// Deletes [bundle]. An expense with refunds needs [refunds]; that delete
  /// is online only (the offline queue cannot carry the choice).
  Future<bool> remove(TransactionBundle bundle, {RefundDisposition? refunds});

  /// `MOB-P3-008`: records money back for the expense [original] into
  /// [accountId]. Online only. [clientId] stays the same for one sheet.
  Future<bool> refund(
    TransactionBundle original, {
    required String clientId,
    required String accountId,
    required BigInt amountMinor,
    required String occurredOn,
  });

  /// Edits an adjustment's signed amount. Online only: no offline queue.
  Future<bool> adjust(TransactionBundle bundle, BigInt signedMinor);
  Future<bool> restore(TransactionBundle bundle);
}

@LazySingleton(as: TransactionViewModel)
class DefaultTransactionViewModel extends TransactionViewModel {
  /// Server limits (MOB-P5-001).
  final AppLimitsSource _limits;

  DefaultTransactionViewModel(
    this._cases,
    this._categoriesUseCases,
    this._tagsUseCases,
    this._wallets,
    this._walletScreen,
    this._profile,
    this._auth,
    this._analytics,
    this._sync,
    this._fx,
    this._limits,
  ) {
    _stage = _auth.stage;
    _seenApplied = _sync.appliedEpoch;
    _auth.addListener(_authChanged);
    _sync.addListener(_syncChanged);
    _walletScreen.addListener(_walletsChanged);
    _categoryChanges = _categoriesUseCases.changes.listen(
      (_) => unawaited(_reloadCategories()),
    );
    _tagChanges = _tagsUseCases.changes.listen((_) => unawaited(_reloadTags()));
    if (_stage == AuthStage.unlocked) Future.microtask(load);
  }

  late final StreamSubscription<void> _categoryChanges;
  late final StreamSubscription<void> _tagChanges;

  /// A category was added, hidden or deleted elsewhere: the composer and the
  /// filters must offer the new list, not the one read at the first load.
  Future<void> _reloadCategories() async {
    if (_stage != AuthStage.unlocked || !composerReady) return;
    final epoch = _epoch;
    final result = await _categoriesUseCases.load();
    if (epoch != _epoch) return;
    result.fold((_) {}, (value) {
      categories = value.all;
      recentCategories = value.recent;
      notifyListeners();
    });
    // Rows show the category name and icon.
    unawaited(_pageAt(++_listEpoch, replace: true));
  }

  final FxRateUseCases _fx;
  final TransactionUseCases _cases;
  final CategoryUseCases _categoriesUseCases;
  final TagUseCases _tagsUseCases;
  final WalletUseCases _wallets;
  final WalletViewModel _walletScreen;
  final ProfileUseCases _profile;
  final AuthViewModel _auth;
  final AnalyticsService _analytics;
  final SyncViewModel _sync;
  late AuthStage _stage;
  late int _seenApplied;
  bool _pendingSyncReload = false;
  int _epoch = 0;
  int _listEpoch = 0;
  int _page = 1;
  int _total = 0;
  List<TxLeg> _legs = const [];
  List<TxLeg> _recentLegs = const [];
  final Set<String> _tracked = {};

  @override
  List<Wallet> wallets = const [];
  @override
  List<WalletCurrency> currencies = const [];
  @override
  List<FinanceCategory> categories = const [];
  @override
  List<FinanceCategory> recentCategories = const [];
  @override
  List<Tag> tags = const [];
  @override
  String? timeZone;
  bool _loading = false;
  bool _writing = false;
  @override
  bool composerReady = false;
  @override
  bool needsReload = false;
  @override
  TransactionFilter filter = TransactionFilter.list;
  @override
  TransactionSummary summary = TransactionSummary.empty;
  @override
  int get total => _total;
  @override
  bool listLoading = false;
  @override
  int fiscalDay = 1;
  @override
  /// Until the profile loads: the currency new accounts start in (server).
  String profileCurrency = CurrencyCatalog.current.defaultCode;
  @override
  TransactionBundle? lastSaved;
  @override
  DateTime? lastSavedAt;
  @override
  AuthFailure? failure;
  @override
  List<TransactionBundle> get rows => groupTransactionLegs(_legs);
  @override
  bool get hasMore => _legs.length < _total;
  @override
  bool get busy => _loading || _writing;
  @override
  bool get canWrite =>
      composerReady &&
      !_writing &&
      !needsReload &&
      _stage == AuthStage.unlocked;

  void _authChanged() {
    if (_stage == _auth.stage) return;
    _stage = _auth.stage;
    _epoch++;
    _listEpoch++;
    _reset();
    notifyListeners();
    if (_stage == AuthStage.unlocked) load();
  }

  List<Wallet>? _walletsMirrored;

  /// A wallet was added, edited or hidden elsewhere (wallet screen, first-run
  /// card): the composer must offer it now, not after a restart.
  void _walletsChanged() {
    final fresh = _walletScreen.wallets;
    if (identical(fresh, _walletsMirrored)) return;
    _walletsMirrored = fresh;
    if (_stage != AuthStage.unlocked || !composerReady || fresh.isEmpty) return;
    wallets = fresh;
    notifyListeners();
    // A ledger row may have been written outside this view model (goal move,
    // debt payment, investment buy, recurring, import): the list follows.
    if (!_writing) unawaited(_pageAt(++_listEpoch, replace: true));
  }

  void _syncChanged() {
    if (_sync.appliedEpoch == _seenApplied) return;
    _pendingSyncReload = true;
    _drainSyncReload();
  }

  void _drainSyncReload() {
    if (!_pendingSyncReload || busy || _stage != AuthStage.unlocked) return;
    _pendingSyncReload = false;
    _seenApplied = _sync.appliedEpoch;
    _walletScreen.load();
    load();
  }

  void _reset() {
    wallets = const [];
    currencies = const [];
    categories = const [];
    recentCategories = const [];
    tags = const [];
    timeZone = null;
    _legs = const [];
    _recentLegs = const [];
    _page = 1;
    _total = 0;
    filter = TransactionFilter.list;
    summary = TransactionSummary.empty;
    listLoading = false;
    fiscalDay = 1;
    failure = null;
    _loading = false;
    _writing = false;
    composerReady = false;
    needsReload = false;
    _tracked.clear();
  }

  void _fail(AuthFailure error) {
    failure = error;
    if (error.code == AuthError.expired) _auth.sessionExpired();
  }

  @override
  String newClientId() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  @override
  String? today() {
    final zone = timeZone;
    if (zone == null) return null;
    return calendarDate(DateTime.now(), zone);
  }

  @override
  String? nowTime() {
    final zone = timeZone;
    if (zone == null) return null;
    return clockTime(DateTime.now(), zone);
  }

  @override
  String? preferredAccountId() =>
      defaultAccountId(wallets: wallets, recentLegs: _recentLegs);

  @override
  String? preferredCategoryId() => defaultCategoryId(recentCategories);

  Future<bool> _references(int epoch) async {
    final profileFuture = _profile.load();
    final walletsFuture = _wallets.load();
    final currenciesFuture = _wallets.currencies();
    final categoriesFuture = _categoriesUseCases.load();
    final profile = await profileFuture;
    final walletResult = await walletsFuture;
    final currencyResult = await currenciesFuture;
    final categoryResult = await categoriesFuture;
    if (epoch != _epoch) return false;
    final profileError = profile.fold<AuthFailure?>(
      (error) {
        _fail(error);
        return error;
      },
      (value) {
        timeZone = value.timezone;
        fiscalDay = value.fiscalDay;
        profileCurrency = value.currency;
        return null;
      },
    );
    if (profileError != null) return false;
    if (walletResult.fold<bool>(
      (error) {
        _fail(error);
        return true;
      },
      (value) {
        wallets = value;
        return false;
      },
    )) {
      return false;
    }
    if (currencyResult.fold<bool>(
      (error) {
        _fail(error);
        return true;
      },
      (value) {
        currencies = value;
        return false;
      },
    )) {
      return false;
    }
    if (categoryResult.fold<bool>(
      (error) {
        _fail(error);
        return true;
      },
      (value) {
        categories = value.all;
        recentCategories = value.recent;
        return false;
      },
    )) {
      return false;
    }
    return true;
  }

  /// A tag was added, renamed or deleted elsewhere (Cá nhân → Nhãn): the
  /// composer and the filters must offer the new list.
  Future<void> _reloadTags() async {
    if (_stage != AuthStage.unlocked || !composerReady) return;
    final epoch = _epoch;
    await _loadTags(epoch);
    if (epoch == _epoch) notifyListeners();
  }

  Future<void> _loadTags(int epoch) async {
    final tagResult = await _tagsUseCases.list();
    if (epoch != _epoch) return;
    tagResult.fold(_fail, (value) {
      tags = value;
    });
  }

  @override
  TransactionQuery queryFor(
    TransactionFilter value, {
    int page = 1,
    int pageSize = 50,
    bool deleted = false,
  }) => _query(value, page: page, pageSize: pageSize, deleted: deleted);

  TransactionQuery _query(
    TransactionFilter value, {
    int page = 1,
    int pageSize = 50,
    bool deleted = false,
  }) => value.toQuery(
    today: today() ?? _deviceToday(),
    fiscalDay: fiscalDay,
    categories: categories,
    page: page,
    pageSize: pageSize,
    deleted: deleted,
  );

  /// List page for [filter]. Uses its own epoch so a filter change can
  /// replace an in-flight page without cancelling reference loads.
  Future<void> _pageAt(int listEpoch, {required bool replace}) async {
    final shown = filter;
    final result = await _cases.list(_query(shown, page: replace ? 1 : _page));
    if (listEpoch != _listEpoch) return;
    result.fold(_fail, (value) {
      _legs = List.unmodifiable(
        replace ? value.legs : [..._legs, ...value.legs],
      );
      _total = value.total;
      _page = value.page;
      summary = value.summary;
      final unfiltered = shown.type == null && !shown.narrowed;
      if (replace && unfiltered) _recentLegs = value.legs;
    });
  }

  @override
  Future<DisplayConverted?> convertedFor(TransactionBundle bundle) =>
      _fx.transactionConverted(bundle.id);

  @override
  Future<void> load() async {
    if (_loading || _writing || _stage != AuthStage.unlocked) return;
    final epoch = ++_epoch;
    _loading = true;
    failure = null;
    notifyListeners();
    final listEpoch = ++_listEpoch;
    final tagsFuture = _loadTags(epoch);
    // The page needs the profile (time zone, month start) for its dates.
    final ready = await _references(epoch);
    if (epoch != _epoch) return;
    final pageFuture = _pageAt(listEpoch, replace: true);
    if (ready) {
      composerReady = true;
      _loading = false;
      notifyListeners();
      await Future.wait([pageFuture, tagsFuture]);
      if (epoch != _epoch) return;
      notifyListeners();
      return;
    }
    await Future.wait([pageFuture, tagsFuture]);
    if (epoch != _epoch) return;
    _loading = false;
    notifyListeners();
  }

  @override
  Future<void> loadMore() async {
    if (!canWrite || !hasMore || _loading) return;
    final epoch = ++_listEpoch;
    _loading = true;
    failure = null;
    _page += 1;
    notifyListeners();
    await _pageAt(epoch, replace: false);
    if (epoch != _listEpoch) return;
    if (failure != null) _page -= 1;
    _loading = false;
    notifyListeners();
  }

  @override
  Future<void> setFilter(TransactionFilter value) async {
    if (_stage != AuthStage.unlocked) return;
    filter = value;
    final listEpoch = ++_listEpoch;
    listLoading = true;
    failure = null;
    notifyListeners();
    await _pageAt(listEpoch, replace: true);
    if (listEpoch != _listEpoch) return;
    listLoading = false;
    notifyListeners();
  }

  @override
  Future<int?> countFor(TransactionFilter value) async {
    final result = await _cases.list(_query(value, pageSize: 1));
    return result.fold((_) => null, (page) => page.summary.count);
  }

  @override
  Future<int?> deletedCount() async {
    final result = await _cases.list(
      _query(
        const TransactionFilter(period: PeriodPreset.allTime),
        pageSize: 1,
        deleted: true,
      ),
    );
    return result.fold((_) => null, (page) => page.summary.count);
  }

  @override
  Future<bool> undoRemove(TransactionBundle bundle) async {
    final removed = await _cases.read(bundle.id);
    return removed.fold((error) {
      _fail(error);
      notifyListeners();
      return false;
    }, (value) => value.deleted ? restore(value) : Future.value(true));
  }

  @override
  Future<TransactionBundle?> open(String id) async {
    if (_writing || _stage != AuthStage.unlocked) return null;
    final epoch = ++_epoch;
    _writing = true;
    failure = null;
    notifyListeners();
    final result = await _cases.read(id);
    if (epoch != _epoch) return null;
    TransactionBundle? bundle;
    result.fold(_fail, (value) => bundle = value);
    _writing = false;
    notifyListeners();
    return bundle;
  }

  Future<bool> _afterWrite(
    int epoch,
    Either<AuthFailure, Object> result,
    void Function() track, {
    String? clientId,
    String? serverId,
  }) async {
    if (epoch != _epoch) return false;
    if (result.isRight()) {
      await _sync.acknowledge(clientId: clientId, serverId: serverId);
      if (epoch != _epoch) return false;
    }
    result.fold(_fail, (_) => track());
    needsReload = failure?.code == AuthError.conflict;
    if (result.isRight()) {
      await _walletScreen.load();
      if (epoch != _epoch) return false;
      await _pageAt(++_listEpoch, replace: true);
    }
    if (epoch != _epoch) return false;
    _writing = false;
    _drainSyncReload();
    notifyListeners();
    return result.isRight();
  }

  bool _offline(Either<AuthFailure, Object> result) =>
      result.fold((error) => error.code == AuthError.network, (_) => false);

  Future<bool> _queue(
    int epoch,
    Future<void> Function() enqueue,
    void Function() track,
  ) async {
    await enqueue();
    if (epoch != _epoch) return false;
    track();
    _writing = false;
    _drainSyncReload();
    notifyListeners();
    return true;
  }

  void _trackSave(TransactionDraft draft, TransactionBundle? existing) {
    if (existing == null) {
      if (_tracked.add(draft.clientIds.first)) {
        _analytics.track(
          AnalyticsEvent.transactionCreated(switch (draft.type) {
            TransactionType.income => TransactionAnalyticsType.income,
            TransactionType.expense => TransactionAnalyticsType.expense,
            TransactionType.transfer => TransactionAnalyticsType.transfer,
            // Never created by the composer; only reconcile writes it.
            TransactionType.adjustment => TransactionAnalyticsType.expense,
            TransactionType.debt => TransactionAnalyticsType.expense,
            TransactionType.refund => TransactionAnalyticsType.expense,
            TransactionType.investment => TransactionAnalyticsType.expense,
          }),
        );
      }
    } else {
      _analytics.track(AnalyticsEvent.transactionEdited);
    }
  }

  @override
  Future<Tag?> createTag(String name, {required String clientId}) async {
    if (!canWrite) return null;
    final epoch = _epoch;
    final result = await _tagsUseCases.create(clientId: clientId, name: name);
    if (epoch != _epoch) return null;
    return result.fold(
      (error) {
        _fail(error);
        notifyListeners();
        return null;
      },
      (tag) {
        tags = List.unmodifiable([...tags, tag]);
        failure = null;
        notifyListeners();
        return tag;
      },
    );
  }

  @override
  Future<bool> save(
    TransactionDraft draft, {
    TransactionBundle? existing,
  }) async {
    if (!canWrite) return false;
    final epoch = ++_epoch;
    _writing = true;
    failure = null;
    notifyListeners();
    final result = await _cases.save(
      draft,
      wallets,
      currencies,
      categories,
      tags,
      existing: existing,
    );
    if (epoch != _epoch) return false;
    lastSaved = result.fold((_) => null, (bundle) => bundle);
    lastSavedAt = lastSaved == null ? null : DateTime.now();
    if (_offline(result)) {
      final prepared = prepareTransaction(
        draft,
        wallets,
        currencies,
        categories,
        tags,
        limits: _limits.requireLimits,
        existing: existing,
      );
      return prepared.fold(
        (_) async {
          _fail(const AuthFailure(AuthError.network));
          _writing = false;
          notifyListeners();
          return false;
        },
        (command) => _queue(
          epoch,
          () => _sync.enqueue(
            mutationFromCommand(command, serverId: existing?.id),
          ),
          () => _trackSave(draft, existing),
        ),
      );
    }
    return _afterWrite(
      epoch,
      result,
      () => _trackSave(draft, existing),
      clientId: draft.clientIds.first,
      serverId: existing?.id,
    );
  }

  @override
  Future<bool> saveQueued(TransactionDraft draft, SyncQueueItem item) async {
    if (!canWrite) return false;
    final epoch = ++_epoch;
    _writing = true;
    failure = null;
    notifyListeners();
    // An update keeps the version it was queued with; a create has none.
    final prepared = prepareTransaction(
      draft,
      wallets,
      currencies,
      categories,
      tags,
      limits: _limits.requireLimits,
      existing: item.serverId == null ? null : bundleFromQueueItem(item),
    );
    final error = prepared.fold<AuthFailure?>((value) => value, (_) => null);
    if (error != null) {
      _fail(error);
      _writing = false;
      notifyListeners();
      return false;
    }
    final command = prepared.getOrElse(() => throw StateError('unreachable'));
    await _sync.enqueue(mutationFromCommand(command, serverId: item.serverId));
    if (epoch != _epoch) return false;
    // Not a new transaction and not stored yet: nothing to mark or undo.
    lastSaved = null;
    lastSavedAt = null;
    _writing = false;
    _drainSyncReload();
    notifyListeners();
    unawaited(_sync.flush());
    return true;
  }

  @override
  Future<bool> adjust(TransactionBundle bundle, BigInt signedMinor) async {
    if (!canWrite || bundle.deleted) return false;
    final epoch = ++_epoch;
    _writing = true;
    failure = null;
    notifyListeners();
    final result = await _cases.adjust(bundle, signedMinor);
    if (epoch != _epoch) return false;
    lastSaved = result.fold((_) => null, (b) => b);
    return _afterWrite(
      epoch,
      result,
      () => _analytics.track(AnalyticsEvent.transactionEdited),
      serverId: bundle.id,
    );
  }

  @override
  Future<bool> remove(
    TransactionBundle bundle, {
    RefundDisposition? refunds,
  }) async {
    if (!canWrite || bundle.deleted) return false;
    final epoch = ++_epoch;
    _writing = true;
    failure = null;
    notifyListeners();
    final result = await _cases.remove(bundle, refunds: refunds);
    if (epoch != _epoch) return false;
    final hasRefunds = refunds != null || bundle.refunded > BigInt.zero;
    if (_offline(result) && !hasRefunds) {
      return _queue(
        epoch,
        () => _sync.enqueue(mutationFromBundle(bundle, SyncAction.delete)),
        () => _analytics.track(AnalyticsEvent.transactionDeleted),
      );
    }
    return _afterWrite(
      epoch,
      result,
      () => _analytics.track(AnalyticsEvent.transactionDeleted),
      clientId: bundle.legs.first.clientId,
      serverId: bundle.id,
    );
  }

  @override
  Future<bool> refund(
    TransactionBundle original, {
    required String clientId,
    required String accountId,
    required BigInt amountMinor,
    required String occurredOn,
  }) async {
    if (!canWrite || original.deleted) return false;
    final epoch = ++_epoch;
    _writing = true;
    failure = null;
    notifyListeners();
    final result = await _cases.refund(
      original,
      RefundCommand(
        clientId: clientId,
        accountId: accountId,
        amountMinor: amountMinor,
        occurredOn: occurredOn,
      ),
    );
    if (epoch != _epoch) return false;
    return _afterWrite(epoch, result, () {}, serverId: original.id);
  }

  @override
  Future<bool> restore(TransactionBundle bundle) async {
    if (!canWrite) return false;
    final epoch = ++_epoch;
    _writing = true;
    failure = null;
    notifyListeners();
    final result = await _cases.restore(bundle, wallets);
    if (epoch != _epoch) return false;
    if (_offline(result)) {
      return _queue(
        epoch,
        () => _sync.enqueue(mutationFromBundle(bundle, SyncAction.restore)),
        () {},
      );
    }
    return _afterWrite(
      epoch,
      result,
      () {},
      clientId: bundle.legs.first.clientId,
      serverId: bundle.id,
    );
  }

  @override
  void dispose() {
    _epoch++;
    _listEpoch++;
    _auth.removeListener(_authChanged);
    _sync.removeListener(_syncChanged);
    _walletScreen.removeListener(_walletsChanged);
    unawaited(_categoryChanges.cancel());
    unawaited(_tagChanges.cancel());
    super.dispose();
  }
}

String _deviceToday() {
  final now = DateTime.now();
  return '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}
