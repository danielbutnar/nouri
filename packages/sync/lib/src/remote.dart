/// The server side of sync: the person's `users/{uid}/records/{key}` documents (phase 5 spec, "Firestore layout").
/// [FirestoreSyncRemote] is the real one; tests may use an in-memory one that keeps the same contract.
library;

import 'firestore.dart';

/// One record as the server holds it: `{version, savedAt, data (JSON text), deleted, serverUpdatedAt, device}`.
class RemoteRecord {
  final String key;
  final int version;
  final String savedAt;

  /// The record's `data` as JSON text; empty for a tombstone.
  final String data;
  final bool deleted;
  final String device;

  /// The server's exact `updateTime` (the push precondition).
  final String updateTime;

  /// The server's request time of the last write (the pull cursor).
  final DateTime? serverUpdatedAt;

  const RemoteRecord({
    required this.key,
    required this.version,
    required this.savedAt,
    required this.data,
    required this.deleted,
    required this.device,
    required this.updateTime,
    this.serverUpdatedAt,
  });

  @override
  String toString() => 'RemoteRecord($key v$version${deleted ? ' deleted' : ''} @ $updateTime)';
}

/// One write of a push. [put] replaces the record (a tombstone has [deleted] true and empty [data]); [remove]
/// deletes the document.
class RemoteWrite {
  final String key;
  final bool remove;
  final int version;
  final String savedAt;
  final String data;
  final bool deleted;

  /// Precondition: the server's `updateTime` must still be this ([ifUpdateTime]), or the document must not exist
  /// ([ifAbsent]). Neither: unconditional.
  final String? ifUpdateTime;
  final bool ifAbsent;

  const RemoteWrite.put(
    this.key, {
    required this.version,
    required this.savedAt,
    required this.data,
    this.deleted = false,
    this.ifUpdateTime,
    this.ifAbsent = false,
  }) : remove = false;

  const RemoteWrite.remove(this.key)
    : remove = true,
      version = 0,
      savedAt = '',
      data = '',
      deleted = false,
      ifUpdateTime = null,
      ifAbsent = false;
}

/// The result of one write: the new `updateTime` and `serverUpdatedAt` (null for a removal).
class RemoteWriteResult {
  final String? updateTime;
  final DateTime? serverUpdatedAt;
  const RemoteWriteResult(this.updateTime, this.serverUpdatedAt);
}

/// A push precondition failed: some record changed on the server since this device's base.
class SyncConflict implements Exception {
  final String message;
  const SyncConflict([this.message = '']);
  @override
  String toString() => 'SyncConflict($message)';
}

abstract interface class SyncRemote {
  /// Records whose `serverUpdatedAt` is after [since] (all when null), oldest first.
  Future<List<RemoteRecord>> changedSince(DateTime? since);

  /// Every record of the person (tombstones included).
  Future<List<RemoteRecord>> all();

  /// One record; null when the document does not exist.
  Future<RemoteRecord?> get(String key);

  /// Applies [writes] atomically (at most [maxBatch]). Throws [SyncConflict] when a precondition fails; nothing is
  /// written then.
  Future<List<RemoteWriteResult>> commit(List<RemoteWrite> writes);

  /// The most writes one [commit] may carry.
  int get maxBatch;
}

/// [SyncRemote] over Firestore: `users/{uid}/records/{key}`.
class FirestoreSyncRemote implements SyncRemote {
  final FirestoreClient client;
  final String uid;

  /// The device name written into each record (`device`, 1 to 64 characters; firebase/firestore.rules).
  final String device;

  FirestoreSyncRemote(this.client, {required this.uid, required this.device}) {
    if (device.isEmpty || device.length > 64) throw ArgumentError.value(device, 'device', '1 to 64 characters');
  }

  @override
  int get maxBatch => 500;

  String get _parent => 'users/$uid';
  String _path(String key) => 'users/$uid/records/$key';

  static RemoteRecord _record(FirestoreDocument doc) {
    final f = doc.fields;
    final ts = f['serverUpdatedAt'];
    return RemoteRecord(
      key: doc.id,
      version: (f['version'] as num?)?.toInt() ?? 0,
      savedAt: f['savedAt'] as String? ?? '',
      data: f['data'] as String? ?? '',
      deleted: f['deleted'] == true,
      device: f['device'] as String? ?? '',
      updateTime: doc.updateTime,
      serverUpdatedAt: ts is DateTime ? ts : null,
    );
  }

  @override
  Future<List<RemoteRecord>> changedSince(DateTime? since) async {
    final docs = await client.runQuery(
      parent: _parent,
      collection: 'records',
      where: since == null ? null : FieldFilter('serverUpdatedAt', FilterOp.greaterThan, since.toUtc()),
      orderBy: const [OrderBy('serverUpdatedAt')],
    );
    return [for (final d in docs) _record(d)];
  }

  @override
  Future<List<RemoteRecord>> all() async => [
    for (final d in await client.listDocuments('$_parent/records')) _record(d),
  ];

  @override
  Future<RemoteRecord?> get(String key) async {
    final doc = await client.get(_path(key));
    return doc == null ? null : _record(doc);
  }

  @override
  Future<List<RemoteWriteResult>> commit(List<RemoteWrite> writes) async {
    if (writes.isEmpty) return const [];
    if (writes.length > maxBatch) throw ArgumentError('At most $maxBatch writes per commit.');
    final CommitResult result;
    try {
      result = await client.commit([
        for (final w in writes)
          if (w.remove)
            FirestoreWrite.delete(_path(w.key))
          else
            FirestoreWrite.set(
              _path(w.key),
              {'version': w.version, 'savedAt': w.savedAt, 'data': w.data, 'deleted': w.deleted, 'device': device},
              serverTimestamps: const ['serverUpdatedAt'],
              precondition: w.ifUpdateTime != null
                  ? Precondition.updateTime(w.ifUpdateTime!)
                  : w.ifAbsent
                  ? const Precondition.exists(false)
                  : null,
            ),
      ]);
    } on FirestoreException catch (e) {
      // An updateTime precondition on a document deleted meanwhile answers NOT_FOUND: also a conflict.
      if (e.kind == FirestoreErrorKind.conflict || e.kind == FirestoreErrorKind.notFound) {
        throw SyncConflict(e.toString());
      }
      rethrow;
    }
    return [
      for (final r in result.writeResults)
        RemoteWriteResult(
          r.updateTime,
          r.transformResults.isNotEmpty && r.transformResults.first is DateTime
              ? r.transformResults.first as DateTime
              : null,
        ),
    ];
  }
}
