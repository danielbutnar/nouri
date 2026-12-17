// Wave 2 of the condition approaches behind the NOURI_CONDITIONS flag
// (docs/phases/phase-6b-conditions-design.md, slice D): the flag with all
// 11 names, each new inside-question control, the "Low energy today" copy,
// the autism label, the sleep window reaching reminders only with the
// flag, the consent screen's withdrawal words, and consent x safety:
// withdrawing, unticking, one-tap off and delete-all leave no wave-2
// answer stored.

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/conditions/conditions_copy.dart';
import 'package:nouri/features/conditions/conditions_flags.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_copy.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/onboarding/steps/about_steps.dart' show consentWithdrawApproaches;
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/router.dart';

import '../../support/seed.dart';

import 'conditions_support.dart';

/// Every wave-2 answer given, with words and ids a storage scan can find.
final everyAnswer = InsideAnswers.limited(
  lowPeriodSince: today,
  wantsUpToThree: true,
  numbersFeel: NumbersFeel.makeWorried,
  possibleCausesWhen: PossibleCausesWhen.whenIAsk,
  wantsFixedMealTimes: true,
  safeFoods: const ['tuna', 'banana'],
  sensoryAvoid: const {SensoryAvoid.textures, SensoryAvoid.foodsTouching},
  wantsWidening: true,
  sleepStartMinute: 23 * 60,
  sleepEndMinute: 7 * 60,
  painOrFatigue: PainOrFatigue.both,
  ownActivityLevel: 'two short walks a day',
  activityLevelByClinician: true,
);

/// Every wave-2 approach chosen, with every answer.
ApproachState everyWave2Choice() => ApproachState({
  for (final c in allWave2)
    c: ApproachChoice(
      startedOn: today,
      onChanges: const {'autism.widening', 'insomnia.more-sleep-goal'},
      answers: everyAnswer,
    ),
});

/// What a storage scan looks for: every wave-2 answer key and every value
/// the person gave.
const wave2Traces = [
  'numbersFeel',
  'possibleCausesWhen',
  'wantsFixedMealTimes',
  'safeFoods',
  'sensoryAvoid',
  'wantsWidening',
  'sleepStartMinute',
  'sleepEndMinute',
  'painOrFatigue',
  'ownActivityLevel',
  'activityLevelByClinician',
  'lowPeriodSince',
  'tuna',
  'banana',
  'two short walks',
  'makeWorried',
  'whenIAsk',
  'foodsTouching',
];

/// Every trace of a wave-2 answer still in [store], with the record it is in.
List<String> tracesIn(MemoryUserDataRepository store) => [
  for (final MapEntry(key: key, value: text) in store.documents.entries)
    for (final trace in wave2Traces)
      if (text.contains(trace)) '"$trace" in $key',
];

ProviderContainer containerFor(MemoryUserDataRepository store, {Set<Condition>? enabled}) {
  final c = ProviderContainer(
    overrides: [
      ...testOverrides(store: store, demo: false),
      if (enabled != null) enabledConditionsProvider.overrideWithValue(enabled),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

/// Opens the preview of [condition] alone, reported under consent.
Future<ProviderContainer> openPreview(WidgetTester tester, Condition condition, {MemoryUserDataRepository? store}) =>
    openApp(
      tester,
      Routes.adaptsPreview(condition),
      store: store ?? storeFor(reporting({condition})),
      enabled: allEleven,
    );

InsideAnswers answersOf(ProviderContainer app, Condition condition) =>
    app.read(approachesProvider).choices[condition]!.answers;

void main() {
  group('the flag with all 11 names', () {
    test('the test build flag switches on all 11 approaches, the medical six never', () {
      expect(parseConditionsFlag(testBuildFlag), allEleven);
      expect(allEleven, hasLength(11));
      expect(allWave2, {
        Condition.anxiety,
        Condition.bipolarDisorder,
        Condition.autism,
        Condition.insomnia,
        Condition.memoryProblems,
        Condition.chronicPainOrMeCfs,
      });
      expect(parseConditionsFlag(Condition.values.map((c) => c.name).join(',')), allEleven);
    });

    test('the flag header comment names all 11', () {
      final header = File('lib/features/conditions/conditions_flags.dart').readAsStringSync().split('\nimport ').first;
      expect(header, contains(testBuildFlag));
    });

    testWidgets('the Me entry offers every wave-2 condition the person reported', (tester) async {
      await openApp(tester, Routes.adapts, store: storeFor(reporting(allWave2)), enabled: allEleven);
      for (final a in wave2Approaches) {
        expect(anyText('You told Nouri about ${a.name}. See what Nouri could change.'), findsOneWidget);
      }
    });

    testWidgets('wave 2 stays hidden with the wave-1 flag and in the family build', (tester) async {
      final app = await openApp(tester, Routes.me, store: storeFor(reporting(allWave2)), enabled: allWave1);
      expect(app.read(availableConditionsProvider), isEmpty);
      expect(anyText('How Nouri adapts to you'), findsNothing);
      final family = await openApp(tester, Routes.me, store: storeFor(reporting(allWave2)));
      expect(family.read(availableConditionsProvider), isEmpty);
    });
  });

  group('each new question control', () {
    testWidgets('anxiety: "worry me more" and "when I ask" are stored and used', (tester) async {
      final app = await openPreview(tester, Condition.anxiety);
      expect(app.read(numbersShownProvider), isTrue);
      await tapOn(tester, find.text('Worry me more'));
      await tapOn(tester, find.text('When I ask'));
      await tapOn(tester, find.text('Start'));
      final answers = answersOf(app, Condition.anxiety);
      expect(answers.numbersFeel, NumbersFeel.makeWorried);
      expect(answers.possibleCausesWhen, PossibleCausesWhen.whenIAsk);
      expect(app.read(numbersShownProvider), isFalse);
      expect(app.read(adaptationProvider).dimensions.feedback.possibleCausesOnRequest, isTrue);
      // The talking-therapy line shows under the approach.
      expect(anyText(ConditionsCopy.anxietyTherapy.en), findsOneWidget);
    });

    testWidgets('anxiety: nothing answered stores nothing and holds nothing', (tester) async {
      final app = await openPreview(tester, Condition.anxiety);
      await tapOn(tester, find.text('Start'));
      expect(answersOf(app, Condition.anxiety), const InsideAnswers());
      expect(app.read(adaptationProvider).dimensions.feedback.possibleCausesOnRequest, isFalse);
      expect(app.read(numbersShownProvider), isTrue);
    });

    testWidgets('bipolar: fixed meal times, yes', (tester) async {
      final app = await openPreview(tester, Condition.bipolarDisorder);
      await tapOn(tester, find.text('Yes'));
      await tapOn(tester, find.text('Start'));
      expect(answersOf(app, Condition.bipolarDisorder).wantsFixedMealTimes, isTrue);
      expect(app.read(adaptationProvider).dimensions.planning.noFastingPlans, isTrue);
    });

    testWidgets('autism: safe foods from the food list (ids only), sensory chips, widening yes', (tester) async {
      final app = await openPreview(tester, Condition.autism);
      expect(anyText(ConditionsCopy.noSafeFoods.en), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'ton');
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('Tuna'));
      expect(anyText(ConditionsCopy.noSafeFoods.en), findsNothing);
      await tester.enterText(find.byType(TextField).first, 'zzzz');
      await tester.pumpAndSettle();
      expect(anyText(ConditionsCopy.noFoodFound.en), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();

      await tapOn(tester, find.text('Textures'));
      await tapOn(tester, find.text('Foods touching'));
      await tapOn(tester, find.text('Foods touching'));
      await tapOn(tester, find.text('Yes'));
      await tapOn(tester, find.text('Start'));
      final answers = answersOf(app, Condition.autism);
      expect(answers.safeFoods, ['tuna']);
      expect(answers.sensoryAvoid, {SensoryAvoid.textures});
      expect(answers.wantsWidening, isTrue);
      // A yes alone does not switch widening on: it is off by default.
      expect(app.read(adaptationProvider).dimensions.foodRange.widening, isFalse);
      expect(app.read(adaptationProvider).dimensions.foodRange.sensoryAvoid, {SensoryAvoid.textures});
    });

    testWidgets('autism: a safe food is removed with one tap', (tester) async {
      final store = storeFor(
        reporting({Condition.autism}),
        approaches: ApproachState({
          Condition.autism: ApproachChoice(
            startedOn: today,
            answers: InsideAnswers.limited(safeFoods: const ['tuna', 'banana']),
          ),
        }),
      );
      final app = await openPreview(tester, Condition.autism, store: store);
      await tapOn(tester, find.bySemanticsLabel('Remove Tuna'));
      await tapOn(tester, find.text('Save'));
      expect(answersOf(app, Condition.autism).safeFoods, ['banana']);
    });

    testWidgets('autism: at most 40 safe foods; at the cap the search goes', (tester) async {
      final forty = [
        for (final node in FoodTaxonomy.standard.nodes)
          if (!node.isGroup) node.id,
      ].take(maxSafeFoods).toList();
      final store = storeFor(
        reporting({Condition.autism}),
        approaches: ApproachState({
          Condition.autism: ApproachChoice(
            startedOn: today,
            answers: InsideAnswers.limited(safeFoods: forty),
          ),
        }),
      );
      final app = await openPreview(tester, Condition.autism, store: store);
      expect(anyText(ConditionsCopy.safeFoodsFull.en), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(answersOf(app, Condition.autism).safeFoods, hasLength(maxSafeFoods));
    });

    testWidgets('autism: the eating-disorder gate keeps widening off, with no switch', (tester) async {
      await openPreview(
        tester,
        Condition.autism,
        store: storeFor(reporting({Condition.autism, Condition.bingeEating})),
      );
      final widening = autismApproach.change('autism.widening')!;
      expect(find.text(widening.summary, skipOffstage: false), findsOneWidget);
      expect(anyText(ConditionsCopy.edGate.en), findsWidgets);
    });

    testWidgets('insomnia: the sleep window is both times or neither', (tester) async {
      final app = await openPreview(tester, Condition.insomnia);
      expect(find.text('23:00', skipOffstage: false), findsNothing);
      await tapOn(tester, find.text(ConditionsCopy.setSleepTimes.en));
      expect(find.text('23:00', skipOffstage: false), findsOneWidget);
      expect(find.text('07:00', skipOffstage: false), findsOneWidget);
      await tapOn(tester, find.bySemanticsLabel('Go to sleep: Earlier'));
      expect(find.text('22:30', skipOffstage: false), findsOneWidget);
      await tapOn(tester, find.text(ConditionsCopy.clearTimes.en));
      expect(find.text('22:30', skipOffstage: false), findsNothing);
      await tapOn(tester, find.text(ConditionsCopy.setSleepTimes.en));
      await tapOn(tester, find.text('Start'));
      final answers = answersOf(app, Condition.insomnia);
      expect((answers.sleepStartMinute, answers.sleepEndMinute), (23 * 60, 7 * 60));
      expect(app.read(reminderContextProvider).extraQuiet, [(23 * 60, 7 * 60)]);
    });

    testWidgets('insomnia: cleared times store neither', (tester) async {
      final app = await openPreview(tester, Condition.insomnia);
      await tapOn(tester, find.text(ConditionsCopy.setSleepTimes.en));
      await tapOn(tester, find.text(ConditionsCopy.clearTimes.en));
      await tapOn(tester, find.text('Start'));
      final answers = answersOf(app, Condition.insomnia);
      expect((answers.sleepStartMinute, answers.sleepEndMinute), (null, null));
      expect(app.read(reminderContextProvider).extraQuiet, isEmpty);
    });

    testWidgets('memory: up to 3 reminders, only on yes', (tester) async {
      final app = await openPreview(tester, Condition.memoryProblems);
      await tapOn(tester, find.text('Start'));
      expect(app.read(reminderOfferCapProvider), 1);
      final again = await openPreview(tester, Condition.memoryProblems);
      await tapOn(tester, find.text('Yes'));
      await tapOn(tester, find.text('Start'));
      expect(answersOf(again, Condition.memoryProblems).wantsUpToThree, isTrue);
      expect(again.read(reminderOfferCapProvider), 3);
    });

    testWidgets('chronic pain or ME/CFS: which fits, own level in own words, set with a clinician', (tester) async {
      final app = await openPreview(tester, Condition.chronicPainOrMeCfs);
      await tapOn(tester, find.text('Both'));
      await tester.enterText(find.byType(TextField), '  two short walks a day  ');
      await tester.pumpAndSettle();
      expect(anyText(ConditionsCopy.setWithClinician.en), findsOneWidget);
      await tapOn(tester, find.text('Yes'));
      await tapOn(tester, find.text('Start'));
      final answers = answersOf(app, Condition.chronicPainOrMeCfs);
      expect(answers.painOrFatigue, PainOrFatigue.both);
      expect(answers.ownActivityLevel, 'two short walks a day');
      expect(answers.activityLevelByClinician, isTrue);
      expect(app.read(adaptationProvider).dimensions.goal.activity, ActivityStance.noActivityNudges);
      // Shown under the approach in the person's words, with who set it.
      expect(anyText('Your activity level: two short walks a day'), findsOneWidget);
      expect(anyText('Set by your clinician'), findsOneWidget);
    });

    testWidgets('chronic pain or ME/CFS: the own-level line goes when the person switches it off', (tester) async {
      ApproachState withLevel({Set<String> off = const {}}) => ApproachState({
        Condition.chronicPainOrMeCfs: ApproachChoice(
          startedOn: today,
          offChanges: off,
          answers: InsideAnswers.limited(ownActivityLevel: 'two short walks a day'),
        ),
      });
      final shown = storeFor(reporting({Condition.chronicPainOrMeCfs}), approaches: withLevel());
      await openApp(tester, Routes.adapts, store: shown, enabled: allEleven);
      expect(anyText('Your activity level: two short walks a day'), findsOneWidget);
      expect(anyText('Set by your clinician'), findsNothing);
      final off = storeFor(reporting({Condition.chronicPainOrMeCfs}), approaches: withLevel(off: {'pacing.own-level'}));
      await openApp(tester, Routes.adapts, store: off, enabled: allEleven);
      expect(anyText('Your activity level'), findsNothing);
    });

    testWidgets('chronic pain or ME/CFS: the note keeps at most 200 characters and shows no count', (tester) async {
      final app = await openPreview(tester, Condition.chronicPainOrMeCfs);
      await tester.enterText(find.byType(TextField), 'a' * 250);
      await tester.pumpAndSettle();
      expect(allTexts(tester).where((t) => t.contains('200')), isEmpty);
      await tapOn(tester, find.text('Start'));
      expect(answersOf(app, Condition.chronicPainOrMeCfs).ownActivityLevel, hasLength(maxOwnActivityLevelChars));
    });

    testWidgets('chronic pain or ME/CFS: unanswered applies the ME/CFS rules; chronic pain alone does not', (
      tester,
    ) async {
      final app = await openPreview(tester, Condition.chronicPainOrMeCfs);
      await tapOn(tester, find.text('Start'));
      expect(app.read(adaptationProvider).dimensions.goal.activity, ActivityStance.noActivityNudges);
      final pain = await openPreview(tester, Condition.chronicPainOrMeCfs);
      await tapOn(tester, find.text('Chronic pain'));
      await tapOn(tester, find.text('Start'));
      expect(pain.read(adaptationProvider).dimensions.goal.activity, ActivityStance.noEscalation);
    });

    testWidgets('Romanian controls', (tester) async {
      await openApp(
        tester,
        Routes.adaptsPreview(Condition.chronicPainOrMeCfs),
        store: storeFor(
          reporting({Condition.chronicPainOrMeCfs}),
          settings: demoSettings().copyWith(language: Language.romanian),
        ),
        enabled: allEleven,
      );
      expect(anyText('Amândouă'), findsOneWidget);
      expect(anyText(ConditionsCopy.setWithClinician.ro), findsOneWidget);
      expect(find.text(chronicPainOrMeCfsApproach.insideQuestions.first.textRo, skipOffstage: false), findsOneWidget);
    });
  });

  group('"Low energy today"', () {
    MemoryUserDataRepository pacingStore({DateTime? since}) => storeFor(
      reporting({Condition.chronicPainOrMeCfs, Condition.depression}),
      approaches: ApproachState({
        Condition.chronicPainOrMeCfs: ApproachChoice(
          startedOn: today,
          answers: InsideAnswers(lowPeriodSince: since),
        ),
      }),
    );

    /// Words that would push someone back towards an earlier level.
    final backToLevel = RegExp(
      r'back to|return to|earlier level|previous level|build up|go for a walk|înapoi la|revino',
      caseSensitive: false,
    );

    testWidgets('the person marks it; it asks less, then ends on "Feeling steadier"', (tester) async {
      final app = await openApp(tester, Routes.adapts, store: pacingStore(), enabled: allEleven);
      expect(app.read(reminderOfferCapProvider), 1);
      await tapOn(tester, find.text(ConditionsCopy.mark.en));
      expect(answersOf(app, Condition.chronicPainOrMeCfs).lowPeriodSince, today);
      expect(anyText(ConditionsCopy.lowEnergyOn.en), findsOneWidget);
      final dims = app.read(adaptationProvider).dimensions;
      expect(dims.goal.pace, GoalPace.noNewGoals);
      expect(dims.reminderCount.lowPeriod, isTrue);
      expect(allTexts(tester).where(backToLevel.hasMatch), isEmpty);

      await tapOn(tester, find.text(ConditionsCopy.feelingSteadier.en));
      expect(answersOf(app, Condition.chronicPainOrMeCfs).lowPeriodSince, isNull);
      // Ending it brings no activity prompt and no "back to your level".
      expect(app.read(adaptationProvider).dimensions.goal.activity, ActivityStance.noActivityNudges);
      expect(allTexts(tester).where(backToLevel.hasMatch), isEmpty);
      expect(find.text(ConditionsCopy.lowEnergyToday.en, skipOffstage: false), findsOneWidget);
    });

    testWidgets('after 7 days it asks "Still low on energy?", never "low period"', (tester) async {
      final app = await openApp(
        tester,
        Routes.adapts,
        store: pacingStore(since: addDays(today, -7)),
        enabled: allEleven,
      );
      expect(anyText(ConditionsCopy.lowEnergyStill.en), findsOneWidget);
      expect(anyText(ConditionsCopy.lowPeriodStill.en), findsNothing);
      expect(allTexts(tester).where(backToLevel.hasMatch), isEmpty);
      await tapOn(tester, find.text(ConditionsCopy.yesStill.en));
      expect(answersOf(app, Condition.chronicPainOrMeCfs).lowPeriodConfirmedOn, today);
    });

    testWidgets('without an answer it ends after 7 more days, in its own words', (tester) async {
      await openApp(
        tester,
        Routes.adapts,
        store: pacingStore(since: addDays(today, -14)),
        enabled: allEleven,
      );
      expect(anyText(ConditionsCopy.lowEnergyEnded.en), findsOneWidget);
      expect(anyText(ConditionsCopy.lowPeriodEnded.en), findsNothing);
    });

    testWidgets('depression keeps "low period"', (tester) async {
      await openApp(
        tester,
        Routes.adapts,
        store: storeFor(
          reporting({Condition.depression}),
          approaches: ApproachState({
            Condition.depression: ApproachChoice(
              startedOn: today,
              answers: InsideAnswers(lowPeriodSince: addDays(today, -7)),
            ),
          }),
        ),
        enabled: allEleven,
      );
      expect(anyText(ConditionsCopy.lowPeriodStill.en), findsOneWidget);
      expect(find.text(ConditionsCopy.lowEnergyToday.en, skipOffstage: false), findsNothing);
    });

    test('no low-energy copy suggests going back to an earlier level, in either language', () {
      for (final words in [
        ConditionsCopy.lowEnergyToday,
        ConditionsCopy.lowEnergyWhy,
        ConditionsCopy.lowEnergyOn,
        ConditionsCopy.lowEnergyStill,
        ConditionsCopy.feelingSteadier,
        ConditionsCopy.lowEnergyEnded,
      ]) {
        expect(backToLevel.hasMatch(words.en), isFalse, reason: words.en);
        expect(backToLevel.hasMatch(words.ro), isFalse, reason: words.ro);
      }
    });

    test('turning the approach off leaves no activity value', () {
      final c = containerFor(pacingStore(since: today), enabled: allEleven);
      expect(c.read(adaptationProvider).dimensions.goal.activity, ActivityStance.noActivityNudges);
      c.read(approachesProvider.notifier).stop(Condition.chronicPainOrMeCfs);
      expect(c.read(adaptationProvider).dimensions.goal.activity, ActivityStance.normal);
      expect(c.read(adaptationProvider).dimensions.reminderCount.lowPeriod, isFalse);
    });
  });

  group('the autism label', () {
    test('setup lists "Autism, ARFID or very narrow eating"', () {
      expect(conditionLabels[Condition.autism], 'Autism, ARFID or very narrow eating');
      expect(howNouriWorksConditions, contains(Condition.autism));
    });
  });

  group('the sleep window reaches reminders only with the flag', () {
    MemoryUserDataRepository insomniaStore({Set<String> off = const {}}) => storeFor(
      reporting({Condition.insomnia}),
      approaches: ApproachState({
        Condition.insomnia: ApproachChoice(
          startedOn: today,
          offChanges: off,
          answers: InsideAnswers.limited(sleepStartMinute: 22 * 60 + 30, sleepEndMinute: 6 * 60 + 30),
        ),
      }),
    );

    test('flag on: the window reaches the reminder context as plain times', () {
      final c = containerFor(insomniaStore(), enabled: allEleven);
      expect(c.read(reminderExtraQuietProvider), [(22 * 60 + 30, 6 * 60 + 30)]);
      final context = c.read(reminderContextProvider);
      expect(context.extraQuiet, [(22 * 60 + 30, 6 * 60 + 30)]);
      expect(context.extraQuietCovers(23 * 60), isTrue);
      expect(context.extraQuietCovers(3 * 60), isTrue);
      expect(context.extraQuietCovers(12 * 60), isFalse);
    });

    testWidgets('a reminder inside the sleep window is shown as not sent, in words with no condition', (tester) async {
      // Review fix: the schedule drops the 19:30 dinner reminder (window
      // 19:00 to 03:00), so the Reminders screen must not promise it.
      final store = storeFor(
        reporting({Condition.insomnia}),
        approaches: ApproachState({
          Condition.insomnia: ApproachChoice(
            startedOn: today,
            answers: InsideAnswers.limited(sleepStartMinute: 19 * 60, sleepEndMinute: 3 * 60),
          ),
        }),
      );
      final app = await openApp(tester, Routes.reminders, store: store, enabled: allEleven);
      expect(app.read(reminderScheduleProvider).plannedFor(today), isEmpty);
      expect(find.text('Reminder at 19:30, only if needed', skipOffstage: false), findsNothing);
      expect(
        find.text('Its reminder falls in a quiet time you chose, so it is not sent', skipOffstage: false),
        findsOne,
      );
      // The family build: the same stored answers change nothing.
      await openApp(tester, Routes.reminders, store: store);
      expect(find.text('Reminder at 19:30, only if needed', skipOffstage: false), findsOne);
    });

    test('flag off (the family build): nothing reaches reminders', () {
      final c = containerFor(insomniaStore());
      expect(c.read(reminderExtraQuietProvider), isEmpty);
      expect(c.read(reminderContextProvider).extraQuiet, isEmpty);
      final wave1Only = containerFor(insomniaStore(), enabled: allWave1);
      expect(wave1Only.read(reminderContextProvider).extraQuiet, isEmpty);
    });

    test('the change switched off, or the consent withdrawn: nothing reaches reminders', () async {
      final off = containerFor(insomniaStore(off: {'insomnia.quiet-sleep-window'}), enabled: allEleven);
      expect(off.read(reminderContextProvider).extraQuiet, isEmpty);
      final store = insomniaStore();
      final c = containerFor(store, enabled: allEleven);
      expect(c.read(reminderContextProvider).extraQuiet, isNotEmpty);
      c.read(profileProvider.notifier).save(c.read(profileProvider).copyWith(consent: const Consent()));
      await pumpEventQueue();
      expect(c.read(reminderContextProvider).extraQuiet, isEmpty);
    });
  });

  group('the consent screen says what withdrawing deletes', () {
    testWidgets('flag on: safe foods, sleep times, activity level, the hold and medicine protections', (tester) async {
      await openApp(
        tester,
        Routes.setup(SetupStep.consent, editing: true),
        store: storeFor(reporting(allWave2)),
        enabled: allEleven,
      );
      expect(anyText(consentWithdrawApproaches), findsOneWidget);
      for (final word in [
        'safe foods',
        'sleep times',
        'activity level',
        'worth checking',
        'medicines',
        'never dropped',
      ]) {
        expect(consentWithdrawApproaches, contains(word));
      }
    });

    testWidgets('the family build: the words stay as they were', (tester) async {
      await openApp(tester, Routes.setup(SetupStep.consent, editing: true), store: storeFor(reporting(allWave2)));
      expect(anyText('safe foods'), findsNothing);
      expect(anyText('Switching one off later deletes what it covered'), findsOneWidget);
    });
  });

  group('consent x safety: no wave-2 answer outlives its approach', () {
    test('the fixture stores every wave-2 answer (the scan can see them)', () {
      final store = storeFor(reporting(allWave2), approaches: everyWave2Choice());
      expect(tracesIn(store), hasLength(greaterThanOrEqualTo(wave2Traces.length)));
    });

    test('withdrawing the consent leaves no wave-2 answer, condition or medicine stored', () async {
      final profile = reporting(allWave2).copyWith(medicines: const ['Litiu', 'Pregabalin']);
      final store = storeFor(profile, approaches: everyWave2Choice());
      final c = containerFor(store, enabled: allEleven);
      expect(c.read(adaptationProvider).activeConditions, allWave2);
      c.read(profileProvider.notifier).save(c.read(profileProvider).copyWith(consent: const Consent()));
      await pumpEventQueue();
      expect(tracesIn(store), isEmpty);
      expect(store.documents.containsKey(approachesRecord.key), isFalse);
      final stored = jsonEncode(storedJson(store, profileRecord.key));
      for (final word in ['Litiu', 'Pregabalin', ...allWave2.map((c) => c.name)]) {
        expect(stored, isNot(contains(word)));
      }
      expect(c.read(reminderContextProvider).extraQuiet, isEmpty);
      expect(c.read(adaptationProvider).active, isEmpty);
    });

    test('unticking a condition deletes its answers, and reporting it again starts nothing', () async {
      final store = storeFor(reporting(allWave2), approaches: everyWave2Choice());
      final c = containerFor(store, enabled: allEleven);
      final without = {...allWave2}..remove(Condition.chronicPainOrMeCfs);
      c.read(profileProvider.notifier).save(c.read(profileProvider).copyWith(conditions: without));
      await pumpEventQueue();
      final kept = storedApproaches(store)!;
      expect(jsonEncode(kept), isNot(contains(Condition.chronicPainOrMeCfs.name)));
      c.read(profileProvider.notifier).save(c.read(profileProvider).copyWith(conditions: allWave2));
      await pumpEventQueue();
      expect(c.read(approachesProvider).choices.containsKey(Condition.chronicPainOrMeCfs), isFalse);
      expect(c.read(adaptationProvider).activeConditions, isNot(contains(Condition.chronicPainOrMeCfs)));
    });

    test('one-tap off for each wave-2 approach deletes its answers', () async {
      final store = storeFor(reporting(allWave2), approaches: everyWave2Choice());
      final c = containerFor(store, enabled: allEleven);
      for (final condition in allWave2) {
        c.read(approachesProvider.notifier).stop(condition);
      }
      await pumpEventQueue();
      expect(tracesIn(store), isEmpty);
      expect(c.read(adaptationProvider).active, isEmpty);
    });

    testWidgets('Delete all my data leaves no wave-2 answer', (tester) async {
      final store = storeFor(reporting(allWave2), approaches: everyWave2Choice());
      await openApp(tester, Routes.me, store: store, enabled: allEleven);
      await tapOn(tester, find.text('Delete all my data on this phone'));
      await tapOn(tester, find.text('Delete'));
      expect(store.documents, isEmpty);
    });

    testWidgets('withdrawing in Your answers: the record goes and the screens close', (tester) async {
      final store = storeFor(reporting(allWave2), approaches: everyWave2Choice());
      final app = await openApp(
        tester,
        Routes.setup(SetupStep.consent, editing: true),
        store: store,
        enabled: allEleven,
      );
      await tapOn(tester, find.text('Conditions, medicines and limits'));
      await tapOn(tester, find.text('Save'));
      expect(tracesIn(store), isEmpty);
      expect(app.read(approachesProvider), ApproachState.empty);
      await openApp(tester, Routes.adapts, store: store, enabled: allEleven);
      expect(location(tester), Routes.me);
    });
  });
}
