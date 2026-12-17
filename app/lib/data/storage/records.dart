// Typed, versioned records of the person's data on top of a
// [UserDataRepository]. Each slice of state (today's log, the plan, the
// shopping ticks, settings, household, safety, ...) is one record:
//
//   {"version": 1, "savedAt": "2026-12-16T13:20:00.000", "data": {...}}
//
// A record written by an older app is passed through its type's [migrate]
// hook before it is decoded. A record that cannot be read (corrupt, or
// written by a newer app) is left untouched and the slice starts from its
// defaults, so a broken record never crashes the app.
//
// Demo and seed content (dishes, recipes, the plan rotation, the default
// household, shopping lines; data/demo_repository.dart) is never stored:
// only what the person entered is. On the first run there are no records,
// so every slice starts from its documented default: an empty day, a 7-day
// plan from today, nothing ticked, default settings, the seed household and
// no safety event.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'user_data_repository.dart';

/// JSON object, as decoded.
typedef Json = Map<String, Object?>;

/// One slice of the person's data: where it is stored, its current format
/// version, and how to read, write and upgrade it.
@immutable
class RecordType<T> {
  const RecordType({
    required this.key,
    required this.version,
    required this.encode,
    required this.decode,
    this.migrate = noMigration,
  });

  /// Storage key, for example `today`.
  final String key;

  /// The format [encode] writes. Raise it when the format changes and teach
  /// [migrate] the step from the version before.
  final int version;

  final Json Function(T value) encode;
  final T Function(Json data) decode;

  /// Upgrades [data] stored as [from] (below [version]) to [version]. The
  /// default refuses, so the slice starts fresh rather than misread.
  final Json Function(Json data, int from) migrate;

  static Json noMigration(Json data, int from) => throw FormatException('No migration from version $from');
}

/// Reads and writes [RecordType]s through a [UserDataRepository].
class UserRecords {
  UserRecords(this.repository, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final UserDataRepository repository;
  final DateTime Function() _clock;

  /// True before the person has stored anything on this device.
  bool get isFirstRun => repository.keys.isEmpty;

  /// The stored value of [type], or null when there is none or it cannot be
  /// read.
  T? load<T>(RecordType<T> type) {
    final text = repository.read(type.key);
    if (text == null) return null;
    try {
      final envelope = jsonDecode(text) as Json;
      final version = envelope['version'] as int;
      var data = envelope['data'] as Json;
      if (version > type.version) {
        throw FormatException('Version $version is newer than ${type.version}');
      }
      if (version < type.version) data = type.migrate(data, version);
      return type.decode(data);
    } on Object catch (error) {
      debugPrint('Nouri: could not read the "${type.key}" record ($error); starting it fresh.');
      return null;
    }
  }

  /// Stores [value] as [type]'s current version.
  Future<void> save<T>(RecordType<T> type, T value) => repository.write(
    type.key,
    jsonEncode({'version': type.version, 'savedAt': _clock().toIso8601String(), 'data': type.encode(value)}),
  );

  /// Removes [type]'s record from this device (consent withdrawn: the data
  /// it covered goes, 0003 part 6).
  Future<void> remove<T>(RecordType<T> type) => repository.remove(type.key);

  /// Removes every record from this device.
  Future<void> deleteAll() => repository.deleteAll();
}

/// The device store. In-memory until main.dart opens the real one and
/// overrides this provider; tests pass their own.
final userDataProvider = Provider<UserDataRepository>((ref) => MemoryUserDataRepository());

/// The person's records. Invalidating it (after "Delete all my data") makes
/// every persisted slice rebuild from the now empty store.
final userRecordsProvider = Provider<UserRecords>(
  (ref) => UserRecords(ref.watch(userDataProvider), clock: ref.watch(clockProvider)),
);

/// The device clock. Tests fix it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// A notifier whose every new state is saved as [record]. The state built
/// by `build` is not saved (it is either what was loaded or a default), so
/// nothing is stored until the person changes something.
mixin PersistedNotifier<T> on Notifier<T> {
  RecordType<T> get record;

  /// The stored value, or null on the first run.
  T? loadStored() => ref.watch(userRecordsProvider).load(record);

  @override
  set state(T value) {
    super.state = value;
    unawaited(
      ref
          .read(userRecordsProvider)
          .save(record, value)
          .catchError((Object error) => debugPrint('Nouri: could not save "${record.key}" ($error).')),
    );
  }
}
