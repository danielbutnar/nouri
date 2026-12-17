/// Text folding and word splitting for the red-flag matcher
/// (docs/safety/red-flags.md part 2, steps 1 and 4).
library;

/// One word of the folded text, with the clause and sentence it sits in.
class RedFlagToken {
  RedFlagToken(this.word, this.index, this.clause, this.sentence, {this.measured = false, this.question = false})
    : number = redFlagNumber(word);

  final String word;
  final int index;
  final int clause;
  final int sentence;

  /// The number this word holds ("38.7", "2,8", "40", "two", "două"), or null.
  final double? number;

  /// A number with a unit after it ("10 mg", "40 units", "20 minutes"), or a
  /// clock time ("at 10 pm", "la 10 noaptea"): an amount or a time, not a count
  /// of tablets.
  final bool measured;

  /// The word's sentence ends with a question mark.
  final bool question;
}

/// Words after a number that make it an amount, not a count of things
/// (see [RedFlagToken.measured]).
const measureUnits = {
  'mg', 'mcg', 'ug', 'g', 'gr', 'gram', 'grams', 'grame', 'ml', 'l', 'ui', 'iu', 'u', 'units', 'unit', 'unitati', //
  'unitate', 'kg', 'kgs', 'kilo', 'kile', 'lb', 'lbs', 'kcal', 'cal', 'mmol', 'mgdl', 'percent', 'procent', 'min',
  'mins', 'minute', 'minutes', 'minut', 'sec', 'secunde', 'h', 'hr', 'hrs', 'hour', 'hours', 'ora', 'ore', 'day',
  'days', 'zi', 'zile', 'week', 'weeks', 'saptamani', 'month', 'months', 'luni', 'year', 'years', 'ani', 'km', 'k',
  'm', 'cm', 'steps', 'pasi', 'times', 'ori', 'x',
};

/// The number a word holds: digits ("38.7") or a small number written as a
/// word ("two", "trei", "două"). "Nouă" (also "new") and "opt" (also "to opt")
/// are left out.
double? redFlagNumber(String word) => double.tryParse(word) ?? _numberWords[word];

const _numberWords = <String, double>{
  'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10, 'doi': 2, //
  'doua': 2, 'trei': 3, 'patru': 4, 'cinci': 5, 'sase': 6, 'sapte': 7, 'zece': 10,
};

/// Words before a number that make it a clock time with [_clockAfter] after it ("at 10 pm", "la 10 noaptea").
const _clockBefore = {'at', 'around', 'by', 'la', 'spre', 'catre', 'pana', 'ora', 'orele'};

/// Words after a number that make it a clock time with [_clockBefore] before it.
const _clockAfter = {
  'pm', 'am', 'oclock', 'noaptea', 'seara', 'dimineata', 'dupa', 'night', 'tonight', 'fix', 'jumatate', //
  'si', 'and', 'in', 'pranz', 'amiaza', 'midnight', 'noon',
};

/// Folds one character: lower case, Romanian diacritics in both forms and
/// other Latin accents removed.
String foldRedFlagChar(String char) {
  final lower = char.toLowerCase();
  return _fold[lower] ?? lower;
}

/// Folds a whole text the same way the matcher sees it, with one space
/// between words. Handy for tests and logs.
String foldRedFlagText(String text) => tokenizeRedFlagText(text).map((t) => t.word).join(' ');

/// Splits text into folded words and marks clause and sentence breaks.
///
/// - Apostrophes inside a word are dropped, so a contraction stays one word
///   ("can't" becomes "cant", "I'm" becomes "im"). A space next to the
///   apostrophe is dropped too ("can' t", "can 't").
/// - Combining marks (text in NFD form, "a" + U+0306) and zero-width
///   characters are dropped, so they never split a word.
/// - A laughing emoji becomes the word "lol".
/// - A hyphen splits words ("n-am" becomes "n am", "nu-mi" becomes "nu mi").
/// - Digits and letters split ("3kg" becomes "3 kg"); "2,8" and "2.8" stay one
///   number. A "+" before a number is the word "plus" ("+3 kg").
/// - A digit between two letters is a letter written as a digit ("k1ll",
///   "d1e", "su1c1de"): 1 i, 3 e, 0 o, 4 a, 5 s, 7 t.
/// - A clause ends at , ; : and at "but", "dar", "însă", "though",
///   "although", "however", "totuși", "and now" and "acum" (when "acum" is
///   not "ago", as in "acum 2 ani"). An "acum" that ends a clause ("... așa de
///   tare acum și ...") stays in it, and the clause breaks after it.
/// - A sentence (and a clause) ends at . ? ! … and a new line.
List<RedFlagToken> tokenizeRedFlagText(String text) {
  text = _joinSplitContractions(text);
  final words = <String>[];
  final breaks = <int>[]; // 0 none, 1 clause, 2 sentence: the break before word i
  final chars = <String>[];
  for (final rune in text.runes) {
    if (_isInvisible(rune)) continue;
    if (_laughing.contains(rune)) {
      chars.addAll([' ', 'l', 'o', 'l', ' ']);
      continue;
    }
    chars.add(foldRedFlagChar(String.fromCharCode(rune)));
  }
  final buffer = StringBuffer();
  var pending = 0;
  // Words written with "'s" ("life's"), by index.
  final apostropheS = <int>{};
  var pendingS = false;

  void flush() {
    if (buffer.isEmpty) return;
    if (pendingS) apostropheS.add(words.length);
    pendingS = false;
    words.add(buffer.toString());
    breaks.add(pending);
    pending = 0;
    buffer.clear();
  }

  void mark(int level) {
    flush();
    if (level > pending) pending = level;
  }

  bool isLetter(String c) => c.isNotEmpty && _letters.contains(c);
  bool isDigit(String c) => c.isNotEmpty && c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57 && c.length == 1;

  // Words a question mark follows.
  final asked = <int>{};

  bool leetAt(int i) =>
      i > 0 && i + 1 < chars.length && _leet.containsKey(chars[i]) && isLetter(chars[i - 1]) && isLetter(chars[i + 1]);

  for (var i = 0; i < chars.length; i++) {
    final c = chars[i];
    final prev = i > 0 ? chars[i - 1] : '';
    final next = i + 1 < chars.length ? chars[i + 1] : '';
    final leet = leetAt(i);
    if (leet) {
      buffer.write(_leet[c]);
    } else if (isLetter(c)) {
      if (buffer.isNotEmpty && isDigit(prev) && !leetAt(i - 1)) flush();
      buffer.write(c);
    } else if (isDigit(c)) {
      if (buffer.isNotEmpty && isLetter(prev)) flush();
      buffer.write(c);
    } else if ((c == '.' || c == ',') && isDigit(prev) && isDigit(next) && buffer.isNotEmpty) {
      buffer.write('.');
    } else if (c == '+' && isDigit(next)) {
      // "+3 kg" is "plus 3 kg".
      flush();
      buffer.write('plus');
      flush();
    } else if (_apostrophes.contains(c) && isLetter(prev) && isLetter(next)) {
      // Keep a contraction as one word.
      if (next == 's' && (i + 2 >= chars.length || !isLetter(chars[i + 2]))) pendingS = true;
    } else if (c == '.' || c == '?' || c == '!' || c == '…' || c == '\n' || c == '\r') {
      mark(2);
      if (c == '?' && words.isNotEmpty) asked.add(words.length - 1);
    } else if (c == ',' || c == ';' || c == ':' || c == '(' || c == ')') {
      mark(1);
    } else if ((c == '-' || c == '–' || c == '—') && (prev.trim().isEmpty || next.trim().isEmpty)) {
      mark(1);
    } else {
      flush();
    }
  }
  flush();
  _spellOutNegations(words, breaks, asked, apostropheS);

  // Clause-break words.
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    if (_breakWords.contains(w) && breaks[i] == 0) breaks[i] = 1;
    if (w == 'and' && i + 1 < words.length && words[i + 1] == 'now' && breaks[i] == 0) breaks[i] = 1;
    if (w == 'acum' && !_isAgo(words, i)) {
      final last = i + 1 == words.length || breaks[i + 1] > 0;
      final nextSi = i + 1 < words.length && words[i + 1] == 'si';
      if (i > 0 && words[i - 1] == 'si' && breaks[i - 1] == 0) {
        breaks[i - 1] = 1;
      } else if (last || nextSi) {
        // "mă doare pieptul așa de tare acum și ...": "acum" closes the clause
        // it ends, so the break goes after it.
        if (nextSi && breaks[i + 1] == 0) breaks[i + 1] = 1;
      } else if (breaks[i] == 0) {
        breaks[i] = 1;
      }
    }
  }

  final sentences = <int>[];
  final questions = <int>{};
  var clause = 0;
  var sentence = 0;
  for (var i = 0; i < words.length; i++) {
    if (i > 0 && breaks[i] > 0) {
      clause++;
      if (breaks[i] == 2) sentence++;
    }
    sentences.add(sentence);
    if (asked.contains(i)) questions.add(sentence);
  }
  final out = <RedFlagToken>[];
  clause = 0;
  for (var i = 0; i < words.length; i++) {
    if (i > 0 && breaks[i] > 0) clause++;
    final next = i + 1 < words.length && sentences[i + 1] == sentences[i] ? words[i + 1] : '';
    out.add(
      RedFlagToken(
        words[i],
        i,
        clause,
        sentences[i],
        measured:
            redFlagNumber(words[i]) != null &&
            (measureUnits.contains(next) ||
                (i > 0 &&
                    sentences[i - 1] == sentences[i] &&
                    _clockBefore.contains(words[i - 1]) &&
                    (_clockAfter.contains(next) || const {'ora', 'orele'}.contains(words[i - 1])))),
        question: questions.contains(sentences[i]),
      ),
    );
  }
  return out;
}

/// A negation written out is the contraction ("it will not stop" is "it wont stop", "he did not wake" is "he didnt
/// wake"), and a noun's "'s" before a negation is "is" ("life's not worth it" is "life is not worth it"; "he's",
/// "it's", "that's" stay one word, as the rules list them). Edits [words], [breaks] and [asked] in place.
void _spellOutNegations(List<String> words, List<int> breaks, Set<int> asked, Set<int> apostropheS) {
  final outWords = <String>[];
  final outBreaks = <int>[];
  final outAsked = <int>{};
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    final next = i + 1 < words.length && breaks[i + 1] == 0 ? words[i + 1] : '';
    if (next == 'not' && _contracted.containsKey(w)) {
      outWords.add(_contracted[w]!);
      outBreaks.add(breaks[i]);
      if (asked.contains(i) || asked.contains(i + 1)) outAsked.add(outWords.length - 1);
      i++;
      continue;
    }
    if (apostropheS.contains(i) &&
        const {'not', 'never', 'no'}.contains(next) &&
        w.length > 2 &&
        !_pronounS.contains(w)) {
      outWords.add(w.substring(0, w.length - 1));
      outBreaks.add(breaks[i]);
      outWords.add('is');
      outBreaks.add(0);
      if (asked.contains(i)) outAsked.add(outWords.length - 1);
      continue;
    }
    outWords.add(w);
    outBreaks.add(breaks[i]);
    if (asked.contains(i)) outAsked.add(outWords.length - 1);
  }
  words
    ..clear()
    ..addAll(outWords);
  breaks
    ..clear()
    ..addAll(outBreaks);
  asked
    ..clear()
    ..addAll(outAsked);
}

/// An auxiliary before "not" and its contraction.
const _contracted = {
  'will': 'wont', 'would': 'wouldnt', 'could': 'couldnt', 'should': 'shouldnt', 'can': 'cant', 'do': 'dont', //
  'does': 'doesnt', 'did': 'didnt', 'is': 'isnt', 'are': 'arent', 'was': 'wasnt', 'were': 'werent', 'has': 'hasnt',
  'have': 'havent', 'had': 'hadnt',
};

/// Words with "'s" that the rules list as one word ("he's" is "hes").
const _pronounS = {'hes', 'shes', 'its', 'thats', 'theres', 'whats', 'whos', 'wheres', 'heres', 'lets', 'hows'};

/// Digits written for letters inside a word ("k1ll", "d1e").
const _leet = {'1': 'i', '3': 'e', '0': 'o', '4': 'a', '5': 's', '7': 't'};

/// Combining marks (U+0300 to U+036F), zero-width characters and the soft
/// hyphen. They never break a word.
bool _isInvisible(int rune) =>
    (rune >= 0x0300 && rune <= 0x036F) ||
    (rune >= 0x200B && rune <= 0x200D) ||
    rune == 0x2060 ||
    rune == 0xFEFF ||
    rune == 0x00AD;

/// Laughing emoji: 😂 🤣 😆 😹 😅.
const _laughing = {0x1F602, 0x1F923, 0x1F606, 0x1F639, 0x1F605};

/// "can' t", "can 't", "don ' t": a contraction split by a space.
final _splitContraction = RegExp(
  r"([A-Za-z])(?:\s+['’‘`´ʼ]\s*|['’‘`´ʼ]\s+)(t|s|m|d|re|ll|ve)(?![A-Za-z])",
  caseSensitive: false,
);

String _joinSplitContractions(String text) => text.replaceAllMapped(_splitContraction, (m) => "${m[1]}'${m[2]}");

/// "acum 2 ani", "acum o ora", "acum cateva minute": "acum" means "ago" here.
bool _isAgo(List<String> words, int i) {
  for (var k = i + 1; k <= i + 3 && k < words.length; k++) {
    if (_timeUnits.contains(words[k])) return true;
  }
  return false;
}

const _timeUnits = {
  'ani', 'an', 'anul', 'luni', 'luna', 'saptamani', 'saptamana', 'zile', 'zi', 'ore', 'ora', 'minute', 'minut', //
  'secunde', 'clipa', 'decenii', 'sapt',
};

const _breakWords = {'but', 'dar', 'insa', 'though', 'although', 'however', 'totusi', 'whereas'};

const _apostrophes = {"'", '’', '‘', '`', '´', 'ʼ'};

const _letters = {
  'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', //
  'w', 'x', 'y', 'z',
};

const _fold = {
  'ă': 'a', 'â': 'a', 'á': 'a', 'à': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ą': 'a', //
  'î': 'i', 'í': 'i', 'ì': 'i', 'ï': 'i',
  'ș': 's', 'ş': 's', 'ś': 's', 'š': 's',
  'ț': 't', 'ţ': 't',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ę': 'e', 'ě': 'e',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ő': 'o', 'ø': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ű': 'u', 'ů': 'u',
  'ç': 'c', 'č': 'c', 'ć': 'c',
  'ñ': 'n', 'ń': 'n', 'ň': 'n',
  'ý': 'y', 'ÿ': 'y',
  'ž': 'z', 'ź': 'z', 'ż': 'z',
  'ł': 'l', 'ğ': 'g', 'ř': 'r', 'ď': 'd',
};
