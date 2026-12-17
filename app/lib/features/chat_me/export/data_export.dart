// "Export my data" (0003 part 6: export of all your data in a readable
// format; while nothing is synced, the export file is the person's backup).
// The file holds every document Nouri stored on this device, under the
// keys that start with `nouri.`, as readable, versioned JSON:
//
//   {
//     "format": "nouri-export",
//     "formatVersion": 1,
//     "exportedAt": "2026-12-16T09:00:00.000",
//     "about": "...",
//     "keyPrefix": "nouri.",
//     "recordCount": 2,
//     "records": {
//       "nouri.profile": {"version": 3, "savedAt": "...", "data": {...}},
//       "nouri.today": {...}
//     }
//   }
//
// Each record is stored exactly as the app keeps it (its own version, the
// time it was saved and its data). A document that is not JSON is kept as
// text, so nothing is silently left out. The one exception is a secret: the
// AI helper's family code is a password for the family's server, so the
// file says "(not exported)" in its place (see [exportSecrets]). The other
// is a local-only record ([localOnlyKeys]: the private packs of collected
// prices and share-alike recipes): the file holds a reference to it (kind,
// format, source and date, no prices or recipes), because the file may be
// shared and those packs stay private (0006, 0002 audit answer C).
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/preview_build.dart';
import '../../../data/storage/user_data_repository.dart';
import 'file_saver.dart' as saver;

/// What the file says it is, and the version of its layout. Raise
/// [exportFormatVersion] when the layout above changes.
const exportFormat = 'nouri-export';
const exportFormatVersion = 1;

/// Fields that are secrets, by record key: left out of the file, which the
/// person keeps as a backup and may share.
const exportSecrets = {
  'aiHelper': ['familyCode'],
};

const exportSecretPlaceholder = '(not exported)';

/// The export as a JSON object: see the file comment.
Map<String, Object?> buildExport(UserDataRepository repository, DateTime now) {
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
    value = localOnlyKeys.contains(key) ? localOnlyReference(value) : _withoutSecrets(key, value);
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
  };
}

/// What the export says in place of a local-only record: that it stays on
/// the device, and which packs it held (kind, format, source, date; never
/// their prices or recipes).
Map<String, Object?> localOnlyReference(Object? value) {
  final data = value is Map ? value['data'] : null;
  Map<String, Object?>? pack(Object? json, String kind) {
    if (json is! Map) return null;
    return {
      'kind': kind,
      'format': json['format'],
      if (json['source'] is String) 'source': json['source'],
      if (json['collectedOn'] is String) 'collectedOn': json['collectedOn'],
      if (json['recipes'] is List) 'recipeCount': (json['recipes'] as List).length,
    };
  }

  return {
    'localOnly': true,
    'about':
        'Private data (collected prices, share-alike recipes) stays on this device and is not in this file. '
        'To restore it, load the pack file again from your private store.',
    if (value is Map && value['savedAt'] is String) 'savedAt': value['savedAt'],
    'packs': [
      if (data is Map) ...[?pack(data['prices'], 'prices'), ?pack(data['recipes'], 'recipes')],
    ],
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
String exportText(UserDataRepository repository, DateTime now) =>
    const JsonEncoder.withIndent('  ').convert(buildExport(repository, now));

/// `nouri-export-2026-12-16.json`; the preview build's says so
/// (`nouri-preview-export-…`), so it is never taken for the family backup.
String exportFileName(DateTime now) =>
    '${previewBuild ? 'nouri-preview-export' : 'nouri-export'}-${isoDate(DateTime.utc(now.year, now.month, now.day))}.json';

/// Saves a text file on this device: a download in the browser (the web
/// app, iPhone included). Returns false where this build cannot save a file
/// (the sheet then offers the copy instead). Tests replace it.
final fileSaverProvider = Provider<Future<bool> Function(String name, String text)>(
  (ref) =>
      (name, text) => saver.saveTextFile(name, text, type: 'application/json'),
);
