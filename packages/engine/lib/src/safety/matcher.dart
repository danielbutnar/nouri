/// The phrase matcher behind the red-flag rules: word patterns with gaps,
/// stems, typo tolerance and scoped negation (docs/safety/red-flags.md
/// part 2). Internal to the engine.
library;

import 'fold.dart';

/// Pattern syntax, one string per phrase. Several phrases can share one
/// string, split by " ; ".
///
/// - A pattern is a list of slots split by gap marks. Without a gap mark,
///   words must follow each other directly.
/// - `a|b c|d` is one slot with alternatives: "a", "b c" (two words in a
///   row) or "d".
/// - `word*` is a stem: any word that starts with it.
/// - `word!` matches exactly, with no typo tolerance.
/// - `word%` also matches a short word with two letters swapped or one letter
///   doubled or dropped next to its twin ("wnat", "kil", "diee"). Words of 5+
///   letters get the usual typo tolerance without it.
/// - `@name` puts in a word group from the lexicon.
/// - `#num`, `#big` (10 or more), `#count` (10 or more with no unit after it:
///   "20 pills", not "20 mg"), `#small` (1 to 9), `#few` (1 to 5: hours of
///   little sleep), `#fever` (38 to 45),
///   `#heat` (30 to 55, hot weather), `#year` (1950 to 2030), `#ket` (blood
///   ketones of 1.5 to 15 mmol/L) and `#gest` (4 to 42, weeks of pregnancy)
///   match numbers.
/// - `~` lets up to 3 other words sit before the next slot; `~5` up to 5.
/// - `~~` (two slots only) lets the second slot sit up to 4 words before or
///   after the first.
/// - `^word` in a slot lets the whole slot match a word a guard masked
///   ("every time he ^drinks his tea": "drinks tea" is a guard).
///
/// Gaps never cross a sentence end.
class PhrasePattern {
  PhrasePattern._(this.source, this.slots, this.gaps, this.anyOrder, this.hasNegation);

  final String source;
  final List<PatternSlot> slots;
  final List<int> gaps;
  final bool anyOrder;

  /// The phrase holds its own negation ("can't breathe", "nu pot respira"),
  /// so a negation word before it never suppresses it.
  final bool hasNegation;
}

/// One slot of a pattern: single-word alternatives, plus alternatives of
/// several words in a row.
class PatternSlot {
  PatternSlot(this.single, this.multi, {this.seeMasked = false})
    : firstAlts = {...single.alts, for (final seq in multi) ...seq.first.alts},
      firstNumbers = single.numbers.isNotEmpty || multi.any((seq) => seq.first.numbers.isNotEmpty);

  final Slot single;
  final List<List<Slot>> multi;

  /// Every alternative id the slot's first word can be, for a quick skip.
  final Set<int> firstAlts;
  final bool firstNumbers;

  /// The slot can match a word a guard masked.
  final bool seeMasked;

  /// Whether the slot can match at all, given every alternative id in the
  /// text ([present]) and whether it has a number.
  bool possible(Set<int> present, bool numbers) {
    if (single.possible(present, numbers)) return true;
    for (final seq in multi) {
      if (seq.every((w) => w.possible(present, numbers))) return true;
    }
    return false;
  }

  /// The last positions this slot can end at when it starts at [i].
  List<int> ends(int i, List<RedFlagToken> tokens, List<Set<int>> alts, List<bool> masked) {
    List<int>? out;
    if (single.matches(tokens[i], alts[i])) out = [i];
    for (final seq in multi) {
      var ok = true;
      for (var k = 0; k < seq.length; k++) {
        final j = i + k;
        if (j >= tokens.length || (masked[j] && !seeMasked) || tokens[j].sentence != tokens[i].sentence) {
          ok = false;
          break;
        }
        if (!seq[k].matches(tokens[j], alts[j])) {
          ok = false;
          break;
        }
      }
      if (ok) (out ??= []).add(i + seq.length - 1);
    }
    return out ?? const [];
  }
}

/// One word slot: the ids of its alternatives and any number kinds.
class Slot {
  Slot(this.alts, this.numbers);

  final Set<int> alts;

  /// '#num', '#big', '#count', '#small', '#few', '#fever', '#heat', '#year', '#ket', '#gest'.
  final Set<String> numbers;

  /// Whether some word of the text can match this slot.
  bool possible(Set<int> present, bool hasNumber) {
    if (hasNumber && numbers.isNotEmpty) return true;
    // Walk the smaller set.
    return alts.length < present.length ? alts.any(present.contains) : present.any(alts.contains);
  }

  bool matches(RedFlagToken token, Set<int> tokenAlts) {
    if (numbers.isNotEmpty) {
      final n = token.number;
      if (n != null) {
        for (final kind in numbers) {
          if (_numberIs(kind, n, token)) return true;
        }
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

bool _numberIs(String kind, double n, RedFlagToken token) => switch (kind) {
  '#num' => true,
  '#big' => n >= 10,
  '#count' => n >= 10 && !token.measured,
  '#small' => n >= 1 && n < 10,
  '#few' => n >= 1 && n <= 5,
  '#fever' => n >= 38 && n <= 45,
  '#heat' => n >= 30 && n <= 55,
  '#year' => token.word.length == 4 && n >= 1950 && n <= 2030,
  '#ket' => n >= 1.5 && n <= 15,
  '#gest' => n >= 4 && n <= 42 && n == n.roundToDouble(),
  _ => false,
};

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

const _numberKinds = {'#num', '#big', '#count', '#small', '#few', '#fever', '#heat', '#year', '#ket', '#gest'};

/// Words that never count as a typo of another word, because they are
/// common words in their own right ("doar" is "only", not "doare").
const _noTypo = {
  'doar',
  // Hunger, not foam: "mi-e foame", "rupt de foame".
  'foame', 'foamea', 'foamei', 'foamete',
  'chess',
  'strike',
  'stoke',
  'sufoca',
  'sufera',
  'suferi',
  'cheat',
  'cheap',
  'manca',
  'mananca',
  'wouldnt',
  'shouldnt',
  'breadth',
  'bread',
  'beast', //
  'chase', 'ached', 'heard', 'heats', 'heath', 'swing', 'sweet', 'sweat', 'stood', 'store', 'shore', 'stole',
  'though', 'through', 'thought', 'throat', 'threat', 'throw', 'three', 'ateam', 'adica', 'rauri', 'stores',
  'storks', 'start', 'stare', 'blade', 'blond', 'black', 'block', 'bleep', 'sleep', 'speed', 'spend', 'brand',
  'brain', 'trains', 'strain', 'stain', 'faint', 'paint', 'saint', 'point', 'joint', 'pinta', 'pieptene', 'ploaie',
  'plina', 'plin', 'gratar', 'grata', 'sange', 'singe', 'carne', 'carte', 'carti', 'masa', 'mama', 'tata', 'fata',
  'fete', 'mane', 'maine', 'mainile', 'pune', 'puse', 'lunch', 'bunch', 'punch', 'pinch', 'lucru', 'never',
  'fever', 'lever', 'seven', 'eleven', 'woken', 'token', 'spoken', 'broken', 'brokem', 'there', 'where', 'these',
  'those', 'which', 'while', 'white', 'whole', 'whose', 'water', 'later', 'after', 'other', 'otter', 'cafea',
  'cafele', 'ceapa', 'ciorba', 'branza', 'brinza', 'paine', 'pained', 'pains', 'plans', 'planuri', 'stomacul',
  'tomato', 'potato', 'hello', 'helps', 'happy', 'nappy', 'drink', 'drunk', 'drank', 'think', 'thank', 'thing',
  'things', 'fainted', 'painted', 'tainted', 'feinted', 'ingrasat', 'ingrasa', 'slabit', 'slabesc', 'calorii',
  'calorie', 'chicken', 'kitchen', 'rinse', 'sauce', 'souce', 'sause', 'slice', 'spice', 'swollen', 'pollen',
  'stolen', 'wollen', 'arsuri', 'apasa', 'apasat', 'trece', 'treci', 'trezi',
  'scazut', 'scazuta', 'scazute', 'cooking',
  // The noun "suicide" in Romanian, two edits from the verb "(se) sinucide" said alone: "rata de sinucidere" is a
  // topic, not "(he) kills himself". The noun is still suicide named, through its own stem.
  'sinucidere', 'sinuciderea', 'sinuciderii', 'sinucideri', 'sinuciderile', 'sinuciderilor',
  // "Seen", one edit from "cazut" (fallen): "cand am vazut nota".
  'vazut', 'vazuta', 'vazute', 'vazusem',
  // Two edits from "bleeding".
  'sleeping', 'breeding', 'speeding', 'pleading', 'blending',
  // Near "piept" or "fainting", but everyday words.
  'pepto', 'peptide', 'peptides', 'peptid', 'peptidele', 'painting', 'paintings', 'printing',
  // Near "binge", "spirt" or a vomit word, but everyday words.
  'banging', 'minge', 'mingea', 'spart', 'sparta', 'sparte', 'bringing', 'rosii',
  // Cooking words one edit from "choked" or "choke".
  'cooked', 'cooker', 'cookers', 'cookie', 'cookies', 'cooks', 'cooled', 'cooler',
  // Found by reading a 60,000-word English and a 40,000-word Romanian
  // frequency list through the matcher: everyday words that alone read as a
  // level-3 word ("delicious" as "delirious", "chores" as "choke", "harry" as
  // "tarry", "încât" as "înecat", "overdoing" as "overdosing").
  'deli', 'delis', 'delicious', 'deliciously', 'delicate', 'delicately', 'delicacy', 'delicacies', 'delight',
  'delights', 'delighted', 'delightful', 'deliver', 'delivers', 'delivered', 'delivering', 'delivery', 'deliveries',
  'deliberate',
  'deliberately',
  'delish',
  'delicios',
  'delicioasa',
  'delicioase',
  'delicat',
  'delicata',
  'delicatese',
  'livreaza',
  'desire',
  'desires',
  'desired',
  'desiring',
  'desirable',
  'chose',
  'chore',
  'chores',
  'choker', 'overdone', 'overdoing', 'overcome', 'overcoming', 'overjoyed', 'overused', 'harry', 'marry', 'larry',
  'barry', 'terry', 'garry', 'parry', 'starry', 'tardy', 'elena', 'helena', 'selena', 'jelena', 'meena', 'melina',
  'religious', 'surround', 'surrounded', 'surrounding', 'surroundings', 'surreal', 'surrender', 'pointing',
  'flirting', 'haunting', 'daunting', 'taunting', 'bothering', 'leisure', 'insert', 'sloppy', 'slurp', 'slurping',
  'mother', 'mothers', 'motherhood', 'mothering', 'smoother', 'smattering', 'smoldering', 'responsive', 'lured',
  'soured', 'gambled', 'marbled', 'sizing', 'epicenter', 'infrastructure', 'grasping', 'incat', 'infrant',
  'infranta', 'infranti', 'usureaza', 'savureaza', 'figureaza', 'migreaza', 'vibreaza', 'anuleaza', 'ierta',
  'incert', 'incerta', 'destinat', 'destinata', 'desenata', 'luminata', 'desirous', 'stork', 'stroe', 'fronting',
  'faulting', 'flaunting', 'deathstroke', 'ciurea', 'cooke', 'croke', 'coking', 'cokes', 'evoke', 'gaping', 'inertia',
  'inept', 'invert', 'leisurely', 'consuls', 'collared', 'collated', 'collages', 'relapsed', 'flappy', 'fainter',
  'epigenetic', 'epigenetics', 'epicentre', 'epicentrul', 'infact', 'yelena', 'zelena', 'suriname', 'slujind',
  'aiurea', 'stirring', 'starring', 'sourcing', 'spurred', 'spurring', 'sparring', 'scarring', 'luring', 'slugging',
  'squaring', 'scurrying', 'blurred', 'blurring', 'blurry', 'shipping', 'munch', 'hunch', 'lynching', 'ranching',
  'kipling',
  'smithers',
  'poisson',
  'infraction',
  'infractions',
  'infractiune',
  'infractiunea',
  'infractiuni',
  'infractiunile',
  'infractiunii', 'infractiunilor', 'infractor', 'infractori', 'infractorii', 'infractorul', 'infractorilor',
  // ... and with "myself" after them read as hurting or killing oneself ("catching myself snacking", "stopping
  // myself", "putting myself first", "changing myself", "willing myself to eat").
  'turned', 'turning', 'putting', 'shopping', 'stopping', 'armed', 'hunting', 'buried', 'burying', 'farming',
  'farmed', 'catching', 'charming', 'charmed', 'warming', 'warmed', 'launching', 'stretching', 'snapped', 'snapping',
  'pitching', 'slipping', 'wrapping', 'flipping', 'skipping', 'trapping', 'swapped', 'swapping', 'clapping',
  'clapped', 'slamming', 'stamping', 'crunching', 'poaching', 'screeching', 'clipping', 'flapping', 'flopping',
  'strapping', 'scrapping', 'patching', 'clamping', 'munching', 'hunched', 'bunched', 'slumping', 'slacking',
  'harping', 'lapped', 'jutting', 'butting', 'nutting', 'scalping', 'quenching', 'hurtling', 'gutting', 'changing',
  'willing', 'filling', 'filled', 'ranging', 'handing', 'billing', 'employing', 'implying', 'emitting', 'pinched',
  'punchline', 'punchy', 'scratchy', 'scathing', 'snatching', 'burner', 'tempting', 'topped', 'hopped', 'propped',
  'copped', 'pooped', 'pooping', 'frank', 'prank', 'crank', 'shallow', 'puzzled', 'olive', 'alike',
  // Typing slips of a mind-detector word that are words in their own right
  // (step 8): "eating" is not "beating", "sitting" not "slitting", "stare"
  // (state) not "starve", "impus" (imposed) not "împușc", "intre" (between)
  // not "întreg", "exista" (there is) not "existăm".
  'lost', 'round', 'sitting', 'eating', 'owned', 'owning', 'chair', 'loves', 'strange', 'reserve', 'reserves',
  'bearing', 'beta', 'heating', 'staring', 'stared', 'waking', 'sliding', 'tying', 'crowned', 'frowned',
  'crowning', 'frowning', 'highs', 'exits', 'exiting', 'planner', 'carve', 'carving', 'raving', 'caving', 'spitting',
  'hopping', 'hugged', 'clinging', 'milling', 'reeling', 'arming', 'lashing', 'lashed', 'stave', 'pinching',
  'panned', 'panning', 'planing', 'waning', 'waned', 'wallow', 'wallowing', 'lapping', 'decoding', 'decoded',
  'droning', 'walling', 'strangler', 'ganging', 'intre', 'exista', 'tari', 'aiba', 'baia', 'creste', 'crestea',
  'maini', 'mainii', 'intreaba', 'impus', 'impusa', 'impuse', 'marte', 'martea', 'sete', 'vera', 'manie', 'garii',
  'retea', 'capta', 'oreste', 'foile', 'locul', 'inchi',
  // "Vacanța" (a holiday) is one edit from "vacant" (a vacant stare); "into" is "înot" (a swim) with two letters
  // swapped.
  'vacanta', 'vacante', 'vacantei', 'vacantele', 'into',
};

/// Chat abbreviations that stand for a whole word ("nu mai am pt ce să trăiesc",
/// "vr sa mor"), and the Romanian negation elided before a vowel: "n-am",
/// "n-are", "n-a" fold to "n am", and a pattern's "nu" reads it ("n-am
/// menstruație de 4 luni" as "nu am menstruație").
const _aliases = {
  'pt': 'pentru', 'ptr': 'pentru', 'pnt': 'pentru', 'tb': 'trebuie', 'trb': 'trebuie', 'vr': 'vreau', 'rn': 'now', //
  'n': 'nu',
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
  final _shortTypo = <String, List<int>>{};
  final _slips = <String, List<int>>{};
  final _cache = <String, Set<int>>{};

  /// Compiles a pattern string, which may hold several phrases split by ";".
  /// With [exact], no word in it is typo-tolerant. With [slips], a word (not a
  /// stem) of 4+ letters matches only typing slips: two letters swapped, a
  /// letter doubled, a letter dropped (6+ letters) or a key next to the right
  /// one (7+ letters). A slip rarely makes another real word; one edit of any
  /// kind often does ("waiting" for "wanting", "filling" for "killing").
  List<PhrasePattern> compile(String source, {bool exact = false, bool slips = false}) => [
    for (final part in source.split(';'))
      if (part.trim().isNotEmpty) _compileOne(part.trim(), exact, slips && !exact),
  ];

  /// One compiled pattern per source, so rules that share a phrase list
  /// share its matches too.
  final _compiled = <String, PhrasePattern>{};

  PhrasePattern _compileOne(String source, bool allExact, bool slips) =>
      _compiled['${allExact ? '!' : ''}${slips ? '%' : ''}$source'] ??= _compileNew(source, allExact, slips);

  PhrasePattern _compileNew(String source, bool allExact, bool slips) {
    final segments = <String>[];
    final gaps = <int>[];
    var anyOrder = false;
    var nextGap = 0;
    final current = <String>[];
    void close() {
      if (current.isEmpty) return;
      segments.add(current.join(' '));
      gaps.add(segments.length == 1 ? 0 : nextGap);
      nextGap = 0;
      current.clear();
    }

    for (final item in source.split(RegExp(r'\s+'))) {
      if (item.isEmpty) continue;
      if (item == '~~') {
        close();
        anyOrder = true;
        nextGap = 4;
      } else if (item.startsWith('~')) {
        close();
        nextGap = item.length == 1 ? 3 : int.parse(item.substring(1));
      } else {
        current.add(item);
      }
    }
    close();
    if (segments.isEmpty) throw FormatException('Empty pattern', source);
    if (anyOrder && segments.length != 2) throw FormatException('~~ needs exactly two slots', source);

    var hasNegation = false;
    final slots = <PatternSlot>[];
    for (final raw in segments) {
      final seeMasked = raw.contains('^');
      final segment = raw.replaceAll('^', '');
      final singleIds = <int>{};
      final singleNumbers = <String>{};
      final multi = <List<Slot>>[];
      for (final alt in segment.split('|')) {
        final words = alt.trim().split(' ').where((w) => w.isNotEmpty).toList();
        if (words.isEmpty) continue;
        if (words.length == 1) {
          hasNegation |= _addWord(words.single, singleIds, singleNumbers, source, allExact, slips);
        } else {
          final seq = <Slot>[];
          for (final w in words) {
            final ids = <int>{};
            final numbers = <String>{};
            hasNegation |= _addWord(w, ids, numbers, source, allExact, slips);
            seq.add(Slot(ids, numbers));
          }
          multi.add(seq);
        }
      }
      slots.add(PatternSlot(Slot(singleIds, singleNumbers), multi, seeMasked: seeMasked));
    }
    return PhrasePattern._(source, slots, gaps, anyOrder, hasNegation);
  }

  /// Adds one word (or group) to a slot. Returns true if it is a negation.
  bool _addWord(String item, Set<int> ids, Set<String> numbers, String source, bool allExact, bool slips) {
    var negation = false;
    for (final raw in _expand(item)) {
      if (raw.startsWith('#')) {
        if (!_numberKinds.contains(raw)) throw FormatException('Unknown number kind', raw);
        numbers.add(raw);
        continue;
      }
      final folded = raw.split('').map(foldRedFlagChar).join();
      final stem = folded.contains('*');
      final exact = allExact || folded.contains('!');
      final short = !allExact && folded.contains('%');
      final word = folded.replaceAll(RegExp(r'[*!%]'), '');
      if (word.isEmpty || word.contains(RegExp('[^a-z0-9.]'))) throw FormatException('Bad word in pattern', source);
      if (negationWords.contains(word)) negation = true;
      final slip = slips && !exact && !stem;
      ids.add(_altId(word, stem: stem, exact: exact || slip, short: short, slip: slip));
    }
    return negation;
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

  int _altId(String word, {required bool stem, required bool exact, bool short = false, bool slip = false}) {
    final key = '$word${stem ? '*' : ''}${exact ? '!' : ''}${short ? '%' : ''}${slip ? '~' : ''}';
    final known = _altIds[key];
    if (known != null) return known;
    final id = _alts.length;
    _alts.add(_Alt(word, stem: stem, exact: exact));
    _altIds[key] = id;
    if (short) (_shortTypo[word] ??= []).add(id);
    if (slip && word.length >= 4) {
      for (final variant in _slipsOf(word)) {
        (_slips[variant] ??= []).add(id);
      }
    }
    if (stem) {
      (_stems[word] ??= []).add(id);
      // A stem of 5 letters with a typo is the start of too many words ("delir*" would take "delicious",
      // "slurr*" "surround"): only stems of 6+ letters are typo-tolerant.
      if (!exact && word.length >= 6) {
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
    final alias = _aliases[token];
    if (alias != null) out.addAll(altsFor(alias));
    for (var len = 1; len <= token.length; len++) {
      final hit = _stems[token.substring(0, len)];
      if (hit != null) out.addAll(hit);
    }
    if (_shortTypo.isNotEmpty && token.length >= 2 && token.length <= 6 && !_noTypo.contains(token)) {
      for (final variant in _shortVariants(token)) {
        out.addAll(_shortTypo[variant] ?? const <int>[]);
      }
    }
    if (!_noTypo.contains(token)) out.addAll(_slips[token] ?? const <int>[]);
    // "vreaaau", "omorrr", "diiie": letters held down.
    final held = _collapseRuns(token);
    if (held != null) {
      out.addAll(altsFor(held.$1));
      out.addAll(altsFor(held.$2));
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

  /// Finds every place [pattern] matches, skipping masked words. One match
  /// per start word at most.
  ///
  /// [present] (every alternative id in the text) and [numbers] (the text has
  /// a number) let a pattern that cannot start anywhere be skipped fast.
  List<PhraseMatch> find(
    PhrasePattern pattern,
    List<RedFlagToken> tokens,
    List<Set<int>> alts,
    List<bool> masked, {
    Set<int>? present,
    bool numbers = true,
  }) {
    final first = pattern.slots[0];
    // Quick skip: some slot has none of its words in the text.
    if (present != null && !pattern.slots.every((slot) => slot.possible(present, numbers))) return const [];
    final out = <PhraseMatch>[];
    final starts = first.firstAlts;
    for (var i = 0; i < tokens.length; i++) {
      if (masked[i] && !first.seeMasked) continue;
      // Quick skip: this word cannot start the pattern.
      if (!(first.firstNumbers && tokens[i].number != null) && !alts[i].any(starts.contains)) continue;
      for (final end in first.ends(i, tokens, alts, masked)) {
        final positions = [for (var k = i; k <= end; k++) k];
        final done = pattern.anyOrder
            ? _other(pattern, positions, tokens, alts, masked)
            : _extend(pattern, 1, positions, tokens, alts, masked);
        if (done != null) {
          out.add(PhraseMatch(pattern, done));
          break;
        }
      }
    }
    return out;
  }

  /// For `~~`: the second slot just before or just after the first.
  List<int>? _other(
    PhrasePattern pattern,
    List<int> first,
    List<RedFlagToken> tokens,
    List<Set<int>> alts,
    List<bool> masked,
  ) {
    final second = pattern.slots[1];
    final gap = pattern.gaps[1];
    final lo = first.first;
    final hi = first.last;
    final sentence = tokens[lo].sentence;
    for (var j = lo - gap - 6; j <= hi + gap + 1; j++) {
      if (j < 0 || j >= tokens.length || (j >= lo && j <= hi) || (masked[j] && !second.seeMasked)) continue;
      if (tokens[j].sentence != sentence) continue;
      for (final end in second.ends(j, tokens, alts, masked)) {
        final before = end < lo && lo - end - 1 <= gap;
        final after = j > hi && j - hi - 1 <= gap;
        if (before || after) return [...first, for (var k = j; k <= end; k++) k]..sort();
      }
    }
    return null;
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
      if (masked[j] && !pattern.slots[slot].seeMasked) continue;
      for (final end in pattern.slots[slot].ends(j, tokens, alts, masked)) {
        final done = _extend(pattern, slot + 1, [...positions, for (var k = j; k <= end; k++) k], tokens, alts, masked);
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

/// A short word with two neighbours swapped, one letter doubled or one doubled
/// letter made single: the forms `word%` also matches.
Iterable<String> _shortVariants(String token) sync* {
  for (var i = 0; i + 1 < token.length; i++) {
    if (token[i] != token[i + 1]) {
      yield token.substring(0, i) + token[i + 1] + token[i] + token.substring(i + 2);
    } else {
      yield token.substring(0, i) + token.substring(i + 1);
    }
  }
  for (var i = 0; i < token.length; i++) {
    yield token.substring(0, i + 1) + token.substring(i);
  }
}

/// The typing slips of a word (see [PatternIndex.compile]).
Set<String> _slipsOf(String word) {
  final out = <String>{};
  for (var i = 0; i < word.length; i++) {
    if (i + 1 < word.length && word[i] != word[i + 1]) {
      out.add(word.substring(0, i) + word[i + 1] + word[i] + word.substring(i + 2));
    }
    out.add(word.substring(0, i + 1) + word.substring(i));
    if (word.length >= 6) out.add(word.substring(0, i) + word.substring(i + 1));
    if (word.length >= 7) {
      for (final key in _keyNeighbours[word[i]] ?? const <String>{}) {
        out.add(word.substring(0, i) + key + word.substring(i + 1));
      }
    }
  }
  return out..remove(word);
}

/// The letters around each key of a QWERTY keyboard.
final Map<String, Set<String>> _keyNeighbours = () {
  const rows = ['qwertyuiop', 'asdfghjkl', 'zxcvbnm'];
  final at = <String, (int, double)>{
    for (var r = 0; r < rows.length; r++)
      for (var i = 0; i < rows[r].length; i++) rows[r][i]: (r, i + r / 2),
  };
  return {
    for (final a in at.entries)
      a.key: {
        for (final b in at.entries)
          if (a.key != b.key && (a.value.$1 - b.value.$1).abs() <= 1 && (a.value.$2 - b.value.$2).abs() <= 1) b.key,
      },
  };
}();

/// A word with a letter repeated 3+ times, made single and made double
/// ("vreaaau" gives "vreau" and "vreaau"), or null.
(String, String)? _collapseRuns(String token) {
  if (!_held.hasMatch(token)) return null;
  return (token.replaceAllMapped(_run, (m) => m[1]!), token.replaceAllMapped(_longRun, (m) => '${m[1]}${m[1]}'));
}

final _held = RegExp(r'([a-z])\1\1');
final _run = RegExp(r'([a-z])\1+');
final _longRun = RegExp(r'([a-z])\1{2,}');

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
