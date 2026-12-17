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

void main() {
  final changes = [for (final a in wave1Approaches) ...a.changes];

  group('registry', () {
    test('wave 1 is ADHD, depression, alcohol, binge eating and quitting smoking', () {
      expect(
        {for (final a in wave1Approaches) a.condition},
        {Condition.adhd, Condition.depression, Condition.alcohol, Condition.bingeEating, Condition.quittingSmoking},
      );
      expect(wave1Approaches, hasLength(5));
      for (final a in wave1Approaches) {
        expect(a.wave, 1);
        expect(approachFor(a.condition), same(a));
      }
      expect(approachFor(Condition.anxiety), isNull);
      expect(approachFor(Condition.diabetes), isNull);
    });

    test('change ids are unique across all approaches and start with their approach', () {
      final ids = [for (final c in changes) c.id];
      expect(ids.toSet(), hasLength(ids.length));
      for (final a in wave1Approaches) {
        final prefix = a.changes.first.id.split('.').first;
        for (final c in a.changes) {
          expect(c.id.split('.').first, prefix);
          expect(a.change(c.id), same(c));
        }
      }
    });

    test('inside question ids are unique and both languages are written', () {
      final ids = [
        for (final a in wave1Approaches)
          for (final q in a.insideQuestions) q.id,
      ];
      expect(ids.toSet(), hasLength(ids.length));
      for (final a in wave1Approaches) {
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
      for (final a in wave1Approaches) {
        expect(a.name.trim(), isNotEmpty);
        expect(a.nameRo.trim(), isNotEmpty);
      }
    });
  });

  group('evidence', () {
    test('every approach and every change has evidence, each with a file, a ref and a grade', () {
      for (final a in wave1Approaches) {
        expect(a.evidence, isNotEmpty, reason: a.condition.name);
        for (final c in a.changes) {
          expect(c.evidence, isNotEmpty, reason: c.id);
        }
      }
      for (final e in [for (final a in wave1Approaches) ...a.evidence, for (final c in changes) ...c.evidence]) {
        expect(e.file, isNotEmpty);
        expect(e.ref, isNotEmpty);
        expect(Grade.values, contains(e.grade));
      }
    });

    test('every cited file exists under research/', () {
      final files = {
        for (final a in wave1Approaches) ...a.evidence.map((e) => e.file),
        for (final c in changes) ...c.evidence.map((e) => e.file),
      };
      for (final f in files) {
        expect(File('${research.path}/$f').existsSync(), isTrue, reason: f);
      }
    });

    test('cited grades never exceed what the research file says (verify round 1)', () {
      ApproachChange byId(String id) => changes.firstWhere((c) => c.id == id);
      // adhd.md §1.2: [H5], [H6] are lab timing tasks of seconds to minutes;
      // they back event anchors, not a 1-3 day plan horizon (§3, grade C).
      expect(byId('adhd.short-plans').evidence.map((e) => e.ref), isNot(contains('[H5], [H6]')));
      expect(byId('adhd.short-plans').evidence.map((e) => e.grade), everyElement(Grade.c));
      // Verify round 4: event anchors are a design inference too (adhd.md
      // §3 and its verification table: unresearched), so C.
      expect(byId('adhd.event-reminders').evidence.map((e) => e.ref), isNot(contains('[H5], [H6]')));
      expect(byId('adhd.event-reminders').evidence.map((e) => e.grade), everyElement(Grade.c));
      // gaps S1: [G3] (A) is CBT-programme efficacy; regular eating as an
      // app feature is C.
      expect(byId('binge.regular-eating-first').evidence.map((e) => e.ref), isNot(contains('S1 [G3]')));
      expect(byId('binge.regular-eating-first').evidence.map((e) => e.grade), everyElement(Grade.c));
      // [H1] measured lab money choices, not feedback timing.
      final h1 = byId('adhd.quick-feedback').evidence.firstWhere((e) => e.ref == '[H1]');
      expect(h1.note, isNot(contains('feedback')));
      // addiction.md §1.5 grades [X12] B/C: the typed grade takes the lower.
      final x12 = [
        ...alcoholApproach.evidence,
        ...byId('alcohol.food-before-drinks').evidence,
      ].where((e) => e.ref == '[X12]');
      expect(x12, hasLength(2));
      expect(x12.map((e) => e.grade), everyElement(Grade.c));
      // Verify round 6: addiction.md §3 Goals gives the 3-month pause no
      // grade (so C); [X26] is the mechanism and [X27] never tested a pause.
      final quit = byId('smoking.protect-the-quit').evidence;
      expect(quit.where((e) => e.grade == Grade.c && e.ref == '§3 Goals'), hasLength(1));
      expect(quit.firstWhere((e) => e.ref == '[X26]').note, contains('mechanism'));
      expect(quit.firstWhere((e) => e.ref == '[X27]').note, contains('not tested'));
      expect(quit.firstWhere((e) => e.ref == '[X27]').note, contains('moderate- or high-certainty'));
      // Verify round 7: the same for the trend-only weight display (addiction.md
      // §3 Feedback and numbers) and the hunger check paired with the last meal
      // (adhd.md §3 Lapse handling): C design inferences, the B source only the
      // mechanism.
      for (final (id, ref, mechanism) in [
        ('smoking.weight-trend', '§3 Feedback and numbers', '[X26]'),
        ('adhd.hunger-last-meal', '§3 Lapse handling', '[H23]'),
      ]) {
        final evidence = byId(id).evidence;
        expect(evidence.where((e) => e.grade == Grade.c && e.ref == ref), hasLength(1), reason: id);
        expect(evidence.firstWhere((e) => e.ref == mechanism).note, contains('mechanism'), reason: id);
      }
    });

    test('a design choice is grade C and says so', () {
      const e = Evidence.designChoice(file: EvidenceFiles.adhd, ref: '§3');
      expect(e.grade, Grade.c);
      expect(e.note, 'design choice');
      expect(e.toString(), contains('(C)'));
    });
  });

  group('changes', () {
    test('each change sets only the dimension it names', () {
      for (final c in changes) {
        final effect = c.effectFor(fullAnswers);
        expect(setDimensions(effect), {c.dimension}, reason: c.id);
      }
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
        for (final a in wave1Approaches) ...a.insideQuestions.map((q) => q.textRo),
        for (final a in wave1Approaches) a.nameRo,
      ]) {
        expect(text, isNot(matches(RegExp('[şţŞŢ]'))), reason: text);
      }
    });

    test('a change that cannot be switched off is on by default', () {
      for (final c in changes.where((c) => !c.switchable)) {
        expect(c.defaultOn, isTrue, reason: c.id);
      }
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
      ]) {
        expect(keys, contains(key));
      }
    });

    test('an approach that sets tone has banned words', () {
      for (final c in changes.where((c) => c.dimension == DimensionKind.tone)) {
        expect(c.effect.tone.bannedWords, isNotEmpty, reason: c.id);
      }
    });
  });

  group('safety rules', () {
    test('the ids are unique, and every approach names known ones', () {
      expect(safetyRuleIds.toSet(), hasLength(safetyRuleIds.length));
      for (final a in wave1Approaches) {
        expect(a.safetyRules, isNotEmpty, reason: a.condition.name);
        expect(safetyRuleIds, containsAll(a.safetyRules), reason: a.condition.name);
      }
    });

    test('each approach depends on the rules the research names', () {
      expect(adhdApproach.safetyRules, containsAll(['binge-eating-screen', 'check-in-4.4']));
      expect(depressionApproach.safetyRules, containsAll(['mental-health-red-flags', 'helplines-phoned']));
      expect(alcoholApproach.safetyRules, containsAll(['alcohol-red-flags', 'check-in-4.4']));
      expect(bingeEatingApproach.safetyRules, containsAll(['binge-eating-screen', 'ed-gate-reported-bed']));
      expect(quittingSmokingApproach.safetyRules, contains('quit-smoking-antipsychotic-note'));
    });
  });
}
