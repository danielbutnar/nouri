// Where the person's own data lives (0009: local-first). The rest of the app
// never sees this interface directly: it reads and writes typed, versioned
// records through [UserRecords] (records.dart). Firebase (0005, 0009, 0014)
// replaces the local implementation behind this same interface later; it
// would also load everything into memory first, so reads stay synchronous.
import 'package:shared_preferences/shared_preferences.dart';

import '../preview_build.dart';

/// Keys whose documents never leave this device (review finding 25; 0006
/// prices override; 0002 audit answer C): the private packs the person
/// loaded (collected prices, share-alike recipes). A synced store (0009,
/// phase 5) must never upload them, and "Export my data" writes only a
/// reference in their place (data_export.dart).
const localOnlyKeys = {'privateData'};

/// JSON documents by key: the seam a synced store replaces.
abstract interface class UserDataRepository {
  /// The document stored under [key], or null when there is none.
  String? read(String key);

  /// Every key this repository holds for Nouri.
  Set<String> get keys;

  /// Stores [document] (JSON text) under [key].
  Future<void> write(String key, String document);

  /// Removes the document under [key], if there is one.
  Future<void> remove(String key);

  /// Removes everything Nouri stored on this device.
  Future<void> deleteAll();
}

/// Keeps documents in memory only: tests, and the app before storage opens.
class MemoryUserDataRepository implements UserDataRepository {
  MemoryUserDataRepository([Map<String, String>? documents]) : documents = {...?documents};

  /// The stored documents; tests read them to see what was written.
  final Map<String, String> documents;

  @override
  String? read(String key) => documents[key];

  @override
  Set<String> get keys => documents.keys.toSet();

  @override
  Future<void> write(String key, String document) async => documents[key] = document;

  @override
  Future<void> remove(String key) async => documents.remove(key);

  @override
  Future<void> deleteAll() async => documents.clear();
}

/// Documents on the device through shared_preferences: localStorage on the
/// web (the iPhone PWA), NSUserDefaults on iOS and macOS, DataStore on
/// Android, a JSON file on desktop. Everything is read once at start, so
/// reads are synchronous; writes reach the device in the background, in the
/// order they were made.
///
/// Why shared_preferences rather than drift/SQLite (named in 0009): today's
/// user data is a handful of small records (under 10 KB), localStorage is
/// synchronous on the web, and it needs no WebAssembly worker or extra web
/// set-up. When the food history grows past what fits comfortably in
/// localStorage (about 5 MB), a drift implementation of this interface
/// replaces it without touching the screens.
class LocalUserDataRepository implements UserDataRepository {
  LocalUserDataRepository._(this._preferences);

  /// Every key Nouri writes starts with this, so "delete all" never touches
  /// anything else stored for the same web origin. The preview build
  /// (data/preview_build.dart) has its own, so the two sites on one origin
  /// never mix their records.
  static const prefix = previewBuild ? previewKeyPrefix : 'nouri.';

  final SharedPreferencesWithCache _preferences;

  /// Opens the device store and loads every Nouri document into memory.
  static Future<LocalUserDataRepository> open() async => LocalUserDataRepository._(
    await SharedPreferencesWithCache.create(cacheOptions: const SharedPreferencesWithCacheOptions()),
  );

  @override
  String? read(String key) {
    final value = _preferences.get(prefix + key);
    return value is String ? value : null;
  }

  @override
  Set<String> get keys => {
    for (final key in _preferences.keys)
      if (key.startsWith(prefix)) key.substring(prefix.length),
  };

  @override
  Future<void> write(String key, String document) => _preferences.setString(prefix + key, document);

  @override
  Future<void> remove(String key) => _preferences.remove(prefix + key);

  @override
  Future<void> deleteAll() async {
    for (final key in keys) {
      await _preferences.remove(prefix + key);
    }
  }
}
