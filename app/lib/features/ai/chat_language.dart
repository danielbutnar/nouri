// Which language Nouri answers a chat message in: the message's own
// (a person who writes Romanian gets Romanian back), else the app's.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chat_me/me_state.dart';

/// "ro" or "en" for [text]. Romanian diacritics, or two common Romanian
/// words, make it Romanian; common English words make it English; else
/// [fallback].
String chatLanguage(String text, {required String fallback}) {
  if (RegExp('[ăâîșşțţ]', caseSensitive: false).hasMatch(text)) return 'ro';
  final words = foldForSearch(text).split(' ').toSet();
  final ro = words.intersection(_ro).length;
  final en = words.intersection(_en).length;
  if (ro > en && ro >= 1) return 'ro';
  if (en > ro && en >= 1) return 'en';
  return fallback;
}

const _ro = {
  'am',
  'si',
  'cu',
  'de',
  'la',
  'mancat',
  'baut',
  'un',
  'o',
  'nu',
  'ma',
  'mi',
  'azi',
  'ieri',
  'pranz',
  'cina',
  'micul',
  'dejun',
  'doua',
  'felie',
  'felii',
  'paine',
  'ciorba',
  'cafea',
  'pahar',
  'dar',
  'acum',
  'foarte',
  'rau',
  'doare',
  'sunt',
  'este',
  'e',
  'pe',
  'din',
  'pentru',
  'mai',
  'ca',
  'iar',
  'aseara',
  'dimineata',
};
const _en = {
  'i',
  'had',
  'ate',
  'drank',
  'a',
  'the',
  'and',
  'with',
  'for',
  'of',
  'my',
  'today',
  'yesterday',
  'lunch',
  'dinner',
  'breakfast',
  'some',
  'two',
  'slice',
  'cup',
  'glass',
  'bowl',
  'is',
  'am',
  'feel',
  'have',
  'just',
  'now',
  'it',
};

/// The app's language setting as "ro" or "en".
final appLanguageCodeProvider = Provider<String>(
  (ref) => ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian ? 'ro' : 'en',
);

/// "13:05" for [time].
String clockTime(DateTime time) => '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
