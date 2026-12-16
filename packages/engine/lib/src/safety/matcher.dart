/// The phrase matcher behind the red-flag rules: word patterns with gaps,
/// stems, typo tolerance and scoped negation (docs/safety/red-flags.md
/// part 2). Internal to the engine.
library;

import 'fold.dart';

/// Pattern syntax, one string per phrase. Several phrases can share one
/// string, split by " ; ".
///
/// - Words are separated by spaces and must follow each other directly.
/// - `a|b|c` is one word slot with alternatives.
/// - `word*` is a stem: any word that starts with it.
/// - `word!` matches exactly, with no typo tolerance.
/// - `@name` puts in a word group from the lexicon.
/// - `#num`, `#big` (10 or more) and `#small` (1 to 9) match numbers.
/// - `~` lets up to 3 other words sit before the next slot; `~5` up to 5.
/// - `~~` (two slots only) lets the second slot sit up to 4 words before or
///   after the first.
///
/// Gaps never cross a sentence end.
class PhrasePattern {
  PhrasePattern._(this.source, this.slots, this.gaps, this.anyOrder, this.hasNegation);

  final String source;
  final List<Slot> slots;
  final List<int> gaps;
  final bool anyOrder;

  /// The phrase holds its own negation ("can't breathe", "nu pot respira"),
  /// so a negation word before it never suppresses it.
  final bool hasNegation;
}

/// One word slot: the ids of its alternatives.
class Slot {
  Slot(this.alts, {this.anyNumber = false, this.bigNumber = false, this.smallNumber = false});

  final Set<int> alts;
  final bool anyNumber;
  final bool bigNumber;
  final bool smallNumber;

  bool matches(RedFlagToken token, Set<int> tokenAlts) {
    if (anyNumber || bigNumber || smallNumber) {
      final n = token.number;
      if (n != null) {
        if (anyNumber) return true;
        if (bigNumber && n >= 10) return true;
        if (smallNumber && n >= 1 && n < 10) return true;
      }
    }
    if (tokenAlts.isEmpty) return false;
    if (tokenAlts.length < alts.length) {
      for (final a in tokenAlts) {
        if (alts.contains(a)) return true;
      }
      return false;
    }
    for (final a in alts) {
      if (tokenAlts.contains(a)) return true;
    }
    return false;
  }
}

/// One alternative word: exact, stem or typo-tolerant.
class _Alt {
  _Alt(this.word, {required this.stem, required this.exact});

  final String word;
  final bool stem;
  final bool exact;
}

/// One place where a pattern matched.
class PhraseMatch {
  PhraseMatch(this.pattern, this.positions);

  final PhrasePattern pattern;
  final List<int> positions;

  int get start => positions.reduce((a, b) => a < b ? a : b);
  int get end => positions.reduce((a, b) => a > b ? a : b);
}

/// Words that never count as a typo of another word, because they are
/// common words in their own right ("doar" is "only", not "doare").
const _noTypo = {
  'doar', 'chess', 'strike', 'stoke', 'sufoca', 'sufera', 'suferi', 'cheat', 'cheap', 'breadth', 'bread', //
  'beast', 'chase', 'ached', 'heard', 'heats', 'heath', 'swing', 'sweet', 'sweat', 'stood', 'store', 'shore',
  'stole', 'though', 'through', 'thought', 'throat', 'threat', 'throw', 'three', 'ateam', 'adica', 'rauri',
  'stores', 'storks', 'start', 'stare', 'blade', 'blond', 'black', 'block', 'bleep', 'sleep', 'speed', 'spend',
  'brand', 'brain', 'trains', 'strain', 'stain', 'faint', 'paint', 'saint', 'point', 'joint', 'pinta', 'pieptene',
  'ploaie', 'plina', 'plin', 'gratar', 'grata', 'sange', 'singe', 'carne', 'carte', 'carti', 'masa', 'mama',
  'tata', 'fata', 'fete', 'mane', 'maine', 'mainile', 'pune', 'puse', 'lunch', 'bunch', 'punch', 'pinch', 'lucru',
  'never', 'fever', 'lever', 'seven', 'eleven', 'woken', 'token', 'spoken', 'broken', 'brokem', 'there', 'where',
  'these', 'those', 'which', 'while', 'white', 'whole', 'whose', 'water', 'later', 'after', 'other', 'otter',
  'cafea', 'cafele', 'ceapa', 'ciorba', 'branza', 'brinza', 'paine', 'pained', 'paint', 'pains', 'plans',
  'planuri', 'stomacul', 'tomato', 'potato', 'hello', 'helps', 'happy', 'nappy', 'drink', 'drunk', 'drank',
  'think', 'thank', 'thing', 'things', 'fainted', 'painted', 'tainted', 'feinted', 'ingrasat', 'ingrasa',
  'slabit', 'slabesc', 'calorii', 'calorie', 'chicken', 'kitchen', 'rinse', 'sauce', 'souce', 'sause', 'slice',
  'spice', 'swollen', 'pollen', 'stolen', 'wollen', 'arsuri', 'apasa', 'apasat', 'trece', 'treci', 'trezi',
};

/// The compiled lexicon: every alternative word of every pattern, with
/// indexes for exact, stem and typo matches.
class PatternIndex {
  PatternIndex(this.groups);

  final Map<String, String> groups;
  final _alts = <_Alt>[];
  final _altIds = <String, int>{};
  final _exact = <String, List<int>>{};
  final _stems = <String, List<int>>{};
  final _typoWords = <String, List<int>>{};
  final _typoStems = <String, List<int>>{};
  final _cache = <String, Set<int>>{};

  /// Compiles a pattern string, which may hold several phrases split by ";".
  List<PhrasePattern> compile(String source) => [
    for (final part in source.split(';'))
      if (part.trim().isNotEmpty) _compileOne(part.trim()),
  ];

  PhrasePattern _compileOne(String source) {
    final slots = <Slot>[];
    final gaps = <int>[];
    var anyOrder = false;
    var hasNegation = false;
    var nextGap = 0;
    for (final item in source.split(RegExp(r'\s+'))) {
      if (item == '~~') {
        anyOrder = true;
        nextGap = 4;
        continue;
      }
      if (item.startsWith('~')) {
        nextGap = item.length == 1 ? 3 : int.parse(item.substring(1));
        continue;
      }
      final ids = <int>{};
      var anyNumber = false;
      var bigNumber = false;
      var smallNumber = false;
      for (final raw in _expand(item)) {
        if (raw == '#num') {
          anyNumber = true;
          continue;
        }
        if (raw == '#big') {
          bigNumber = true;
          continue;
        }
        if (raw == '#small') {
          smallNumber = true;
          continue;
        }
        final folded = raw.split('').map(foldRedFlagChar).join();
        final stem = folded.endsWith('*');
        final exact = folded.endsWith('!');
        final word = folded.replaceAll(RegExp(r'[*!]'), '');
        if (word.isEmpty) throw FormatException('Empty word in pattern', source);
        if (negationWords.contains(word)) hasNegation = true;
        ids.add(_altId(word, stem: stem, exact: exact));
      }
      slots.add(Slot(ids, anyNumber: anyNumber, bigNumber: bigNumber, smallNumber: smallNumber));
      gaps.add(slots.length == 1 ? 0 : nextGap);
      nextGap = 0;
    }
    if (slots.isEmpty) throw FormatException('Empty pattern', source);
    if (anyOrder && slots.length != 2) throw FormatException('~~ needs exactly two slots', source);
    return PhrasePattern._(source, slots, gaps, anyOrder, hasNegation);
  }

  Iterable<String> _expand(String item) sync* {
    for (final alt in item.split('|')) {
      if (alt.startsWith('@')) {
        final group = groups[alt.substring(1)];
        if (group == null) throw FormatException('Unknown word group', alt);
        yield* _expand(group);
      } else if (alt.isNotEmpty) {
        yield alt;
      }
    }
  }

  int _altId(String word, {required bool stem, required bool exact}) {
    final key = '$word${stem ? '*' : ''}${exact ? '!' : ''}';
    final known = _altIds[key];
    if (known != null) return known;
    final id = _alts.length;
    _alts.add(_Alt(word, stem: stem, exact: exact));
    _altIds[key] = id;
    if (stem) {
      (_stems[word] ??= []).add(id);
      if (!exact && word.length >= 5) {
        for (final key in _deletes(word, 1)) {
          (_typoStems[key] ??= []).add(id);
        }
      }
    } else {
      (_exact[word] ??= []).add(id);
      if (!exact && word.length >= 5) {
        for (final key in _deletes(word, word.length >= 8 ? 2 : 1)) {
          (_typoWords[key] ??= []).add(id);
        }
      }
    }
    return id;
  }

  /// The alternative ids a text word matches. Cached per word.
  Set<int> altsFor(String token) {
    final cached = _cache[token];
    if (cached != null) return cached;
    final out = <int>{...?_exact[token]};
    for (var len = 1; len <= token.length; len++) {
      final hit = _stems[token.substring(0, len)];
      if (hit != null) out.addAll(hit);
    }
    if (token.length >= 5 && !_noTypo.contains(token) && double.tryParse(token) == null) {
      for (final key in _deletes(token, token.length >= 8 ? 2 : 1)) {
        for (final id in _typoWords[key] ?? const <int>[]) {
          final alt = _alts[id];
          final allowed = alt.word.length >= 8 && token.length >= 8 ? 2 : 1;
          if (alt.word.length >= 5 && _distance(token, alt.word, allowed) <= allowed) out.add(id);
        }
      }
      for (var len = 4; len <= token.length; len++) {
        final prefix = token.substring(0, len);
        for (final key in _deletes(prefix, 1)) {
          for (final id in _typoStems[key] ?? const <int>[]) {
            if (_distance(prefix, _alts[id].word, 1) <= 1) out.add(id);
          }
        }
      }
    }
    if (_cache.length > 20000) _cache.clear();
    return _cache[token] = out;
  }

  /// Finds every place [pattern] matches, skipping masked words.
  List<PhraseMatch> find(PhrasePattern pattern, List<RedFlagToken> tokens, List<Set<int>> alts, List<bool> masked) {
    final out = <PhraseMatch>[];
    final first = pattern.slots[0];
    for (var i = 0; i < tokens.length; i++) {
      if (masked[i] || !first.matches(tokens[i], alts[i])) continue;
      if (pattern.anyOrder) {
        final second = pattern.slots[1];
        final gap = pattern.gaps[1];
        for (var j = i - gap - 1; j <= i + gap + 1; j++) {
          if (j < 0 || j >= tokens.length || j == i || masked[j]) continue;
          if (tokens[j].sentence != tokens[i].sentence) continue;
          if (second.matches(tokens[j], alts[j])) {
            out.add(PhraseMatch(pattern, [i, j]));
            break;
          }
        }
        continue;
      }
      final positions = _extend(pattern, 1, [i], tokens, alts, masked);
      if (positions != null) out.add(PhraseMatch(pattern, positions));
    }
    return out;
  }

  List<int>? _extend(
    PhrasePattern pattern,
    int slot,
    List<int> positions,
    List<RedFlagToken> tokens,
    List<Set<int>> alts,
    List<bool> masked,
  ) {
    if (slot == pattern.slots.length) return positions;
    final last = positions.last;
    final gap = pattern.gaps[slot];
    for (var j = last + 1; j <= last + 1 + gap && j < tokens.length; j++) {
      if (tokens[j].sentence != tokens[last].sentence) break;
      if (masked[j]) continue;
      if (pattern.slots[slot].matches(tokens[j], alts[j])) {
        final done = _extend(pattern, slot + 1, [...positions, j], tokens, alts, masked);
        if (done != null) return done;
      }
    }
    return null;
  }
}

/// Words that negate a symptom phrase right after them (part 2, step 4).
/// "can't" and "cannot" are left out on purpose: they mostly sit inside a
/// symptom ("can't breathe").
const negationWords = {
  'no', 'not', 'dont', 'doesnt', 'didnt', 'isnt', 'arent', 'wasnt', 'werent', 'havent', 'hasnt', 'hadnt', //
  'never', 'without', 'nor', 'neither', 'nothing', 'none', 'nu', 'n', 'fara', 'niciun', 'nicio', 'nici', 'deloc',
  'niciodata', 'nimic', 'cant', 'cannot', 'couldnt', 'wont', 'aint', 'nam', 'nau', 'nai',
};

/// Negation words that suppress a phrase when they sit before it.
const suppressingNegations = {
  'no', 'not', 'dont', 'doesnt', 'didnt', 'isnt', 'arent', 'wasnt', 'werent', 'havent', 'hasnt', 'hadnt', //
  'never', 'without', 'nor', 'neither', 'none', 'nu', 'n', 'fara', 'niciun', 'nicio', 'nici', 'deloc',
  'niciodata', 'aint', 'nam', 'nau', 'nai',
};

/// All strings within [d] deletions of [word], [word] included.
Set<String> _deletes(String word, int d) {
  final out = {word};
  var frontier = {word};
  for (var step = 0; step < d; step++) {
    final next = <String>{};
    for (final w in frontier) {
      if (w.length <= 1) continue;
      for (var i = 0; i < w.length; i++) {
        next.add(w.substring(0, i) + w.substring(i + 1));
      }
    }
    out.addAll(next);
    frontier = next;
  }
  return out;
}

/// Edit distance with adjacent swaps (optimal string alignment), stopping
/// early once it passes [limit].
int _distance(String a, String b, int limit) {
  if ((a.length - b.length).abs() > limit) return limit + 1;
  final n = a.length;
  final m = b.length;
  var prev2 = List<int>.filled(m + 1, 0);
  var prev = List<int>.generate(m + 1, (j) => j);
  var cur = List<int>.filled(m + 1, 0);
  for (var i = 1; i <= n; i++) {
    cur[0] = i;
    var rowMin = cur[0];
    for (var j = 1; j <= m; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      var v = prev[j] + 1;
      if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
      if (prev[j - 1] + cost < v) v = prev[j - 1] + cost;
      if (i > 1 &&
          j > 1 &&
          a.codeUnitAt(i - 1) == b.codeUnitAt(j - 2) &&
          a.codeUnitAt(i - 2) == b.codeUnitAt(j - 1) &&
          prev2[j - 2] + 1 < v) {
        v = prev2[j - 2] + 1;
      }
      cur[j] = v;
      if (v < rowMin) rowMin = v;
    }
    if (rowMin > limit) return limit + 1;
    final t = prev2;
    prev2 = prev;
    prev = cur;
    cur = t;
  }
  return prev[m];
}
