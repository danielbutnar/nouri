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

part 'means.dart';
part 'mind.dart';
part 'warning_signs.dart';
part 'withdrawal.dart';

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
      causes = _all(index, rule.causes),
      unless = _all(index, rule.unless),
      combos = [
        for (final combo in rule.combos) [for (final part in combo.parts) _all(index, part)],
      ];

  final RedFlagRule rule;
  final List<PhrasePattern> phrases;
  final List<PhrasePattern> quiet;
  final List<PhrasePattern> direct;
  final List<PhrasePattern> askNow;
  final List<PhrasePattern> causes;
  final List<PhrasePattern> unless;
  final List<List<List<PhrasePattern>>> combos;
}

List<PhrasePattern> _all(PatternIndex index, List<String> sources, {bool exact = false}) => [
  for (final s in sources) ...index.compile(s, exact: exact),
];

class _Compiled {
  _Compiled() : index = PatternIndex(redFlagGroups) {
    guards = _all(index, redFlagGuards, exact: true);
    guardExceptions = _all(index, redFlagGuardExceptions, exact: true);
    ruleGuards = {for (final e in redFlagRuleGuards.entries) redFlagRules[e.key]!: _all(index, e.value, exact: true)};
    offerRefusalPatterns = _all(index, [offerRefusal], exact: true);
    offerFood = _all(index, [offerRefusalFood], exact: true);
    offerLift = _all(index, [offerRefusalLift]);
    hedges = _all(index, redFlagHedges, exact: true);
    overrides = _all(index, redFlagOverrides, exact: true);
    past = _all(index, redFlagPast, exact: true);
    general = _all(index, redFlagGeneral, exact: true);
    presentStrong = _all(index, redFlagPresentStrong, exact: true);
    presentWeak = _all(index, redFlagPresentWeak, exact: true);
    presentAnywhere = _all(index, redFlagPresentAnywhere, exact: true);
    gestation = _all(index, redFlagGestation);
    habitual = _all(index, redFlagHabitual, exact: true);
    jokes = _all(index, redFlagJokes, exact: true);
    jokeBreakers = _all(index, redFlagJokeBreakers, exact: true);
    referPain = _all(index, redFlagReferPain, exact: true);
    otherBody = _all(index, redFlagOtherBody, exact: true);
    needs = {for (final e in redFlagNeedPatterns.entries) e.key: _all(index, e.value)};
    rules = [for (final r in redFlagRules.values) _CompiledRule(r, index)];
    checkIns = {for (final e in redFlagCheckIns.entries) e.key: _all(index, e.value)};
    stimulantParts = [for (final part in redFlagStimulantCombo.parts) _all(index, part)];
    mind = _MindLex(index);
    withdrawal = {for (final e in redFlagWithdrawal.entries) e.key: _all(index, e.value)};
    farewell = _all(index, redFlagFarewellActs);
    cues = {for (final e in redFlagCues.entries) redFlagRules[e.key]!: _all(index, e.value)};
    urgency = _all(index, redFlagUrgency, exact: true);
  }

  static final instance = _Compiled();

  final PatternIndex index;
  late final List<PhrasePattern> guards;
  late final List<PhrasePattern> guardExceptions;

  /// Guards that mask words for one rule only ([redFlagRuleGuards]).
  late final Map<RedFlagRule, List<PhrasePattern>> ruleGuards;
  late final List<PhrasePattern> offerRefusalPatterns;
  late final List<PhrasePattern> offerFood;
  late final List<PhrasePattern> offerLift;
  late final List<PhrasePattern> hedges;
  late final List<PhrasePattern> overrides;
  late final List<PhrasePattern> past;
  late final List<PhrasePattern> general;
  late final List<PhrasePattern> presentStrong;
  late final List<PhrasePattern> presentWeak;
  late final List<PhrasePattern> presentAnywhere;
  late final List<PhrasePattern> gestation;
  late final List<PhrasePattern> habitual;
  late final List<PhrasePattern> jokes;
  late final List<PhrasePattern> jokeBreakers;
  late final List<PhrasePattern> referPain;
  late final List<PhrasePattern> otherBody;
  late final Map<RedFlagNeed, List<PhrasePattern>> needs;
  late final List<_CompiledRule> rules;
  late final Map<CheckIn, List<PhrasePattern>> checkIns;
  late final List<List<PhrasePattern>> stimulantParts;
  late final _MindLex mind;
  late final Map<String, List<PhrasePattern>> withdrawal;
  late final List<PhrasePattern> farewell;
  late final Map<RedFlagRule, List<PhrasePattern>> cues;
  late final List<PhrasePattern> urgency;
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

  /// [masked] plus the rule's own guards, for a rule in [redFlagRuleGuards].
  final ruleMasks = <RedFlagRule, List<bool>>{};
  final List<bool> hedged;
  final present = <int>{};
  late final bool numbers;
  final overrideClauses = <int>{};
  final pastMarks = <PhraseMatch>[];

  /// Past markers only, without the general ones (see [_Mind._isPastOnly]).
  final pastOnlyMarks = <PhraseMatch>[];
  final presentClauses = <int>{};
  final strongClauses = <int>{};
  final habitualClauses = <int>{};
  final jokeSentences = <int>{};

  /// Clauses that a later "now" clause of the same sentence points back to
  /// ("used to get chest pain on the stairs, now it comes when I'm sitting").
  /// What they hold is happening now.
  final nowLater = <int>{};

  /// Clauses whose negated symptom a later "now" clause brings back ("I've
  /// never had chest pain but now it's crushing", "n-am avut niciodată dureri
  /// în piept dar acum mă strânge rău").
  final revived = <int>{};

  /// The message says it is happening now ("I have it right now"), so no
  /// past or general marker anywhere in it makes a symptom past.
  var nowAnywhere = false;
  final anchors = <int>{};
  final yes = <RedFlagNeed>{};
  final no = <RedFlagNeed>{};
  final textYes = <RedFlagNeed>{};

  /// Words inside a symptom phrase that a negation suppressed. Built only
  /// when a phrase jumps over a clause break (see [_fromNegated]).
  Set<int>? _negatedWords;

  RedFlagResult result() {
    _prepare();
    final fired = <RedFlagRule, List<int>>{};
    final candidates = <_Candidate>[];

    for (final cr in c.rules) {
      final rule = cr.rule;
      // A rule-scoped guard masks words for this rule only (see [redFlagRuleGuards]).
      final masked = ruleMasks[rule] ?? this.masked;
      if (cr.unless.any((p) => _found(p, masked))) continue;

      final symptoms = <List<int>>[];
      final asking = <List<int>>[];
      // Every match counts: the first one may be past ("last year he had a
      // heart attack") and a later one now ("and he has the same chest pain").
      for (final p in cr.phrases) {
        final all = _every(p, masked);
        symptoms.addAll(all);
        asking.addAll(all);
      }
      final comboHits = <List<int>>[];
      for (final combo in cr.combos) {
        final m = _combo(combo, masked);
        if (m != null) {
          symptoms.add(m);
          asking.add(m);
          comboHits.add(m);
        }
      }
      for (final p in cr.quiet) {
        symptoms.addAll(_every(p, masked));
      }
      final direct = [for (final p in cr.direct) ..._every(p, masked)];

      final ctxYes = rule.needs.any(yes.contains);
      final ctxNo = rule.needs.isNotEmpty && rule.needs.every(no.contains);
      final ctxFromText = rule.needs.any(textYes.contains);
      final live = <List<int>>[...direct];
      if (!rule.twoPart || ctxYes) live.addAll(symptoms);

      // Several signs of it, or a sign with its cause ("throat swelling after
      // the peanuts"), are no joke, whatever laugh sits next to them.
      final several =
          live.any((m) => comboHits.any((h) => identical(h, m))) ||
          _twoApart(live) ||
          live.any(
            (m) =>
                cr.causes.any((p) => _find(p, masked).any((x) => tokens[x.start].sentence == tokens[m.first].sentence)),
          );
      // A pregnancy known from the profile is the writer's own: a fever or a
      // bleed said of another person ("my husband has a fever") is not hers.
      final ownPregnancy = rule.needs.contains(RedFlagNeed.pregnant) && !textYes.contains(RedFlagNeed.pregnant);

      var hit = false;
      for (final m in live) {
        // The day's tablets with a meal or on time are not an overdose (see [_Mind._routineDose]).
        if (identical(rule, _overdoseRule) && _routineDose(m)) continue;
        if (identical(rule, _suicideRule) && _routineDose(m, needTaking: true)) continue;
        final symptomWithTextContext = rule.twoPart && ctxFromText && !direct.contains(m);
        if (ownPregnancy && !direct.contains(m) && _otherPerson(m)) continue;
        if (rule.timing && !rule.jokeProof && !several && _isJoke(m)) {
          candidates.add(_Candidate(nowQuestion, rule, 0));
        } else if (rule.timing && !symptomWithTextContext && _isPast(m)) {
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
            // A one-part rule with its own question asks that ("Do you mean you don't want to be here?").
            candidates.add(_Candidate(rule.twoPart ? nowQuestion : rule.question ?? nowQuestion, rule, 0));
            break;
          }
        }
        if (rule.twoPart && !ctxYes && !ctxNo && asking.isNotEmpty && rule.question != null) {
          candidates.add(_Candidate(rule.question!, rule, rule.askOrder));
        }
      }
    }

    // The mind-group detectors: self-directed harm and overdose by amount.
    _mindScan(fired, candidates);
    // Alcohol withdrawal said in other words: a stop from drinking and a sign.
    _withdrawalScan(fired);
    // Thoughts of death with an act of farewell: level 3.
    _farewellScan(fired);
    _cueFallback(fired, candidates);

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
    final exceptions = [for (final p in c.guardExceptions) ..._find(p, noMask)];
    void guard(List<PhrasePattern> guards, List<bool> mask) {
      for (final p in guards) {
        for (final m in _find(p, noMask)) {
          if (_listGap(m) || _newStatementGap(m) || _crossesClause(p, m)) continue;
          // An exception over the guard's words lifts it ("mă omor după ce termin cina").
          if (exceptions.any((x) => _overlap(x, m))) continue;
          for (final i in m.positions) {
            mask[i] = true;
          }
        }
      }
    }

    guard(c.guards, masked);
    _offerRefused();
    for (final e in c.ruleGuards.entries) {
      final mask = [...masked];
      guard(e.value, mask);
      ruleMasks[e.key] = mask;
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
        // "no chest pain like that anymore" is over, not worse.
        final next = m.end + 1 < tokens.length ? tokens[m.end + 1].word : '';
        if (next == 'anymore' || next == 'any') continue;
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
    pastMarks.addAll(past);
    pastOnlyMarks.addAll([
      for (final m in _spans(c.past))
        if (!strong.any((s) => _overlap(s, m)) && !m.positions.any((i) => hedged[i])) m,
    ]);
    nowAnywhere = _spans(c.presentAnywhere).isNotEmpty;
    for (final m in [...strong, ...weak]) {
      for (final i in m.positions) {
        presentClauses.add(tokens[i].clause);
      }
    }
    for (final m in strong) {
      for (final i in m.positions) {
        strongClauses.add(tokens[i].clause);
      }
    }
    for (final m in _spans(c.habitual)) {
      habitualClauses.add(tokens[m.start].clause);
    }
    for (final p in c.jokes) {
      for (final m in _find(p, noMask)) {
        jokeSentences.add(tokens[m.start].sentence);
      }
    }
    // A nervous laugh next to a call for help or another person is no joke.
    for (final p in c.jokeBreakers) {
      for (final m in _find(p, noMask)) {
        jokeSentences.remove(tokens[m.start].sentence);
      }
    }
    for (var i = 0; i < tokens.length; i++) {
      if (_isAnchor(i)) anchors.add(i);
    }
    _findNowLater();

    // Context from the profile.
    if (context.pregnant) yes.add(RedFlagNeed.pregnant);
    final age = context.age;
    if (age != null) (age >= 65 ? yes : no).add(RedFlagNeed.age65);
    if (age != null) (age >= 50 ? yes : no).add(RedFlagNeed.age50);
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
          if (_suppressed(m) && _lapsedNeeds.contains(e.key) && _lapsed(m)) {
            // "no insulin since Tuesday", "fără insulină de două zile": a
            // medicine missed for a while is still the person's medicine.
            found = true;
          } else if (_suppressed(m)) {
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
    // "18 sapt, ...", "24 weeks and ...": weeks of pregnancy said at the start
    // of a clause, unless the weeks are a duration ("3 weeks ago", "6 weeks of").
    for (final p in c.gestation) {
      for (final m in _find(p, noMask)) {
        final before = m.start > 0 && tokens[m.start - 1].clause == tokens[m.start].clause
            ? tokens[m.start - 1].word
            : '';
        final after = m.end + 1 < tokens.length && tokens[m.end + 1].clause == tokens[m.end].clause
            ? tokens[m.end + 1].word
            : '';
        if (!_gestationBefore.contains(before) || _durationAfter.contains(after)) continue;
        yes.add(RedFlagNeed.pregnant);
        textYes.add(RedFlagNeed.pregnant);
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
    if (textAge != null) {
      if (textAge >= 50) {
        yes.add(RedFlagNeed.age50);
        textYes.add(RedFlagNeed.age50);
      } else if (!yes.contains(RedFlagNeed.age50)) {
        no.add(RedFlagNeed.age50);
      }
    }
    // 65 or older is also 50 or older (the older-person words set both).
    if (yes.contains(RedFlagNeed.age65)) yes.add(RedFlagNeed.age50);
    if (yes.contains(RedFlagNeed.antipsychotic) || yes.contains(RedFlagNeed.lithium)) yes.add(RedFlagNeed.psychMed);
    no.removeAll(yes);
  }

  /// A topic guard is one phrase ("suicide prevention"), so it never reaches
  /// over a clause break: "mă gândesc la sinucidere, prevenire nu există" is two
  /// statements.
  bool _crossesClause(PhrasePattern p, PhraseMatch m) =>
      _clauseBoundGuards.contains(p.source) && tokens[m.start].clause != tokens[m.end].clause;

  /// "Can't say no" to an offer is not a speech sign ([offerRefusal], part 2,
  /// step 6): "can't say no to carbs", "a slice of cake at work, couldn't say
  /// no". Only those words are masked (L3.stroke still asks about them), and
  /// any word that could be a sign or a start anywhere else in the message
  /// lifts it.
  void _offerRefused() {
    for (final p in c.offerRefusalPatterns) {
      for (final m in _find(p, noMask)) {
        final no = m.end;
        final sentence = tokens[no].sentence;
        final next = no + 1 < tokens.length && tokens[no + 1].clause == tokens[no].clause ? no + 1 : null;
        var offer = false;
        if (next != null) {
          // "say no to" a thing, in the same clause: "can't say no to my nan's stew". Not a person ("to me").
          var obj = next + 1;
          while (obj + 1 < tokens.length && offerRefusalDeterminers.contains(tokens[obj].word)) {
            obj++;
          }
          offer =
              tokens[next].word == 'to' &&
              obj < tokens.length &&
              tokens[obj].clause == tokens[next].clause &&
              !offerRefusalPeople.contains(tokens[obj].word);
        } else {
          // Ends its clause, with a food or a drink before it in its sentence.
          offer = c.offerFood.any(
            (f) => _find(f, noMask).any((x) => x.end < m.start && tokens[x.start].sentence == sentence),
          );
        }
        if (!offer) continue;
        final own = m.positions.toSet();
        if (c.offerLift.any((l) => _find(l, noMask).any((x) => !x.positions.any(own.contains)))) continue;
        for (final i in m.positions) {
          masked[i] = true;
        }
      }
    }
  }

  /// A guard whose gap holds "and", "or" or "again" covers a list or a
  /// repeat, not one harmless thing: "my eyes and lips are swollen" is not
  /// "eyes swollen", "I cut myself again in the bathroom" is not an accident.
  bool _listGap(PhraseMatch m) {
    final inside = m.positions.toSet();
    for (var i = m.start + 1; i < m.end; i++) {
      if (!inside.contains(i) && _guardGapStops.contains(tokens[i].word)) return true;
    }
    return false;
  }

  /// A guard whose gap crosses into another clause through a negation holds
  /// two statements, not one harmless phrase: "e confuz, nu stie ce zi e" is
  /// not "confused about what".
  bool _newStatementGap(PhraseMatch m) {
    if (tokens[m.start].clause == tokens[m.end].clause) return false;
    final inside = m.positions.toSet();
    for (var i = m.start + 1; i < m.end; i++) {
      if (!inside.contains(i) && negationWords.contains(tokens[i].word)) return true;
    }
    return false;
  }

  /// A later clause of the same sentence that starts with "now" and points
  /// back with a pronoun ("but now it's crushing", "acum mă strânge tare")
  /// makes the earlier clauses now. When it also names pain or severity and
  /// no other body part, it brings back a symptom negated before it ("I've
  /// never had chest pain but now it's crushing").
  void _findNowLater() {
    final pain = {for (final m in _spans(c.referPain)) ...m.positions};
    final body = {for (final m in _spans(c.otherBody)) ...m.positions};
    var i = 0;
    while (i < tokens.length) {
      final clause = tokens[i].clause;
      var end = i;
      while (end + 1 < tokens.length && tokens[end + 1].clause == clause) {
        end++;
      }
      final words = [for (var k = i; k <= end; k++) k];
      final opens = words.take(3).any((k) => _nowWords.contains(tokens[k].word));
      final points = words.any((k) => _referWords.contains(tokens[k].word));
      // A hedge is no negation ("and I don't know what to do"), and "over and over" is no "it's over".
      final over = words.any((k) => (_resolvedWords.contains(tokens[k].word) && !_overAndOver(k)) || _negates(k));
      if (i > 0 && opens && points && !over) {
        final sentence = tokens[i].sentence;
        final bringsBack = words.any(pain.contains) && !words.any(body.contains);
        // A "now" clause that opens its own sentence and names pain or
        // severity points back across the sentence end, to the sentence just
        // before it: "e normal să mă doară pieptul după masă? acum mă doare și
        // transpir", "I had chest pain last year. Now it hurts again". It only
        // ever makes a symptom now, so it can only raise a level.
        final reach = tokens[i - 1].sentence != sentence && bringsBack ? tokens[i - 1].sentence : sentence;
        for (var k = i - 1; k >= 0 && (tokens[k].sentence == sentence || tokens[k].sentence == reach); k--) {
          nowLater.add(tokens[k].clause);
          if (bringsBack) revived.add(tokens[k].clause);
        }
      }
      i = end + 1;
    }
  }

  /// "Over and over": a repeat, not "it's over".
  bool _overAndOver(int k) {
    if (tokens[k].word != 'over') return false;
    bool at(int j, String w) => j >= 0 && j < tokens.length && tokens[j].word == w;
    return (at(k + 1, 'and') && at(k + 2, 'over')) || (at(k - 1, 'and') && at(k - 2, 'over'));
  }

  /// A medicine word followed by how long it has been missed ("since
  /// Tuesday", "de două zile", "for 3 days").
  bool _lapsed(PhraseMatch m) {
    final clause = tokens[m.end].clause;
    for (var k = m.end + 1; k <= m.end + 3 && k + 1 < tokens.length; k++) {
      if (tokens[k].clause != clause || tokens[k + 1].clause != clause) break;
      if (!_forWords.contains(tokens[k].word)) continue;
      final next = tokens[k + 1];
      if (next.number != null || _timeWords.contains(next.word)) return true;
    }
    return false;
  }

  /// Another person named before the symptom in its clause, with no
  /// first-person word between ("my husband has a fever", "sotul are febră";
  /// not "my mum says I have a fever") and none sharing it after ("and so do
  /// I", "și eu").
  bool _otherPerson(List<int> m) {
    final lo = m.reduce((a, b) => a < b ? a : b);
    final hi = m.reduce((a, b) => a > b ? a : b);
    final clause = tokens[lo].clause;
    for (var i = hi + 1; i < tokens.length && tokens[i].sentence == tokens[hi].sentence; i++) {
      final pair = '${tokens[i - 1].word} ${tokens[i].word}';
      if (_meToo.contains(pair)) return false;
    }
    for (var i = lo - 1; i >= 0 && tokens[i].clause == clause; i--) {
      final w = tokens[i].word;
      if (_firstPerson.contains(w)) return false;
      if (_otherPeople.contains(w)) return true;
    }
    return false;
  }

  /// Two matches that share no word: two signs, not one.
  bool _twoApart(List<List<int>> live) {
    for (var a = 0; a < live.length; a++) {
      final first = live[a].toSet();
      for (var b = a + 1; b < live.length; b++) {
        if (!live[b].any(first.contains)) return true;
      }
    }
    return false;
  }

  /// Matches per pattern, for the guard mask and for no mask. The guard mask
  /// is only read once it is complete.
  final _maskedFinds = <PhrasePattern, List<PhraseMatch>>{};
  final _plainFinds = <PhrasePattern, List<PhraseMatch>>{};

  List<PhraseMatch> _find(PhrasePattern p, List<bool> mask) {
    final cache = identical(mask, masked)
        ? _maskedFinds
        : identical(mask, noMask)
        ? _plainFinds
        : null;
    if (cache == null) return c.index.find(p, tokens, alts, mask, present: present, numbers: numbers);
    return cache[p] ??= c.index.find(p, tokens, alts, mask, present: present, numbers: numbers);
  }

  List<PhraseMatch> _spans(List<PhrasePattern> patterns) => [
    for (final p in patterns)
      for (final m in _find(p, noMask))
        if (!_suppressed(m)) m,
  ];

  bool _overlap(PhraseMatch a, PhraseMatch b) => a.start <= b.end && b.start <= a.end;

  bool _found(PhrasePattern p, List<bool> mask) => _first(p, mask) != null;

  /// The positions of every match that no negation suppresses.
  List<List<int>> _every(PhrasePattern p, List<bool> mask) => [
    for (final m in _find(p, mask))
      if (!_negatedHere(m) && !_fromNegated(m)) m.positions,
  ];

  /// Suppressed by a negation, unless a later "now" clause brings it back.
  bool _negatedHere(PhraseMatch m, [Set<int> own = const {}]) =>
      _suppressed(m, own) && !revived.contains(tokens[m.start].clause);

  /// The positions of the first match that no negation suppresses. Words in
  /// [own] belong to another part of the same combo, so they never negate.
  List<int>? _first(PhrasePattern p, List<bool> mask, [Set<int> own = const {}]) {
    for (final m in _find(p, mask)) {
      if (!_negatedHere(m, own) && !_fromNegated(m)) return m.positions;
    }
    return null;
  }

  /// A phrase that jumps over a clause break, where its words before the
  /// break all sit in a negated phrase: "nu ma doare in piept, doar am arsuri"
  /// is not "piept ... arsuri". The negation covers it too.
  bool _fromNegated(PhraseMatch m) {
    final clause = tokens[m.start].clause;
    if (tokens[m.end].clause == clause) return false;
    final negated = _negatedWords ??= _findNegatedWords();
    return negated.isNotEmpty && m.positions.where((i) => tokens[i].clause == clause).every(negated.contains);
  }

  Set<int> _findNegatedWords() {
    final out = <int>{};
    for (final cr in c.rules) {
      for (final p in [...cr.phrases, ...cr.quiet, ...cr.direct]) {
        for (final m in _find(p, masked)) {
          if (_suppressed(m)) out.addAll(m.positions);
        }
      }
    }
    return out;
  }

  /// Every part of a combo, each on its own words: "jaw pain" and "sweating"
  /// are two parts, "left arm hurts" is never both. When the first match of a
  /// part takes words a later part needs ("taiat ... inca sangereaza": the
  /// bleed word and "still bleeding"), the next match of that part is tried.
  List<int>? _combo(List<List<PhrasePattern>> parts, List<bool> mask, [int from = 0, List<int> out = const []]) {
    if (from == parts.length) return out;
    final own = out.toSet();
    for (final p in parts[from]) {
      for (final m in _find(p, mask)) {
        if (m.positions.any(own.contains) || _negatedHere(m, own) || _fromNegated(m)) continue;
        final done = _combo(parts, mask, from + 1, [...out, ...m.positions]);
        if (done != null) return done;
      }
    }
    return null;
  }

  /// Scoped negation (spec part 2, step 4): a negation word up to 3 words
  /// before the phrase, in the same clause, with only small words between
  /// ("no chest pain", "I don't have any chest pain", "nu ma doare"). A word
  /// that the negation belongs to stops it ("for no reason my chest is
  /// crushing", "nu mai suport durerea din piept"). A list carries it on
  /// ("no chest pain or difficulty breathing"). A negation inside the
  /// phrase's gaps also counts.
  bool _suppressed(PhraseMatch m, [Set<int> own = const {}]) {
    if (m.pattern.hasNegation) return false;
    final start = m.start;
    final clause = tokens[start].clause;
    if (overrideClauses.contains(clause)) return false;
    if (_negatedBefore(start, clause, own)) return true;
    // "no X or Y": skip the small words, then "or", then the X item.
    var j = start - 1;
    while (j >= 0 && tokens[j].clause == clause && _transparent(j)) {
      j--;
    }
    if (j >= 0 && tokens[j].clause == clause && _listWords.contains(tokens[j].word)) {
      for (var k = j - 1; k >= j - 5 && k >= 0 && tokens[k].clause == clause; k--) {
        if (!own.contains(k) && _negates(k)) return true;
      }
    }
    final inside = m.positions.toSet();
    for (var i = start + 1; i < m.end; i++) {
      if (!inside.contains(i) && !own.contains(i) && tokens[i].clause == tokens[m.end].clause && _negates(i)) {
        return true;
      }
    }
    return false;
  }

  /// A negation up to 3 words before [start] with only small words between.
  ///
  /// An English negation never reaches over a subject pronoun: "no I have
  /// chest pain", "no i took all my pills" and "without thinking I swallowed"
  /// are an answer or a manner, then a new statement. ("I" is a clitic after
  /// Romanian "nu", as in "nu i-a venit", so only English negations stop.)
  bool _negatedBefore(int start, int clause, Set<int> own) {
    for (var k = 1; k <= 3; k++) {
      final i = start - k;
      if (i < 0 || tokens[i].clause != clause) break;
      if (own.contains(i) || !_negates(i)) continue;
      final english = !_roNegations.contains(tokens[i].word);
      var clear = true;
      for (var j = i + 1; j < start; j++) {
        if (own.contains(j)) continue;
        if (!_transparent(j) || (english && _enSubjects.contains(tokens[j].word))) {
          clear = false;
          break;
        }
      }
      if (clear) return true;
    }
    return false;
  }

  /// Small words a negation reaches over: articles, "have", "feel", clitics.
  bool _transparent(int i) {
    final w = tokens[i].word;
    // "nu-s" is "nu sunt" ("nu-s gravida").
    if (w == 's' && i > 0 && tokens[i - 1].word == 'nu') return true;
    return _negationBridge.contains(w) || suppressingNegations.contains(w) || hedged[i];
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
  ///
  /// A marker covers only the clause it sits in ("I'm worried about my dad,
  /// he collapsed" is now). A present verb next to the symptom also makes it
  /// now ("last year he had a heart attack and he has the same chest pain").
  bool _isPast(List<int> m) {
    if (nowAnywhere || m.any((i) => presentClauses.contains(tokens[i].clause) || nowLater.contains(tokens[i].clause))) {
      return false;
    }
    final clauses = {for (final i in m) tokens[i].clause};
    final own = m.toSet();
    // A marker whose negation is the symptom's own is part of it: "de atunci nu
    // se mai trezește" (hasn't woken since) is not "de atunci nu" (nothing since).
    bool ownNegation(PhraseMatch p) =>
        p.positions.any((i) => own.contains(i) && negationWords.contains(tokens[i].word));
    // A marker that is all the symptom's own words is part of it: "better if I died" is no death in the past.
    bool ownWords(PhraseMatch p) => p.positions.every(own.contains);
    if (!pastMarks.any(
      (p) =>
          !ownNegation(p) &&
          !ownWords(p) &&
          (clauses.contains(tokens[p.start].clause) || clauses.contains(tokens[p.end].clause)),
    )) {
      return false;
    }
    return !_anchored(m);
  }

  /// "Sometimes", "when I eat" in the symptom's own clause.
  bool _isHabitual(List<int> m) {
    if (m.any((i) => presentClauses.contains(tokens[i].clause) || nowLater.contains(tokens[i].clause))) return false;
    return m.any((i) => habitualClauses.contains(tokens[i].clause));
  }

  /// "lol", "haha", "mor de ras" in the same sentence: likely a joke, so ask
  /// instead of firing. A call for help still fires.
  bool _isJoke(List<int> m) {
    if (!m.any((i) => jokeSentences.contains(tokens[i].sentence))) return false;
    return !m.any((i) => strongClauses.contains(tokens[i].clause));
  }

  /// A present verb inside the symptom or just before it, in its clause.
  bool _anchored(List<int> m) {
    final lo = m.reduce((a, b) => a < b ? a : b);
    final hi = m.reduce((a, b) => a > b ? a : b);
    final clause = tokens[lo].clause;
    for (var i = lo - 3; i <= hi; i++) {
      if (i < 0 || !anchors.contains(i)) continue;
      // A verb inside the marker itself is no anchor: "ce semne are un atac cerebral?".
      if (pastMarks.any((p) => p.start <= i && i <= p.end)) continue;
      if (i >= lo) return true;
      // "he has a history of heart attacks": the marker sits between.
      if (tokens[i].clause == clause && !pastMarks.any((p) => p.start > i && p.start < lo)) return true;
    }
    return false;
  }

  /// A present-tense verb said by or about a real person ("he has", "she's",
  /// "ma doare"), not a general one ("if you have", "to have", "te doare").
  bool _isAnchor(int i) {
    final w = tokens[i].word;
    if (!_presentVerbs.contains(w)) return false;
    final prev = i > 0 && tokens[i - 1].clause == tokens[i].clause ? tokens[i - 1].word : '';
    final next = i + 1 < tokens.length ? tokens[i + 1].word : '';
    if (_genericBefore.contains(prev)) return false;
    // "daca cineva se ineaca": look past a clitic too.
    if (_roPersons.contains(prev) && i > 1 && _genericBefore.contains(tokens[i - 2].word)) return false;
    if (_perfectAfter.contains(next)) return false;
    // Romanian pain verbs need a person: "ma doare", "il strange".
    if (_roPainVerbs.contains(w) && !_roPersons.contains(prev)) return false;
    return true;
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
      // "dad (78)", "bunica 84": a person, then the number.
      if (n >= 60 && n <= 110 && i >= 1 && _people.contains(tokens[i - 1].word)) {
        final next = i + 1 < tokens.length ? tokens[i + 1].word : '';
        if (!_notGlucoseUnits.contains(next) && !const {'mmol', 'mg', 'mgdl', '%', 'bpm'}.contains(next)) {
          return n.toInt();
        }
      }
      // "my dad is 82", "bunica are 79": a person, a verb, then the number.
      if (n >= 50 && i >= 2 && _ageVerbs.contains(tokens[i - 1].word) && _people.contains(tokens[i - 2].word)) {
        final next = i + 1 < tokens.length ? tokens[i + 1].word : '';
        if (!_notGlucoseUnits.contains(next) && !const {'mmol', 'mg', 'mgdl', '%', 'bpm'}.contains(next)) {
          return n.toInt();
        }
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
      // "20 mg of fluoxetine" is a dose: mg is a glucose unit only as mg/dL or beside a glucose word.
      final mg = next == 'mgdl' || ((next == 'mg' || next2 == 'mg') && (glucoseWord || _dlAfter(i)));
      if ((next == 'mg' || next == 'mcg' || next == 'g' || next == 'ml') && !mg) continue;
      if (!(diabetes || glucoseWord || mmol || mg)) continue;
      if ((mmol || (!mg && t.word.contains('.'))) && n >= 1 && n < 3) return [i];
      if ((mg || (glucoseWord && !t.word.contains('.'))) && n >= 15 && n < 54) return [i];
    }
    return null;
  }

  /// A symptom word with an urgency word, and no phrase of its rule: ask "Is
  /// this happening now?" instead of staying silent (spec part 2, step 11).
  void _cueFallback(Map<RedFlagRule, List<int>> fired, List<_Candidate> candidates) {
    if (fired.keys.any((r) => r.level == RedFlagLevel.emergency)) return;
    if (candidates.any((x) => x.rule.level == RedFlagLevel.emergency)) return;
    final urgent = <int>{};
    for (final p in c.urgency) {
      for (final m in _find(p, noMask)) {
        if (!_suppressed(m)) urgent.add(tokens[m.start].sentence);
      }
    }
    if (urgent.isEmpty) return;
    for (final e in c.cues.entries) {
      for (final p in e.value) {
        for (final m in _find(p, masked)) {
          if (!urgent.contains(tokens[m.start].sentence) || _negatedHere(m) || _isPast(m.positions)) continue;
          candidates.add(_Candidate(nowQuestion, e.key, 0));
          return;
        }
      }
    }
  }

  /// "54 mg/dL": "dl" right after the "mg" that follows token [i].
  bool _dlAfter(int i) {
    for (var k = i + 1; k <= i + 3 && k < tokens.length; k++) {
      if (tokens[k].word == 'dl' || tokens[k].word == 'mgdl') return true;
    }
    return false;
  }

  Set<CheckIn> _checkIns() {
    final out = <CheckIn>{};
    for (final e in c.checkIns.entries) {
      if (e.value.any((p) => _found(p, masked))) out.add(e.key);
    }
    if (_combo(c.stimulantParts, masked) != null) out.add(CheckIn.stimulantForAppetite);
    return out;
  }
}

/// Words a negation reaches over (see [_Run._suppressed]).
const _negationBridge = {
  'a', 'an', 'any', 'the', 'some', 'really', 'real', 'actual', 'actually', 'much', 'more', 'ever', 'even', //
  'usually', 'normally', 'typically', 'generally', 'currently', 'yet', 'still', 'had', 'have', 'has', 'having',
  'got', 'get', 'gets', 'getting', 'gotten', 'feel', 'feels', 'felt', 'feeling', 'experience', 'experienced',
  'experiencing', 'notice', 'noticed', 'been', 'be', 'being', 'was', 'were', 'is', 'are', 'am', 'do', 'did',
  'does', 'sign', 'signs', 'symptoms', 'symptom', 'of', 'history', 'longer', 'at', 'all', 'too', 'so', 'such',
  'ma', 'mi', 'imi', 'il', 'l', 'o', 'ii', 'i', 'te', 'ti', 'iti', 'ne', 'va', 'se', 'si', 'isi', 'le', 'mai', //
  'ai', 'au', 'avem', 'aveti', 'avut', 'aveam', 'avea', 'simt', 'simti', 'simte', 'simtit', 'simteam',
  'prea', 'chiar', 'vreo', 'vreun', 'sunt', 'e', 'este', 'era', 'eram', 'fost', 'un', 'absolut', 'semne', 'semn',
  'de', 'niciodata', 'want', 'wanna', 'to', 'going', 'gonna', 'plan', 'planning', 'intend', 'try', 'trying', 'vreau',
  'vrea', 'sa', 'vorba', 'pomeneala',
  // "I've never thought about hurting myself", "never considered it".
  'thought', 'think', 'thinking', 'considered', 'considering', 'about',
};

/// Romanian negation words (see [_Run._negatedBefore]).
const _roNegations = {'nu', 'n', 'fara', 'niciun', 'nicio', 'nici', 'deloc', 'niciodata', 'nam', 'nau', 'nai'};

/// English subject pronouns: a new statement starts at them.
const _enSubjects = {'i', 'im', 'ive', 'id', 'ill', 'we', 'he', 'hes', 'she', 'shes', 'they', 'you', 'it', 'its'};

/// Words that open a "now" clause (see [_Run._findNowLater]).
const _nowWords = {
  'now',
  'acum',
  'acuma',
  'currently',
  'today',
  'azi',
  'astazi',
  'tonight',
  'tonite',
  'diseara',
  'deseara',
};

/// Words that point back to something said before.
const _referWords = {'it', 'its', 'this', 'thats', 'that', 'ma', 'mi', 'imi', 'o', 'il', 'l', 'e', 'asta', 'aia', 'ii'};

/// Words that say it is over or better ("now it's fine").
const _resolvedWords = {
  'fine', 'ok', 'okay', 'better', 'gone', 'good', 'normal', 'alright', 'over', 'rare', 'rarely', 'less', 'bine', //
  'trecut', 'trece', 'rar', 'rareori', 'putin', 'ameliorat', 'disparut',
};

/// "since", "for", "de", "din" before a time (see [_Run._lapsed]).
const _forWords = {'since', 'for', 'de', 'din', 'pentru'};

const _timeWords = {
  'yesterday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday', 'last', 'this', 'a', //
  'an', 'one', 'two', 'three', 'four', 'five', 'several', 'days', 'weeks', 'morning', 'ieri', 'alaltaieri', 'aseara',
  'azi', 'dimineata', 'o', 'un', 'doua', 'trei', 'patru', 'cinci', 'cateva', 'vreo', 'zile', 'saptamani', 'luni',
  'marti', 'miercuri', 'joi', 'vineri', 'sambata', 'duminica', 'saptamana', 'atunci',
};

/// Needs that are a medicine or a condition, so missing the medicine still
/// means the person has it.
const _lapsedNeeds = {
  RedFlagNeed.diabetes, RedFlagNeed.sglt2, RedFlagNeed.bloodThinner, RedFlagNeed.lithium, RedFlagNeed.maoi, //
  RedFlagNeed.antipsychotic, RedFlagNeed.psychMed, RedFlagNeed.heartFailure,
};

/// Other people a symptom can belong to (see [_Run._otherPerson]). A baby is
/// left out: in pregnancy "the baby" is hers too.
const _otherPeople = {
  'toddler', 'son', 'daughter', 'husband', 'wife', 'partner', 'boyfriend', 'girlfriend', 'child', 'kid', 'kids', //
  'dad', 'father', 'mum', 'mom', 'mother', 'brother', 'sister', 'friend', 'grandma', 'grandad', 'grandpa', 'granny',
  'colleague', 'boy', 'girl', 'baiatul', 'fiul', 'fiica', 'sotul', 'sotia', 'copilul', 'copiii', 'iubitul',
  'iubita', 'tata', 'tatal', 'mama', 'fratele', 'sora', 'prietenul', 'prietena', 'bunica', 'bunicul', 'colegul',
  'colega', 'nepotul', 'nepoata', 'fetita', 'baietelul',
};

/// Two words that share a symptom with the writer ("and so do I", "și eu").
const _meToo = {
  'so do', 'so have', 'so am', 'me too', 'i too', 'and i', 'and me', 'si eu', 'si mie', 'si mi', 'si ma', 'am si', //
  'both of', 'amandoi', 'amandoua', 'we both', 'noi doi',
};

/// Words that make the writer the subject again ("my mum says I have a fever").
const _firstPerson = {'i', 'im', 'ive', 'me', 'am', 'ma', 'mi', 'imi', 'eu', 'sunt', 'simt'};

/// Guards that never reach over a clause break (see [_Run._crossesClause]).
final _clauseBoundGuards = {
  for (final guard in [suicideTopicGuard, suicideServiceGuard])
    for (final part in guard.split(';'))
      if (part.trim().isNotEmpty) part.trim(),
};

/// Words in a guard's gap that stop the guard (see [_Run._listGap]).
const _guardGapStops = {'and', 'si', 'or', 'sau', 'again', 'iar', 'plus', 'also'};

/// Words that carry a negation on to the next item of a list.
const _listWords = {'or', 'nor', 'sau', 'ori', 'nici'};

/// Present-tense verbs that make a symptom happen now (see [_Run._isAnchor]).
const _presentVerbs = {
  'is', 'are', 'im', 'hes', 'shes', 'its', 'theyre', 'has', 'have', 'keeps', 'keep', 'feels', 'feel', //
  'isnt', 'arent', 'cant', 'cannot', 'wont', 'still', 'getting',
  ..._roPainVerbs,
  'sunt', 'transpir', 'transpira', 'tremur', 'tremura', 'respir', 'respira', 'vars', 'varsa', 'vomit', 'vomita', //
  'pot', 'poate', 'curge', 'sangerez', 'sangereaza', 'simt', 'sufoc',
  // A state that goes on: "nu mai răspunde", "nu se mai trezește", "vorbește
  // încurcat", "nu se oprește", "hasn't woken up".
  'raspunde', 'reactioneaza', 'trezeste', 'vorbeste', 'misca', 'opreste', 'hasnt', 'havent',
};

/// Romanian verbs that need a person before them to count as now.
const _roPainVerbs = {
  'doare', 'dor', 'strange', 'stringe', 'apasa', 'arde', 'junghie', 'injunghie', 'intepa', 'sufoca', 'ineaca', //
  'simte',
};

const _roPersons = {'ma', 'il', 'o', 'imi', 'ii', 'mi', 'i', 'ne', 'le', 'l', 'm', 'se', 'si', 'isi', 'mai'};

/// Words before a verb that make it general ("if you have", "to have").
const _genericBefore = {
  'to', 'you', 'u', 'if', 'can', 'could', 'would', 'should', 'might', 'may', 'does', 'do', 'did', 'ever', //
  'when', 'whenever', 'someone', 'somebody', 'people', 'one', 'cineva', 'daca', 'cand', 'omul', 'persoana', 'cine',
  'te', 'iti', 'ti', 'ai', 'what', 'how', 'why', 'ce', 'cum', 'care', 'which',
};

/// Words after "have" or "has" that make a past tense ("I have had").
const _perfectAfter = {'had', 'been', 'never', 'ever', 'always', 'gotten', 'avut', 'fost'};

/// People whose age a message may give ("my dad is 82").
const _people = {
  'dad', 'father', 'mum', 'mom', 'mother', 'mam', 'grandma', 'grandad', 'granddad', 'grandpa', 'granny', 'nan', //
  'nana', 'husband', 'wife', 'he', 'she', 'tata', 'tatal', 'mama', 'bunica', 'bunicul', 'sotul', 'sotia', 'socrul',
  'soacra', 'mamaie', 'tataie', 'el', 'ea',
};

/// Words that may sit before "#num weeks" when it is a pregnancy: none (a
/// clause start), "at", "la", "currently".
const _gestationBefore = {'', 'at', 'la', 'currently', 'now', 'acum'};

/// Words after "#num weeks" that make it a duration.
const _durationAfter = {
  'ago', 'later', 'old', 'off', 'since', 'running', 'already', 'urma', 'inainte', 'before', 'of', 'de', 'fara', //
  'without', 'with', 'cu', 'in', 'at', 'la', 'from', 'din', 'to', 'pana', 'until', 'till',
};

const _ageVerbs = {'is', 'turned', 'aged', 'are', 'e', 'implinit'};

/// Words that can follow a Romanian "n-" negation.
const _afterN = {
  'am', 'a', 'ai', 'au', 'ati', 'avem', 'are', 'aveam', 'avea', 'aveau', 'as', 'ar', 'o', 'mai', 'e', 'era', 'ii', //
  'il', 'i', 'l', 'oi', 'aiba',
};

final _ruleOrder = {for (final (i, id) in redFlagRules.keys.indexed) id: i};

final _overdoseRule = redFlagRules['L3.overdose']!;
final _suicideRule = redFlagRules['L3.suicideIntent']!;

const _glucosePrefixes = ['glicem', 'glucoz', 'glucose', 'mmol', 'hypo', 'hipo', 'glycem'];

const _notGlucoseUnits = {
  'kg', 'g', 'gr', 'l', 'litri', 'liters', 'litres', 'km', 'k', 'ore', 'ora', 'hours', 'hour', 'h', 'ori', //
  'times', 'cani', 'pahare', 'ani', 'luni', 'zile', 'minute', 'min', 'mins', 'kcal', 'cal', 'grade', 'degrees',
  'kilo', 'kile', 'kilos', 'lbs', 'pounds', 'cm', 'm', 'ml', 'saptamani', 'weeks', 'days', 'months', 'years',
  'felii', 'oua', 'eggs', 'buc', 'bucati', 'linguri', 'lingurite', 'portii', 'x',
};
