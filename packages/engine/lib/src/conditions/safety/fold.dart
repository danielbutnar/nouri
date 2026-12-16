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

/// [text] lower-cased, with Romanian and common Latin diacritics removed
/// (ă â → a, î → i, ș ş → s, ț ţ → t). Upper-case letters fold the same way.
/// Nothing else changes.
String foldDiacritics(String text) {
  final lower = text.toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    out.write(_folds[char] ?? char);
  }
  return out.toString();
}
