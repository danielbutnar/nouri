// Phase 8 plugged into phase 6 in the app (docs/phases/phase-8-habits-design.md,
// "Plug-in to phase 6"): the safety pause, the approaches' adaptation, the
// medicine answers under the consent (0003 part 6), "My doctor knows" per
// medicine, and the lithium and level-2 check-in wording.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/cut_down/cut_down_copy.dart';
import 'package:nouri/features/cut_down/cut_down_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

final today = DateTime.utc(2026, 12, 16);

Future<ProviderContainer> open(
  WidgetTester tester,
  String location, {
  required UserDataRepository store,
  List<Override> extra = const [],
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      ...testOverrides(store: store, cutDown: const {CutDownKind.caffeine, CutDownKind.sweets}),
      ...extra,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

String location(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

MemoryUserDataRepository store({required Profile profile, CutDownRecord? record}) => storeWith((records) {
  unawaited(records.save(profileRecord, profile));
  if (record != null) unawaited(records.save(cutDownRecord, record));
});

Profile withMedicines(List<String> medicines, {bool consent = true}) => demoProfile().copyWith(
  consent: Consent(conditionsAndMedicines: consent),
  medicines: medicines,
  noMedicines: medicines.isEmpty,
);

CutDownGoal caffeine({DateTime? stepOn, int week = 1}) => CutDownGoal(
  kind: CutDownKind.caffeine,
  startedOn: addDays(today, -20),
  baseline: [for (final slot in DaySlot.values) DrinkAt.atSlot(CaffeineDrink.filterCoffee, slot)],
  caffeineEnd: const CaffeineEndGoal.lessCoffee(2),
  week: week,
  stepOn: stepOn ?? addDays(today, -8),
);

/// Answers every yes/no row "No", except the rows whose question is in [yes].
Future<void> answer(WidgetTester tester, {Set<String> yes = const {}}) async {
  final rows = find.text(noLabel).evaluate().length;
  for (var i = 0; i < rows; i++) {
    await tap(tester, find.text(noLabel).at(i));
  }
  for (final question in yes) {
    await tester.ensureVisible(find.text(question));
    await tester.pumpAndSettle();
    final row = find.ancestor(of: find.text(question), matching: find.byType(Column)).first;
    await tap(tester, find.descendant(of: row, matching: find.text(yesLabel)));
  }
  await tap(tester, find.text(continueLabel));
}

void main() {
  group('medicine answers under the consent (0003 part 6)', () {
    testWidgets('withdrawing the consent forgets the answer and "My doctor knows"; the plan waits', (tester) async {
      final profile = withMedicines(['Lithium']);
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: profile,
          record: CutDownRecord(
            goal: caffeine(),
            medicineAnswer: CaffeineMedicineAnswer.yesDoctorKnows,
            doctorKnowsFor: const {MedicineClass.lithium},
          ),
        ),
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.waitsForDoctor));
      app.read(profileProvider.notifier).save(profile.copyWith(consent: const Consent()));
      await tester.pumpAndSettle();
      final record = app.read(cutDownProvider);
      expect(record.medicineAnswer, isNull);
      expect(record.doctorKnowsFor, isEmpty);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.waitsForDoctor);
    });

    testWidgets('without the consent no answer is stored, and a stored one is dropped on load', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: demoProfile(),
          record: const CutDownRecord(
            medicineAnswer: CaffeineMedicineAnswer.noneOfThese,
            doctorKnowsFor: {MedicineClass.clozapine},
          ),
        ),
      );
      expect(app.read(cutDownProvider).medicineAnswer, isNull);
      expect(app.read(cutDownProvider).doctorKnowsFor, isEmpty);
      app.read(cutDownProvider.notifier).setMedicineAnswer(CaffeineMedicineAnswer.noneOfThese);
      expect(app.read(cutDownProvider).medicineAnswer, isNull);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.waitsForDoctor);
    });

    testWidgets('"My doctor knows" covers only the medicines it was given for', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(['Lithium']),
          record: CutDownRecord(goal: caffeine(), doctorKnowsFor: const {MedicineClass.lithium}),
        ),
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.waitsForDoctor));
      app.read(profileProvider.notifier).save(withMedicines(['Lithium', 'Teofilină']));
      await tester.pumpAndSettle();
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.waitsForDoctor);
      expect(find.text(doctorLine), findsOneWidget);
      await tap(tester, find.text(doctorKnowsLabel));
      expect(app.read(cutDownProvider).doctorKnowsFor, {MedicineClass.lithium, MedicineClass.theophylline});
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.waitsForDoctor));
    });

    Profile unknownMedicines() => demoProfile().copyWith(
      consent: const Consent(conditionsAndMedicines: true),
      medicines: const [],
      noMedicines: false,
    );

    testWidgets('"Yes, and my doctor knows" never covers a doctor-first medicine typed later', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: unknownMedicines(),
          record: CutDownRecord(goal: caffeine(), medicineAnswer: CaffeineMedicineAnswer.yesDoctorKnows),
        ),
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.waitsForDoctor));
      app.read(profileProvider.notifier).save(withMedicines(['Teofilină']));
      await tester.pumpAndSettle();
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.waitsForDoctor);
      await tap(tester, find.text(doctorKnowsLabel));
      expect(app.read(cutDownProvider).doctorKnowsFor, {MedicineClass.theophylline});
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.waitsForDoctor));
    });

    testWidgets('after a plain "Yes", "My doctor knows" covers the answer only, not a medicine typed later', (
      tester,
    ) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: unknownMedicines(),
          record: CutDownRecord(goal: caffeine(), medicineAnswer: CaffeineMedicineAnswer.yes),
        ),
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.waitsForDoctor);
      await tap(tester, find.text(doctorKnowsLabel));
      expect(app.read(cutDownProvider).medicineAnswer, CaffeineMedicineAnswer.yesDoctorKnows);
      expect(app.read(cutDownProvider).doctorKnowsFor, isEmpty);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.waitsForDoctor));
      app.read(profileProvider.notifier).save(withMedicines(['Leponex']));
      await tester.pumpAndSettle();
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.waitsForDoctor);
    });

    testWidgets('a caffeine goal reached (maintenance) forgets the answers too', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(['Lithium']),
          record: CutDownRecord(
            goal: caffeine(),
            medicineAnswer: CaffeineMedicineAnswer.noneOfThese,
            doctorKnowsFor: const {MedicineClass.lithium},
          ),
        ),
      );
      app.read(cutDownProvider.notifier).reach(MaintenanceMode.weeklyEstimate);
      expect(app.read(cutDownProvider).maintenance, isNotNull);
      expect(app.read(cutDownProvider).medicineAnswer, isNull);
      expect(app.read(cutDownProvider).doctorKnowsFor, isEmpty);
    });

    testWidgets('a caffeine goal that ends forgets the answers, so the next one asks again', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(['Lithium']),
          record: CutDownRecord(
            goal: caffeine(),
            medicineAnswer: CaffeineMedicineAnswer.noneOfThese,
            doctorKnowsFor: const {MedicineClass.lithium},
          ),
        ),
      );
      app.read(cutDownProvider.notifier).stop();
      expect(app.read(cutDownProvider).medicineAnswer, isNull);
      expect(app.read(cutDownProvider).doctorKnowsFor, isEmpty);
    });

    testWidgets('a new caffeine setup asks again', (tester) async {
      final app = await open(
        tester,
        Routes.cutDownKind(CutDownKind.caffeine),
        store: store(
          profile: withMedicines(const []),
          record: const CutDownRecord(
            medicineAnswer: CaffeineMedicineAnswer.noneOfThese,
            doctorKnowsFor: {MedicineClass.lithium},
          ),
        ),
      );
      expect(app.read(cutDownProvider).medicineAnswer, isNull);
      expect(app.read(cutDownProvider).doctorKnowsFor, isEmpty);
    });
  });

  // The stored part 2.1 pause (phase 4 at the integration merge e2afbfe):
  // seeded through the app's own safety state, never an override.
  group('the stored safety pause (0003 part 2.1)', () {
    const cue = CueReminder(minute: 8 * 60, weekdays: {1, 2, 3, 4, 5, 6, 7});

    testWidgets('the family build has none: reminders and goals as before', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(const []),
          record: CutDownRecord(goal: caffeine()),
        ),
      );
      expect(app.read(safetyPauseRecordProvider), isNull);
      expect(app.read(safetyPauseProvider), isFalse);
      expect(app.read(reminderContextProvider).safetyPause, isFalse);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.paused));
      expect(find.text(nextStepLabel, skipOffstage: false), findsOneWidget);
    });

    testWidgets('a stored pause pauses caffeine and its cue reminder; "I\'m OK now" (endPause) brings both back', (
      tester,
    ) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(const []),
          record: CutDownRecord(goal: caffeine()),
        ),
      );
      app.read(reminderRecordProvider.notifier).setCue(cue);
      await tester.pumpAndSettle();
      expect(app.read(reminderScheduleProvider).settings.cue, cue);
      expect(app.read(cutDownCuePausedProvider), isFalse);

      app.read(safetyProvider.notifier).startPause(lithiumShakingWorseRule, message: 'test', lang: 'en');
      await tester.pumpAndSettle();
      expect(app.read(safetyPauseRecordProvider)?.trigger, lithiumShakingWorseRule);
      final access = app.read(cutDownAccessProvider(CutDownKind.caffeine));
      expect(access.form, CutDownForm.paused);
      expect(access.pauseReasons, {CutDownPauseReason.safetyPause});
      expect(app.read(safetyPauseProvider), isTrue);
      expect(app.read(reminderContextProvider).safetyPause, isTrue);
      expect(app.read(cutDownCuePausedProvider), isTrue);
      expect(app.read(reminderScheduleProvider).settings.cue, isNull);
      expect(find.text(safetyPauseLine, skipOffstage: false), findsOneWidget);
      expect(find.text(lostControlPauseLine, skipOffstage: false), findsNothing);
      expect(find.text(nextStepLabel, skipOffstage: false), findsNothing);

      app.read(safetyProvider.notifier).endPause();
      await tester.pumpAndSettle();
      expect(app.read(safetyPauseRecordProvider), isNull);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.paused));
      expect(app.read(reminderContextProvider).safetyPause, isFalse);
      expect(app.read(cutDownCuePausedProvider), isFalse);
      expect(app.read(reminderScheduleProvider).settings.cue, cue);
      expect(find.text(safetyPauseLine, skipOffstage: false), findsNothing);
      expect(find.text(nextStepLabel, skipOffstage: false), findsOneWidget);
    });

    testWidgets('while paused, "Something feels wrong" still opens the check-in (red flags are never paused)', (
      tester,
    ) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(const []),
          record: CutDownRecord(goal: caffeine()),
        ),
      );
      app.read(safetyProvider.notifier).startPause(lithiumShakingWorseRule, message: 'test', lang: 'en');
      await tester.pumpAndSettle();
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      expect(find.text(headacheAnswerLabel(HeadacheAnswer.fine)), findsOneWidget);
    });

    testWidgets('a counted goal shows the safety line, not the lost-control one', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(const []),
          record: CutDownRecord(
            goal: CutDownGoal(
              kind: CutDownKind.sweets,
              startedOn: addDays(today, -3),
              usualPerWeek: 14,
              steps: [GoalStep(from: addDays(today, -3), weekly: 11)],
              end: const EndGoal.oneADay(),
            ),
          ),
        ),
      );
      app.read(safetyProvider.notifier).startPause(lithiumShakingWorseRule, message: 'test', lang: 'en');
      await tester.pumpAndSettle();
      expect(find.text(safetyPauseLine, skipOffstage: false), findsOneWidget);
      expect(find.text(lostControlPauseLine, skipOffstage: false), findsNothing);
    });

    // Review finding 20: the hold pauses the goal even for a rule that stores
    // no pause (the headache stop is part 2.4, not 2.1).
    testWidgets('the emergency hold pauses the goal while it is on, with no stored pause', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(const []),
          record: CutDownRecord(goal: caffeine()),
        ),
      );
      app.read(safetyProvider.notifier).hold(headacheRedFlagStop);
      await tester.pump();
      expect(app.read(safetyPauseRecordProvider), isNull);
      final access = app.read(cutDownAccessProvider(CutDownKind.caffeine));
      expect(access.form, CutDownForm.paused);
      expect(access.pauseReasons, {CutDownPauseReason.safetyPause});
      expect(app.read(cutDownCuePausedProvider), isTrue);
      app.read(safetyProvider.notifier).release();
      await tester.pump();
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.paused));
    });

    // Review finding 14: a goal of a kind this build hides counts as no goal.
    testWidgets('cutDownCuePausedProvider reads no goal of a hidden kind', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(const []),
          record: CutDownRecord(
            goal: CutDownGoal(
              kind: CutDownKind.fastFood,
              startedOn: addDays(today, -3),
              usualPerWeek: 4,
              steps: [GoalStep(from: addDays(today, -3), weekly: 3)],
              end: const EndGoal.oneADay(),
            ),
          ),
        ),
      );
      expect(app.read(shownCutDownGoalProvider), isNull);
      app.read(safetyProvider.notifier).startPause(lithiumShakingWorseRule, message: 'test', lang: 'en');
      await tester.pumpAndSettle();
      expect(app.read(cutDownCuePausedProvider), isFalse);
    });
  });

  group("phase 6's adaptation", () {
    testWidgets('a low period (D1 noNewGoals) starts no new goal', (tester) async {
      final profile = demoProfile().copyWith(
        consent: const Consent(conditionsAndMedicines: true),
        conditions: const {Condition.depression},
        noMedicines: true,
      );
      final adaptation = Adaptation.resolve(
        profile: profile,
        gates: SafetyGates.of(profile, today),
        state: ApproachState({
          Condition.depression: ApproachChoice(
            startedOn: addDays(today, -30),
            answers: InsideAnswers(appetite: Appetite.same, lowPeriodSince: addDays(today, -2)),
          ),
        }),
        enabled: const {Condition.depression},
        today: today,
      );
      final app = await open(
        tester,
        Routes.cutDownKind(CutDownKind.caffeine),
        store: store(profile: profile),
        extra: [adaptationProvider.overrideWithValue(adaptation)],
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).stepsHeld, isTrue);
      expect(find.text(approachNoNewGoalLine), findsOneWidget);
      expect(find.text(nextLabel), findsNothing);
    });
  });

  group('the check-in on lithium', () {
    MemoryUserDataRepository lithium() => store(
      profile: withMedicines(['Lithium']),
      record: CutDownRecord(goal: caffeine(), doctorKnowsFor: const {MedicineClass.lithium}),
    );

    testWidgets('a sudden rise shows the lithium line and a check-in link to the lithium questions', (tester) async {
      CaffeineTap coffee(DateTime date) =>
          CaffeineTap(date: date, drink: DrinkAt.atSlot(CaffeineDrink.filterCoffee, DaySlot.morning));
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: withMedicines(['Lithium']),
          record: CutDownRecord(
            goal: caffeine(),
            doctorKnowsFor: const {MedicineClass.lithium},
            taps: [coffee(addDays(today, -1)), for (var i = 0; i < 4; i++) coffee(today)],
          ),
        ),
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).notes, contains(CutDownNote.riseWarning));
      final rise = find.text(riseLithiumLine, skipOffstage: false);
      expect(rise, findsOneWidget);
      final link = find.descendant(
        of: find.ancestor(of: rise, matching: find.byType(Column)).first,
        matching: find.text(checkInLabel, skipOffstage: false),
      );
      expect(link, findsWidgets);
      await tap(tester, link);
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      expect(find.text(redFlagQuestion(RedFlag.lithiumShaking)), findsOneWidget);
      expect(find.text(redFlagQuestion(RedFlag.lithiumVomitingOrDiarrhoea)), findsOneWidget);
    });

    // Review finding 5: the lithium 112 stop is a part 2.1 row, so it starts
    // the stored pause, which outlasts "I'm safe now".
    testWidgets('a lithium emergency, then "I\'m safe now": the pause stays on and the goal is paused', (tester) async {
      final app = await open(tester, Routes.today, store: lithium());
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      await answer(tester, yes: {redFlagQuestion(RedFlag.lithiumConfusion)});
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).events.last.rule, lithiumCaffeineStop.id);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tap(tester, find.text(EmergencyCopy.safeNow('en')));
      expect(app.read(emergencyHoldProvider), isFalse);
      expect(app.read(safetyProvider).pause, isNotNull);
      expect(app.read(safetyProvider).pause!.trigger, lithiumCaffeineStop.id);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.paused);
      expect(app.read(reminderContextProvider).safetyPause, isTrue);
    });

    test('the lithium stop starts the pause, as the engine\'s L3.lithium does', () {
      expect(startsSafetyPause(lithiumCaffeineStop.id), isTrue);
      expect(startsSafetyPause('L3.lithium'), isTrue);
      expect(startsSafetyPause(lithiumShakingWorseRule), isTrue);
      expect(startsSafetyPause(headacheRedFlagStop.id), isFalse);
    });

    testWidgets('shaking after vomiting or diarrhoea is 112, with the lithium stop', (tester) async {
      final app = await open(tester, Routes.today, store: lithium());
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      expect(find.text(redFlagQuestion(RedFlag.lithiumVomitingOrDiarrhoea)), findsOneWidget);
      await answer(
        tester,
        yes: {redFlagQuestion(RedFlag.lithiumShaking), redFlagQuestion(RedFlag.lithiumVomitingOrDiarrhoea)},
      );
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).events.last.rule, lithiumCaffeineStop.id);
    });

    testWidgets('a bit more shaky after vomiting or diarrhoea is 112 with the lithium stop, as phase 4 L3.lithium', (
      tester,
    ) async {
      final app = await open(tester, Routes.today, store: lithium());
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      await answer(
        tester,
        yes: {redFlagQuestion(RedFlag.lithiumShakingMild), redFlagQuestion(RedFlag.lithiumVomitingOrDiarrhoea)},
      );
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).events.last.rule, lithiumCaffeineStop.id);
    });

    testWidgets('large, jerky shaking alone is 112 with the lithium stop, as phase 4 L3.lithium', (tester) async {
      final app = await open(tester, Routes.today, store: lithium());
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      await answer(tester, yes: {redFlagQuestion(RedFlag.lithiumShaking)});
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).events.last.rule, lithiumCaffeineStop.id);
    });

    testWidgets(
      'a bit more shaky alone: the lithium line only and the pause; with another level-2 reason, both lines',
      (tester) async {
        final app = await open(tester, Routes.today, store: lithium());
        await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
        await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
        await answer(tester, yes: {redFlagQuestion(RedFlag.lithiumShakingMild)});
        expect(find.text(lithiumShakingText), findsOneWidget);
        expect(find.text(levelTwoLine), findsNothing);
        await tap(tester, find.text(doneLabel));
        // Review finding 12: the same pause as these words typed in chat
        // (L2.lithiumShakingWorse, typed_chat_test.dart).
        expect(app.read(safetyProvider).pause?.trigger, lithiumShakingWorseRule);
        expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.paused);
        expect(app.read(emergencyHoldProvider), isFalse);

        await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
        await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.hard)));
        await answer(
          tester,
          yes: {redFlagQuestion(RedFlag.lithiumShakingMild), redFlagQuestion(RedFlag.worseDayByDay)},
        );
        expect(find.text(lithiumShakingText), findsOneWidget);
        expect(find.text(levelTwoLine), findsOneWidget);
      },
    );

    testWidgets('in a Romanian app the kept record of a bit more shaky is Romanian, words and all', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeWith((records) {
          unawaited(records.save(profileRecord, withMedicines(['Lithium'])));
          unawaited(
            records.save(cutDownRecord, CutDownRecord(goal: caffeine(), doctorKnowsFor: const {MedicineClass.lithium})),
          );
          unawaited(records.save(settingsRecord, demoSettings().copyWith(language: Language.romanian)));
        }),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      await answer(tester, yes: {redFlagQuestion(RedFlag.lithiumShakingMild)});
      final event = app.read(safetyProvider).events.last;
      expect(event.rule, lithiumShakingWorseRule);
      expect(event.lang, 'ro');
      expect(event.message, lithiumShakingWorseMessageRo);
    });

    testWidgets('no shaking: no pause', (tester) async {
      final app = await open(tester, Routes.today, store: lithium());
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      await answer(tester);
      expect(app.read(safetyProvider).pause, isNull);
    });
  });

  group('the check-in on an MAO inhibitor (0003 part 2.4, phase 4 L3.maoiCrisis)', () {
    MemoryUserDataRepository maoi() => store(
      profile: withMedicines(['Moclobemide']),
      record: CutDownRecord(goal: caffeine()),
    );

    testWidgets('a hard headache is 112, never "see a doctor soon"', (tester) async {
      final app = await open(tester, Routes.today, store: maoi());
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.hard)));
      await answer(tester);
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).events.last.rule, headacheRedFlagStop.id);
    });

    testWidgets('a bit of a headache asks about a pounding heart or stiff neck; a yes is 112', (tester) async {
      await open(tester, Routes.today, store: maoi());
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.aBit)));
      expect(find.text(redFlagQuestion(RedFlag.maoiHeartOrNeck)), findsOneWidget);
      await answer(tester, yes: {redFlagQuestion(RedFlag.maoiHeartOrNeck)});
      expect(location(tester), Routes.emergency);
    });
  });

  group('the fever question in pregnancy or after birth (0003 part 2.4, phase 4 L3.pregnancy)', () {
    testWidgets('a yes is 112 even when the profile does not say pregnant', (tester) async {
      final profile = withMedicines(const []).copyWith(sex: Sex.female, pregnancy: Pregnancy.none);
      final app = await open(
        tester,
        Routes.today,
        store: store(
          profile: profile,
          record: CutDownRecord(goal: caffeine()),
        ),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.aBit)));
      expect(find.text(redFlagQuestion(RedFlag.pregnancyFever)), findsOneWidget);
      await answer(tester, yes: {redFlagQuestion(RedFlag.pregnancyFever)});
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).events.last.rule, headacheRedFlagStop.id);
    });
  });
}
