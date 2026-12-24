import 'package:dartz/dartz.dart';
import 'package:fake_async/fake_async.dart';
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

import '../auth/fakes.dart';
import '../transactions/transaction_view_model_test.dart';
import '../../support/server_config_fixture.dart';

void main() {
  late DefaultAuthViewModel auth;
  late RecordingAnalytics analytics;

  setUp(() {
    analytics = RecordingAnalytics();
    auth =
        DefaultAuthViewModel(
            DefaultAuthUseCases(
              AuthRepositoryImpl(
                FakeApi(),
                MemoryVault(),
                FakeBiometrics(),
                testServerConfigModel(),
              ),
              testServerConfigModel(),
            ),
          )
          ..stage = AuthStage.unlocked
          ..hasPin = true
          ..ready = true;
  });

  tearDown(() => auth.dispose());

  test('network retry and rejection do not record amounts', () async {
    final repository = _Repository([_item('one')]);
    final model = _model(repository, auth, analytics);
    repository.failure = const AuthFailure(AuthError.network);
    await model.flush();
    expect(model.items.single.retryCount, 1);
    expect(model.items.single.status, SyncItemStatus.pending);
    expect(analytics.events.single['event'], 'sync_failed');
    expect(analytics.events.single.containsKey('notes'), isFalse);
    expect('${analytics.events}', isNot(contains('secret-note')));
    expect('${analytics.events}', isNot(contains('150000')));

    repository.failure = null;
    repository.results = [
      const SyncItemResult(
        opId: 'one',
        status: 'rejected',
        review: false,
        duplicateHint: false,
      ),
    ];
    await model.flush();
    expect(model.items.single.status, SyncItemStatus.failed);
    expect(analytics.events, hasLength(2));
    model.dispose();
  });

  test(
    'conflict is kept and schema mismatch does not clear the queue',
    () async {
      final repository = _Repository([_item('one')]);
      final model = _model(repository, auth, analytics);
      repository.results = [
        SyncItemResult(
          opId: 'one',
          status: 'conflict',
          review: true,
          duplicateHint: false,
          serverUpdatedAt: DateTime.utc(2026, 1, 16),
        ),
      ];
      await model.flush();
      expect(model.items.single.status, SyncItemStatus.conflict);
      expect(model.items.single.review, isTrue);
      expect(model.items.single.serverUpdatedAt, DateTime.utc(2026, 1, 16));
      expect(analytics.events, isEmpty);

      repository.failure = const AuthFailure(
        AuthError.conflict,
        serverCode: 'SYNC_SCHEMA_MISMATCH',
      );
      repository.items = [_item('two')];
      model.items = repository.items;
      await model.flush();
      expect(model.schemaMismatch, isTrue);
      expect(model.items, hasLength(1));
      expect(analytics.events, isEmpty);
      model.dispose();
    },
  );

  test(
    'a 409 that is not the schema mismatch does not park the queue',
    () async {
      final repository = _Repository([_item('one')]);
      final model = _model(repository, auth, analytics);
      for (final failure in [
        const AuthFailure(AuthError.conflict),
        const AuthFailure(
          AuthError.conflict,
          serverCode: 'TRANSACTION_CONFLICT',
        ),
      ]) {
        repository.failure = failure;
        await model.flush();
        expect(model.schemaMismatch, isFalse, reason: '${failure.serverCode}');
        // Still queued, still pending: the next flush tries again.
        expect(model.items.single.status, SyncItemStatus.pending);
      }
      model.dispose();
    },
  );

  test(
    'applied and replayed leave the queue and a batch stops at 50',
    () async {
      final queued = [
        for (var i = 0; i < 51; i++)
          _item(
            'op-$i',
            clientId:
                '00000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
            createdAt: DateTime.utc(2026, 1, 1, 0, i),
          ),
      ];
      final repository = _Repository(queued);
      final model = _model(repository, auth, analytics);
      await model.flush();
      expect(repository.batches.single, hasLength(50));
      expect(model.items.single.opId, 'op-50');

      repository.results = [
        const SyncItemResult(
          opId: 'op-50',
          status: 'replayed',
          review: false,
          duplicateHint: true,
          transactionId: 'new-1',
          duplicateIds: ['old-1'],
        ),
      ];
      await model.flush();
      expect(model.items, isEmpty);
      expect(model.duplicate?.newId, 'new-1');
      expect(model.duplicate?.existingId, 'old-1');
      expect('${analytics.events}', isNot(contains('op-50')));
      model.dispose();
    },
  );

  test(
    'tracks how the last attempt went and when the server last answered',
    () async {
      final repository = _Repository([_item('one')]);
      final model = _model(repository, auth, analytics);
      repository.failure = const AuthFailure(AuthError.network);
      await model.flush();
      expect(model.link, SyncLink.offline);
      expect(model.lastSyncedAt, isNull);
      repository.failure = const AuthFailure(AuthError.unavailable);
      await model.flush();
      expect(model.link, SyncLink.unavailable);
      repository.failure = null;
      await model.flush();
      expect(model.link, SyncLink.ok);
      expect(model.lastSyncedAt, isNotNull);
      expect(repository.stamp, model.lastSyncedAt);
      await model.clear();
      expect(model.lastSyncedAt, isNull);
    },
  );

  test(
    'a change queued offline goes out by itself once the network is back',
    () {
      fakeAsync((async) {
        final repository = _Repository(const [])
          ..failure = const AuthFailure(AuthError.network);
        final model = _model(repository, auth, analytics);
        async.flushMicrotasks();
        model.enqueue(_mutation());
        async.elapse(const Duration(seconds: 12));
        expect(repository.batches, isNotEmpty);
        expect(model.items, hasLength(1));
        expect(model.link, SyncLink.offline);

        repository.failure = null;
        async.elapse(const Duration(seconds: 61));
        expect(model.items, isEmpty);
        expect(model.link, SyncLink.ok);

        final sent = repository.batches.length;
        async.elapse(const Duration(minutes: 10));
        expect(repository.batches, hasLength(sent));
        model.dispose();
      });
    },
  );

  test('waits longer between tries and counts one failure while offline', () {
    fakeAsync((async) {
      final repository = _Repository([_item('one')])
        ..failure = const AuthFailure(AuthError.network);
      final model = _model(repository, auth, analytics);
      async.elapse(const Duration(minutes: 10));
      expect(repository.batches.length, inInclusiveRange(8, 14));
      expect(analytics.events, hasLength(1));
      model.dispose();
      final sent = repository.batches.length;
      async.elapse(const Duration(minutes: 10));
      expect(repository.batches, hasLength(sent));
    });
  });

  test('locking the app stops the tries', () {
    fakeAsync((async) {
      final repository = _Repository([_item('one')])
        ..failure = const AuthFailure(AuthError.network);
      final model = _model(repository, auth, analytics);
      async.flushMicrotasks();
      auth.lock();
      final sent = repository.batches.length;
      async.elapse(const Duration(minutes: 10));
      expect(repository.batches, hasLength(sent));
      model.dispose();
    });
  });

  test('retry sends a failed change again and leaves the others', () async {
    final failed = _item(
      'one',
    ).copyWith(status: SyncItemStatus.failed, reason: SyncReason.unavailable);
    final repository = _Repository([failed, _item('two')]);
    final model = _model(repository, auth, analytics);
    await model.flush();
    expect(model.items.map((i) => i.opId), ['one']);
    await model.retry('one');
    expect(model.items, isEmpty);
    expect(repository.batches.last.single.opId, 'one');
  });

  test('each alike pair is asked about once, in order', () async {
    final repository = _Repository([_item('one'), _item('two')])
      ..results = const [
        SyncItemResult(
          opId: 'one',
          status: 'applied',
          review: false,
          duplicateHint: true,
          transactionId: 'n1',
          duplicateIds: ['o1'],
        ),
        SyncItemResult(
          opId: 'two',
          status: 'applied',
          review: false,
          duplicateHint: true,
          transactionId: 'n2',
          duplicateIds: ['o2'],
        ),
      ];
    final model = _model(repository, auth, analytics);
    await model.flush();
    expect(model.duplicate?.newId, 'n1');
    model.dismissDuplicate();
    expect(model.duplicate?.newId, 'n2');
    model.dismissDuplicate();
    expect(model.duplicate, isNull);
  });

  test(
    'keeping this device\'s version sends it again on the server version',
    () async {
      final conflict = _item('one').copyWith(
        action: SyncAction.update,
        serverId: 'srv-1',
        version: 1,
        status: SyncItemStatus.conflict,
        reason: SyncReason.changedElsewhere,
        server: const SyncServerCopy(
          id: 'srv-1',
          version: 4,
          occurredOn: '2026-10-22',
          amountMinor: '-60000',
          currencyCode: 'VND',
        ),
      );
      final repository = _Repository([conflict]);
      final model = _model(repository, auth, analytics);
      // Let the flush the view model starts on creation finish first.
      await Future<void>.delayed(Duration.zero);
      await model.keepLocal('one');
      expect(repository.batches.single.single.version, 4);
      expect(repository.batches.single.single.action, SyncAction.update);
      expect(model.items, isEmpty);
    },
  );

  test('sign-out clears the queue and lock keeps it', () async {
    final repository = _Repository(const []);
    repository.results = const [];
    final model = _model(repository, auth, analytics);
    await model.enqueue(
      const SyncMutation(
        action: SyncAction.create,
        clientId: '11111111-1111-4111-8111-111111111111',
        type: TransactionType.expense,
        occurredOn: '2026-01-15',
        notes: 'secret-note',
        legs: [
          SyncLeg(
            clientId: '11111111-1111-4111-8111-111111111111',
            accountId: 'card',
            currencyCode: 'VND',
            amountMinor: '-150000',
          ),
        ],
      ),
    );
    expect(model.items, hasLength(1));
    auth.lock();
    await Future<void>.delayed(Duration.zero);
    expect(model.items, hasLength(1));

    await auth.forgetDevice();
    await Future<void>.delayed(Duration.zero);
    expect(auth.stage, AuthStage.signedOut);
    expect(model.items, isEmpty);
    expect(repository.items, isEmpty);
    model.dispose();
  });
}

SyncMutation _mutation() => const SyncMutation(
  action: SyncAction.create,
  clientId: '11111111-1111-4111-8111-111111111111',
  type: TransactionType.expense,
  occurredOn: '2026-01-15',
  legs: [
    SyncLeg(
      clientId: '11111111-1111-4111-8111-111111111111',
      accountId: 'card',
      currencyCode: 'VND',
      amountMinor: '-150000',
    ),
  ],
);

DefaultSyncViewModel _model(
  _Repository repository,
  DefaultAuthViewModel auth,
  RecordingAnalytics analytics,
) {
  return DefaultSyncViewModel(DefaultSyncUseCases(repository), auth, analytics);
}

class _Repository implements SyncRepository {
  _Repository(this.items);

  List<SyncQueueItem> items;
  AuthFailure? failure;
  List<SyncItemResult>? results;
  final batches = <List<SyncQueueItem>>[];

  @override
  Future<List<SyncQueueItem>> read() async => items;

  @override
  Future<void> write(List<SyncQueueItem> value) async => items = value;

  DateTime? stamp;
  @override
  Future<DateTime?> lastSyncedAt() async => stamp;
  @override
  Future<void> markSynced(DateTime at) async => stamp = at;
  SyncRetention retention = const SyncRetention();
  @override
  Future<SyncRetention> readRetention() async => retention;
  @override
  Future<void> writeRetention(SyncRetention value) async => retention = value;

  @override
  Future<void> clear() async {
    items = const [];
    stamp = null;
  }

  @override
  Future<Either<AuthFailure, List<SyncItemResult>>> submit(
    List<SyncQueueItem> batch,
  ) async {
    batches.add(batch);
    if (failure != null) return left(failure!);
    return right(
      results ??
          [
            for (final item in batch)
              SyncItemResult(
                opId: item.opId,
                status: 'applied',
                review: false,
                duplicateHint: false,
              ),
          ],
    );
  }
}

SyncQueueItem _item(
  String opId, {
  String clientId = '11111111-1111-4111-8111-111111111111',
  DateTime? createdAt,
}) {
  return SyncQueueItem(
    opId: opId,
    clientId: clientId,
    action: SyncAction.create,
    type: TransactionType.expense,
    occurredOn: '2026-01-15',
    notes: 'secret-note',
    legs: [
      SyncLeg(
        clientId: clientId,
        accountId: 'card',
        currencyCode: 'VND',
        amountMinor: '-150000',
      ),
    ],
    createdAt: createdAt ?? DateTime.utc(2026, 1, 15),
    retryCount: 0,
    status: SyncItemStatus.pending,
    review: false,
  );
}
