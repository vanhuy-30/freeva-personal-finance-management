import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../core/logging/app_logger.dart';
import '../../auth/data/authorized_api.dart';
import '../../auth/domain/auth_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../domain/sync_item.dart';
import '../domain/sync_repository.dart';
import 'sync_queue_vault.dart';

@LazySingleton(as: SyncRepository)
class SyncRepositoryImpl implements SyncRepository {
  SyncRepositoryImpl(this._api, this._vault, this._logger);

  final AuthorizedApi _api;
  final SyncQueueVault _vault;
  final AppLogger _logger;

  // The parsed queue lives in memory after the first read: every later read
  // or write skips the secure-storage read and the JSON decode, and a write
  // costs one encode and one storage write.
  bool _loaded = false;
  List<SyncQueueItem> _items = const [];
  DateTime? _stamp;
  SyncRetention _retention = const SyncRetention();

  Future<Map<String, dynamic>?> _readMap() async {
    final raw = await _vault.read();
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      _logger.error('sync queue unreadable');
      return null;
    }
  }

  Future<void> _load() async {
    if (_loaded) return;
    final map = await _readMap();
    final items = map?['items'];
    if (items is List) {
      try {
        _items = [
          for (final item in items) _item(item as Map<String, dynamic>),
        ];
      } catch (_) {
        _logger.error('sync queue unreadable');
        _items = const [];
      }
    }
    final stamp = map?['lastSyncedAt'];
    _stamp = stamp is String ? DateTime.tryParse(stamp)?.toUtc() : null;
    final owner = map?['owner'];
    _retention = SyncRetention(
      owner: owner is String ? owner : null,
      waiting: map?['waiting'] == true,
    );
    _loaded = true;
  }

  @override
  Future<List<SyncQueueItem>> read() async {
    await _load();
    return List.of(_items);
  }

  @override
  Future<DateTime?> lastSyncedAt() async {
    await _load();
    return _stamp;
  }

  @override
  Future<SyncRetention> readRetention() async {
    await _load();
    return _retention;
  }

  @override
  Future<void> writeRetention(SyncRetention value) async {
    await _load();
    _retention = value;
    await _persist();
  }

  Future<void> _persist() async {
    if (_items.isEmpty && _stamp == null && _retention.isEmpty) {
      await _vault.delete();
      return;
    }
    await _vault.write(
      jsonEncode({
        'items': [for (final item in _items) _json(item)],
        if (_stamp != null) 'lastSyncedAt': _stamp!.toUtc().toIso8601String(),
        if (_retention.owner != null) 'owner': _retention.owner,
        if (_retention.waiting) 'waiting': true,
      }),
    );
  }

  @override
  Future<void> write(List<SyncQueueItem> items) async {
    await _load();
    _items = List.of(items);
    await _persist();
  }

  @override
  Future<void> markSynced(DateTime at) async {
    await _load();
    _stamp = at;
    await _persist();
  }

  @override
  Future<void> clear() async {
    _items = const [];
    _stamp = null;
    _retention = const SyncRetention();
    _loaded = true;
    await _vault.delete();
  }

  @override
  Future<Either<AuthFailure, List<SyncItemResult>>> submit(
    List<SyncQueueItem> batch,
  ) async {
    final result = await _api.request(
      'POST',
      'sync',
      body: {
        'schemaVersion': syncSchemaVersion,
        'operations': [for (final item in batch) _operation(item)],
      },
    );
    return result.fold(left, (json) {
      try {
        final results = json['results'];
        if (results is! List) {
          return left(const AuthFailure(AuthError.unavailable));
        }
        return right([
          for (final item in results) _result(item as Map<String, dynamic>),
        ]);
      } catch (_) {
        return left(const AuthFailure(AuthError.unavailable));
      }
    });
  }

  Map<String, dynamic> _operation(SyncQueueItem item) {
    switch (item.action) {
      case SyncAction.create:
        return {'opId': item.opId, 'action': 'create', 'body': _body(item)};
      case SyncAction.update:
        return {
          'opId': item.opId,
          'action': 'update',
          'id': item.serverId,
          'body': _body(item, version: item.version),
        };
      case SyncAction.delete:
        return {
          'opId': item.opId,
          'action': 'delete',
          'id': item.serverId,
          'version': item.version,
        };
      case SyncAction.restore:
        return {
          'opId': item.opId,
          'action': 'update',
          'id': item.serverId,
          'body': {'version': item.version, 'deleted': false},
        };
    }
  }

  Map<String, dynamic> _body(SyncQueueItem item, {int? version}) => {
    if (version == null) 'type': item.type?.name,
    if (version != null) 'version': version,
    'occurredOn': item.occurredOn,
    'occurredTime': item.occurredTime,
    'categoryId': item.categoryId,
    'notes': item.notes,
    'merchant': item.merchant,
    'tagIds': item.tagIds,
    'legs': [
      for (final leg in item.legs)
        {
          'clientId': leg.clientId,
          'accountId': leg.accountId,
          'currencyCode': leg.currencyCode,
          'amountMinor': leg.amountMinor,
        },
    ],
    'fx': item.rate == null
        ? null
        : {'rate': item.rate, 'quotedAt': item.quotedAt},
  };
}

Map<String, dynamic> _json(SyncQueueItem item) => {
  'opId': item.opId,
  'clientId': item.clientId,
  'serverId': item.serverId,
  'action': item.action.name,
  'type': item.type?.name,
  'occurredOn': item.occurredOn,
  'occurredTime': item.occurredTime,
  'categoryId': item.categoryId,
  'notes': item.notes,
  'merchant': item.merchant,
  'tagIds': item.tagIds,
  'legs': [
    for (final leg in item.legs)
      {
        'clientId': leg.clientId,
        'accountId': leg.accountId,
        'currencyCode': leg.currencyCode,
        'amountMinor': leg.amountMinor,
      },
  ],
  'rate': item.rate,
  'quotedAt': item.quotedAt,
  'version': item.version,
  'createdAt': item.createdAt.toUtc().toIso8601String(),
  'serverUpdatedAt': item.serverUpdatedAt?.toUtc().toIso8601String(),
  'retryCount': item.retryCount,
  'status': item.status.name,
  'review': item.review,
  'reason': item.reason?.name,
  'server': item.server == null ? null : _copyJson(item.server!),
};

Map<String, dynamic> _copyJson(SyncServerCopy copy) => {
  'id': copy.id,
  'version': copy.version,
  'occurredOn': copy.occurredOn,
  'occurredTime': copy.occurredTime,
  'amountMinor': copy.amountMinor,
  'currencyCode': copy.currencyCode,
  'categoryId': copy.categoryId,
  'notes': copy.notes,
  'merchant': copy.merchant,
  'updatedAt': copy.updatedAt?.toUtc().toIso8601String(),
};

SyncServerCopy _copyFrom(Map<String, dynamic> json) => SyncServerCopy(
  id: json['id'] as String,
  version: json['version'] as int,
  occurredOn: json['occurredOn'] as String,
  occurredTime: json['occurredTime'] as String?,
  amountMinor: json['amountMinor'] as String,
  currencyCode: json['currencyCode'] as String,
  categoryId: json['categoryId'] as String?,
  notes: json['notes'] as String?,
  merchant: json['merchant'] as String?,
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String).toUtc(),
);

/// The server's bundle as the compact copy kept for comparing. For a transfer
/// the money-out leg stands for it.
SyncServerCopy? _copyOfBundle(Object? transaction) {
  if (transaction is! Map<String, dynamic>) return null;
  final legs = transaction['legs'];
  if (legs is! List || legs.isEmpty) return null;
  final list = legs.cast<Map<String, dynamic>>();
  final leg = list.firstWhere(
    (l) => (l['amountMinor'] as String).startsWith('-'),
    orElse: () => list.first,
  );
  final stamp = leg['updatedAt'];
  return SyncServerCopy(
    id: leg['id'] as String,
    version: leg['version'] as int,
    occurredOn: leg['occurredOn'] as String,
    occurredTime: leg['occurredTime'] as String?,
    amountMinor: leg['amountMinor'] as String,
    currencyCode: leg['currencyCode'] as String,
    categoryId: leg['categoryId'] as String?,
    notes: leg['notes'] as String?,
    merchant: leg['merchant'] as String?,
    updatedAt: stamp is String ? DateTime.tryParse(stamp)?.toUtc() : null,
  );
}

SyncQueueItem _item(Map<String, dynamic> json) {
  final legs = json['legs'];
  final tagIds = json['tagIds'];
  return SyncQueueItem(
    opId: json['opId'] as String,
    clientId: json['clientId'] as String,
    serverId: json['serverId'] as String?,
    action: SyncAction.values.byName(json['action'] as String),
    type: json['type'] == null
        ? null
        : TransactionType.values.byName(json['type'] as String),
    occurredOn: json['occurredOn'] as String?,
    occurredTime: json['occurredTime'] as String?,
    categoryId: json['categoryId'] as String?,
    notes: json['notes'] as String?,
    merchant: json['merchant'] as String?,
    tagIds: tagIds is List
        ? List.unmodifiable(tagIds.cast<String>())
        : const [],
    legs: legs is List
        ? [
            for (final leg in legs.cast<Map<String, dynamic>>())
              SyncLeg(
                clientId: leg['clientId'] as String,
                accountId: leg['accountId'] as String,
                currencyCode: leg['currencyCode'] as String,
                amountMinor: leg['amountMinor'] as String,
              ),
          ]
        : const [],
    rate: json['rate'] as String?,
    quotedAt: json['quotedAt'] as String?,
    version: json['version'] as int?,
    createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
    serverUpdatedAt: json['serverUpdatedAt'] == null
        ? null
        : DateTime.parse(json['serverUpdatedAt'] as String).toUtc(),
    retryCount: json['retryCount'] as int? ?? 0,
    status: SyncItemStatus.values.byName(json['status'] as String),
    review: json['review'] == true,
    reason: json['reason'] == null
        ? null
        : SyncReason.values.byName(json['reason'] as String),
    server: json['server'] == null
        ? null
        : _copyFrom(json['server'] as Map<String, dynamic>),
  );
}

SyncItemResult _result(Map<String, dynamic> json) {
  final transaction = json['transaction'];
  final copy = _copyOfBundle(transaction);
  final duplicates = json['duplicates'];
  final error = json['error'];
  return SyncItemResult(
    opId: json['opId'] as String,
    status: json['status'] as String,
    review: json['review'] == true,
    duplicateHint: duplicates is List && duplicates.isNotEmpty,
    serverUpdatedAt: copy?.updatedAt,
    errorCode: error is Map<String, dynamic> ? error['code'] as String? : null,
    server: json['status'] == 'conflict' ? copy : null,
    transactionId: copy?.id,
    duplicateIds: duplicates is List
        ? [
            for (final d in duplicates)
              if (d is Map<String, dynamic>) d['id'] as String,
          ]
        : const [],
  );
}
