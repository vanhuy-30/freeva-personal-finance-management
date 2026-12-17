import 'package:dartz/dartz.dart';

import '../../auth/domain/auth_repository.dart';
import 'sync_item.dart';

/// Whose changes are in the queue, and whether they wait for that account to
/// sign in again after the session ran out.
class SyncRetention {
  const SyncRetention({this.owner, this.waiting = false});

  /// Normalised email of the account that made the queued changes.
  final String? owner;
  final bool waiting;

  bool get isEmpty => owner == null && !waiting;

  SyncRetention copyWith({String? owner, bool? waiting}) => SyncRetention(
    owner: owner ?? this.owner,
    waiting: waiting ?? this.waiting,
  );
}

abstract class SyncRepository {
  Future<List<SyncQueueItem>> read();
  Future<void> write(List<SyncQueueItem> items);

  /// When a batch was last accepted by the server; null before the first.
  Future<DateTime?> lastSyncedAt();
  Future<void> markSynced(DateTime at);

  Future<SyncRetention> readRetention();
  Future<void> writeRetention(SyncRetention value);

  /// Forgets the queue, the last sync time and the owner (sign-out).
  Future<void> clear();
  Future<Either<AuthFailure, List<SyncItemResult>>> submit(
    List<SyncQueueItem> batch,
  );
}
