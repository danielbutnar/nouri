/// What the sync engine keeps on the device (phase 5 spec, "Sync"): the person's records as the app stores them,
/// and, separately, per key the **base** (the last synced state) and a **dirty** flag, plus the time of the last pull.
/// The app keeps the metadata under its own prefix (`nouri-sync.`), cleared with "Delete all my data".
library;

import 'dart:convert';

/// The last synced state of one record key.
class SyncMeta {
  /// The record's `data` as last synced, as JSON text (already redacted: what the server holds). Null when there is
  /// no base: never synced, or the server copy is gone.
  final String? baseData;

  /// The server's exact `updateTime` of the base (the push precondition). Null when there is no base.
  final String? baseUpdateTime;

  /// The record format version of the base.
  final int baseVersion;

  /// The base is a tombstone ("Delete all my data" on some device).
  final bool baseDeleted;

  /// A local change waits to be pushed. Advisory: a push compares the record with the base anyway, so unchanged
  /// data is never re-pushed.
  final bool dirty;

  /// The server holds this key in a format version newer than this app knows. The engine leaves both copies alone
  /// until the app knows that version.
  final int? remoteNewer;

  /// The `data` text of a push sent but not confirmed (review round 4): the commit may have reached the server while
  /// its answer was lost (a timeout, a dropped connection). When the next pull finds exactly this text on the server,
  /// it is this device's own write and becomes the base, rather than a change made elsewhere that a counter would add
  /// a second time.
  final String? pendingData;

  const SyncMeta({
    this.baseData,
    this.baseUpdateTime,
    this.baseVersion = 0,
    this.baseDeleted = false,
    this.dirty = false,
    this.remoteNewer,
    this.pendingData,
  });

  static const empty = SyncMeta();

  bool get hasBase => baseUpdateTime != null;
  bool get hasLiveBase => hasBase && !baseDeleted;

  /// The data last synced is known but the server copy it matched is gone ([SyncEngine.detachBases]): the next push
  /// writes the record again, and a merge with a copy another device put back still uses it as the common base.
  bool get hasDetachedBase => baseUpdateTime == null && baseData != null && !baseDeleted;

  SyncMeta copyWith({
    bool? dirty,
    int? remoteNewer,
    bool clearRemoteNewer = false,
    String? pendingData,
    bool clearPending = false,
  }) => SyncMeta(
    baseData: baseData,
    baseUpdateTime: baseUpdateTime,
    baseVersion: baseVersion,
    baseDeleted: baseDeleted,
    dirty: dirty ?? this.dirty,
    remoteNewer: clearRemoteNewer ? null : (remoteNewer ?? this.remoteNewer),
    pendingData: clearPending ? null : (pendingData ?? this.pendingData),
  );

  Map<String, Object?> toJson() => {
    'baseData': ?baseData,
    'baseUpdateTime': ?baseUpdateTime,
    'baseVersion': baseVersion,
    'baseDeleted': baseDeleted,
    'dirty': dirty,
    'remoteNewer': ?remoteNewer,
    'pendingData': ?pendingData,
  };

  static SyncMeta fromJson(Map json) => SyncMeta(
    baseData: json['baseData'] as String?,
    baseUpdateTime: json['baseUpdateTime'] as String?,
    baseVersion: json['baseVersion'] as int? ?? 0,
    baseDeleted: json['baseDeleted'] as bool? ?? false,
    dirty: json['dirty'] as bool? ?? false,
    remoteNewer: json['remoteNewer'] as int?,
    pendingData: json['pendingData'] as String?,
  );

  String encode() => jsonEncode(toJson());

  /// Reads [encode]'s text; a corrupt entry reads as no base (the next sync re-fetches and merges).
  static SyncMeta decode(String text) {
    try {
      return fromJson(jsonDecode(text) as Map);
    } on Object {
      return empty;
    }
  }

  @override
  String toString() => 'SyncMeta(${toJson()})';
}

/// The device side of sync. Records are the app's envelopes as text: `{"version": 1, "savedAt": "…", "data": {…}}`
/// (app/lib/data/storage/records.dart).
abstract interface class SyncStore {
  /// Keys of every record stored on this device.
  Iterable<String> get recordKeys;
  String? readRecord(String key);
  Future<void> writeRecord(String key, String text);
  Future<void> deleteRecord(String key);

  /// Keys that have metadata.
  Iterable<String> get metaKeys;
  SyncMeta? readMeta(String key);

  /// Stores [meta] for [key]; null removes it.
  Future<void> writeMeta(String key, SyncMeta? meta);

  /// The largest `serverUpdatedAt` seen by a pull, or null before the first pull.
  DateTime? get lastPull;
  Future<void> setLastPull(DateTime? time);
}

/// A string key-value store, as the app's device storage offers (read, write, delete, keys).
abstract interface class KeyValueStore {
  Iterable<String> get keys;
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// An in-memory [KeyValueStore] (tests, and the app before its device store opens).
class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> values;
  MemoryKeyValueStore([Map<String, String>? values]) : values = values ?? {};

  @override
  Iterable<String> get keys => values.keys.toList();
  @override
  String? read(String key) => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// A [SyncStore] over the app's records store and a metadata store that keeps entries under [prefix]
/// (`nouri-sync.<key>` and `nouri-sync.@lastPull`). The two may be the same store: record keys that start with
/// [prefix] are not records.
class KeyValueSyncStore implements SyncStore {
  final KeyValueStore records;
  final KeyValueStore meta;
  final String prefix;

  KeyValueSyncStore({required this.records, KeyValueStore? meta, this.prefix = 'nouri-sync.'}) : meta = meta ?? records;

  String get _lastPullKey => '$prefix@lastPull';

  @override
  Iterable<String> get recordKeys => records.keys.where((k) => !k.startsWith(prefix));
  @override
  String? readRecord(String key) => records.read(key);
  @override
  Future<void> writeRecord(String key, String text) => records.write(key, text);
  @override
  Future<void> deleteRecord(String key) => records.delete(key);

  @override
  Iterable<String> get metaKeys => [
    for (final k in meta.keys)
      if (k.startsWith(prefix) && k != _lastPullKey) k.substring(prefix.length),
  ];
  @override
  SyncMeta? readMeta(String key) {
    final text = meta.read('$prefix$key');
    return text == null ? null : SyncMeta.decode(text);
  }

  @override
  Future<void> writeMeta(String key, SyncMeta? value) =>
      value == null ? meta.delete('$prefix$key') : meta.write('$prefix$key', value.encode());

  @override
  DateTime? get lastPull => DateTime.tryParse(meta.read(_lastPullKey) ?? '')?.toUtc();
  @override
  Future<void> setLastPull(DateTime? time) =>
      time == null ? meta.delete(_lastPullKey) : meta.write(_lastPullKey, time.toUtc().toIso8601String());
}

/// An in-memory [SyncStore].
class MemorySyncStore extends KeyValueSyncStore {
  MemorySyncStore() : super(records: MemoryKeyValueStore(), meta: MemoryKeyValueStore());
}
