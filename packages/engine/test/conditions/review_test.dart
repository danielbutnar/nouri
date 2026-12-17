// Invariants added in the independent review of the slice A framework.
// They widen the exhaustive test in adaptation_test.dart: more answer
// values (unanswered, future, lapsed, out of range), random switch choices,
// three ages, and every flag of every dimension, not only the protective
// ones.
import 'dart:io';
import 'dart:math';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 16);

DateTime day(int offset) => DateTime.utc(today.year, today.month, today.day + offset);

const five = [
  Condition.adhd,
  Condition.depression,
  Condition.alcohol,
  Condition.bingeEating,
  Condition.quittingSmoking,
];

Set<Condition> subset(int mask) => {
  for (var i = 0; i < five.length; i++)
    if (mask & (1 << i) != 0) five[i],
};

/// research/, from packages/engine (where `dart test` runs).
final research = Directory('../../research');

/// Every short tag the model may see (0015 decision 7). A closed list, so a new tag
/// that names a condition cannot slip in unnoticed.
const allowedTags = {
  'process_goals',
  'steady_goals',
  'no_new_goals',
  'regular_eating_first',
  'no_new_deficit',
  'short_plans',
  'few_choices',
  'no_cook',
  'anchor_meals',
  'words_only',
  'trend_only',
  'no_norms',
  'no_alcohol_calories',
  'no_streaks',
  'lapse_planDidNotFit',
  'lapse_lapseNotRelapse',
  'lapse_oneKindLine',
  'lapse_nextRegularMeal',
  'short',
  'gentle',
  'literal',
  'no_exclamation',
  'no_willpower',
  'one_idea',
  'ask_last_meal',
  'no_alcohol',
};

/// Every or-combined flag, by name. Adding an approach may only add flags.
/// Trigger-food distance is left out: the eating-disorder gate removes it.
Map<String, bool> flags(Dimensions d) => {
  'regularEatingFirst': d.goal.regularEatingFirst,
  'deficitPausedByDefault': d.goal.deficitPausedByDefault,
  'anchorMeals': d.planning.anchorMeals,
  'standingShoppingList': d.planning.standingShoppingList,
  'noEnergyMeal': d.planning.noEnergyMeal,
  'noCookOptions': d.planning.noCookOptions,
  'predictableWeek': d.planning.predictableWeek,
  'foodBeforeDrinks': d.planning.foodBeforeDrinks,
  'anchorToEvents': d.reminderStyle.anchorToEvents,
  'fixedTimes': d.reminderStyle.fixedTimes,
  'bestTimeOfDay': d.reminderStyle.bestTimeOfDay,
  'beforeNamedEvent': d.reminderStyle.beforeNamedEvent,
  'neverRelativeDelay': d.reminderStyle.neverRelativeDelay,
  'noRepeats': d.reminderStyle.noRepeats,
  'neverLateAtNight': d.reminderStyle.neverLateAtNight,
  'neverNagAboutLogging': d.reminderStyle.neverNagAboutLogging,
  'lowPeriod': d.reminderCount.lowPeriod,
  'immediate': d.feedback.immediate,
  'noNorms': d.feedback.noNorms,
  'noAlcoholCalories': d.feedback.noAlcoholCalories,
  'oneLineOneIcon': d.feedback.oneLineOneIcon,
  'streaksHidden': d.reward.streaksHidden,
  'noResettingCounters': d.reward.noResettingCounters,
  'noBadges': d.reward.noBadges,
  'short': d.tone.short,
  'gentle': d.tone.gentle,
  'literal': d.tone.literal,
  'noExclamation': d.tone.noExclamation,
  'noWillpowerLanguage': d.tone.noWillpowerLanguage,
  'oneIdeaPerMessage': d.tone.oneIdeaPerMessage,
  'hungerCheckWithLastMeal': d.bodySignals.hungerCheckWithLastMeal,
  'askAppetiteDirection': d.bodySignals.askAppetiteDirection,
  'alcoholAbsent': d.foodRange.alcoholAbsent,
};

/// [a]'s dimensions with a 0003 deficit block counted as the deficit pause
/// it replaces (settledBySafety; as in adaptation_test.dart).
Dimensions withGateBlocks(Adaptation a) => a.gates.weightLossAllowed
    ? a.dimensions
    : Dimensions.combine([
        a.dimensions,
        const Dimensions(goal: GoalDimension(deficitPausedByDefault: true)),
      ], eatingDisorderGate: a.eatingDisorderGate);

/// [more] keeps everything [fewer] has, on every dimension.
/// [deficitBlocked]: a 0003 deficit block holds in [more], so the
/// quit-window pause it replaces is not needed.
void expectSuperset(Dimensions more, Dimensions fewer, String reason, {bool deficitBlocked = false}) {
  final m = flags(more);
  for (final e in flags(fewer).entries) {
    if (e.value) expect(m[e.key], isTrue, reason: '$reason: ${e.key}');
  }
  expect(more.goal.pace.index, greaterThanOrEqualTo(fewer.goal.pace.index), reason: '$reason: pace');
  expect(more.feedback.form.index, greaterThanOrEqualTo(fewer.feedback.form.index), reason: '$reason: form');
  expect(more.lapse.script.index, greaterThanOrEqualTo(fewer.lapse.script.index), reason: '$reason: lapse');
  expect(more.planning.horizonDays, lessThanOrEqualTo(fewer.planning.horizonDays), reason: '$reason: horizon');
  expect(more.planning.maxChoices ?? 99, lessThanOrEqualTo(fewer.planning.maxChoices ?? 99), reason: reason);
  expect(more.reward.ringEnoughDays ?? 7, lessThanOrEqualTo(fewer.reward.ringEnoughDays ?? 7), reason: reason);
  expect(more.tone.keys, containsAll(fewer.tone.keys), reason: '$reason: banned words');
  expect(more.bodySignals.doseAnchors, containsAll(fewer.bodySignals.doseAnchors), reason: '$reason: anchors');
  if (fewer.bodySignals.quitWindowEnds case final end? when !deficitBlocked) {
    expect(more.bodySignals.quitWindowEnds, isNotNull, reason: '$reason: quit window');
    expect(more.bodySignals.quitWindowEnds!.isBefore(end), isFalse, reason: '$reason: quit window');
  }
}

/// One random person: answers from wide value sets, random switches, an
/// age and an eating screen.
class Sample {
  Sample(Random r)
    : answers = InsideAnswers(
        takesStimulant: _pick(r, [null, true, false]),
        doseMinute: _pick(r, [null, 7 * 60, 0, 24 * 60 - 1, -5, 5000]),
        wearOffMinute: _pick(r, [null, 15 * 60, 24 * 60]),
        wantsUpToThree: _pick(r, [null, true, false]),
        appetite: _pick(r, [null, ...Appetite.values]),
        lowPeriodSince: _pick(r, [null, day(-2), day(-8), day(-20), day(3)]),
        lowPeriodConfirmedOn: _pick(r, [null, day(-1), day(-10), day(-30)]),
        alcoholGoal: _pick(r, [null, ...AlcoholGoal.values]),
        clinicianHelping: _pick(r, [null, true, false]),
        quitDate: _pick(r, [null, day(-10), day(-90), day(-91), day(-200), day(30)]),
      ),
      edScreen = r.nextBool(),
      birthDate = _pick(r, [DateTime.utc(1990, 5, 1), DateTime.utc(2009, 6, 1), DateTime.utc(1950, 1, 1)])!,
      off = {
        for (final a in wave1Approaches)
          for (final c in a.changes)
            if (r.nextInt(4) == 0) c.id,
      },
      on = {
        for (final a in wave1Approaches)
          for (final c in a.changes)
            if (r.nextBool()) c.id,
      };

  final InsideAnswers answers;
  final bool edScreen;
  final DateTime birthDate;
  final Set<String> off;
  final Set<String> on;

  static T? _pick<T>(Random r, List<T?> values) => values[r.nextInt(values.length)];

  Profile profile(Set<Condition> conditions) => Profile(
    birthDate: birthDate,
    sex: Sex.female,
    heightCm: 170,
    weightKg: 75,
    consent: const Consent(body: true, conditionsAndMedicines: true),
    conditions: conditions,
    eatingScreen: EatingScreen(
      takenOn: today,
      positive: edScreen,
      history: EatingDisorderHistory.no,
      restrictsForOtherReasons: false,
    ),
  );

  ApproachState state(Set<Condition> conditions) => ApproachState({
    for (final c in conditions)
      c: ApproachChoice(startedOn: day(-30), offChanges: off, onChanges: on, answers: answers),
  });

  Adaptation resolve(Set<Condition> conditions) {
    final p = profile(conditions);
    return Adaptation.resolve(
      profile: p,
      gates: SafetyGates.of(p, today),
      state: state(conditions),
      enabled: conditions,
      today: today,
    );
  }

  @override
  String toString() => 'answers=${answers.toJson()} ed=$edScreen born=${birthDate.year} off=$off on=$on';
}

void main() {
  group('random sweep: 1,500 people x every subset of the five approaches', () {
    test('no throw; every flag only grows; gates rule; the ED gate overrides; tags stay generic', () {
      final r = Random(20261216);
      var resolves = 0;
      for (var n = 0; n < 1500; n++) {
        final s = Sample(r);
        final results = <int, Adaptation>{};
        for (var mask = 0; mask < 32; mask++) {
          final conditions = subset(mask);
          final reason = '$conditions $s';
          final p = s.profile(conditions);
          final gates = SafetyGates.of(p, today);
          late Adaptation a;
          expect(() => a = s.resolve(conditions), returnsNormally, reason: reason);
          results[mask] = a;
          resolves++;

          expect(a.activeConditions, conditions, reason: reason);
          expect(a.dimensions.isAtLeastAsProtectiveAs(Dimensions.neutral), isTrue, reason: reason);
          expectSuperset(a.dimensions, Dimensions.neutral, reason);

          // The gates decide first, every time.
          if (!gates.numbersShown(true)) expect(a.numbersShown(true), isFalse, reason: reason);
          if (!gates.weightLossAllowed) expect(a.deficitByDefault, isFalse, reason: reason);
          expect(a.reminderOfferUpTo, inInclusiveRange(0, gates.maxReminders), reason: reason);
          expect(a.numbersShown(false), isFalse, reason: reason);

          // No offer above 1 in a low period.
          if (conditions.contains(Condition.depression) && s.answers.lowPeriodActive(today)) {
            expect(a.reminderOfferUpTo, lessThanOrEqualTo(1), reason: reason);
          }
          // Up to 3 only on an explicit yes.
          if (s.answers.wantsUpToThree != true) expect(a.reminderOfferUpTo, 1, reason: reason);

          // The eating-disorder gate takes trigger-food distance away, from
          // the values and from what the screen lists.
          if (a.eatingDisorderGate) {
            expect(a.dimensions.foodRange.triggerFoodDistance, isFalse, reason: reason);
            expect(a.numbersShown(true), isFalse, reason: reason);
            for (final active in a.active) {
              for (final c in active.changes) {
                expect(c.effectFor(active.choice.answers).foodRange.triggerFoodDistance, isFalse, reason: reason);
              }
            }
          }
          // A reported binge-eating disorder always brings the gate.
          if (conditions.contains(Condition.bingeEating)) expect(a.eatingDisorderGate, isTrue, reason: reason);

          // Every active change is on for the person and applies today, or
          // a 0003 rule holds it on; one a 0003 rule keeps off never
          // applies; a fixed change that applies is never missing.
          final settled = settledBySafety(p, gates);
          for (final active in a.active) {
            final ids = {for (final c in active.changes) c.id};
            for (final c in active.approach.changes) {
              final applies = c.appliesTo(active.choice.answers, today);
              if (settled[c.id] == SafetySettles.keptOn) {
                expect(ids, contains(c.id), reason: '$reason ${c.id}');
              } else if (settled[c.id] == SafetySettles.keptOff) {
                expect(ids, isNot(contains(c.id)), reason: '$reason ${c.id}');
              } else if (ids.contains(c.id)) {
                expect(c.isOnFor(active.choice) && applies, isTrue, reason: '$reason ${c.id}');
              } else if (!c.switchable && applies) {
                fail('fixed change ${c.id} missing: $reason');
              }
            }
          }

          // Zero alcohol (0003 part 5): alcohol stays out of everything.
          if (conditions.contains(Condition.alcohol) && zeroAlcoholFor(p, gates) != null) {
            expect(a.dimensions.foodRange.alcoholAbsent, isTrue, reason: reason);
            expect(a.dimensions.planning.foodBeforeDrinks, isFalse, reason: reason);
          }

          // One line per applied change, each naming what the person told Nouri.
          expect(a.lines.length, a.active.fold<int>(0, (n, x) => n + x.changes.length), reason: reason);
          for (final line in a.lines) {
            expect(conditions, contains(line.condition), reason: reason);
            expect(line.text, startsWith('Because you told Nouri about '), reason: reason);
            expect(line.textRo, startsWith('Pentru că i-ai spus lui Nouri despre '), reason: reason);
          }

          // The model sees only generic tags.
          expect(allowedTags, containsAll(a.modelTags), reason: reason);
        }
        for (var mask = 0; mask < 32; mask++) {
          for (var i = 0; i < five.length; i++) {
            if (mask & (1 << i) != 0) continue;
            final more = results[mask | (1 << i)]!;
            final fewer = results[mask]!;
            final reason = '${subset(mask)} + ${five[i]} $s';
            // A 0003 deficit block counts as the pause it replaces.
            final moreHeld = withGateBlocks(more);
            expectSuperset(moreHeld, fewer.dimensions, reason, deficitBlocked: !more.gates.weightLossAllowed);
            expect(moreHeld.isAtLeastAsProtectiveAs(fewer.dimensions), isTrue, reason: reason);
            if (fewer.deficitPaused != null) {
              expect(more.deficitPaused != null || !more.gates.weightLossAllowed, isTrue, reason: reason);
            }
            if (!fewer.deficitByDefault) expect(more.deficitByDefault, isFalse, reason: reason);
            if (more.numbersShown(true)) expect(fewer.numbersShown(true), isTrue, reason: reason);
          }
        }
      }
      expect(resolves, 1500 * 32);
    });
  });

  group('eating-disorder gate', () {
    test('a switched-on trigger-food distance is not listed while the gate applies', () {
      final p = Profile(
        birthDate: DateTime.utc(1990, 5, 1),
        sex: Sex.male,
        heightCm: 180,
        weightKg: 80,
        consent: const Consent(body: true, conditionsAndMedicines: true),
        conditions: const {Condition.bingeEating},
        eatingScreen: EatingScreen(
          takenOn: today,
          positive: false,
          history: EatingDisorderHistory.no,
          restrictsForOtherReasons: false,
        ),
      );
      final a = Adaptation.resolve(
        profile: p,
        gates: SafetyGates.of(p, today),
        state: ApproachState({
          Condition.bingeEating: ApproachChoice(startedOn: today, onChanges: const {'binge.trigger-food-distance'}),
        }),
        enabled: const {Condition.bingeEating},
        today: today,
      );
      expect(a.eatingDisorderGate, isTrue);
      expect([for (final l in a.lines) l.changeId], isNot(contains('binge.trigger-food-distance')));
      expect([for (final c in a.active.single.changes) c.id], isNot(contains('binge.trigger-food-distance')));
      expect(a.dimensions.foodRange.triggerFoodDistance, isFalse);
      // The gate's own protections hold.
      expect(a.numbersShown(true), isFalse);
      expect(a.deficitByDefault, isFalse);
      expect(a.reminderOfferUpTo, 1);
    });
  });

  group('changes found in review', () {
    test('"up to 3" is offered only on an explicit yes', () {
      final change = adhdApproach.change('adhd.up-to-three')!;
      expect(change.appliesTo(InsideAnswers.none, today), isFalse);
      expect(change.appliesTo(const InsideAnswers(wantsUpToThree: false), today), isFalse);
      expect(change.appliesTo(const InsideAnswers(wantsUpToThree: true), today), isTrue);
    });

    test('"food before drinks" has its own planning flag, not the no-energy meal', () {
      final effect = alcoholApproach.change('alcohol.food-before-drinks')!.effect;
      expect(effect.planning.foodBeforeDrinks, isTrue);
      expect(effect.planning.noEnergyMeal, isFalse);
      expect(
        PlanningDimension.combine(const [PlanningDimension(foodBeforeDrinks: true), PlanningDimension.neutral]),
        const PlanningDimension(foodBeforeDrinks: true),
      );
      expect(const PlanningDimension(foodBeforeDrinks: true), isNot(PlanningDimension.neutral));
    });

    test('the depression reminder change does not promise a count D4 can raise', () {
      final c = depressionApproach.change('depression.best-time')!;
      expect(c.dimension, DimensionKind.reminderStyle);
      expect(c.summary.toLowerCase(), isNot(contains('one reminder')));
      expect(c.summaryRo.toLowerCase(), isNot(contains('un memento')));
    });

    test('a "still" dated before the start never shortens a low period', () {
      final a = InsideAnswers(lowPeriodSince: day(-3), lowPeriodConfirmedOn: day(-20));
      expect(a.lowPeriodActive(today), isTrue);
      expect(a.lowPeriodStillDue(today), isFalse);
      expect(a.lowPeriodLapsed(today), isFalse);
      expect(a.lowPeriodActive(day(10)), isTrue);
      expect(a.lowPeriodActive(day(11)), isFalse);
    });

    test('a low period that starts in the future is not on yet', () {
      final a = InsideAnswers(lowPeriodSince: day(3));
      expect(a.lowPeriodActive(today), isFalse);
      expect(a.lowPeriodStillDue(today), isFalse);
      expect(a.lowPeriodLapsed(today), isFalse);
    });
  });

  group('safety rule ids', () {
    // All eleven since phase 6b (the safety slice adds the wave-2 rule ids
    // and readiness entries; approaches_test.dart checks the same contract).
    test('each approach names exactly the rules the readiness registry holds it to', () {
      expect(safetyRuleIds.toSet(), SafetyRuleIds.all.toSet());
      for (final a in allApproaches) {
        expect(a.safetyRules.toSet(), approachSafetyRules[a.condition]?.toSet(), reason: a.condition.name);
      }
      expect(approachSafetyRules.keys.toSet(), {for (final a in allApproaches) a.condition});
    });

    test('no approach is in the family build', () {
      for (final a in allApproaches) {
        expect(familyBuildApproaches, isNot(contains(a.condition)));
      }
    });
  });

  group('evidence references', () {
    final all = [
      for (final a in wave1Approaches) ...a.evidence,
      for (final a in wave1Approaches)
        for (final c in a.changes) ...c.evidence,
    ];

    test('every bracketed reference is in the cited file', () {
      for (final e in all) {
        final text = File('${research.path}/${e.file}').readAsStringSync();
        for (final m in RegExp(r'\[[A-Z]\d+[a-z]?\]').allMatches(e.ref)) {
          expect(text, contains(m.group(0)), reason: '$e');
        }
      }
    });

    test('every finding, solution or section named is a heading in the cited file', () {
      for (final e in all) {
        final text = File('${research.path}/${e.file}').readAsStringSync();
        for (final m in RegExp(r'\b([FSP]\d+)\b').allMatches(e.ref)) {
          expect(text, contains('### ${m.group(1)}.'), reason: '$e');
        }
        if (RegExp(r'§(\d+(?:\.\d+)?)').firstMatch(e.ref) case final m?) {
          final section = m.group(1)!;
          expect(text, matches(RegExp('^#{2,3} ${RegExp.escape(section)}[. ]', multiLine: true)), reason: '$e');
          // A named part after the section number ("§3 Planning load").
          final part = e.ref.substring(m.end).trim();
          if (part.isNotEmpty && !part.startsWith('D')) expect(text, contains(part), reason: '$e');
        }
        // A named row of a table ("Planning load row").
        if (e.ref.endsWith(' row')) {
          expect(text, contains('**${e.ref.substring(0, e.ref.length - 4)}**'), reason: '$e');
        }
      }
    });

    test('grade C notes say "design choice" when the source is silent', () {
      for (final a in wave1Approaches) {
        for (final c in a.changes) {
          for (final e in c.evidence) {
            if (e.note.contains('design choice')) expect(e.grade, Grade.c, reason: c.id);
          }
        }
      }
    });
  });
}
