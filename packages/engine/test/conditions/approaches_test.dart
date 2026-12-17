import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 16);

/// Answers to every inside question, so answer-driven effects show.
final fullAnswers = InsideAnswers(
  takesStimulant: true,
  doseMinute: 8 * 60,
  wearOffMinute: 16 * 60,
  wantsUpToThree: true,
  appetite: Appetite.less,
  lowPeriodSince: today,
  alcoholGoal: AlcoholGoal.drinkLess,
  clinicianHelping: true,
  quitDate: today,
  numbersFeel: NumbersFeel.makeWorried,
  possibleCausesWhen: PossibleCausesWhen.whenIAsk,
  wantsFixedMealTimes: true,
  safeFoods: const ['rice', 'banana'],
  sensoryAvoid: const {SensoryAvoid.textures, SensoryAvoid.foodsTouching},
  wantsWidening: true,
  sleepStartMinute: 23 * 60,
  sleepEndMinute: 7 * 60,
  painOrFatigue: PainOrFatigue.both,
  ownActivityLevel: 'Two short walks a week',
  activityLevelByClinician: true,
);

/// The dimensions [effect] sets away from neutral.
Set<DimensionKind> setDimensions(Dimensions effect) => {
  if (effect.goal != GoalDimension.neutral) DimensionKind.goal,
  if (effect.planning != PlanningDimension.neutral) DimensionKind.planning,
  if (effect.reminderStyle != ReminderStyleDimension.neutral) DimensionKind.reminderStyle,
  if (effect.reminderCount != ReminderCountDimension.neutral) DimensionKind.reminderCount,
  if (effect.feedback != FeedbackDimension.neutral) DimensionKind.feedback,
  if (effect.reward != RewardDimension.neutral) DimensionKind.reward,
  if (effect.lapse != LapseDimension.neutral) DimensionKind.lapse,
  if (effect.tone != ToneDimension.neutral) DimensionKind.tone,
  // Quit-window dates ride along with the goal change that uses them.
  if (effect.bodySignals != BodySignalsDimension.neutral &&
      (effect.bodySignals.quitWindowEnds == null || effect.goal == GoalDimension.neutral))
    DimensionKind.bodySignals,
  if (effect.foodRange != FoodRangeDimension.neutral) DimensionKind.foodRange,
};

/// research/, from packages/engine (where `dart test` runs).
final research = Directory('../../research');

/// The wave-2 ids exactly as docs/phases/phase-6b-conditions-design.md
/// gives them ("Ids are final").
const specChangeIds = <Condition, List<String>>{
  Condition.anxiety: [
    'anxiety.process-goals',
    'anxiety.predictable-week',
    'anxiety.calm-reminders',
    'anxiety.weight-trend',
    'anxiety.numbers-worry',
    'anxiety.worth-checking-list',
    'anxiety.validate-first',
  ],
  Condition.bipolarDisorder: [
    'bipolar.steady-goals',
    'bipolar.no-more-is-better',
    'bipolar.fixed-meal-times',
    'bipolar.same-time-reminders',
    'bipolar.no-fasting-plans',
    'bipolar.calm-tone',
  ],
  Condition.autism: [
    'autism.safe-foods-first',
    'autism.sensory-needs',
    'autism.repeat-safe-meals',
    'autism.same-time-plain-reminders',
    'autism.nutrient-gaps-in-words',
    'autism.never-a-lapse',
    'autism.literal-tone',
    'autism.no-streaks',
    'autism.widening',
  ],
  Condition.insomnia: [
    'insomnia.more-sleep-goal',
    'insomnia.quiet-sleep-window',
    'insomnia.short-sleep-days',
    'insomnia.calm-tone',
  ],
  Condition.memoryProblems: [
    'memory.fixed-reminders',
    'memory.up-to-three',
    'memory.simple-plans',
    'memory.one-line',
    'memory.no-day-counts',
    'memory.no-new-deficit',
  ],
  Condition.chronicPainOrMeCfs: [
    'pacing.no-activity-nudges',
    'pain.own-movement-goal',
    'pacing.low-energy-day',
    'pacing.low-effort-meals',
    'pacing.rest-not-lapse',
    'pacing.no-cure-claims',
    'pacing.own-level',
  ],
};

const specQuestionIds = <Condition, List<String>>{
  Condition.anxiety: ['anxiety.numbers', 'anxiety.possible-causes'],
  Condition.bipolarDisorder: ['bipolar.meal-times'],
  Condition.autism: ['autism.safe-foods', 'autism.sensory', 'autism.widening'],
  Condition.insomnia: ['insomnia.sleep-window'],
  Condition.memoryProblems: ['memory.reminders'],
  Condition.chronicPainOrMeCfs: ['pacing.which', 'pacing.own-level'],
};

/// `approachSafetyRules` in the spec ("New safety rules").
const specSafetyRules = <Condition, Set<String>>{
  Condition.anxiety: {'mental-health-red-flags', 'helplines-phoned', 'possible-causes-hold-guard'},
  Condition.bipolarDisorder: {
    'mental-health-red-flags',
    'helplines-phoned',
    'binge-eating-screen',
    'lithium-diet-plans',
  },
  Condition.autism: {'check-in-4.4', 'arfid-widening-guard'},
  Condition.insomnia: {'sleep-window-quiet'},
  Condition.memoryProblems: {'memory-red-flags', 'check-in-4.4'},
  Condition.chronicPainOrMeCfs: {'medicine-weight', 'mecfs-dietitian-note', 'check-in-4.4'},
};

/// The seven new rule ids, the contract shared with the safety slice.
const wave2RuleIds = {
  'possible-causes-hold-guard',
  'lithium-diet-plans',
  'memory-red-flags',
  'medicine-weight',
  'mecfs-dietitian-note',
  'sleep-window-quiet',
  'arfid-widening-guard',
};

const medicalConditions = {
  Condition.diabetes,
  Condition.highBloodPressure,
  Condition.kidneyDisease,
  Condition.heartFailure,
  Condition.liverDisease,
  Condition.coeliacDisease,
};

/// NICE rationale pages and the guideline they explain (pain-fatigue.md
/// references).
const rationaleOf = {'[P2]': '[P1]', '[P4]': '[P3]'};

/// The grade a research file gives a reference in its reference list
/// (`- [Q12] … **C** …`); null when the line gives none.
Grade? listedGrade(String text, String ref) {
  final line = text.split('\n').where((l) => l.startsWith('- $ref ')).firstOrNull;
  if (line == null) return null;
  final m = RegExp(r'\*\*([ABC])\b').allMatches(line).lastOrNull;
  return m == null ? null : Grade.values.byName(m.group(1)!.toLowerCase());
}

void main() {
  final changes = [for (final a in allApproaches) ...a.changes];
  final wave2Changes = [for (final a in wave2Approaches) ...a.changes];

  group('registry', () {
    test('wave 1 is ADHD, depression, alcohol, binge eating and quitting smoking', () {
      expect(
        {for (final a in wave1Approaches) a.condition},
        {Condition.adhd, Condition.depression, Condition.alcohol, Condition.bingeEating, Condition.quittingSmoking},
      );
      expect(wave1Approaches, hasLength(5));
      for (final a in wave1Approaches) {
        expect(a.wave, 1);
      }
    });

    test('wave 2 is exactly the six of 0015 item 1, and the registry holds all eleven', () {
      expect(wave2Approaches, hasLength(6));
      expect(
        {for (final a in wave2Approaches) a.condition},
        {
          Condition.anxiety,
          Condition.bipolarDisorder,
          Condition.autism,
          Condition.insomnia,
          Condition.memoryProblems,
          Condition.chronicPainOrMeCfs,
        },
      );
      for (final a in wave2Approaches) {
        expect(a.wave, 2);
      }
      expect(allApproaches, hasLength(11));
      expect(allApproaches, [...wave1Approaches, ...wave2Approaches]);
      expect({for (final a in allApproaches) a.condition}, hasLength(11));
    });

    test('approachFor finds each of the eleven, and none for the six medical conditions', () {
      for (final a in allApproaches) {
        expect(approachFor(a.condition), same(a), reason: a.condition.name);
      }
      for (final c in medicalConditions) {
        expect(approachFor(c), isNull, reason: c.name);
      }
      expect(medicalConditions.length + allApproaches.length, Condition.values.length);
    });

    test('every wave-2 change id and question id is exactly as the spec gives it, and no other exists', () {
      for (final a in wave2Approaches) {
        expect([for (final c in a.changes) c.id], specChangeIds[a.condition], reason: a.condition.name);
        expect([for (final q in a.insideQuestions) q.id], specQuestionIds[a.condition], reason: a.condition.name);
      }
    });

    test('change ids are unique across all approaches and start with their approach', () {
      final ids = [for (final c in changes) c.id];
      expect(ids.toSet(), hasLength(ids.length));
      for (final a in allApproaches) {
        // Chronic pain or ME/CFS: "pacing." for both rule sets, "pain." for
        // the chronic-pain-only movement goal (spec ids).
        final prefixes = a.condition == Condition.chronicPainOrMeCfs
            ? {'pacing', 'pain'}
            : {a.changes.first.id.split('.').first};
        for (final c in a.changes) {
          expect(prefixes, contains(c.id.split('.').first), reason: c.id);
          expect(a.change(c.id), same(c));
        }
      }
    });

    test('inside question ids are unique and both languages are written', () {
      final ids = [
        for (final a in allApproaches)
          for (final q in a.insideQuestions) q.id,
      ];
      expect(ids.toSet(), hasLength(ids.length));
      for (final a in allApproaches) {
        // Binge eating asks nothing until a yes to "a clinician helps" is
        // used (0003 part 7; README §8 "store the least").
        if (a.condition != Condition.bingeEating) expect(a.insideQuestions, isNotEmpty);
        for (final q in a.insideQuestions) {
          expect(q.text.trim(), isNotEmpty);
          expect(q.textRo.trim(), isNotEmpty);
          expect(q.textRo, isNot(q.text));
        }
      }
    });

    test('binge eating does not ask about a clinician until the answer is used (verify round 2)', () {
      expect(bingeEatingApproach.insideQuestions.map((q) => q.id), isNot(contains('binge.clinician')));
    });

    test('every approach names its condition in both languages', () {
      for (final a in allApproaches) {
        expect(a.name.trim(), isNotEmpty);
        expect(a.nameRo.trim(), isNotEmpty);
      }
      expect(autismApproach.name, 'autism, ARFID or narrow eating');
      expect(chronicPainOrMeCfsApproach.name, 'chronic pain or ME/CFS');
    });

    test('the wave-2 Romanian is marked as not reviewed yet', () {
      expect(wave2RomanianReviewed, isFalse);
    });
  });

  group('evidence', () {
    final cited = [for (final a in allApproaches) ...a.evidence, for (final c in changes) ...c.evidence];

    test('every approach and every change has evidence, each with a file, a ref and a grade', () {
      for (final a in allApproaches) {
        expect(a.evidence, isNotEmpty, reason: a.condition.name);
        for (final c in a.changes) {
          expect(c.evidence, isNotEmpty, reason: c.id);
        }
      }
      for (final e in cited) {
        expect(e.file, isNotEmpty);
        expect(e.ref, isNotEmpty);
        expect(Grade.values, contains(e.grade));
      }
    });

    test('every cited file exists under research/', () {
      for (final f in {for (final e in cited) e.file}) {
        expect(File('${research.path}/$f').existsSync(), isTrue, reason: f);
      }
    });

    // README §3.3 Reminders says "never right after weighing" but nothing
    // about missed reminders, so the no-repeat part is a design choice.
    test('anxiety calm reminders mark "not sent again if missed" as a design choice', () {
      final change = changes.singleWhere((c) => c.id == 'anxiety.calm-reminders');
      expect(change.effect.reminderStyle.noRepeats, isTrue);
      expect(change.evidence.where((e) => e.note.startsWith('design choice') && e.grade == Grade.c), isNotEmpty);
    });

    // Every change is listed whatever the answers, with its status under it
    // (0015 criterion 3), so a change that depends on an answer must not say
    // the person gave it (phase 6b verify round 2, EV2-2).
    test('a change that depends on an answer does not claim the person gave it', () {
      final asserts = RegExp(r'^(You said|You chose|You told|Ai spus|Ai ales)');
      for (final c in changes.where((c) => c.appliesWhen != null)) {
        expect(c.summary, isNot(matches(asserts)), reason: c.id);
        expect(c.summaryRo, isNot(matches(asserts)), reason: c.id);
      }
    });

    // No cited source covers not re-sending a missed reminder (phase 6b
    // verify round 2, EV2-3): each change that sets it says so plainly.
    test('"a missed one is not sent again" is marked as a design choice wherever it is claimed', () {
      for (final id in ['anxiety.calm-reminders', 'memory.fixed-reminders']) {
        final change = changes.singleWhere((c) => c.id == id);
        expect(change.effect.reminderStyle.noRepeats, isTrue, reason: id);
        expect(
          change.evidence.where((e) => e.note.startsWith('design choice') && e.note.contains('missed')),
          isNotEmpty,
          reason: id,
        );
      }
    });

    test('wave 2 cites the files this phase added (spec ground rule 12)', () {
      final files = {
        for (final a in wave2Approaches) ...a.evidence.map((e) => e.file),
        for (final c in wave2Changes) ...c.evidence.map((e) => e.file),
      };
      expect(files, containsAll([EvidenceFiles.wave2, EvidenceFiles.painFatigue, EvidenceFiles.otherModel]));
    });

    // Wave-1 refs are checked in review_test.dart with its own patterns; the
    // wave-2 checks below read every wave-2 ref.
    final wave2Cited = [for (final a in wave2Approaches) ...a.evidence, for (final c in wave2Changes) ...c.evidence];

    test('every bracketed reference in a wave-2 ref is in the cited file', () {
      for (final e in wave2Cited) {
        final text = File('${research.path}/${e.file}').readAsStringSync();
        final refs = RegExp(r'\[[A-Z]+\d+[a-z]?\]').allMatches(e.ref).map((m) => m.group(0)!);
        for (final r in refs) {
          expect(text, contains(r), reason: '$e');
        }
      }
    });

    test('every section, finding, part or guideline number in a wave-2 ref is in the cited file', () {
      for (final e in wave2Cited) {
        final text = File('${research.path}/${e.file}').readAsStringSync();
        final bare = e.ref.replaceAll(RegExp(r'\[[A-Z]+\d+[a-z]?\]'), '');
        if (RegExp(r'§(\d+(?:\.\d+)?)').firstMatch(bare) case final m?) {
          final section = m.group(1)!;
          expect(text, matches(RegExp('^#{2,3} ${RegExp.escape(section)}[. ]', multiLine: true)), reason: '$e');
          final part = bare.substring(m.end).trim();
          if (part.isNotEmpty) expect(text, contains(part), reason: '$e');
          continue;
        }
        // Findings (F1), parts of other-and-model (A1, B5) and gaps (S5),
        // with an optional named part after them ("B5 Planning load").
        final heads = RegExp(r'\b([A-Z]\d+)\b').allMatches(bare).map((m) => m.group(1)!).toList();
        for (final h in heads) {
          if (h.startsWith('L')) {
            expect(text, contains('| $h |'), reason: '$e');
          } else {
            expect(text, matches(RegExp('^#{2,3} ${RegExp.escape(h)}\\.', multiLine: true)), reason: '$e');
          }
        }
        if (RegExp(r'^[A-Z]\d+ ([A-Za-z].*)$').firstMatch(bare.trim()) case final m?) {
          expect(text, contains(m.group(1)!), reason: '$e');
        }
        // NICE recommendation numbers ("1.11.14").
        for (final n in RegExp(r'\b\d+\.\d+\.\d+\b').allMatches(bare)) {
          expect(text, contains(n.group(0)!), reason: '$e');
        }
      }
    });

    test('no wave-2 grade is stronger than the reference list of its file gives', () {
      for (final e in wave2Cited) {
        final text = File('${research.path}/${e.file}').readAsStringSync();
        for (final m in RegExp(r'\[[PQ]\d+\]').allMatches(e.ref)) {
          // A NICE rationale page takes its guideline's grade ([P4] is the
          // NG193 rationale, graded A in pain-fatigue F4); any other
          // reference listed with no grade (a protocol) can only be C.
          final ref = rationaleOf[m.group(0)!] ?? m.group(0)!;
          final listed = listedGrade(text, ref) ?? Grade.c;
          expect(e.grade.index, greaterThanOrEqualTo(listed.index), reason: '$e (file: ${listed.name})');
        }
      }
    });

    test('grades of the older refs wave 2 cites match the files (wave2-evidence Part 1 is binding)', () {
      final byRef = <String, Grade>{
        for (final e in wave2Cited)
          if (!e.ref.contains('§') && !e.ref.contains(' ') && !e.ref.startsWith('[P') && !e.ref.startsWith('[Q'))
            '${e.file} ${e.ref}': e.grade,
      };
      // mood-anxiety.md, README.md, other-and-model.md, gaps.md and area 04
      // as wave2-evidence.md §1 checked them.
      const expected = {
        '[M5]': Grade.a,
        '[M7]': Grade.a,
        '[M18]': Grade.b, // A/B: the typed grade takes the lower
        '[M19]': Grade.a,
        '[M26]': Grade.c,
        '[N18]': Grade.c,
        '[O1]': Grade.c, // corrected precision
        '[O2]': Grade.c,
        '[O4]': Grade.c,
        '[O9]': Grade.c, // "not in proportion" is the between-study regression
        '[O10]': Grade.a,
        '[O15]': Grade.b,
        '[O16]': Grade.c,
        '[O17]': Grade.c,
        '[O18]': Grade.c,
        'S5': Grade.a,
        'L16': Grade.a,
      };
      for (final MapEntry(key: where, value: grade) in byRef.entries) {
        final ref = where.split(' ').last;
        if (expected[ref] case final want?) expect(grade, want, reason: where);
      }
      expect(byRef.keys.map((k) => k.split(' ').last).toSet(), containsAll(expected.keys));
    });

    test('binding corrections from wave2-evidence Part 1 hold', () {
      // [M18] supports lithium weight gain only, not salt and fluid.
      final m18 = bipolarApproach.evidence.firstWhere((e) => e.ref == '[M18]');
      expect(m18.note, contains('weight only'));
      // [O1] is very uncertain (3 studies).
      final o1 = autismApproach.evidence.firstWhere((e) => e.ref == '[O1]');
      expect(o1.note, contains('very uncertain'));
      expect(o1.grade, Grade.c);
      // [O32] is uncontrolled: not cited as support.
      expect(wave2Cited.map((e) => e.ref), everyElement(isNot(contains('[O32]'))));
      // "No reminder for a meal already logged" is a design inference.
      final skip = memoryApproach.change('memory.fixed-reminders')!.evidence.firstWhere((e) => e.ref == '§1.6');
      expect(skip.grade, Grade.c);
      expect(skip.note, contains('design choice'));
      // [N19]'s reinforcement loop is a proposed model.
      final n19 = anxietyApproach
          .change('anxiety.worth-checking-list')!
          .evidence
          .firstWhere((e) => e.ref.contains('[N19]'));
      expect(n19.note, contains('proposed model'));
      // [O13] says nothing about harm: "never run sleep restriction" is a scope choice.
      final o13 = insomniaApproach.evidence.firstWhere((e) => e.note.contains('[O13]'));
      expect(o13.grade, Grade.c);
      expect(o13.note, contains('scope choice'));
      // Self-guided widening has no evidence; the change is a design choice.
      final widening = autismApproach.change('autism.widening')!.evidence;
      expect(widening.where((e) => e.note.contains('design choice')), hasLength(1));
    });

    test('a design choice is grade C and says so', () {
      const e = Evidence.designChoice(file: EvidenceFiles.adhd, ref: '§3');
      expect(e.grade, Grade.c);
      expect(e.note, 'design choice');
      expect(e.toString(), contains('(C)'));
      for (final e in cited.where((e) => e.note.contains('design choice'))) {
        expect(e.grade, Grade.c, reason: '$e');
      }
    });

    test('a guideline with weaker evidence beneath says so (spec "Grades")', () {
      for (final e in wave2Cited.where((e) => e.ref.startsWith('[P1]') && e.grade == Grade.a)) {
        expect(e.note, anyOf(contains('C beneath'), contains('C consensus')), reason: '$e');
      }
    });
  });

  group('changes', () {
    test('each change sets exactly the dimensions it names; a display-only change sets none', () {
      for (final c in changes) {
        for (final answers in [fullAnswers, InsideAnswers.none]) {
          final set = setDimensions(c.effectFor(answers));
          if (c.displayOnly) {
            expect(set, isEmpty, reason: c.id);
          } else if (answers == fullAnswers) {
            expect(set, c.dimensions, reason: c.id);
          } else {
            expect(c.dimensions, containsAll(set), reason: c.id);
          }
        }
      }
      expect([for (final c in changes.where((c) => c.displayOnly)) c.id], ['pacing.own-level']);
    });

    test('no change is less protective than no approach', () {
      for (final c in changes) {
        expect(c.effectFor(fullAnswers).isAtLeastAsProtectiveAs(Dimensions.neutral), isTrue, reason: c.id);
        expect(c.effectFor(InsideAnswers.none).isAtLeastAsProtectiveAs(Dimensions.neutral), isTrue, reason: c.id);
      }
    });

    test('summaries are written in both languages', () {
      for (final c in changes) {
        expect(c.summary.trim(), isNotEmpty, reason: c.id);
        expect(c.summaryRo.trim(), isNotEmpty, reason: c.id);
        expect(c.summaryRo, isNot(c.summary), reason: c.id);
      }
    });

    test('Romanian copy uses comma-below ș and ț, not the cedilla forms', () {
      for (final text in [
        for (final c in changes) c.summaryRo,
        for (final a in allApproaches) ...a.insideQuestions.map((q) => q.textRo),
        for (final a in allApproaches) a.nameRo,
        for (final c in changes) ...c.effect.tone.bannedWords.map((w) => w.ro),
      ]) {
        expect(text, isNot(matches(RegExp('[şţŞŢ]'))), reason: text);
      }
    });

    test('the fixed changes are exactly the wave-1 set plus the three NICE "do not" and state changes', () {
      expect(
        {for (final c in changes.where((c) => !c.switchable)) c.id},
        {
          'depression.low-period-reminders',
          'binge.regular-eating-first',
          'binge.words-only',
          'binge.next-regular-meal',
          'pacing.no-activity-nudges',
          'pacing.low-energy-day',
          'pacing.no-cure-claims',
        },
      );
    });

    test('a change that cannot be switched off is on by default', () {
      for (final c in changes.where((c) => !c.switchable)) {
        expect(c.defaultOn, isTrue, reason: c.id);
      }
    });

    test('wave 2 has exactly two opt-in changes: food widening and the more-sleep goal', () {
      expect(
        {for (final c in wave2Changes.where((c) => !c.defaultOn)) c.id},
        {'autism.widening', 'insomnia.more-sleep-goal'},
      );
    });

    test('switches: on by default unless switched off; opt-in only when switched on; fixed ones stay on', () {
      final choice = ApproachChoice(startedOn: today);
      final eventReminders = adhdApproach.change('adhd.event-reminders')!;
      final cue = alcoholApproach.change('alcohol.cue-before-event')!;
      final wordsOnly = bingeEatingApproach.change('binge.words-only')!;
      expect(eventReminders.isOnFor(choice), isTrue);
      expect(eventReminders.isOnFor(choice.copyWith(offChanges: {eventReminders.id})), isFalse);
      expect(cue.isOnFor(choice), isFalse);
      expect(cue.isOnFor(choice.copyWith(onChanges: {cue.id})), isTrue);
      expect(wordsOnly.isOnFor(choice.copyWith(offChanges: {wordsOnly.id})), isTrue);
      final nudges = chronicPainOrMeCfsApproach.change('pacing.no-activity-nudges')!;
      expect(nudges.isOnFor(choice.copyWith(offChanges: {nudges.id})), isTrue);
      final widening = autismApproach.change('autism.widening')!;
      expect(widening.isOnFor(choice), isFalse);
      expect(widening.isOnFor(choice.copyWith(onChanges: {widening.id})), isTrue);
    });

    test('dose anchors come from the answers, only on medicine', () {
      final dose = adhdApproach.change('adhd.dose-anchors')!;
      expect(dose.appliesTo(fullAnswers, today), isTrue);
      expect(dose.appliesTo(fullAnswers.copyWith(takesStimulant: false), today), isFalse);
      expect(dose.appliesTo(InsideAnswers.none, today), isFalse);
      expect(dose.effectFor(fullAnswers).bodySignals.doseAnchors, {480, 960});
      expect(dose.effectFor(fullAnswers.copyWith(doseMinute: 5000)).bodySignals.doseAnchors, {960});
    });

    test('alcohol: "not at all" keeps alcohol out; "drink less" sets a process goal', () {
      final absent = alcoholApproach.change('alcohol.not-at-all')!;
      final less = alcoholApproach.change('alcohol.drink-less-goal')!;
      const notAtAll = InsideAnswers(alcoholGoal: AlcoholGoal.notAtAll);
      const drinkLess = InsideAnswers(alcoholGoal: AlcoholGoal.drinkLess);
      expect(absent.appliesTo(notAtAll, today), isTrue);
      expect(absent.appliesTo(drinkLess, today), isFalse);
      expect(less.appliesTo(drinkLess, today), isTrue);
      expect(less.appliesTo(notAtAll, today), isFalse);
    });

    test('quitting smoking pauses a deficit for 3 months, ending on the window\'s last day', () {
      final protect = quittingSmokingApproach.change('smoking.protect-the-quit')!;
      final quit = InsideAnswers(quitDate: today);
      expect(protect.appliesTo(quit, today), isTrue);
      expect(protect.appliesTo(quit, today.add(const Duration(days: 90))), isTrue);
      expect(protect.appliesTo(quit, today.add(const Duration(days: 91))), isFalse);
      expect(protect.effectFor(quit).bodySignals.quitWindowEnds, today.add(const Duration(days: 90)));
      expect(protect.effectFor(quit).goal.deficitPausedByDefault, isTrue);
    });
  });

  group('wave 2: what each answer switches', () {
    bool applies(ConditionApproach a, String id, InsideAnswers answers) => a.change(id)!.appliesTo(answers, today);

    test('anxiety: words only on "numbers make me more worried"; the hold only on "when I ask"', () {
      for (final feel in [null, ...NumbersFeel.values]) {
        expect(
          applies(anxietyApproach, 'anxiety.numbers-worry', InsideAnswers(numbersFeel: feel)),
          feel == NumbersFeel.makeWorried,
        );
      }
      // Unanswered is straight away (0003 part 1 default).
      for (final when in [null, ...PossibleCausesWhen.values]) {
        expect(
          applies(anxietyApproach, 'anxiety.worth-checking-list', InsideAnswers(possibleCausesWhen: when)),
          when == PossibleCausesWhen.whenIAsk,
        );
      }
      expect(anxietyApproach.change('anxiety.weight-trend')!.effect.feedback.minTrendWeeks, 4);
      expect(anxietyApproach.change('anxiety.validate-first')!.effect.tone.keys, {
        'should|ar trebui',
        'worrying|îngrijorător',
        'alarming|alarmant',
      });
    });

    test('bipolar: fixed meal times only on a yes; activity never "more is better"; no fasting plans', () {
      for (final yes in [null, true, false]) {
        expect(
          applies(bipolarApproach, 'bipolar.fixed-meal-times', InsideAnswers(wantsFixedMealTimes: yes)),
          yes == true,
        );
      }
      final meals = bipolarApproach.change('bipolar.fixed-meal-times')!.effect;
      expect(meals.planning.predictableWeek && meals.planning.anchorMeals && meals.reminderStyle.fixedTimes, isTrue);
      expect(bipolarApproach.change('bipolar.no-more-is-better')!.effect.goal.activity, ActivityStance.noMoreIsBetter);
      expect(bipolarApproach.change('bipolar.no-fasting-plans')!.effect.planning.noFastingPlans, isTrue);
      final reminders = bipolarApproach.change('bipolar.same-time-reminders')!.effect.reminderStyle;
      expect(reminders.fixedTimes && reminders.neverLateAtNight, isTrue);
    });

    test('autism: sensory needs come from the answer; widening only on a yes; safe-food days never a lapse', () {
      final sensory = autismApproach.change('autism.sensory-needs')!;
      expect(sensory.effectFor(InsideAnswers.none), Dimensions.neutral);
      for (final s in SensoryAvoid.values) {
        expect(sensory.effectFor(InsideAnswers(sensoryAvoid: {s})).foodRange.sensoryAvoid, {s});
      }
      for (final yes in [null, true, false]) {
        expect(applies(autismApproach, 'autism.widening', InsideAnswers(wantsWidening: yes)), yes == true);
      }
      expect(autismApproach.change('autism.widening')!.effect.foodRange.widening, isTrue);
      expect(autismApproach.change('autism.never-a-lapse')!.effect.lapse.safeFoodDaysNeverLapse, isTrue);
      expect(autismApproach.change('autism.safe-foods-first')!.effect.foodRange.safeFoodsFirst, isTrue);
      expect(autismApproach.change('autism.nutrient-gaps-in-words')!.effect.feedback.nutrientGapsInWords, isTrue);
      final plain = autismApproach.change('autism.same-time-plain-reminders')!.effect.reminderStyle;
      expect(plain.fixedTimes && plain.noRepeats && plain.neverNagAboutLogging, isTrue);
    });

    test('insomnia: the sleep window is quiet, across midnight; none until both times are given', () {
      final quiet = insomniaApproach.change('insomnia.quiet-sleep-window')!;
      final night = quiet.effectFor(fullAnswers).reminderStyle;
      expect(night.neverLateAtNight, isTrue);
      expect(night.quietKeys, {const QuietWindow(23 * 60, 7 * 60).key});
      expect(night.isQuietAt(23 * 60 + 30), isTrue);
      expect(night.isQuietAt(6 * 60), isTrue);
      expect(night.isQuietAt(7 * 60), isFalse);
      expect(night.isQuietAt(12 * 60), isFalse);
      // Both or neither.
      expect(quiet.effectFor(const InsideAnswers(sleepStartMinute: 23 * 60)).reminderStyle.quietWindows, isEmpty);
      expect(quiet.effectFor(InsideAnswers.none).reminderStyle.quietWindows, isEmpty);
      expect(quiet.effectFor(InsideAnswers.none).reminderStyle.neverLateAtNight, isTrue);
      // A daytime sleeper's window does not cross midnight.
      final day = quiet.effectFor(const InsideAnswers(sleepStartMinute: 8 * 60, sleepEndMinute: 15 * 60));
      expect(day.reminderStyle.isQuietAt(10 * 60), isTrue);
      expect(day.reminderStyle.isQuietAt(2 * 60), isFalse);
      expect(insomniaApproach.change('insomnia.more-sleep-goal')!.effect.goal.sleepGoalOffered, isTrue);
      expect(insomniaApproach.change('insomnia.short-sleep-days')!.effect.bodySignals.shortSleepCheck, isTrue);
    });

    test('memory: up to 3 only on an explicit yes; no reminder for a logged meal; one tap done', () {
      for (final yes in [null, true, false]) {
        expect(applies(memoryApproach, 'memory.up-to-three', InsideAnswers(wantsUpToThree: yes)), yes == true);
      }
      final r = memoryApproach.change('memory.fixed-reminders')!.effect.reminderStyle;
      expect(r.fixedTimes && r.oneTapDone && r.skipIfLogged && r.noRepeats, isTrue);
      expect(memoryApproach.change('memory.simple-plans')!.effect.planning.maxChoices, 3);
      expect(memoryApproach.change('memory.no-new-deficit')!.effect.goal.deficitPausedByDefault, isTrue);
    });

    test('chronic pain or ME/CFS: the ME/CFS rules for ME/CFS, both and unanswered; pain rules for pain alone', () {
      final a = chronicPainOrMeCfsApproach;
      for (final which in [null, ...PainOrFatigue.values]) {
        final answers = InsideAnswers(painOrFatigue: which);
        final meCfs = which != PainOrFatigue.chronicPain;
        expect(applies(a, 'pacing.no-activity-nudges', answers), meCfs, reason: '$which');
        expect(applies(a, 'pain.own-movement-goal', answers), !meCfs, reason: '$which');
        // Both sets: the rest applies whichever was answered.
        expect(applies(a, 'pacing.low-effort-meals', answers), isTrue);
        expect(applies(a, 'pacing.rest-not-lapse', answers), isTrue);
        expect(applies(a, 'pacing.no-cure-claims', answers), isTrue);
      }
      expect(a.change('pacing.no-activity-nudges')!.effect.goal.activity, ActivityStance.noActivityNudges);
      expect(a.change('pain.own-movement-goal')!.effect.goal.activity, ActivityStance.noEscalation);
      expect(a.change('pacing.no-cure-claims')!.effect.tone.noCureClaims, isTrue);
      expect(a.change('pacing.rest-not-lapse')!.effect.tone.keys, {
        'push through|forțează',
        'no pain, no gain|fără durere, fără câștig',
        'just a little more|doar puțin mai mult',
      });
    });

    test('"Low energy today" uses the low-period fields and sets the gentler asks while it is on', () {
      final low = chronicPainOrMeCfsApproach.change('pacing.low-energy-day')!;
      final on = InsideAnswers(lowPeriodSince: today.subtract(const Duration(days: 2)));
      expect(low.appliesTo(on, today), isTrue);
      expect(low.appliesTo(InsideAnswers.none, today), isFalse);
      // The same 7 + 7 day rule as depression: gone after 14 days unconfirmed.
      expect(low.appliesTo(on, today.add(const Duration(days: 12))), isFalse);
      final e = low.effect;
      expect(e.goal.pace, GoalPace.noNewGoals);
      expect(e.planning.noCookOptions && e.planning.noEnergyMeal, isTrue);
      expect(e.reminderCount.lowPeriod, isTrue);
      expect(e.reward.ringEnoughDays, 3);
      expect(e.lapse.script, LapseScript.oneKindLine);
      // It never sets an activity value, so ending it brings no activity prompt.
      expect(e.goal.activity, ActivityStance.normal);
    });

    test('the own activity level is shown only once noted, and never sets a value', () {
      final own = chronicPainOrMeCfsApproach.change('pacing.own-level')!;
      expect(own.appliesTo(InsideAnswers.none, today), isFalse);
      expect(own.appliesTo(const InsideAnswers(ownActivityLevel: '10 minutes a day'), today), isTrue);
      expect(own.effectFor(fullAnswers), Dimensions.neutral);
      expect(own.dimensions, isEmpty);
    });

    test('no wave-2 approach raises engagement by default (0003 part 2.3)', () {
      final choice = ApproachChoice(startedOn: today);
      for (final a in wave2Approaches) {
        final effects = [
          for (final c in a.changes)
            if (c.isOnFor(choice) && c.appliesTo(InsideAnswers.none, today)) c.effectFor(InsideAnswers.none),
        ];
        final d = Dimensions.combine(effects);
        expect(d.reminderCount.offerUpTo, defaultReminderOffer, reason: a.condition.name);
        expect(d.goal.sleepGoalOffered, isFalse, reason: a.condition.name);
        expect(d.foodRange.widening, isFalse, reason: a.condition.name);
        expect(d.feedback.possibleCausesOnRequest, isFalse, reason: a.condition.name);
      }
    });
  });

  group('banned words', () {
    final all = [for (final c in changes) ...c.effectFor(fullAnswers).tone.bannedWords];

    test('every banned word has English and Romanian', () {
      expect(all, isNotEmpty);
      for (final w in all) {
        expect(w.en.trim(), isNotEmpty);
        expect(w.ro.trim(), isNotEmpty);
      }
    });

    test('the words the research names are all covered in both languages', () {
      final keys = {for (final w in all) w.key};
      for (final key in [
        'alcoholic|alcoolic',
        'addict|dependent',
        'clean|curat',
        'relapse|recădere',
        'challenge|provocare',
        'willpower|voință',
        'should|ar trebui',
        'push through|forțează',
      ]) {
        expect(keys, contains(key));
      }
    });

    test('a wave-1 change that sets tone has banned words; every tone change sets a tone value', () {
      for (final c in [for (final a in wave1Approaches) ...a.changes].where((c) => c.dimension == DimensionKind.tone)) {
        expect(c.effect.tone.bannedWords, isNotEmpty, reason: c.id);
      }
      for (final c in changes.where((c) => c.dimensions.contains(DimensionKind.tone))) {
        expect(c.effect.tone, isNot(ToneDimension.neutral), reason: c.id);
      }
    });
  });

  group('safety rules', () {
    test('the ids are unique, and every approach names known ones', () {
      expect(safetyRuleIds.toSet(), hasLength(safetyRuleIds.length));
      for (final a in allApproaches) {
        expect(a.safetyRules, isNotEmpty, reason: a.condition.name);
        expect(safetyRuleIds, containsAll(a.safetyRules), reason: a.condition.name);
      }
    });

    test('the seven new rule ids are the spec\'s strings, shared with the safety slice', () {
      expect({
        ApproachRuleIds.possibleCausesHoldGuard,
        ApproachRuleIds.lithiumDietPlans,
        ApproachRuleIds.memoryRedFlags,
        ApproachRuleIds.medicineWeight,
        ApproachRuleIds.mecfsDietitianNote,
        ApproachRuleIds.sleepWindowQuiet,
        ApproachRuleIds.arfidWideningGuard,
      }, wave2RuleIds);
      expect(safetyRuleIds, containsAll(wave2RuleIds));
      expect(safetyRuleIds, hasLength(8 + wave2RuleIds.length));
    });

    test('each approach depends on the rules the research names', () {
      expect(adhdApproach.safetyRules, containsAll(['binge-eating-screen', 'check-in-4.4']));
      expect(depressionApproach.safetyRules, containsAll(['mental-health-red-flags', 'helplines-phoned']));
      expect(alcoholApproach.safetyRules, containsAll(['alcohol-red-flags', 'check-in-4.4']));
      expect(bingeEatingApproach.safetyRules, containsAll(['binge-eating-screen', 'ed-gate-reported-bed']));
      expect(quittingSmokingApproach.safetyRules, contains('quit-smoking-antipsychotic-note'));
      for (final a in wave2Approaches) {
        expect(a.safetyRules.toSet(), specSafetyRules[a.condition], reason: a.condition.name);
      }
    });

    // The contract with the safety slice (spec "Slices"): it adds the same
    // strings to SafetyRuleIds and the readiness map. These two tests pass
    // once both slices have landed.
    test('the approach rule ids equal the readiness registry\'s SafetyRuleIds.all', () {
      expect(safetyRuleIds.toSet(), SafetyRuleIds.all.toSet());
    });

    test('each of the eleven approaches names exactly the rules the readiness registry holds it to', () {
      for (final a in allApproaches) {
        expect(approachSafetyRules[a.condition]?.toSet(), a.safetyRules.toSet(), reason: a.condition.name);
      }
      expect(approachSafetyRules.keys.toSet(), {for (final a in allApproaches) a.condition});
    });

    test('no approach is in the family build, and none may ship yet', () {
      expect(familyBuildApproaches, isEmpty);
      for (final a in allApproaches) {
        expect(mayShip(a.condition), isFalse, reason: a.condition.name);
      }
    });
  });

  group('the model sees no condition', () {
    test('each approach alone, with every answer given, yields only generic tags', () {
      const words = [
        'anxi',
        'bipolar',
        'mania',
        'lithium',
        'autis',
        'arfid',
        'insomnia',
        'memory',
        'dementia',
        'pain',
        'mecfs',
        'me_cfs',
        'fatigue',
        'adhd',
        'depress',
      ];
      for (final a in allApproaches) {
        final d = Dimensions.combine([for (final c in a.changes) c.effectFor(fullAnswers)]);
        for (final tag in d.modelTags) {
          for (final w in words) {
            expect(tag.toLowerCase(), isNot(contains(w)), reason: '${a.condition.name}: $tag');
          }
        }
      }
    });
  });
}
