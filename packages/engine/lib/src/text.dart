// Text matching shared by the rules that read the person's own words or
// check Nouri's copy: the if-then plan check (behaviour.dart), the cutting-
// down word lists (cut_down/wording.dart) and medicine names
// (cut_down/medicines.dart). Pure and deterministic.
//
// Matching is always on whole words and phrases of folded text, never on
// substrings: "sin" must not match "since", and "earn" must not match
// "learn" (docs/phases/phase-8-habits-design.md, engineering review E14).
// Folding lowercases and drops Romanian diacritics, so "Mănânc fără pâine"
// and "mananc fara paine" read the same (both spellings of ș and ț, with
// comma and with cedilla, are folded).
import 'conditions/safety/fold.dart';

/// [text] lowercased and folded as the safety word lists fold it
/// (conditions/safety/fold.dart: Romanian and common Latin diacritics, in
/// precomposed or combining form, dropped; invisible characters inside
/// words dropped), with curly apostrophes made straight. One fold for every
/// list, so a keyboard that sends "a" + U+0306 for "ă" never splits a word
/// (phase 6 plug-in; a tightening for every list matched here).
String foldText(String text) => foldDiacritics(text).replaceAll(RegExp('[\u2018\u2019]'), "'");

/// The words of [text], folded ([foldText]), in order. Anything that is not
/// a letter or an apostrophe splits words, so "don't" stays one word and
/// "m-am" is two. Quote marks around a word and a possessive "'s" are
/// dropped, so "'detox'" reads as "detox" and "insulin's" as "insulin".
List<String> wordsIn(String text) => [
  for (final raw in foldText(text).split(RegExp(r"[^a-z']+")))
    if (_bare(raw) case final word when word.isNotEmpty) word,
];

final _edgeQuotes = RegExp(r"^'+|'+$");

String _bare(String word) {
  final bare = word.replaceAll(_edgeQuotes, '');
  return bare.endsWith("'s") ? bare.substring(0, bare.length - 2) : bare;
}

/// The [phrases] that occur in [text] as whole words, in the order the
/// phrases are given. A phrase is folded and split like [text], so it may
/// be written with diacritics.
List<String> phrasesIn(String text, Iterable<String> phrases) {
  final words = wordsIn(text);
  return [
    for (final phrase in phrases)
      if (_contains(words, wordsIn(phrase))) phrase,
  ];
}

bool _contains(List<String> words, List<String> phrase) {
  if (phrase.isEmpty) return false;
  for (var i = 0; i + phrase.length <= words.length; i++) {
    var all = true;
    for (var j = 0; j < phrase.length && all; j++) {
      all = words[i + j] == phrase[j];
    }
    if (all) return true;
  }
  return false;
}
