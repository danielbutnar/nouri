// Text folding for the safety word lists and the medicine names (0005
// part 1: "diacritic-folded"). Romanian is often typed without diacritics,
// and with the cedilla forms (ş, ţ) as well as the comma forms (ș, ț), so
// every form is folded to plain a–z before matching.

const _folds = {
  'ă': 'a',
  'â': 'a',
  'î': 'i',
  'ș': 's',
  'ş': 's',
  'ț': 't',
  'ţ': 't',
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'å': 'a',
  'ã': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'ő': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'ű': 'u',
  'ç': 'c',
  'ñ': 'n',
};

/// Combining marks (U+0300–U+036F), sent by some keyboards as a separate
/// character after the letter ("a" + U+0306 for "ă"), and invisible
/// characters inside words (zero-width space, joiners, soft hyphen, word
/// joiner, byte-order mark). Both are dropped, so "tra\u0306iesc" reads as
/// "traiesc" and a hidden character cannot split a word.
bool _dropped(int rune) =>
    (rune >= 0x0300 && rune <= 0x036F) ||
    (rune >= 0x200B && rune <= 0x200D) ||
    rune == 0x00AD ||
    rune == 0x2060 ||
    rune == 0xFEFF;

/// [text] lower-cased, with Romanian and common Latin diacritics removed
/// (ă â → a, î → i, ș ş → s, ț ţ → t), in their precomposed or combining
/// form. Upper-case letters fold the same way. Invisible characters inside
/// words are dropped. Nothing else changes.
String foldDiacritics(String text) {
  final lower = text.toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    if (_dropped(rune)) continue;
    final char = String.fromCharCode(rune);
    out.write(_folds[char] ?? char);
  }
  return out.toString();
}
