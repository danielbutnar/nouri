// Where sync keeps its own state on the device (phase 5 spec, "Sync"): beside
// the person's records, never among them. The records live under `nouri.`
// (the export and "Delete all my data" cover exactly those); sync keeps
//
//   nouri-sync.<key>    the base of each record (last synced data and the
//                       server's update time) and its dirty flag, plus
//                       nouri-sync.@lastPull, the pull cursor (A2's store);
//   nouri-account.<k>   the sign-in session (only the refresh token and who
//                       it belongs to, never a password or an id token), this
//                       device's name, the account's sync choices as last
//                       read, and when this device last synced; and
//                       `dataOwner`, the account the records on this phone
//                       belong to (F2: another account signing in never gets
//                       them). An opaque id kept for that protection only.
//
// Neither is exported: the session is a credential, not the person's data,
// and the bases are copies of records the export already holds. Both are
// cleared when the person signs out and removes this phone's data, or when
// the account is gone.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri_sync/nouri_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/user_data_repository.dart';

/// Strings under one prefix of the device store (shared_preferences: localStorage on the web). Keys are full keys,
/// prefix included; writing outside the prefix is refused.
class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore(this._preferences, this.prefix) : assert(prefix.isNotEmpty);

  final SharedPreferencesWithCache _preferences;
  final String prefix;

  @override
  Iterable<String> get keys => _preferences.keys.where((k) => k.startsWith(prefix)).toList();

  @override
  String? read(String key) {
    final value = _preferences.get(_checked(key));
    return value is String ? value : null;
  }

  @override
  Future<void> write(String key, String value) => _preferences.setString(_checked(key), value);

  @override
  Future<void> delete(String key) => _preferences.remove(_checked(key));

  String _checked(String key) {
    if (!key.startsWith(prefix)) throw ArgumentError.value(key, 'key', 'outside $prefix');
    return key;
  }
}

/// The person's records as A2's [KeyValueStore]: the sync engine reads, merges into and deletes the device records
/// through this, beneath the syncing wrapper, so a merge never counts as a local change.
class RecordsKeyValueStore implements KeyValueStore {
  RecordsKeyValueStore(this.records);

  final UserDataRepository records;

  @override
  Iterable<String> get keys => records.keys;

  @override
  String? read(String key) => records.read(key);

  @override
  Future<void> write(String key, String value) => records.write(key, value);

  @override
  Future<void> delete(String key) => records.delete(key);
}

/// Removes every key of [store].
Future<void> clearStore(KeyValueStore store) async {
  for (final key in store.keys.toList()) {
    await store.delete(key);
  }
}

/// The device side of sync: the records (unwrapped), the engine's metadata and the account state.
class SyncStorage {
  SyncStorage({required this.records, required this.meta, required this.account});

  /// In memory (tests).
  SyncStorage.memory(this.records) : meta = MemoryKeyValueStore(), account = MemoryKeyValueStore();

  /// Over the device store, sharing [preferences] with [records].
  SyncStorage.device(SharedPreferencesWithCache preferences, this.records)
    : meta = PrefsKeyValueStore(preferences, metaPrefix),
      account = PrefsKeyValueStore(preferences, accountPrefix);

  static const metaPrefix = 'nouri-sync.';
  static const accountPrefix = 'nouri-account.';

  /// The person's records, without the syncing wrapper.
  final UserDataRepository records;

  /// `nouri-sync.*` (A2's [KeyValueSyncStore] metadata).
  final KeyValueStore meta;

  /// `nouri-account.*`.
  final KeyValueStore account;

  late final SyncStore syncStore = KeyValueSyncStore(
    records: RecordsKeyValueStore(records),
    meta: meta,
    prefix: metaPrefix,
  );

  String? readAccount(String name) => account.read('$accountPrefix$name');

  Future<void> writeAccount(String name, String? value) =>
      value == null ? account.delete('$accountPrefix$name') : account.write('$accountPrefix$name', value);

  /// This device's name in the records it pushes (`device`, 1 to 64 characters): random, made once, so the server
  /// copy never carries anything about the person or the phone.
  Future<String> deviceName() async {
    final saved = readAccount('device');
    if (saved != null && saved.isNotEmpty && saved.length <= 64) return saved;
    final random = Random.secure();
    final name = 'device-${List.generate(12, (_) => random.nextInt(36).toRadixString(36)).join()}';
    await writeAccount('device', name);
    return name;
  }

  Map<String, Object?>? readAccountJson(String name) {
    final text = readAccount(name);
    if (text == null) return null;
    try {
      final value = jsonDecode(text);
      return value is Map<String, Object?> ? value : null;
    } on FormatException {
      return null;
    }
  }
}

/// The device side of sync. main.dart overrides it when sync is configured; nothing reads it in the default
/// (local-only) build.
final syncStorageProvider = Provider<SyncStorage>(
  (ref) => throw StateError('Sync storage is opened in main.dart when NOURI_FIREBASE is set.'),
);
