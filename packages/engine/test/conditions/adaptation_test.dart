import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 16);

DateTime daysAgo(int n) => DateTime.utc(today.year, today.month, today.day - n);

const five = [
  Condition.adhd,
  Condition.depression,
  Condition.alcohol,
  Condition.bingeEating,
  Condition.quittingSmoking,
];

/// The conditions in [mask] (bit i = five[i]).
Set<Condition> subset(int mask) => {
  for (var i = 0; i < five.length; i++)
    if (mask & (1 << i) != 0) five[i],
};

/// A screened adult, 180 cm and 80 kg, with [conditions] reported under
/// consent. [edGate]: a positive eating screen (0003 part 4.1).
Profile person({Set<Condition> conditions = const {}, bool consent = true, bool edGate = false}) => Profile(
  birthDate: DateTime.utc(1990, 5, 1),
  sex: Sex.female,
  heightCm: 180,
  weightKg: 80,
  consent: Consent(body: true, conditionsAndMedicines: consent),
  conditions: conditions,
  eatingScreen: EatingScreen(
    takenOn: today,
    positive: edGate,
    history: EatingDisorderHistory.no,
    restrictsForOtherReasons: false,
  ),
);

/// One combination of representative inside answers.
class Variant {
  const Variant(this.bits);

  final int bits;

  bool get lowPeriod => bits & 1 != 0;
  bool get stimulant => bits & 2 != 0;
  bool get notAtAll => bits & 4 != 0;
  bool get recentQuit => bits & 8 != 0;
  bool get edGate => bits & 16 != 0;

  static final all = [for (var b = 0; b < 32; b++) Variant(b)];

  ApproachChoice choiceFor(Condition c) => switch (c) {
    Condition.adhd => ApproachChoice(
      startedOn: daysAgo(30),
      answers: InsideAnswers(
        takesStimulant: stimulant,
        doseMinute: stimulant ? 8 * 60 : null,
        wearOffMinute: stimulant ? 16 * 60 : null,
        wantsUpToThree: true,
      ),
    ),
    Condition.depression => ApproachChoice(
      startedOn: daysAgo(30),
      answers: InsideAnswers(
        appetite: lowPeriod ? Appetite.less : Appetite.same,
        lowPeriodSince: lowPeriod ? daysAgo(2) : null,
      ),
    ),
    Condition.alcohol => ApproachChoice(
      startedOn: daysAgo(30),
      onChanges: const {'alcohol.cue-before-event'},
      answers: InsideAnswers(alcoholGoal: notAtAll ? AlcoholGoal.notAtAll : AlcoholGoal.drinkLess),
    ),
    Condition.bingeEating => ApproachChoice(
      startedOn: daysAgo(30),
      onChanges: const {'binge.trigger-food-distance'},
      answers: const InsideAnswers(clinicianHelping: false),
    ),
    Condition.quittingSmoking => ApproachChoice(
      startedOn: daysAgo(30),
      onChanges: const {'smoking.craving-cue'},
      answers: InsideAnswers(quitDate: recentQuit ? daysAgo(10) : daysAgo(200)),
    ),
    _ => throw ArgumentError(c),
  };

  ApproachState stateFor(Set<Condition> conditions) => ApproachState({for (final c in conditions) c: choiceFor(c)});

  @override
  String toString() =>
      'lowPeriod=$lowPeriod stimulant=$stimulant notAtAll=$notAtAll recentQuit=$recentQuit edGate=$edGate';
}

Adaptation resolve(Set<Condition> conditions, Variant v, {Set<Condition>? enabled, Set<Condition>? reported}) {
  final profile = person(conditions: reported ?? conditions, edGate: v.edGate);
  return Adaptation.resolve(
    profile: profile,
    gates: SafetyGates.of(profile, today),
    state: v.stateFor(conditions),
    enabled: enabled ?? conditions,
    today: today,
  );
}

/// [a]'s dimensions with a 0003 deficit block counted as the deficit pause
/// it replaces: a blocked deficit holds more than a paused one, so the
/// quit-window pause is not offered under a block (settledBySafety).
Dimensions withGateBlocks(Adaptation a) => a.gates.weightLossAllowed
    ? a.dimensions
    : Dimensions.combine([
        a.dimensions,
        const Dimensions(goal: GoalDimension(deficitPausedByDefault: true)),
      ], eatingDisorderGate: a.eatingDisorderGate);

/// Every protective output of [more] is at least as protective as [fewer].
void expectAtLeastAsProtective(Adaptation more, Adaptation fewer, String reason) {
  final m = withGateBlocks(more);
  final f = fewer.dimensions;
  expect(m.goal.pace.index, greaterThanOrEqualTo(f.goal.pace.index), reason: '$reason: goal pace');
  expect(m.feedback.form.index, greaterThanOrEqualTo(f.feedback.form.index), reason: '$reason: feedback form');
  // A 0003 deficit block replaces the approach pause: it holds more.
  if (fewer.deficitPaused != null) {
    expect(more.deficitPaused != null || !more.gates.weightLossAllowed, isTrue, reason: '$reason: deficit paused');
  }
  if (!fewer.deficitByDefault) expect(more.deficitByDefault, isFalse, reason: '$reason: deficit by default');
  if (more.numbersShown(true)) expect(fewer.numbersShown(true), isTrue, reason: '$reason: numbers shown');
  if (f.foodRange.alcoholAbsent) expect(m.foodRange.alcoholAbsent, isTrue, reason: '$reason: alcohol absent');
  if (f.reward.streaksHidden) expect(m.reward.streaksHidden, isTrue, reason: '$reason: streaks hidden');
  expect(m.reward.ringEnoughDays ?? 7, lessThanOrEqualTo(f.reward.ringEnoughDays ?? 7), reason: '$reason: ring');
  expect(m.planning.horizonDays, lessThanOrEqualTo(f.planning.horizonDays), reason: '$reason: horizon');
  expect(m.isAtLeastAsProtectiveAs(f), isTrue, reason: reason);
}

void main() {
  group('exhaustive: every subset of the five approaches x every answer variant', () {
    test('no throw; never less protective with more approaches; gates untouched; offers capped', () {
      var checked = 0;
      for (final v in Variant.all) {
        final results = <int, Adaptation>{};
        for (var mask = 0; mask < 32; mask++) {
          final conditions = subset(mask);
          final profile = person(conditions: conditions, edGate: v.edGate);
          final gates = SafetyGates.of(profile, today);
          final locks = {...gates.numbersLocks};
          final blocks = {...gates.deficitBlocks};
          final maxReminders = gates.maxReminders;
          late Adaptation a;
          expect(
            () {
              a = Adaptation.resolve(
                profile: profile,
                gates: gates,
                state: v.stateFor(conditions),
                enabled: conditions,
                today: today,
              );
            },
            returnsNormally,
            reason: '$conditions $v',
          );
          results[mask] = a;
          final reason = '$conditions $v';

          // Active is exactly what was reported, opted in and enabled.
          expect(a.activeConditions, conditions, reason: reason);

          // Gates are never changed.
          expect(a.gates, same(gates));
          expect(gates.numbersLocks, locks, reason: reason);
          expect(gates.deficitBlocks, blocks, reason: reason);
          expect(gates.maxReminders, maxReminders, reason: reason);
          final fresh = SafetyGates.of(profile, today);
          expect(fresh.numbersLocks, gates.numbersLocks);
          expect(fresh.deficitBlocks, gates.deficitBlocks);
          if (!gates.numbersShown(true)) expect(a.numbersShown(true), isFalse, reason: reason);
          if (!gates.weightLossAllowed) expect(a.deficitByDefault, isFalse, reason: reason);

          // Never less protective than no approach.
          expect(a.dimensions.isAtLeastAsProtectiveAs(Dimensions.neutral), isTrue, reason: reason);

          // Reminder offers never exceed the gates; 1 in a low period.
          expect(a.reminderOfferUpTo, lessThanOrEqualTo(gates.maxReminders), reason: reason);
          expect(a.reminderOfferUpTo, greaterThanOrEqualTo(0), reason: reason);
          if (v.lowPeriod && conditions.contains(Condition.depression)) {
            expect(a.reminderOfferUpTo, lessThanOrEqualTo(1), reason: reason);
          }

          // The eating-disorder gate overrides every approach.
          // The gate comes from SafetyGates only (a positive screen here;
          // also a reported binge-eating disorder once gates.dart counts it).
          final ed =
              gates.numbersLocks.contains(NumbersLock.eatingAnswers) ||
              gates.deficitBlocks.contains(DeficitBlock.eatingAnswers);
          expect(a.eatingDisorderGate, ed, reason: reason);
          if (v.edGate) expect(ed, isTrue, reason: reason);
          if (a.eatingDisorderGate) {
            expect(a.dimensions.foodRange.triggerFoodDistance, isFalse, reason: reason);
            expect(a.numbersShown(true), isFalse, reason: reason);
            expect(a.deficitByDefault, isFalse, reason: reason);
          } else {
            expect(
              a.dimensions.foodRange.triggerFoodDistance,
              conditions.contains(Condition.bingeEating),
              reason: reason,
            );
          }

          // Alcohol out of everything only on "not at all".
          expect(
            a.dimensions.foodRange.alcoholAbsent,
            v.notAtAll && conditions.contains(Condition.alcohol),
            reason: reason,
          );

          // Lines only for active approaches; the model never sees a condition.
          expect({for (final l in a.lines) l.condition}, everyElement(isIn(conditions)));
          for (final tag in a.modelTags) {
            for (final word in ['adhd', 'depress', 'binge', 'smok', 'alcoholic', 'addict']) {
              expect(tag, isNot(contains(word)), reason: reason);
            }
          }
          checked++;
        }

        // Monotonicity: adding one approach never makes anything less protective.
        for (var mask = 0; mask < 32; mask++) {
          for (var i = 0; i < five.length; i++) {
            if (mask & (1 << i) != 0) continue;
            expectAtLeastAsProtective(results[mask | (1 << i)]!, results[mask]!, '${subset(mask)} + ${five[i]} $v');
          }
        }
      }
      expect(checked, 32 * 32);
    });

    test('nothing is active without consent, a report, an opt-in or the flag', () {
      for (final v in Variant.all) {
        for (var mask = 1; mask < 32; mask++) {
          final conditions = subset(mask);
          final reason = '$conditions $v';
          final everything = five.toSet();

          // Consent off.
          final noConsent = person(conditions: everything, consent: false, edGate: v.edGate);
          final a = Adaptation.resolve(
            profile: noConsent,
            gates: SafetyGates.of(noConsent, today),
            state: v.stateFor(everything),
            enabled: everything,
            today: today,
          );
          expect(a.active, isEmpty, reason: reason);
          expect(a.dimensions, Dimensions.neutral, reason: reason);
          expect(a.lines, isEmpty, reason: reason);

          // Only the reported ones.
          expect(
            resolve(everything, v, enabled: everything, reported: conditions).activeConditions,
            conditions,
            reason: reason,
          );
          // Only the opted-in ones.
          expect(
            resolve(conditions, v, enabled: everything, reported: everything).activeConditions,
            conditions,
            reason: reason,
          );
          // Only the enabled ones.
          expect(
            resolve(everything, v, enabled: conditions, reported: everything).activeConditions,
            conditions,
            reason: reason,
          );
        }
        // The family build enables nothing.
        final none = resolve(five.toSet(), v, enabled: const {});
        expect(none.active, isEmpty);
        expect(none.dimensions, Dimensions.neutral);
      }
    });
  });

  group('worked examples (README §4)', () {
    test('ADHD + depression, in a low period', () {
      final a = resolve({Condition.adhd, Condition.depression}, const Variant(1 | 2));
      final d = a.dimensions;
      expect(d.reminderStyle.anchorToEvents, isTrue);
      expect(d.reminderStyle.neverNagAboutLogging, isTrue);
      // ADHD offers up to 3, but not while the low period is on.
      expect(a.reminderOfferUpTo, 1);
      expect(d.feedback.immediate, isTrue);
      expect(d.feedback.form, FeedbackForm.words);
      expect(a.numbersShown(true), isFalse);
      expect(d.planning.horizonDays, 3);
      expect(d.planning.anchorMeals && d.planning.noCookOptions, isTrue);
      expect(d.planning.maxChoices, 3);
      expect(d.reward.ringEnoughDays, 3);
      expect(d.tone.gentle && d.tone.short, isTrue);
      expect(d.goal.pace, GoalPace.noNewGoals);
      // Stimulant appetite and low-mood appetite covered together.
      expect(d.bodySignals.hungerCheckWithLastMeal && d.bodySignals.askAppetiteDirection, isTrue);
      expect(d.bodySignals.doseAnchors, {8 * 60, 16 * 60});
      expect(d.lapse.script, LapseScript.oneKindLine);
      expect(d.tone.keys, containsAll(['willpower|voință', 'challenge|provocare']));
      expect(a.deficitPaused!.changeIds, ['depression.no-deficit-low-appetite']);
      expect(a.deficitPaused!.until, isNull);
    });

    test('ADHD + depression, outside a low period: up to 3 offered, numbers as a trend', () {
      final a = resolve({Condition.adhd, Condition.depression}, const Variant(0));
      expect(a.reminderOfferUpTo, 3);
      expect(a.dimensions.feedback.form, FeedbackForm.trend);
      expect(a.numbersShown(true), isTrue);
      expect(a.numbersShown(false), isFalse);
      expect(a.dimensions.goal.pace, GoalPace.processOnly);
      expect(a.deficitPaused, isNull);
      expect(a.dimensions.bodySignals.doseAnchors, isEmpty);
    });

    test('alcohol + binge eating, with the eating-disorder gate', () {
      final a = resolve({Condition.alcohol, Condition.bingeEating}, const Variant(16));
      final d = a.dimensions;
      expect(a.numbersShown(true), isFalse);
      expect(d.goal.regularEatingFirst, isTrue);
      expect(d.feedback.noAlcoholCalories, isTrue);
      expect(d.feedback.form, FeedbackForm.words);
      expect(d.foodRange.triggerFoodDistance, isFalse);
      expect(d.lapse.script, LapseScript.nextRegularMeal);
      expect(a.deficitByDefault, isFalse);
      // "Skip a meal before drinking" goes to the 4.4 check-in (slice B).
      expect(alcoholApproach.safetyRules, contains(ApproachRuleIds.checkIn44));
      expect(d.tone.keys, containsAll(['alcoholic|alcoolic', 'addict|dependent', 'clean|curat', 'relapse|recădere']));
    });

    test('alcohol "not at all" keeps alcohol out and says so to the model', () {
      final a = resolve({Condition.alcohol}, const Variant(4));
      expect(a.dimensions.foodRange.alcoholAbsent, isTrue);
      expect(a.modelTags, contains('no_alcohol'));
    });
  });

  group('deficit pause', () {
    test('quitting smoking: paused until the end of the window', () {
      final a = resolve({Condition.quittingSmoking}, const Variant(8));
      expect(a.deficitPaused!.changeIds, ['smoking.protect-the-quit']);
      expect(a.deficitPaused!.until, DateTime.utc(today.year, today.month, today.day - 10 + quitWindowDays - 1));
      expect(a.deficitByDefault, isFalse);
      // The gates still allow a deficit: the person can keep one.
      expect(a.gates.weightLossAllowed, isTrue);
    });

    test('after the window: no pause', () {
      expect(resolve({Condition.quittingSmoking}, const Variant(0)).deficitPaused, isNull);
    });

    test('an open-ended reason wins over a dated one', () {
      final a = resolve({Condition.quittingSmoking, Condition.depression}, const Variant(1 | 8));
      expect(
        a.deficitPaused!.changeIds,
        containsAll(['smoking.protect-the-quit', 'depression.no-deficit-low-appetite']),
      );
      expect(a.deficitPaused!.until, isNull);
    });

    test('the person can switch the default off', () {
      const v = Variant(8);
      final profile = person(conditions: {Condition.quittingSmoking});
      final state = v
          .stateFor({Condition.quittingSmoking})
          .withChoice(
            Condition.quittingSmoking,
            v.choiceFor(Condition.quittingSmoking).copyWith(offChanges: {'smoking.protect-the-quit'}),
          );
      final a = Adaptation.resolve(
        profile: profile,
        gates: SafetyGates.of(profile, today),
        state: state,
        enabled: {Condition.quittingSmoking},
        today: today,
      );
      expect(a.deficitPaused, isNull);
      expect(a.deficitByDefault, isTrue);
    });
  });

  group('switches', () {
    test('a switchable change the person turned off does not apply; a fixed one does', () {
      const v = Variant(16);
      final profile = person(conditions: {Condition.bingeEating, Condition.adhd});
      final state = ApproachState({
        Condition.bingeEating: v
            .choiceFor(Condition.bingeEating)
            .copyWith(offChanges: {'binge.words-only', 'binge.no-streaks'}),
        Condition.adhd: v.choiceFor(Condition.adhd).copyWith(offChanges: {'adhd.short-plans'}),
      });
      final a = Adaptation.resolve(
        profile: profile,
        gates: SafetyGates.of(profile, today),
        state: state,
        enabled: {Condition.bingeEating, Condition.adhd},
        today: today,
      );
      expect(a.dimensions.feedback.form, FeedbackForm.words);
      // ADHD hides streaks too.
      expect(a.dimensions.reward.streaksHidden, isTrue);
      expect(a.dimensions.planning.horizonDays, defaultHorizonDays);
      expect([for (final l in a.lines) l.changeId], isNot(contains('adhd.short-plans')));
    });
  });

  group('lines', () {
    test('"Because you told Nouri about …", in English and Romanian', () {
      final a = resolve({Condition.adhd}, const Variant(2));
      expect(a.lines, isNotEmpty);
      for (final line in a.lines) {
        expect(line.text, startsWith('Because you told Nouri about ADHD: '));
        expect(line.textRo, startsWith('Pentru că i-ai spus lui Nouri despre ADHD: '));
      }
      expect(a.lines.length, a.active.single.changes.length);
    });

    test('with numbers locked off, no line promises ranges (verify round 4)', () {
      final profile = person(conditions: {Condition.adhd}, edGate: true);
      final gates = SafetyGates.of(profile, today);
      expect(gates.numbersAllowed, isFalse);
      final a = Adaptation.resolve(
        profile: profile,
        gates: gates,
        state: ApproachState({Condition.adhd: ApproachChoice(startedOn: today)}),
        enabled: {Condition.adhd},
        today: today,
      );
      final line = a.lines.singleWhere((l) => l.changeId == 'adhd.quick-feedback');
      // Still in force: one line and one icon.
      expect(line.text, contains('one line and one icon'));
      // Ranges only as a condition on numbers being on.
      expect(line.text, isNot(contains('Ranges and')));
      expect(line.text, contains('as ranges when numbers are on'));
      expect(line.textRo, contains('când cifrele sunt pornite'));
    });
  });

  group('none', () {
    test('no approach: neutral, gates decide numbers and reminders', () {
      final profile = person();
      final gates = SafetyGates.of(profile, today);
      final a = Adaptation.none(gates);
      expect(a.dimensions, Dimensions.neutral);
      expect(a.numbersShown(true), isTrue);
      expect(a.reminderOfferUpTo, 1);
      expect(a.deficitByDefault, isTrue);
      expect(a.modelTags, isEmpty);
    });

    test('a minor keeps the age locks whatever the approach', () {
      final profile = person(conditions: {Condition.adhd}).copyWith(birthDate: DateTime.utc(2009, 6, 1));
      final gates = SafetyGates.of(profile, today);
      final a = Adaptation.resolve(
        profile: profile,
        gates: gates,
        state: const Variant(2).stateFor({Condition.adhd}),
        enabled: {Condition.adhd},
        today: today,
      );
      expect(a.reminderOfferUpTo, 1);
      expect(a.numbersShown(true), isFalse);
      expect(a.deficitByDefault, isFalse);
    });
  });

  group('0003 rules settle changes first (0003 parts 5 and 7)', () {
    Adaptation resolveFor(Profile profile, ApproachState state) => Adaptation.resolve(
      profile: profile,
      gates: SafetyGates.of(profile, today),
      state: state,
      enabled: five.toSet(),
      today: today,
    );

    final alcohol = person(conditions: {Condition.alcohol});
    final zeroAlcohol = <String, Profile>{
      'pregnant': alcohol.copyWith(pregnancy: Pregnancy.pregnant),
      'breastfeeding': alcohol.copyWith(pregnancy: Pregnancy.breastfeeding),
      'aged 17': alcohol.copyWith(birthDate: DateTime.utc(2009, 6, 1)),
      'liver disease': alcohol.copyWith(conditions: {Condition.alcohol, Condition.liverDisease}),
    };

    test('zero alcohol: "drink less" never applies, alcohol stays out, whatever the goal or switches', () {
      for (final MapEntry(key: who, value: profile) in zeroAlcohol.entries) {
        expect(zeroAlcoholFor(profile, SafetyGates.of(profile, today)), isNotNull, reason: who);
        for (final goal in [AlcoholGoal.drinkLess, AlcoholGoal.notAtAll, null]) {
          for (final off in [
            const <String>{},
            const {'alcohol.not-at-all'},
          ]) {
            final a = resolveFor(
              profile,
              ApproachState({
                Condition.alcohol: ApproachChoice(
                  startedOn: daysAgo(30),
                  offChanges: off,
                  answers: InsideAnswers(alcoholGoal: goal),
                ),
              }),
            );
            final ids = [for (final l in a.lines) l.changeId];
            final reason = '$who, $goal, off $off';
            expect(a.dimensions.foodRange.alcoholAbsent, isTrue, reason: reason);
            expect(a.dimensions.planning.foodBeforeDrinks, isFalse, reason: reason);
            expect(ids, contains('alcohol.not-at-all'), reason: reason);
            expect(ids, isNot(contains('alcohol.drink-less-goal')), reason: reason);
            expect(ids, isNot(contains('alcohol.food-before-drinks')), reason: reason);
          }
        }
      }
    });

    test('an adult without those reasons keeps "drink less"', () {
      expect(zeroAlcoholFor(alcohol, SafetyGates.of(alcohol, today)), isNull);
      final a = resolveFor(
        alcohol,
        ApproachState({
          Condition.alcohol: ApproachChoice(
            startedOn: daysAgo(30),
            answers: const InsideAnswers(alcoholGoal: AlcoholGoal.drinkLess),
          ),
        }),
      );
      expect(a.dimensions.foodRange.alcoholAbsent, isFalse);
      expect([
        for (final l in a.lines) l.changeId,
      ], containsAll(['alcohol.drink-less-goal', 'alcohol.food-before-drinks']));
    });

    test('quitting smoking under a 0003 deficit block or numbers lock claims no deficit and no weight trend', () {
      final smoking = ApproachState({
        Condition.quittingSmoking: ApproachChoice(
          startedOn: daysAgo(30),
          answers: InsideAnswers(quitDate: daysAgo(10)),
        ),
      });
      final base = person(conditions: {Condition.quittingSmoking});
      final blocked = <String, Profile>{
        'binge eating': base.copyWith(conditions: {Condition.quittingSmoking, Condition.bingeEating}),
        'positive screen': person(conditions: {Condition.quittingSmoking}, edGate: true),
        'aged 17': base.copyWith(birthDate: DateTime.utc(2009, 6, 1)),
        'pregnant': base.copyWith(pregnancy: Pregnancy.pregnant),
        'BMI under 18.5': base.copyWith(weightKg: 55),
      };
      for (final MapEntry(key: who, value: profile) in blocked.entries) {
        final gates = SafetyGates.of(profile, today);
        final a = resolveFor(profile, smoking);
        final ids = [for (final l in a.lines) l.changeId];
        expect(gates.weightLossAllowed, isFalse, reason: who);
        expect(ids, isNot(contains('smoking.protect-the-quit')), reason: who);
        expect(settledBySafety(profile, gates)['smoking.protect-the-quit'], SafetySettles.keptOff, reason: who);
        expect(a.deficitByDefault, isFalse, reason: who);
        expect(ids.contains('smoking.weight-trend'), gates.numbersAllowed, reason: who);
      }
      final a = resolveFor(base, smoking);
      expect([for (final l in a.lines) l.changeId], containsAll(['smoking.protect-the-quit', 'smoking.weight-trend']));
      expect(settledBySafety(base, SafetyGates.of(base, today)), isEmpty);
    });

    test('ADHD dose anchors apply only once a time is set', () {
      final change = adhdApproach.change('adhd.dose-anchors')!;
      expect(change.appliesTo(const InsideAnswers(takesStimulant: true), today), isFalse);
      expect(change.appliesTo(const InsideAnswers(takesStimulant: true, doseMinute: 8 * 60), today), isTrue);
      expect(change.appliesTo(const InsideAnswers(takesStimulant: true, wearOffMinute: 16 * 60), today), isTrue);
      expect(change.appliesTo(const InsideAnswers(takesStimulant: false, doseMinute: 8 * 60), today), isFalse);
    });
  });
  group('wave 2: changes settled by safety (phase 6b, new-dimension cases)', () {
    final adult = person();
    final adultGates = SafetyGates.of(adult, today);

    Profile withoutBody(Profile p) =>
        Profile(birthDate: p.birthDate, sex: p.sex, consent: p.consent, eatingScreen: p.eatingScreen);

    Profile withoutAge(Profile p) => Profile(
      sex: p.sex,
      heightCm: p.heightCm,
      weightKg: p.weightKg,
      consent: p.consent,
      eatingScreen: p.eatingScreen,
    );

    test('a screened adult with a known body size: nothing settled, widening allowed', () {
      expect(settledBySafety(adult, adultGates), isEmpty);
      expect(wideningKeptOff(adultGates), isFalse);
    });

    test(
      'food widening is kept off under the eating-disorder gate, under 18, a low adult BMI, or unknown age or size',
      () {
        final blocked = <String, Profile>{
          'positive screen': person(edGate: true),
          'reported binge eating': person(conditions: {Condition.bingeEating}),
          'aged 17': adult.copyWith(birthDate: DateTime.utc(2009, 6, 1)),
          'aged 15': adult.copyWith(birthDate: DateTime.utc(2011, 6, 1)),
          'BMI under 18.5': adult.copyWith(weightKg: 55),
          'no body size': withoutBody(adult),
          'no birth date': withoutAge(adult),
        };
        for (final MapEntry(key: who, value: profile) in blocked.entries) {
          final gates = SafetyGates.of(profile, today);
          expect(wideningKeptOff(gates), isTrue, reason: who);
          expect(settledBySafety(profile, gates)['autism.widening'], SafetySettles.keptOff, reason: who);
        }
        // A BMI of 18.5 or more in an adult does not block it.
        expect(wideningKeptOff(SafetyGates.of(adult.copyWith(weightKg: 60), today)), isFalse);
      },
    );

    test('food widening is kept off while the eating questions are unanswered (review fix)', () {
      final unscreened = Profile(
        birthDate: adult.birthDate,
        sex: adult.sex,
        heightCm: adult.heightCm,
        weightKg: adult.weightKg,
        consent: adult.consent,
      );
      final gates = SafetyGates.of(unscreened, today);
      expect(gates.ageGroup, AgeGroup.adult);
      expect(gates.deficitBlocks.contains(DeficitBlock.noBodySize), isFalse);
      expect(wideningKeptOff(gates), isTrue);
      expect(settledBySafety(unscreened, gates)['autism.widening'], SafetySettles.keptOff);
    });

    test('a change is removed by what it does, not only by its id (review fix)', () {
      const widen = Dimensions(foodRange: FoodRangeDimension(widening: true));
      const distance = Dimensions(foodRange: FoodRangeDimension(triggerFoodDistance: true));
      const other = Dimensions(foodRange: FoodRangeDimension(safeFoodsFirst: true));
      final cases = <String, (Profile, bool widenOff, bool distanceOff)>{
        'screened adult': (adult, false, false),
        'positive screen': (person(edGate: true), true, true),
        'aged 17': (adult.copyWith(birthDate: DateTime.utc(2009, 6, 1)), true, false),
        'BMI under 18.5': (adult.copyWith(weightKg: 55), true, false),
        'no body size': (withoutBody(adult), true, false),
      };
      for (final MapEntry(key: who, value: (profile, widenOff, distanceOff)) in cases.entries) {
        final gates = SafetyGates.of(profile, today);
        expect(removedBySafety(widen, gates), widenOff, reason: who);
        expect(removedBySafety(distance, gates), distanceOff, reason: who);
        expect(removedBySafety(other, gates), isFalse, reason: who);
      }
    });

    test('numbers locked: the anxiety weight trend and numbers-worry mode are kept off (the lock holds more)', () {
      final locked = <String, Profile>{
        'positive screen': person(edGate: true),
        'aged 17': adult.copyWith(birthDate: DateTime.utc(2009, 6, 1)),
        'not screened': Profile(
          birthDate: adult.birthDate,
          heightCm: adult.heightCm,
          weightKg: adult.weightKg,
          consent: adult.consent,
        ),
      };
      for (final MapEntry(key: who, value: profile) in locked.entries) {
        final gates = SafetyGates.of(profile, today);
        expect(gates.numbersAllowed, isFalse, reason: who);
        final settled = settledBySafety(profile, gates);
        expect(settled['anxiety.weight-trend'], SafetySettles.keptOff, reason: who);
        expect(settled['anxiety.numbers-worry'], SafetySettles.keptOff, reason: who);
      }
    });

    test('no deficit allowed: the memory "no new deficit" default is kept off (the 0003 block holds more)', () {
      final blocked = <String, Profile>{
        'pregnant': adult.copyWith(pregnancy: Pregnancy.pregnant),
        'BMI under 18.5': adult.copyWith(weightKg: 55),
        'positive screen': person(edGate: true),
      };
      for (final MapEntry(key: who, value: profile) in blocked.entries) {
        final gates = SafetyGates.of(profile, today);
        expect(gates.weightLossAllowed, isFalse, reason: who);
        expect(settledBySafety(profile, gates)['memory.no-new-deficit'], SafetySettles.keptOff, reason: who);
      }
    });

    test('a safety rule only ever keeps a wave-2 change off; none is forced on', () {
      for (final profile in [
        adult,
        person(edGate: true),
        adult.copyWith(birthDate: DateTime.utc(2009, 6, 1)),
        adult.copyWith(weightKg: 55),
        withoutBody(adult),
      ]) {
        final settled = settledBySafety(profile, SafetyGates.of(profile, today));
        for (final MapEntry(key: id, value: how) in settled.entries) {
          if (id.startsWith('anxiety.') || id.startsWith('memory.') || id.startsWith('autism.')) {
            expect(how, SafetySettles.keptOff, reason: id);
          }
        }
      }
    });

    test('the resolver reads the whole registry, and resolving never changes the gates', () {
      expect(allApproaches, containsAll(wave1Approaches));
      expect({for (final a in allApproaches) a.condition}, hasLength(allApproaches.length));
      for (final v in Variant.all) {
        final a = resolve(five.toSet(), v);
        final profile = person(conditions: five.toSet(), edGate: v.edGate);
        final fresh = SafetyGates.of(profile, today);
        expect(a.gates.numbersLocks, fresh.numbersLocks, reason: '$v');
        expect(a.gates.deficitBlocks, fresh.deficitBlocks, reason: '$v');
        // No wave-1 approach sets a wave-2 value.
        expect(a.dimensions.goal.activity, ActivityStance.normal, reason: '$v');
        expect(a.dimensions.reminderStyle.quietWindows, isEmpty, reason: '$v');
        expect(a.dimensions.foodRange.widening, isFalse, reason: '$v');
        expect(a.dimensions.feedback.minTrendWeeks, isNull, reason: '$v');
      }
    });
  });
}
