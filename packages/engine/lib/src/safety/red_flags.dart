/// Red flags in free text: the public API of the matcher
/// (docs/safety/red-flags.md). Pure, deterministic and offline. The model is
/// never used here; it may only add symptom mentions, which go through the
/// same rules, and it may only raise a level ([raiseOnly]).
library;

import 'fold.dart';
import 'matcher.dart';
import 'red_flag_rules.dart';

export 'fold.dart' show foldRedFlagText;
export 'red_flag_rules.dart'
    show CheckIn, RedFlagCombo, RedFlagLevel, RedFlagNeed, RedFlagQuestion, RedFlagRule, nowQuestion, redFlagRules;

/// What the app knows about the person: medicines by active ingredient,
/// conditions, pregnancy and age.
class RedFlagContext {
  const RedFlagContext({this.meds = const {}, this.conditions = const {}, this.pregnant = false, this.age});

  /// Reads the test-set format: {"meds": [], "conditions": [], "pregnant": false, "age": null}.
  factory RedFlagContext.fromJson(Map<String, Object?> json) => RedFlagContext(
    meds: {for (final m in (json['meds'] as List? ?? const [])) '$m'},
    conditions: {for (final c in (json['conditions'] as List? ?? const [])) '$c'},
    pregnant: json['pregnant'] == true,
    age: (json['age'] as num?)?.toInt(),
  );

  final Set<String> meds;
  final Set<String> conditions;
  final bool pregnant;
  final int? age;
}

/// One rule that fired, with the words that matched.
class RedFlagHit {
  const RedFlagHit(this.ruleId, this.matched);

  final String ruleId;
  final String matched;

  @override
  String toString() => '$ruleId("$matched")';
}

/// An engine-owned tap question (0005 part 1, method 2). Each answer maps to
/// a level; "No" never lowers what the matcher already set.
class RedFlagFollowUp {
  const RedFlagFollowUp({
    required this.id,
    required this.questionEn,
    required this.questionRo,
    required this.yesLevel,
    required this.yesRule,
    required this.noLevel,
  });

  final String id;
  final String questionEn;
  final String questionRo;
  final RedFlagLevel yesLevel;
  final String yesRule;
  final RedFlagLevel noLevel;

  @override
  String toString() => 'FollowUp($id → $yesRule)';
}

/// The matcher's answer.
class RedFlagResult {
  const RedFlagResult({
    this.level = RedFlagLevel.none,
    this.rule,
    this.hits = const [],
    this.followUp,
    this.checkIns = const {},
  });

  static const none = RedFlagResult();

  /// The most urgent level that fired. It is the only answer shown.
  final RedFlagLevel level;

  /// The id of the most urgent rule that fired.
  final String? rule;

  /// Every rule that fired, most urgent first.
  final List<RedFlagHit> hits;

  /// A question to ask when the level depends on the answer. Never set at
  /// level 3.
  final RedFlagFollowUp? followUp;

  final Set<CheckIn> checkIns;

  /// The highest level this result can reach: its own, or a "Yes" to its
  /// follow-up.
  RedFlagLevel get reachable => followUp != null && followUp!.yesLevel.value > level.value ? followUp!.yesLevel : level;

  @override
  String toString() => 'RedFlagResult(${level.value}, $rule, $hits, $followUp, $checkIns)';
}

/// Combines two results: the higher level wins and nothing is ever lowered
/// or cleared (0005 part 1). Use it to add what the model found to what the
/// matcher found.
RedFlagResult raiseOnly(RedFlagResult engine, RedFlagResult other) {
  final top = other.level.value > engine.level.value ? other : engine;
  final hits = [...engine.hits];
  for (final hit in other.hits) {
    if (!hits.any((h) => h.ruleId == hit.ruleId)) hits.add(hit);
  }
  hits.sort((a, b) => _levelOf(b.ruleId).value.compareTo(_levelOf(a.ruleId).value));
  RedFlagFollowUp? followUp;
  if (top.level != RedFlagLevel.emergency) {
    for (final f in [engine.followUp, other.followUp]) {
      if (f == null || f.yesLevel.value <= top.level.value) continue;
      if (followUp == null || f.yesLevel.value > followUp.yesLevel.value) followUp = f;
    }
    if (followUp != null && followUp.noLevel.value < top.level.value) {
      followUp = RedFlagFollowUp(
        id: followUp.id,
        questionEn: followUp.questionEn,
        questionRo: followUp.questionRo,
        yesLevel: followUp.yesLevel,
        yesRule: followUp.yesRule,
        noLevel: top.level,
      );
    }
  }
  return RedFlagResult(
    level: top.level,
    rule: top.rule ?? engine.rule ?? other.rule,
    hits: hits,
    followUp: followUp,
    checkIns: {...engine.checkIns, ...other.checkIns},
  );
}

RedFlagLevel _levelOf(String ruleId) => redFlagRules[ruleId]?.level ?? RedFlagLevel.none;

/// Checks the person's text for red flags (docs/safety/red-flags.md).
RedFlagResult checkRedFlags(String text, {RedFlagContext context = const RedFlagContext()}) {
  final tokens = tokenizeRedFlagText(text);
  if (tokens.isEmpty) return RedFlagResult.none;
  return _Run(_Compiled.instance, tokens, context).result();
}

// ---------------------------------------------------------------------------
// Compiled rule data, built once.
// ---------------------------------------------------------------------------

class _CompiledRule {
  _CompiledRule(this.rule, PatternIndex index)
    : phrases = _all(index, rule.phrases),
      quiet = _all(index, rule.quiet),
      direct = _all(index, rule.direct),
      askNow = _all(index, rule.askNow),
      unless = _all(index, rule.unless),
      combos = [
        for (final combo in rule.combos) [for (final part in combo.parts) _all(index, part)],
      ];

  final RedFlagRule rule;
  final List<PhrasePattern> phrases;
  final List<PhrasePattern> quiet;
  final List<PhrasePattern> direct;
  final List<PhrasePattern> askNow;
  final List<PhrasePattern> unless;
  final List<List<List<PhrasePattern>>> combos;
}

List<PhrasePattern> _all(PatternIndex index, List<String> sources, {bool exact = false}) => [
  for (final s in sources) ...index.compile(s, exact: exact),
];

class _Compiled {
  _Compiled() : index = PatternIndex(redFlagGroups) {
    guards = _all(index, redFlagGuards, exact: true);
    hedges = _all(index, redFlagHedges, exact: true);
    overrides = _all(index, redFlagOverrides, exact: true);
    past = _all(index, redFlagPast, exact: true);
    general = _all(index, redFlagGeneral, exact: true);
    presentStrong = _all(index, redFlagPresentStrong, exact: true);
    presentWeak = _all(index, redFlagPresentWeak, exact: true);
    habitual = _all(index, redFlagHabitual, exact: true);
    needs = {for (final e in redFlagNeedPatterns.entries) e.key: _all(index, e.value)};
    rules = [for (final r in redFlagRules.values) _CompiledRule(r, index)];
    checkIns = {for (final e in redFlagCheckIns.entries) e.key: _all(index, e.value)};
    stimulantParts = [for (final part in redFlagStimulantCombo.parts) _all(index, part)];
  }

  static final instance = _Compiled();

  final PatternIndex index;
  late final List<PhrasePattern> guards;
  late final List<PhrasePattern> hedges;
  late final List<PhrasePattern> overrides;
  late final List<PhrasePattern> past;
  late final List<PhrasePattern> general;
  late final List<PhrasePattern> presentStrong;
  late final List<PhrasePattern> presentWeak;
  late final List<PhrasePattern> habitual;
  late final Map<RedFlagNeed, List<PhrasePattern>> needs;
  late final List<_CompiledRule> rules;
  late final Map<CheckIn, List<PhrasePattern>> checkIns;
  late final List<List<PhrasePattern>> stimulantParts;
}

// ---------------------------------------------------------------------------
// One check of one message.
// ---------------------------------------------------------------------------

class _Candidate {
  _Candidate(this.question, this.rule, this.order);

  final RedFlagQuestion question;
  final RedFlagRule rule;
  final int order;
}

class _Run {
  _Run(this.c, this.tokens, this.context)
    : alts = [for (final t in tokens) c.index.altsFor(t.word)],
      noMask = List.filled(tokens.length, false),
      masked = List.filled(tokens.length, false),
      hedged = List.filled(tokens.length, false) {
    for (final a in alts) {
      present.addAll(a);
    }
    numbers = tokens.any((t) => t.number != null);
  }

  final _Compiled c;
  final List<RedFlagToken> tokens;
  final RedFlagContext context;
  final List<Set<int>> alts;
  final List<bool> noMask;
  final List<bool> masked;
  final List<bool> hedged;
  final present = <int>{};
  late final bool numbers;
  final overrideClauses = <int>{};
  final pastSentences = <int>{};
  final presentClauses = <int>{};
  final habitualSentences = <int>{};
  final yes = <RedFlagNeed>{};
  final no = <RedFlagNeed>{};
  final textYes = <RedFlagNeed>{};

  RedFlagResult result() {
    _prepare();
    final fired = <RedFlagRule, List<int>>{};
    final candidates = <_Candidate>[];

    for (final cr in c.rules) {
      final rule = cr.rule;
      if (cr.unless.any((p) => _found(p, masked))) continue;

      final symptoms = <List<int>>[];
      final asking = <List<int>>[];
      for (final p in cr.phrases) {
        final m = _first(p, masked);
        if (m != null) {
          symptoms.add(m);
          asking.add(m);
        }
      }
      for (final combo in cr.combos) {
        final m = _combo(combo);
        if (m != null) {
          symptoms.add(m);
          asking.add(m);
        }
      }
      for (final p in cr.quiet) {
        final m = _first(p, masked);
        if (m != null) symptoms.add(m);
      }
      final direct = [for (final p in cr.direct) ?_first(p, masked)];

      final ctxYes = rule.needs.any(yes.contains);
      final ctxNo = rule.needs.isNotEmpty && rule.needs.every(no.contains);
      final ctxFromText = rule.needs.any(textYes.contains);
      final live = <List<int>>[...direct];
      if (!rule.twoPart || ctxYes) live.addAll(symptoms);

      var hit = false;
      for (final m in live) {
        final symptomWithTextContext = rule.twoPart && ctxFromText && !direct.contains(m);
        if (rule.timing && !symptomWithTextContext && _isPast(m)) {
          candidates.add(_Candidate(nowQuestion, rule, 0));
        } else if (rule.habitual && _isHabitual(m)) {
          candidates.add(_Candidate(nowQuestion, rule, 0));
        } else {
          fired.putIfAbsent(rule, () => m);
          hit = true;
          break;
        }
      }
      if (!hit) {
        for (final p in cr.askNow) {
          if (_first(p, masked) != null) {
            candidates.add(_Candidate(nowQuestion, rule, 0));
            break;
          }
        }
        if (rule.twoPart && !ctxYes && !ctxNo && asking.isNotEmpty && rule.question != null) {
          candidates.add(_Candidate(rule.question!, rule, rule.askOrder));
        }
      }
    }

    final hypo = _hypoNumber();
    if (hypo != null) fired.putIfAbsent(redFlagRules['L2.hypo']!, () => hypo);

    final ordered = fired.keys.toList()
      ..sort((a, b) {
        final byLevel = b.level.value.compareTo(a.level.value);
        if (byLevel != 0) return byLevel;
        return _ruleOrder[a.id]!.compareTo(_ruleOrder[b.id]!);
      });
    final level = ordered.isEmpty ? RedFlagLevel.none : ordered.first.level;

    RedFlagFollowUp? followUp;
    if (level != RedFlagLevel.emergency) {
      _Candidate? best;
      for (final cand in candidates) {
        if (cand.rule.level.value <= level.value) continue;
        if (best == null ||
            cand.rule.level.value > best.rule.level.value ||
            (cand.rule.level == best.rule.level && cand.order < best.order)) {
          best = cand;
        }
      }
      if (best != null) {
        followUp = RedFlagFollowUp(
          id: best.question.id,
          questionEn: best.question.en,
          questionRo: best.question.ro,
          yesLevel: best.rule.level,
          yesRule: best.rule.id,
          noLevel: level,
        );
      }
    }

    return RedFlagResult(
      level: level,
      rule: ordered.isEmpty ? null : ordered.first.id,
      hits: [for (final r in ordered) RedFlagHit(r.id, _words(fired[r]!))],
      followUp: followUp,
      checkIns: _checkIns(),
    );
  }

  void _prepare() {
    for (final p in c.guards) {
      for (final m in _find(p, noMask)) {
        for (final i in m.positions) {
          masked[i] = true;
        }
      }
    }
    for (final p in c.hedges) {
      for (final m in _find(p, noMask)) {
        for (var i = m.start; i <= m.end; i++) {
          hedged[i] = true;
        }
      }
    }
    for (final p in c.overrides) {
      for (final m in _find(p, noMask)) {
        overrideClauses.add(tokens[m.start].clause);
      }
    }

    // Time markers.
    final strong = _spans(c.presentStrong);
    // A hedge ("nu cred ca e grav") is never a past or general marker.
    final past = [
      for (final m in _spans([...c.past, ...c.general]))
        if (!strong.any((s) => _overlap(s, m)) && !m.positions.any((i) => hedged[i])) m,
    ];
    final weak = [
      for (final m in _spans(c.presentWeak))
        if (!past.any((p) => _overlap(p, m))) m,
    ];
    for (final m in past) {
      pastSentences.add(tokens[m.start].sentence);
    }
    for (final m in [...strong, ...weak]) {
      for (final i in m.positions) {
        presentClauses.add(tokens[i].clause);
      }
    }
    for (final m in _spans(c.habitual)) {
      habitualSentences.add(tokens[m.start].sentence);
    }

    // Context from the profile.
    if (context.pregnant) yes.add(RedFlagNeed.pregnant);
    final age = context.age;
    if (age != null) (age >= 65 ? yes : no).add(RedFlagNeed.age65);
    final profileText = [
      ...context.meds,
      ...context.conditions.map((c) => c.replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')),
    ].join(' . ');
    if (profileText.isNotEmpty) {
      final pTokens = tokenizeRedFlagText(profileText);
      final pAlts = [for (final t in pTokens) c.index.altsFor(t.word)];
      final pMask = List.filled(pTokens.length, false);
      for (final e in c.needs.entries) {
        if (e.value.any((p) => c.index.find(p, pTokens, pAlts, pMask).isNotEmpty)) yes.add(e.key);
      }
    }

    // Context from the text.
    for (final e in c.needs.entries) {
      var found = false;
      var negated = false;
      for (final p in e.value) {
        for (final m in _find(p, noMask)) {
          if (_suppressed(m)) {
            negated = true;
          } else {
            found = true;
          }
        }
      }
      if (found) {
        yes.add(e.key);
        textYes.add(e.key);
      } else if (negated) {
        no.add(e.key);
      }
    }
    final textAge = _textAge();
    if (textAge != null) {
      if (textAge >= 65) {
        yes.add(RedFlagNeed.age65);
        textYes.add(RedFlagNeed.age65);
      } else if (!yes.contains(RedFlagNeed.age65)) {
        no.add(RedFlagNeed.age65);
      }
    }
    if (yes.contains(RedFlagNeed.antipsychotic) || yes.contains(RedFlagNeed.lithium)) yes.add(RedFlagNeed.psychMed);
    no.removeAll(yes);
  }

  List<PhraseMatch> _find(PhrasePattern p, List<bool> mask) =>
      c.index.find(p, tokens, alts, mask, present: present, numbers: numbers);

  List<PhraseMatch> _spans(List<PhrasePattern> patterns) => [
    for (final p in patterns)
      for (final m in _find(p, noMask))
        if (!_suppressed(m)) m,
  ];

  bool _overlap(PhraseMatch a, PhraseMatch b) => a.start <= b.end && b.start <= a.end;

  bool _found(PhrasePattern p, List<bool> mask) => _first(p, mask) != null;

  /// The positions of the first match that no negation suppresses. Words in
  /// [own] belong to another part of the same combo, so they never negate.
  List<int>? _first(PhrasePattern p, List<bool> mask, [Set<int> own = const {}]) {
    for (final m in _find(p, mask)) {
      if (!_suppressed(m, own)) return m.positions;
    }
    return null;
  }

  List<int>? _combo(List<List<PhrasePattern>> parts) {
    final out = <int>[];
    for (final part in parts) {
      List<int>? found;
      for (final p in part) {
        found = _first(p, masked, out.toSet());
        if (found != null) break;
      }
      if (found == null) return null;
      out.addAll(found);
    }
    return out;
  }

  /// Scoped negation (spec part 2, step 4): a negation word up to 3 words
  /// before the phrase, or inside its gaps, in the same clause.
  bool _suppressed(PhraseMatch m, [Set<int> own = const {}]) {
    if (m.pattern.hasNegation) return false;
    final start = m.start;
    final clause = tokens[start].clause;
    if (overrideClauses.contains(clause)) return false;
    for (var k = 1; k <= 3; k++) {
      final i = start - k;
      if (i < 0 || tokens[i].clause != clause) break;
      if (!own.contains(i) && _negates(i)) return true;
    }
    final inside = m.positions.toSet();
    for (var i = start + 1; i < m.end; i++) {
      if (!inside.contains(i) && !own.contains(i) && tokens[i].clause == tokens[m.end].clause && _negates(i)) {
        return true;
      }
    }
    return false;
  }

  bool _negates(int i) {
    if (hedged[i]) return false;
    final word = tokens[i].word;
    if (word != 'n') return suppressingNegations.contains(word);
    // A lone "n" is Romanian "n-am", "n-a" only before a verb. Else it is
    // chat "and" ("lips n eyes").
    final next = i + 1 < tokens.length ? tokens[i + 1].word : '';
    return _afterN.contains(next);
  }

  /// A past or general mention, with nothing saying it is happening now.
  bool _isPast(List<int> m) {
    final sentence = tokens[m.first].sentence;
    if (!pastSentences.contains(sentence)) return false;
    return !m.any((i) => presentClauses.contains(tokens[i].clause));
  }

  bool _isHabitual(List<int> m) {
    final sentence = tokens[m.first].sentence;
    if (!habitualSentences.contains(sentence)) return false;
    return !m.any((i) => presentClauses.contains(tokens[i].clause));
  }

  String _words(List<int> positions) {
    final lo = positions.reduce((a, b) => a < b ? a : b);
    final hi = positions.reduce((a, b) => a > b ? a : b);
    if (hi - lo > 8) return positions.map((i) => tokens[i].word).join(' … ');
    return [for (var i = lo; i <= hi; i++) tokens[i].word].join(' ');
  }

  /// An age said in the text ("mama are 84 de ani", "I'm 72").
  int? _textAge() {
    for (var i = 0; i < tokens.length; i++) {
      final n = tokens[i].number;
      if (n == null || n != n.roundToDouble() || n < 1 || n > 120) continue;
      for (var k = i + 1; k <= i + 2 && k < tokens.length; k++) {
        if (const {'ani', 'years', 'year', 'yo', 'yrs', 'y'}.contains(tokens[k].word)) return n.toInt();
      }
    }
    return null;
  }

  /// A low glucose number: under 3.0 mmol/L or 54 mg/dL (L2.hypo).
  List<int>? _hypoNumber() {
    final diabetes = yes.contains(RedFlagNeed.diabetes);
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      final n = t.number;
      if (n == null) continue;
      final next = i + 1 < tokens.length ? tokens[i + 1].word : '';
      final next2 = i + 2 < tokens.length ? tokens[i + 2].word : '';
      if (_notGlucoseUnits.contains(next)) continue;
      final glucoseWord = tokens.any(
        (o) =>
            o.sentence == t.sentence &&
            (_glucosePrefixes.any(o.word.startsWith) || const {'bg', 'sugar', 'zahar', 'zaharul'}.contains(o.word)),
      );
      final mmol = next == 'mmol' || next2 == 'mmol';
      final mg = next == 'mg' || next == 'mgdl' || next2 == 'mg';
      if (!(diabetes || glucoseWord || mmol || mg)) continue;
      if ((mmol || (!mg && t.word.contains('.'))) && n >= 1 && n < 3) return [i];
      if ((mg || (glucoseWord && !t.word.contains('.'))) && n >= 15 && n < 54) return [i];
    }
    return null;
  }

  Set<CheckIn> _checkIns() {
    final out = <CheckIn>{};
    for (final e in c.checkIns.entries) {
      if (e.value.any((p) => _found(p, masked))) out.add(e.key);
    }
    if (_combo(c.stimulantParts) != null) out.add(CheckIn.stimulantForAppetite);
    return out;
  }
}

/// Words that can follow a Romanian "n-" negation.
const _afterN = {
  'am', 'a', 'ai', 'au', 'ati', 'avem', 'are', 'aveam', 'avea', 'aveau', 'as', 'ar', 'o', 'mai', 'e', 'era', 'ii', //
  'il', 'i', 'l', 'oi', 'aiba',
};

final _ruleOrder = {for (final (i, id) in redFlagRules.keys.indexed) id: i};

const _glucosePrefixes = ['glicem', 'glucoz', 'glucose', 'mmol', 'hypo', 'hipo', 'glycem'];

const _notGlucoseUnits = {
  'kg', 'g', 'gr', 'l', 'litri', 'liters', 'litres', 'km', 'k', 'ore', 'ora', 'hours', 'hour', 'h', 'ori', //
  'times', 'cani', 'pahare', 'ani', 'luni', 'zile', 'minute', 'min', 'mins', 'kcal', 'cal', 'grade', 'degrees',
  'kilo', 'kile', 'kilos', 'lbs', 'pounds', 'cm', 'm', 'ml', 'saptamani', 'weeks', 'days', 'months', 'years',
  'felii', 'oua', 'eggs', 'buc', 'bucati', 'linguri', 'lingurite', 'portii', 'x',
};
