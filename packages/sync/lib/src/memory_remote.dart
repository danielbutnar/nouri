/// An in-memory [SyncRemote] with Firestore's precondition semantics: one server shared by several simulated
/// devices in tests (packages/sync and the app). Counts reads and writes the way Firestore bills them.
library;

import 'firestore.dart';
import 'policy.dart';
import 'remote.dart';

class MemorySyncRemote implements SyncRemote {
  final Map<String, RemoteRecord> docs = {};

  /// Documents written (committed writes), and documents read (a query returning nothing costs one).
  int writes = 0;
  int reads = 0;

  /// When set, every call throws it (e.g. to simulate being offline).
  Object? failWith;

  /// Called before a commit is applied (tests use it to slip in another device's write).
  Future<void> Function(List<RemoteWrite> writes)? beforeCommit;

  /// When set and it answers false, a commit that writes (not only removes) a record is refused as the rules refuse
  /// it while the account's sync is off (review round 2). [MemorySyncAccount] sets it from its consent.
  bool Function()? writesAllowed;

  /// When set, a commit with a write that needs a health kind this answers without ([healthKindsNeeded]) is refused
  /// as the rules refuse it (review round 3; S5.5). [MemorySyncAccount] sets it from the account's kinds.
  Set<HealthKind> Function()? healthKindsAllowed;

  int _clock = 0;

  @override
  int maxBatch;

  MemorySyncRemote({this.maxBatch = 500});

  DateTime _tick() => DateTime.utc(2026, 12, 16).add(Duration(microseconds: ++_clock));

  void _check() {
    if (failWith != null) throw failWith!;
  }

  @override
  Future<List<RemoteRecord>> changedSince(DateTime? since) async {
    _check();
    final out = [
      for (final d in docs.values)
        if (since == null || d.serverUpdatedAt!.isAfter(since)) d,
    ]..sort((a, b) => a.serverUpdatedAt!.compareTo(b.serverUpdatedAt!));
    reads += out.isEmpty ? 1 : out.length;
    return out;
  }

  @override
  Future<List<RemoteRecord>> all() async {
    _check();
    reads += docs.isEmpty ? 1 : docs.length;
    return docs.values.toList();
  }

  @override
  Future<RemoteRecord?> get(String key) async {
    _check();
    reads++;
    return docs[key];
  }

  @override
  Future<List<RemoteWriteResult>> commit(List<RemoteWrite> writes) async {
    _check();
    if (writes.length > maxBatch) throw ArgumentError('At most $maxBatch writes per commit.');
    await beforeCommit?.call(writes);
    if (writes.any((w) => !w.remove) && !(writesAllowed?.call() ?? true)) {
      throw const FirestoreException(FirestoreErrorKind.permissionDenied, 'PERMISSION_DENIED', 'sync is off');
    }
    if (healthKindsAllowed?.call() case final allowed?
        when writes.any(
          (w) => !w.remove && !allowed.containsAll(healthKindsNeeded(w.key, w.data, deleted: w.deleted)),
        )) {
      throw const FirestoreException(FirestoreErrorKind.permissionDenied, 'PERMISSION_DENIED', 'health kind is off');
    }
    for (final w in writes) {
      final current = docs[w.key];
      if (w.ifAbsent && current != null) throw SyncConflict('${w.key} exists');
      if (w.ifUpdateTime != null && current?.updateTime != w.ifUpdateTime) throw SyncConflict('${w.key} changed');
    }
    final time = _tick();
    final results = <RemoteWriteResult>[];
    for (final w in writes) {
      if (w.remove) {
        docs.remove(w.key);
        results.add(const RemoteWriteResult(null, null));
        continue;
      }
      final updateTime = time.toIso8601String();
      docs[w.key] = RemoteRecord(
        key: w.key,
        version: w.version,
        savedAt: w.savedAt,
        data: w.data,
        deleted: w.deleted,
        device: 'memory',
        updateTime: updateTime,
        serverUpdatedAt: time,
      );
      results.add(RemoteWriteResult(updateTime, time));
    }
    this.writes += writes.length;
    return results;
  }

  /// Writes [key] as another device would (outside any engine).
  void put(String key, {required String data, int version = 1, bool deleted = false, String savedAt = ''}) {
    final time = _tick();
    docs[key] = RemoteRecord(
      key: key,
      version: version,
      savedAt: savedAt,
      data: data,
      deleted: deleted,
      device: 'other',
      updateTime: time.toIso8601String(),
      serverUpdatedAt: time,
    );
  }
}
