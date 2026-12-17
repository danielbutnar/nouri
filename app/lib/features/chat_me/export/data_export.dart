// "Export my data" (0003 part 6: export of all your data in a readable
// format; while nothing is synced, the export file is the person's backup).
// The file holds every document Nouri stored on this device, under the
// keys that start with `nouri.`, as readable, versioned JSON:
//
//   {
//     "format": "nouri-export",
//     "formatVersion": 2,
//     "exportedAt": "2026-12-16T09:00:00.000",
//     "about": "...",
//     "keyPrefix": "nouri.",
//     "recordCount": 2,
//     "records": {
//       "nouri.profile": {"version": 3, "savedAt": "...", "data": {...}},
//       "nouri.today": {...}
//     },
//     "household": {...}
//   }
//
// Each record is stored exactly as the app keeps it (its own version, the
// time it was saved and its data). A document that is not JSON is kept as
// text, so nothing is silently left out. The one exception is a secret: the
// AI helper's family code is a password for the family's server, so the
// file says "(not exported)" in its place (see [exportSecrets]).
//
// `household` (format version 2; phase 5 spec, "Export"): only for a person
// signed in to a build with a backend. The household's shared documents
// this person can read, read from the server when the file is made: the
// household, its members with the name, initials and rule labels each chose
// to share, the shared eater cards, the shared list and the shared pantry
// (tombstones left out). Account ids are not written (the household's own
// id holds its creator's): the file is about what the household shares,
// and the ids say nothing more.
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../../data/storage/user_data_repository.dart';
import 'file_saver.dart' as saver;

/// What the file says it is, and the version of its layout. Raise
/// [exportFormatVersion] when the layout above changes.
const exportFormat = 'nouri-export';
const exportFormatVersion = 2;

/// Fields that are secrets, by record key: left out of the file, which the
/// person keeps as a backup and may share.
const exportSecrets = {
  'aiHelper': ['familyCode'],
};

const exportSecretPlaceholder = '(not exported)';

/// The export as a JSON object: see the file comment. [household] is [householdExport]'s section, left out when
/// null (no backend, or not signed in).
Map<String, Object?> buildExport(UserDataRepository repository, DateTime now, {Map<String, Object?>? household}) {
  final records = <String, Object?>{};
  for (final key in repository.keys.toList()..sort()) {
    final text = repository.read(key);
    if (text == null) continue;
    Object? value;
    try {
      value = jsonDecode(text);
    } on FormatException {
      value = text;
    }
    value = _withoutSecrets(key, value);
    records['${LocalUserDataRepository.prefix}$key'] = value;
  }
  return {
    'format': exportFormat,
    'formatVersion': exportFormatVersion,
    'exportedAt': now.toIso8601String(),
    'about':
        'Everything Nouri stored on this device, under keys starting with "${LocalUserDataRepository.prefix}". '
        'Each record keeps its own format version, the time it was saved and its data.',
    'keyPrefix': LocalUserDataRepository.prefix,
    'recordCount': records.length,
    'records': records,
    'household': ?household,
  };
}

Object? _withoutSecrets(String key, Object? value) {
  final secrets = exportSecrets[key];
  if (secrets == null) return value;
  // A record that cannot be read is left out rather than risk the secret.
  if (value is! Map<String, Object?>) return exportSecretPlaceholder;
  final data = value['data'];
  if (data is! Map<String, Object?>) return {...value, 'data': exportSecretPlaceholder};
  return {
    ...value,
    'data': {
      for (final MapEntry(:key, :value) in data.entries) key: secrets.contains(key) ? exportSecretPlaceholder : value,
    },
  };
}

/// The export as indented JSON text, for people as well as programs.
String exportText(UserDataRepository repository, DateTime now, {Map<String, Object?>? household}) =>
    const JsonEncoder.withIndent('  ').convert(buildExport(repository, now, household: household));

/// What `household.about` says.
const householdExportAbout =
    'The household\'s shared documents you can read, read from the household when you exported: the household, '
    'its members with the name, initials and labels each chose to share, shared eater cards, the shared list and '
    'the shared pantry.';

/// The `household` section, read fresh from [service] (phase 5 spec, "Export"). Without a connection or on any
/// other failure the section says it could not be read, instead of holding an old copy.
Future<Map<String, Object?>> householdExport(HouseholdService service, DateTime now) async {
  final base = {'about': householdExportAbout, 'readAt': now.toIso8601String()};
  try {
    final hid = await service.currentHouseholdId();
    if (hid == null) return {...base, 'inHousehold': false};
    final results = await Future.wait<Object>([
      service.household(hid),
      service.members(hid),
      service.eaters(hid),
      service.listItems(hid),
      service.pantryItems(hid),
    ]);
    final info = results[0] as HouseholdInfo;
    final members = results[1] as List<HouseholdMember>;
    final eaters = results[2] as List<EaterCardData>;
    final list = results[3] as List<SharedListItem>;
    final pantry = results[4] as List<SharedPantryItem>;
    return {
      ...base,
      'inHousehold': true,
      'household': {'name': info.name, 'hidePrices': info.hidePrices, 'createdByYou': info.createdBy == service.uid},
      'members': [
        for (final m in members)
          {
            'name': m.name,
            'initials': m.initials,
            'role': m.role.name,
            'labels': m.labels,
            'you': m.uid == service.uid,
          },
      ],
      'eaterCards': [for (final e in eaters) e.toJson()],
      'list': [
        for (final i in list)
          if (!i.deleted) {'id': i.id, ...i.fields()..remove('deleted')},
      ],
      'pantry': [
        for (final p in pantry)
          if (!p.deleted) {'id': p.id, ...p.fields()..remove('deleted')},
      ],
    };
  } on Object catch (e) {
    final kind = e is HouseholdException ? e.kind : HouseholdErrorKind.failed;
    return {
      ...base,
      'readFailed': true,
      'problem': kind == HouseholdErrorKind.offline
          ? 'No connection when the file was made, so the household could not be read.'
          : 'The household could not be read when the file was made.',
    };
  }
}

/// `nouri-export-2026-12-16.json`.
String exportFileName(DateTime now) => 'nouri-export-${isoDate(DateTime.utc(now.year, now.month, now.day))}.json';

/// Saves a text file on this device: a download in the browser (the web
/// app, iPhone included). Returns false where this build cannot save a file
/// (the sheet then offers the copy instead). Tests replace it.
final fileSaverProvider = Provider<Future<bool> Function(String name, String text)>(
  (ref) =>
      (name, text) => saver.saveTextFile(name, text, type: 'application/json'),
);
