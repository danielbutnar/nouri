// Cutting down (phase 8): the picker, the setup of each kind, the gated
// forms, the safety steps (doctor first, the pregnancy limit, red flags to
// the emergency screen), the card on Today, the lapse sheet, and the record
// across a reload, an export and "Delete all".
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/cut_down/cut_down_card.dart';
import 'package:nouri/features/cut_down/cut_down_copy.dart';
import 'package:nouri/features/cut_down/cut_down_flags.dart';
import 'package:nouri/features/cut_down/cut_down_state.dart';
import 'package:nouri/features/cut_down/lapse_sheet.dart';
import 'package:nouri/features/habits/habit_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

const allKinds = {CutDownKind.sweetDrinks, CutDownKind.sweets, CutDownKind.fastFood};

/// The screening question "a bit" used to get before G4 (headache-check.md,
/// NICE CG150 section): never shown now.
const _oldScreeningQuestion = 'Is anything about it new, unusual or getting worse?';

Future<ProviderContainer> open(
  WidgetTester tester,
  String location, {
  UserDataRepository? store,
  Set<CutDownKind> cutDown = const {CutDownKind.caffeine},
  bool demo = true,
  DateTime? now,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: testOverrides(store: store ?? setUpStore(), cutDown: cutDown, demo: demo, now: now),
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

Future<void> next(WidgetTester tester) => tap(tester, find.text(nextLabel));

/// Next until the environment page (at most 12 pages), picking the first
/// caffeine goal on the goal page.
Future<void> toEnvironment(WidgetTester tester) async {
  for (var i = 0; i < 12 && find.text(environmentTitle).evaluate().isEmpty; i++) {
    if (find.text(goalTitle).evaluate().isNotEmpty && find.text('Less coffee').evaluate().isNotEmpty) {
      await tap(tester, find.text('Less coffee'));
    }
    await next(tester);
  }
  expect(find.text(environmentTitle), findsOneWidget);
}

String location(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

/// A finished setup with [profile] instead of the demo one, and [record].
MemoryUserDataRepository storeFor({Profile? profile, CutDownRecord? record, Habit? habit}) => storeWith((records) {
  if (profile != null) unawaited(records.save(profileRecord, profile));
  if (record != null) unawaited(records.save(cutDownRecord, record));
  if (habit != null) unawaited(records.save(habitRecord, habit));
});

/// The demo profile with medicines known as none (so caffeine asks
/// nothing about them).
Profile knownMedicines([Profile? base]) =>
    (base ?? demoProfile()).copyWith(consent: const Consent(conditionsAndMedicines: true), noMedicines: true);

final today = DateTime.utc(2026, 12, 16);

/// The demo profile with the binge-eating questions not answered ("Not
/// now", or saved before they existed): the gates read it as not screened
/// (SG-21), so sweets, sweet drinks and fast food start swap-first.
Profile bingeNotAnswered() {
  final base = demoProfile();
  final screen = base.eatingScreen!;
  return base.copyWith(
    eatingScreen: EatingScreen(
      takenOn: screen.takenOn,
      positive: screen.positive,
      history: screen.history,
      restrictsForOtherReasons: screen.restrictsForOtherReasons,
    ),
  );
}

/// A store whose profile has the binge-eating questions not answered.
MemoryUserDataRepository bingeNotAnsweredStore({Habit? habit}) => storeFor(profile: bingeNotAnswered(), habit: habit);

/// A caffeine goal started a few days ago: 4 filter coffees, down to 2
/// cups, one step taken yesterday.
CutDownRecord caffeineGoal({DateTime? stepOn, int week = 1}) => CutDownRecord(
  medicineAnswer: CaffeineMedicineAnswer.noneOfThese,
  goal: CutDownGoal(
    kind: CutDownKind.caffeine,
    startedOn: addDays(today, -10),
    baseline: [for (final slot in DaySlot.values) DrinkAt.atSlot(CaffeineDrink.filterCoffee, slot)],
    caffeineEnd: const CaffeineEndGoal.lessCoffee(2),
    week: week,
    stepOn: stepOn ?? addDays(today, -1),
  ),
);

/// A sweets goal: usual 2 a day, 11 a week now.
CutDownRecord sweetsGoal({List<DateTime> lostControl = const []}) => CutDownRecord(
  goal: CutDownGoal(
    kind: CutDownKind.sweets,
    startedOn: addDays(today, -3),
    usualPerWeek: 14,
    steps: [GoalStep(from: addDays(today, -3), weekly: 11)],
    end: const EndGoal.oneADay(),
  ),
  lostControlDays: lostControl,
);

void main() {
  group('which goals show', () {
    // Release gate (c) is met (2026-12-17: ICHD-3 8.3.1 and NICE CG150,
    // standing in for NICE CKS, dated in 0003 part 2.4), so the family build
    // shows caffeine and only caffeine (design "Release", D.Test).
    testWidgets('the family build (no flag) shows caffeine only, and Me has the row', (tester) async {
      final app = await open(tester, Routes.cutDown, demo: false, cutDown: const {});
      expect(app.read(visibleCutDownKindsProvider), [CutDownKind.caffeine]);
      expect(find.text(notAvailableLine), findsNothing);
      expect(find.text('Less coffee or caffeine'), findsOneWidget);
      for (final name in ['Fewer sweets', 'Fewer sweet drinks', 'Less fast food or takeaway']) {
        expect(find.text(name, skipOffstage: false), findsNothing);
      }
      await open(tester, Routes.me, demo: false, cutDown: const {});
      expect(find.text(pickerTitle, skipOffstage: false), findsOneWidget);
    });

    testWidgets('a typed address for a hidden goal opens nothing', (tester) async {
      for (final kind in [CutDownKind.sweets, CutDownKind.sweetDrinks, CutDownKind.fastFood]) {
        await open(tester, Routes.cutDownKind(kind), demo: false, cutDown: const {});
        expect(find.text(notAvailableLine), findsOneWidget);
        expect(find.text(nextLabel), findsNothing);
      }
    });

    testWidgets('the family build opens the caffeine setup by its address', (tester) async {
      await open(tester, Routes.cutDownKind(CutDownKind.caffeine), demo: false, cutDown: const {});
      expect(find.text(notAvailableLine), findsNothing);
    });

    testWidgets('the caffeine flag shows caffeine only', (tester) async {
      final app = await open(tester, Routes.cutDown, demo: false);
      expect(app.read(visibleCutDownKindsProvider), [CutDownKind.caffeine]);
      expect(find.text('Less coffee or caffeine'), findsOneWidget);
    });

    testWidgets('the flag shows the others, in the engine order', (tester) async {
      final app = await open(tester, Routes.cutDown, cutDown: CutDownKind.values.toSet());
      expect(app.read(visibleCutDownKindsProvider), CutDownKind.values);
      expect(parseCutDownFlag('sweets, fastFood,nonsense'), {CutDownKind.sweets, CutDownKind.fastFood});
      expect(parseCutDownFlag('sweets,fastfood,SweetDrinks'), {
        CutDownKind.sweets,
        CutDownKind.fastFood,
        CutDownKind.sweetDrinks,
      });
      expect(parseCutDownFlag(''), isEmpty);
    });

    testWidgets('Me has the row, and it opens the picker', (tester) async {
      await open(tester, Routes.me);
      await tap(tester, find.text(pickerTitle));
      expect(location(tester), Routes.cutDown);
    });

    testWidgets('Today is unchanged without a goal', (tester) async {
      final app = await open(tester, Routes.today);
      expect(app.read(hasCutDownGoalProvider), isFalse);
      expect(find.byType(CutDownCard, skipOffstage: false), findsNothing);
    });
  });

  group('setup', () {
    testWidgets('caffeine: the medicine question, a usual day, a goal, the taper, then Today', (tester) async {
      final app = await open(tester, Routes.cutDown);
      await tap(tester, find.text(startLabel));
      expect(location(tester), Routes.cutDownKind(CutDownKind.caffeine));
      await tester.enterText(find.byType(EditableText), 'too much coffee');
      await next(tester);
      // "Too much coffee" says nothing about it being hard to go without:
      // the person's words are quoted back, no experience asserted.
      expect(find.text(neutralReflection('too much coffee')), findsOneWidget);
      expect(find.text(reflection(CutDownKind.caffeine)), findsNothing);
      await next(tester);
      // Medicines are not known: one tap, only the answer is kept. Without
      // the conditions-and-medicines consent Nouri asks for it first and
      // keeps nothing until then (0003 part 6).
      expect(find.text(medicineQuestion), findsOneWidget);
      expect(find.text('None of these'), findsNothing);
      expect(find.text(medicineConsentLine), findsOneWidget);
      await tap(tester, find.text(medicineConsentLabel));
      expect(find.text(medicineConsentLine), findsNothing);
      expect(app.read(profileProvider).consent.conditionsAndMedicines, isTrue);
      await tap(tester, find.text('None of these'));
      expect(app.read(cutDownProvider).medicineAnswer, CaffeineMedicineAnswer.noneOfThese);
      await next(tester);
      expect(find.text(caffeineBaselinePrompt), findsOneWidget);
      for (final slot in ['Morning', 'Midday', 'Afternoon', 'Evening']) {
        await tap(tester, find.text(slot));
        await tap(tester, find.text(addDrinkLabel));
      }
      expect(find.text('About 360 mg a day'), findsOneWidget);
      await next(tester);
      await tap(tester, find.text('Less coffee'));
      await next(tester);
      expect(find.textContaining('Week 1: the filter coffee at 19:00 becomes'), findsOneWidget);
      await next(tester); // swap
      await next(tester); // environment
      await next(tester); // plan
      await tap(tester, find.text(startGoalLabel)); // the plan is optional
      final goal = app.read(cutDownProvider).goal!;
      expect(goal.kind, CutDownKind.caffeine);
      expect(goal.baseline, hasLength(4));
      expect(goal.caffeineEnd, const CaffeineEndGoal.lessCoffee(3));
      expect(goal.words, 'too much coffee');
      expect(location(tester), Routes.today);
      expect(find.byType(CutDownCard, skipOffstage: false), findsOneWidget);
      // No cue, no plan unless asked for.
      expect(app.read(reminderRecordProvider).settings.cue, isNull);
      expect(app.read(habitProvider), isNull);
    });

    testWidgets('sweet drinks: a usual day, the first goal a quarter lower, a plan and a cue reminder', (tester) async {
      final app = await open(
        tester,
        Routes.cutDownKind(CutDownKind.sweetDrinks),
        cutDown: allKinds,
        store: bingeNotAnsweredStore(),
      );
      await next(tester);
      await next(tester);
      // The binge-eating questions are not answered: swaps first.
      expect(find.text(notesTitle), findsOneWidget);
      expect(find.text(formLine(CutDownForm.swapFirst, mgShown: true)!), findsOneWidget);
      await next(tester);
      await tap(tester, find.bySemanticsLabel(moreLabel)); // 3 a day
      await next(tester);
      expect(find.text(perWeek(16)), findsOneWidget); // 21 → 16 (H S2)
      // "None" needs a negative gate: not offered.
      expect(find.text(endLabel(EndPoint.none)), findsNothing);
      await next(tester);
      await tap(tester, find.text('Water'));
      await next(tester);
      await next(tester);
      await tap(tester, find.text(makePlanLabel));
      await tap(tester, find.text('When I sit down for lunch, I will have sparkling water with lemon.'));
      await next(tester);
      await tap(tester, find.text(remindMeLabel));
      expect(find.textContaining(cueBudgetNote), findsOneWidget);
      await tap(tester, find.text(startGoalLabel));
      final record = app.read(cutDownProvider);
      expect(record.goal!.kind, CutDownKind.sweetDrinks);
      expect(record.goal!.usualPerWeek, 21);
      expect(record.goal!.weeklyGoal, 16);
      expect(record.goal!.end, const EndGoal.oneADay());
      expect(record.goal!.swap, 'Water');
      expect(record.goal!.planIsGoal, isTrue);
      expect(app.read(habitProvider)!.sentence, 'When I sit down for lunch, I will have sparkling water with lemon.');
      expect(
        app.read(reminderRecordProvider).settings.cue,
        const CueReminder(minute: 15 * 60, weekdays: {1, 2, 3, 4, 5}),
      );
    });

    testWidgets('sweets: the goal starts, the taste message shows once', (tester) async {
      final app = await open(
        tester,
        Routes.cutDownKind(CutDownKind.sweets),
        cutDown: allKinds,
        store: bingeNotAnsweredStore(),
      );
      await next(tester);
      await next(tester);
      await next(tester); // notes
      await next(tester); // usual 2 a day
      expect(find.text(tasteMessage), findsOneWidget);
      expect(find.text(perWeek(10)), findsOneWidget); // 14 → 10
      await next(tester);
      await next(tester);
      await next(tester);
      await tap(tester, find.text(startGoalLabel));
      expect(app.read(cutDownProvider).goal!.weeklyGoal, 10);
    });

    testWidgets('fast food: the person names what counts; one fewer a week', (tester) async {
      final app = await open(
        tester,
        Routes.cutDownKind(CutDownKind.fastFood),
        cutDown: allKinds,
        store: bingeNotAnsweredStore(),
      );
      await tap(tester, find.text('delivery'));
      await next(tester);
      await next(tester);
      await next(tester); // notes
      // No usual week yet: Next waits for it, so the goal is never built
      // from a guess.
      await next(tester);
      expect(find.text(fastFoodBaselineTitle), findsOneWidget);
      await tap(tester, find.text('4–6'));
      await next(tester);
      expect(find.text(fastFoodTargetLine(4)), findsOneWidget);
      // The eating-disorder gate is not negative (binge-eating questions not
      // answered):
      // the evidence note leaves out its weight sentence.
      expect(find.textContaining('weight gain'), findsNothing);
      await next(tester);
      await next(tester);
      await next(tester);
      await tap(tester, find.text(startGoalLabel));
      final goal = app.read(cutDownProvider).goal!;
      expect(goal.words, 'delivery');
      expect(goal.usualPerWeek, 5);
      expect(goal.weeklyGoal, 4);
      expect(goal.fastFoodStep, FastFoodStep.oneFewer);
    });

    testWidgets('one goal at a time: another kind can wait in line', (tester) async {
      final app = await open(
        tester,
        Routes.cutDown,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      expect(find.text(yourGoalTag), findsOneWidget);
      await tap(tester, find.text(queueLabel));
      expect(app.read(cutDownProvider).queued, isNotNull);
      expect(find.text(nextUpTag), findsOneWidget);
    });

    testWidgets('a plan made while another runs is saved for later, not run alongside', (tester) async {
      final app = await open(
        tester,
        Routes.cutDownKind(CutDownKind.sweets),
        cutDown: allKinds,
        store: bingeNotAnsweredStore(
          habit: Habit(cue: 'get home', action: 'drink a glass of water', startedOn: today),
        ),
      );
      for (var i = 0; i < 7; i++) {
        await next(tester);
      }
      await tap(tester, find.text(makePlanLabel));
      await tap(tester, find.text('When I am at the till and see chocolate, I will pick up chewing gum.'));
      await tap(tester, find.text(queuePlanLabel));
      await next(tester);
      await tap(tester, find.text(startGoalLabel));
      expect(app.read(habitProvider)!.cue, 'get home');
      expect(app.read(cutDownProvider).queuedPlan!.action, 'pick up chewing gum');
    });
  });

  group('gated forms', () {
    testWidgets('eating questions not answered: caffeine in cups, and "why" is asked', (tester) async {
      final profile = Profile(
        birthDate: DateTime.utc(1990, 5, 1),
        sex: Sex.male,
        consent: const Consent(conditionsAndMedicines: true),
        noMedicines: true,
        completedOn: today,
      );
      final app = await open(tester, Routes.cutDown, store: storeFor(profile: profile));
      expect(find.text(formLine(CutDownForm.cupsOnly, mgShown: true)!), findsOneWidget);
      await tap(tester, find.text(startLabel));
      await next(tester);
      await next(tester);
      expect(find.text(whyTitle), findsOneWidget);
      await tap(tester, find.text(whyLabel(CaffeineWhy.appetiteOrWeight)));
      // The interim 4.4 check-in with the eating questions offered again.
      expect(find.text(appetiteCheckInLine), findsOneWidget);
      expect(find.text(rescreenLabel), findsOneWidget);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).has(CutDownFlag.checkInWanted), isTrue);
      await next(tester);
      await next(tester); // notes
      await tap(tester, find.text(addDrinkLabel));
      // Numbers off for mg: cups only.
      expect(find.text('1 cup a day'), findsOneWidget);
      await next(tester);
      expect(find.text(caffeineGoalLabel(CaffeineGoal.lessCaffeine)), findsNothing);
    });

    testWidgets('under 18: sweets are about adding and swapping, without counting', (tester) async {
      final profile = demoProfile().copyWith(birthDate: DateTime.utc(2009, 1, 1));
      final app = await open(
        tester,
        Routes.cutDown,
        cutDown: allKinds,
        store: storeFor(profile: profile),
      );
      expect(find.text(formLine(CutDownForm.addAndSwap, mgShown: true)!, skipOffstage: false), findsWidgets);
      expect(app.read(cutDownAccessProvider(CutDownKind.sweets)).counts, isFalse);
    });

    testWidgets('loss-of-control words get the GP line, never a label', (tester) async {
      await open(tester, Routes.cutDownKind(CutDownKind.sweets), cutDown: allKinds, store: bingeNotAnsweredStore());
      await tester.enterText(find.byType(EditableText), "I can't stop once I start");
      await next(tester);
      // Sweets start swap-first (binge-eating questions not answered), so the line
      // says so; never for caffeine, which is not about eating.
      expect(find.text('$lostControlLine ${formLine(CutDownForm.swapFirst, mgShown: false)}'), findsOneWidget);
    });

    testWidgets('caffeine: no loss-of-control line about eating, and no reflection of words never said', (
      tester,
    ) async {
      await open(tester, Routes.cutDownKind(CutDownKind.caffeine), store: storeFor(profile: knownMedicines()));
      await next(tester);
      expect(find.text(reflectionSkippedLine), findsOneWidget);
      expect(find.text(reflection(CutDownKind.caffeine)), findsNothing);
    });

    testWidgets("caffeine: \"I can't stop\" gets the reflection, not the eating line", (tester) async {
      await open(tester, Routes.cutDownKind(CutDownKind.caffeine), store: storeFor(profile: knownMedicines()));
      await tester.enterText(find.byType(EditableText), "I can't stop drinking coffee");
      await next(tester);
      expect(find.text(reflection(CutDownKind.caffeine)), findsOneWidget);
      expect(find.textContaining(lostControlLine), findsNothing);
    });

    for (final (words, fits) in [
      ('I want to be healthier', false),
      ('too many biscuits at work', false),
      ("Once I open a packet I can't stop", true),
    ]) {
      testWidgets(
        'sweets: "$words" ${fits ? 'gets the per-kind reflection' : 'is quoted back, no experience asserted'}',
        (tester) async {
          await open(tester, Routes.cutDownKind(CutDownKind.sweets), cutDown: allKinds);
          await tester.enterText(find.byType(EditableText), words);
          await next(tester);
          expect(find.text(reflection(CutDownKind.sweets)), fits ? findsOneWidget : findsNothing);
          expect(find.text(neutralReflection(words)), fits ? findsNothing : findsOneWidget);
        },
      );
    }

    // Fix round (2026-12-17): words with a red-flag or crisis sign are never quoted back.
    testWidgets('words with a red-flag sign are not quoted back', (tester) async {
      const words = 'sweets are the only thing that helps when I want to hurt myself';
      await open(tester, Routes.cutDownKind(CutDownKind.sweets), cutDown: allKinds);
      await tester.enterText(find.byType(EditableText), words);
      await next(tester);
      expect(checkRedFlags(words).level, isNot(RedFlagLevel.none));
      expect(find.text(neutralReflection(words)), findsNothing);
      expect(find.text(reflectionSkippedLine), findsOneWidget);
    });

    for (final (words, word) in [('my coffee addiction', 'addiction'), ('o dependență de cafea', 'dependență')]) {
      testWidgets('"$words": the person\'s own word is quoted back as typed', (tester) async {
        await open(tester, Routes.cutDownKind(CutDownKind.caffeine), store: storeFor(profile: knownMedicines()));
        await tester.enterText(find.byType(EditableText), words);
        await next(tester);
        expect(find.text(quotedWord(CutDownKind.caffeine, word)), findsOneWidget);
      });
    }

    testWidgets('no food-distance idea where distance is ruled out: swap-first and add-and-swap sweets', (
      tester,
    ) async {
      // Adult with the binge-eating questions not answered: swap-first (noDistance).
      final adult = await open(
        tester,
        Routes.cutDownKind(CutDownKind.sweets),
        cutDown: allKinds,
        store: bingeNotAnsweredStore(),
      );
      expect(adult.read(cutDownAccessProvider(CutDownKind.sweets)).has(CutDownFlag.noDistance), isTrue);
      await toEnvironment(tester);
      expect(find.text(sweetsDistanceIdea), findsNothing);
      expect(find.text('Fruit where you can see it'), findsOneWidget);
      // Under 18: add-and-swap, nothing counted.
      final minor = demoProfile().copyWith(birthDate: DateTime.utc(2009, 1, 1));
      final young = await open(
        tester,
        Routes.cutDownKind(CutDownKind.sweets),
        cutDown: allKinds,
        store: storeFor(profile: minor),
      );
      expect(young.read(cutDownAccessProvider(CutDownKind.sweets)).form, CutDownForm.addAndSwap);
      await toEnvironment(tester);
      expect(find.text(sweetsDistanceIdea), findsNothing);
      expect(find.text('Fruit where you can see it'), findsOneWidget);
      // With distance allowed the idea is there (the engine decides when).
      expect(environmentIdeas(CutDownKind.sweets, energyDrinks: false, distance: true), contains(sweetsDistanceIdea));
    });

    for (final energy in [false, true]) {
      testWidgets('caffeine: the energy-drink idea ${energy ? 'with' : 'without'} an energy drink in the usual day', (
        tester,
      ) async {
        await open(tester, Routes.cutDownKind(CutDownKind.caffeine), store: storeFor(profile: knownMedicines()));
        await next(tester);
        await next(tester);
        if (energy) await tap(tester, find.text(drinkName(CaffeineDrink.energyDrink)));
        await tap(tester, find.text(addDrinkLabel));
        await toEnvironment(tester);
        expect(find.text('No energy drinks in the fridge'), energy ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('insulin words open the check-in with the eating questions', (tester) async {
      await open(tester, Routes.cutDownKind(CutDownKind.sweetDrinks), cutDown: allKinds);
      await tester.enterText(find.byType(EditableText), 'I skip my insulin to make up for sweets');
      await next(tester);
      expect(find.text(insulinCheckInLine), findsOneWidget);
      expect(find.text(rescreenLabel), findsOneWidget);
    });
  });

  group('safety steps', () {
    testWidgets('doctor first: the plan waits for "My doctor knows"', (tester) async {
      final app = await open(tester, Routes.cutDownKind(CutDownKind.caffeine));
      await next(tester);
      await next(tester);
      await tap(tester, find.text(medicineConsentLabel));
      await tap(tester, find.text('Yes'));
      await next(tester);
      expect(find.text(doctorLine), findsOneWidget);
      expect(tester.widget<NouriButton>(find.widgetWithText(NouriButton, nextLabel)).onPressed, isNull);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.waitsForDoctor);
      await tap(tester, find.text(nextLabel)); // disabled: nothing happens
      expect(find.text(doctorLine), findsOneWidget);
      await tap(tester, find.text(doctorKnowsLabel));
      // A "Yes" names no medicine: the answer becomes "Yes, and my doctor
      // knows", and no class is stored (a medicine typed later still waits).
      expect(app.read(cutDownProvider).medicineAnswer, CaffeineMedicineAnswer.yesDoctorKnows);
      expect(app.read(cutDownProvider).doctorKnowsFor, isEmpty);
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, isNot(CutDownForm.waitsForDoctor));
      await next(tester);
      expect(find.text(doctorLine), findsNothing);
    });

    testWidgets('pregnancy: a fixed limit of about 200 mg, no taper, no stopping all at once', (tester) async {
      final profile = knownMedicines(demoProfile().copyWith(sex: Sex.female, pregnancy: Pregnancy.pregnant));
      final app = await open(tester, Routes.cutDownKind(CutDownKind.caffeine), store: storeFor(profile: profile));
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).form, CutDownForm.fixedLimit);
      await next(tester);
      await next(tester);
      await next(tester); // notes
      await tap(tester, find.text(addDrinkLabel));
      await next(tester);
      expect(find.text('Your limit: about 200 mg a day.'), findsOneWidget);
      await next(tester);
      expect(find.text(taperTitle), findsNothing);
      expect(find.text(stopAllLabel), findsNothing);
      expect(find.text(swapTitle), findsOneWidget);
    });

    testWidgets('a red flag goes to the emergency screen, never to withdrawal advice', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: caffeineGoal()),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.veryBad)));
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      // Yes to the first question, no to the rest.
      await tap(tester, find.text(yesLabel));
      final questions = find.text(noLabel).evaluate().length;
      for (var i = 1; i < questions; i++) {
        await tap(tester, find.text(noLabel).at(i));
      }
      await tap(tester, find.text(continueLabel));
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).hold, isTrue);
      expect(app.read(safetyProvider).events.last.rule, headacheRedFlagStop.id);
      expect(find.text(headacheRedFlagStop.headline), findsOneWidget);
      // Only the first answer is kept, never the red-flag answers.
      expect(app.read(cutDownProvider).checkIns.single.answer, HeadacheAnswer.veryBad);
    });

    // A yes to a level-3 question opens Continue at once: 112 never waits
    // behind the questions still to come (audit pre-pass round 2).
    testWidgets('a yes to the first (thunderclap) question opens 112 without answering the rest', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: caffeineGoal()),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.veryBad)));
      // Before any answer Continue is off.
      final button = find.widgetWithText(NouriButton, continueLabel);
      await tester.ensureVisible(button);
      expect(tester.widget<NouriButton>(button).onPressed, isNull);
      await tap(tester, find.text(yesLabel));
      expect(tester.widget<NouriButton>(button).onPressed, isNotNull);
      await tap(tester, find.text(continueLabel));
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).hold, isTrue);
      expect(app.read(safetyProvider).events.last.rule, headacheRedFlagStop.id);
    });

    testWidgets('a level-2 yes alone does not skip the remaining questions', (tester) async {
      await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: caffeineGoal()),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.veryBad)));
      final row = find
          .ancestor(of: find.text(redFlagQuestion(RedFlag.worseDayByDay)), matching: find.byType(Column))
          .first;
      await tap(tester, find.descendant(of: row, matching: find.text(yesLabel)));
      final button = find.widgetWithText(NouriButton, continueLabel);
      await tester.ensureVisible(button);
      expect(tester.widget<NouriButton>(button).onPressed, isNull);
    });

    // The check-in opens the 112 screen in the app's language (phase 8,
    // 2026-12-17): a Romanian app never gets the English screen.
    testWidgets('in a Romanian app the red flag opens the Romanian emergency screen', (tester) async {
      final store = storeWith((records) {
        unawaited(records.save(profileRecord, knownMedicines()));
        unawaited(records.save(cutDownRecord, caffeineGoal()));
        unawaited(records.save(settingsRecord, demoSettings().copyWith(language: Language.romanian)));
      });
      final app = await open(tester, Routes.today, store: store);
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.veryBad)));
      await tap(tester, find.text(yesLabel));
      final questions = find.text(noLabel).evaluate().length;
      for (var i = 1; i < questions; i++) {
        await tap(tester, find.text(noLabel).at(i));
      }
      await tap(tester, find.text(continueLabel));
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).events.last.lang, 'ro');
      expect(app.read(safetyProvider).events.last.rule, headacheRedFlagStopRo.id);
      expect(find.text(headacheRedFlagStopRo.headline), findsOneWidget);
      expect(find.text(EmergencyCopy.callButton('ro')), findsOneWidget);
      expect(find.text(headacheRedFlagStop.headline), findsNothing);
    });
  });

  group('the check-in', () {
    Future<ProviderContainer> checkIn(WidgetTester tester, HeadacheAnswer answer, {Profile? profile}) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(profile: profile ?? knownMedicines(), record: caffeineGoal()),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(answer)));
      return app;
    }

    Future<void> answerAll(WidgetTester tester, {String? yes}) async {
      if (yes != null) {
        await tester.ensureVisible(find.text(yes));
        await tester.pumpAndSettle();
      }
      final rows = find.text(noLabel).evaluate().length;
      for (var i = 0; i < rows; i++) {
        await tap(tester, find.text(noLabel).at(i));
      }
      if (yes != null) {
        final row = find.ancestor(of: find.text(yes), matching: find.byType(Column)).first;
        await tap(tester, find.descendant(of: row, matching: find.text(yesLabel)));
      }
      await tap(tester, find.text(continueLabel));
    }

    testWidgets('level 2: see a doctor soon, and the step holds', (tester) async {
      final app = await checkIn(tester, HeadacheAnswer.veryBad);
      await answerAll(tester, yes: redFlagQuestion(RedFlag.worseDayByDay));
      expect(find.text(levelTwoLine), findsOneWidget);
      expect(find.text(stepHeldLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
      expect(app.read(cutDownProvider).goal!.offerFrom, addDays(today, 7));
      expect(app.read(safetyProvider).hold, isFalse);
    });

    testWidgets('level 1: pain relievers on most days, talk to the GP; no product named', (tester) async {
      await checkIn(tester, HeadacheAnswer.aBit);
      await answerAll(tester, yes: painRelieversQuestion);
      expect(find.text(levelOneLine), findsOneWidget);
      expect(find.text(painRelieverLine), findsOneWidget);
    });

    testWidgets('level 0, hard: "hold this step" is pre-selected and kept', (tester) async {
      final app = await checkIn(tester, HeadacheAnswer.hard);
      await answerAll(tester);
      expect(find.text(commonLine), findsOneWidget);
      await tap(tester, find.text(doneLabel));
      expect(app.read(cutDownProvider).goal!.offerFrom, addDays(today, 7));
    });

    testWidgets('lithium: every check-in asks; unsteady walking is an emergency', (tester) async {
      final profile = demoProfile().copyWith(
        consent: const Consent(conditionsAndMedicines: true),
        medicines: const ['Lithium'],
      );
      final store = storeWith((records) {
        unawaited(records.save(profileRecord, profile));
        final record = caffeineGoal();
        unawaited(
          records.save(
            cutDownRecord,
            CutDownRecord(
              goal: record.goal,
              medicineAnswer: record.medicineAnswer,
              doctorKnowsFor: const {MedicineClass.lithium},
            ),
          ),
        );
      });
      final app = await open(tester, Routes.today, store: store);
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      expect(find.text(redFlagQuestion(RedFlag.lithiumShaking)), findsOneWidget);
      await answerAll(tester, yes: redFlagQuestion(RedFlag.lithiumUnsteady));
      expect(location(tester), Routes.emergency);
      expect(app.read(safetyProvider).events.last.rule, lithiumCaffeineStop.id);
    });

    // research/behaviour/headache-check.md (fact-checked 2026-12-17).
    Future<ProviderContainer> checkInOn(WidgetTester tester, CutDownRecord record, HeadacheAnswer answer) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: record),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(answer)));
      return app;
    }

    CutDownRecord baselineWeek() {
      final record = caffeineGoal(week: 0);
      return CutDownRecord(
        medicineAnswer: record.medicineAnswer,
        goal: CutDownGoal(
          kind: CutDownKind.caffeine,
          startedOn: addDays(today, -3),
          baseline: record.goal!.baseline,
          caffeineEnd: record.goal!.caffeineEnd,
        ),
      );
    }

    testWidgets('L1: the baseline week gets no withdrawal line, and "a bit" asks the full list', (tester) async {
      await checkInOn(tester, baselineWeek(), HeadacheAnswer.aBit);
      expect(find.text(_oldScreeningQuestion), findsNothing);
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      await answerAll(tester);
      expect(find.text(notUsualNoStepLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
      expect(find.text(keepStepLabel), findsNothing);
    });

    testWidgets('L1: "hard" in the baseline week is level 1 too, never the withdrawal line', (tester) async {
      await checkInOn(tester, baselineWeek(), HeadacheAnswer.hard);
      await answerAll(tester);
      expect(find.text(notUsualNoStepLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });

    testWidgets('L2: a headache first reported on day 5 after a step: level 1 and the full list', (tester) async {
      await checkInOn(tester, caffeineGoal(stepOn: addDays(today, -5)), HeadacheAnswer.aBit);
      expect(find.text(_oldScreeningQuestion), findsNothing);
      for (final flag in [
        RedFlag.thunderclap,
        RedFlag.feverStiffNeckOrRash,
        RedFlag.fever,
        RedFlag.confusionOrFainting,
        RedFlag.neurologicalSigns,
        RedFlag.headInjury,
        RedFlag.coughStrainOrPosture,
        RedFlag.worseDayByDay,
        RedFlag.newKind,
        RedFlag.painfulRedEye,
        RedFlag.vomiting,
        RedFlag.jawOrScalp,
        RedFlag.cancerOrWeakImmunity,
        RedFlag.newMedicine,
      ]) {
        expect(find.text(redFlagQuestion(flag), skipOffstage: false), findsOneWidget, reason: flag.name);
      }
      await answerAll(tester);
      expect(find.text(notUsualPatternLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });

    testWidgets('L2: already reported on day 1 of this step, day 5 is still inside the window', (tester) async {
      final record = caffeineGoal(stepOn: addDays(today, -5));
      final reported = CutDownRecord(
        medicineAnswer: record.medicineAnswer,
        goal: record.goal,
        checkIns: [CheckInRecord(date: addDays(today, -4), answer: HeadacheAnswer.aBit)],
      );
      await checkInOn(tester, reported, HeadacheAnswer.aBit);
      // G4: "a bit" asks the full list inside the window too.
      expect(find.text(_oldScreeningQuestion), findsNothing);
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      await answerAll(tester);
      expect(find.text(commonLine), findsOneWidget);
      expect(find.text(notUsualPatternLine), findsNothing);
    });

    CutDownRecord withCheckIns(CutDownRecord record, List<CheckInRecord> checkIns) =>
        CutDownRecord(medicineAnswer: record.medicineAnswer, goal: record.goal, checkIns: checkIns);

    testWidgets('L2: first reported on day 5, the day-6 check-in is still level 1 and the full list', (tester) async {
      final reported = withCheckIns(caffeineGoal(stepOn: addDays(today, -6)), [
        CheckInRecord(date: addDays(today, -1), answer: HeadacheAnswer.aBit),
      ]);
      await checkInOn(tester, reported, HeadacheAnswer.aBit);
      expect(find.text(_oldScreeningQuestion), findsNothing);
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      await answerAll(tester);
      expect(find.text(notUsualPatternLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });

    testWidgets('L2: a report on the step day itself does not carry day 3 into the window', (tester) async {
      final reported = withCheckIns(caffeineGoal(stepOn: addDays(today, -3)), [
        CheckInRecord(date: addDays(today, -3), answer: HeadacheAnswer.aBit),
      ]);
      await checkInOn(tester, reported, HeadacheAnswer.aBit);
      expect(find.text(_oldScreeningQuestion), findsNothing);
      await answerAll(tester);
      expect(find.text(notUsualPatternLine), findsOneWidget);
    });

    testWidgets('the window edge: 2 days after a step is inside', (tester) async {
      await checkInOn(tester, caffeineGoal(stepOn: addDays(today, -2)), HeadacheAnswer.aBit);
      // G4: "a bit" asks the full list inside the window too.
      expect(find.text(_oldScreeningQuestion), findsNothing);
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      await answerAll(tester);
      expect(find.text(commonLine), findsOneWidget);
      expect(find.text(notUsualPatternLine), findsNothing);
    });

    testWidgets('the window edge: 3 days after a step is outside', (tester) async {
      await checkInOn(tester, caffeineGoal(stepOn: addDays(today, -3)), HeadacheAnswer.aBit);
      expect(find.text(_oldScreeningQuestion), findsNothing);
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      await answerAll(tester);
      expect(find.text(notUsualPatternLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });

    testWidgets('L8: a new medicine is named even when another level-1 reason comes first', (tester) async {
      await checkInOn(tester, caffeineGoal(stepOn: addDays(today, -3)), HeadacheAnswer.aBit);
      await answerAll(tester, yes: redFlagQuestion(RedFlag.newMedicine));
      expect(find.text(notUsualPatternLine), findsOneWidget);
      expect(find.text(newMedicineLine), findsOneWidget);
    });

    // NICE CG150 1.1.1 (headache-check.md G3, G4): "a bit" on day 1 asks the
    // full list, and its answers count.
    testWidgets('G4: "a bit" on day 1 with a head injury is 112', (tester) async {
      await checkIn(tester, HeadacheAnswer.aBit);
      await answerAll(tester, yes: redFlagQuestion(RedFlag.headInjury));
      expect(location(tester), Routes.emergency);
    });

    testWidgets('G3: "a bit" on day 1 with a new kind of headache, under 50: the GP line', (tester) async {
      await checkIn(tester, HeadacheAnswer.aBit);
      await answerAll(tester, yes: redFlagQuestion(RedFlag.newKind));
      expect(find.text(notUsualPatternLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });

    // Browser review, 2026-12-17 (a Nouri choice, C; no behaviour evidence
    // either way): "very bad or unusual" with every answer no is never
    // called "common", and hold is pre-selected as for "hard".
    testWidgets('very bad with every answer no on day 1: the GP line, no "common", hold pre-selected', (tester) async {
      final app = await checkIn(tester, HeadacheAnswer.veryBad);
      await answerAll(tester);
      expect(find.text(veryBadLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
      expect(find.text(holdOfferLine), findsOneWidget);
      await tap(tester, find.text(doneLabel));
      expect(app.read(cutDownProvider).goal!.offerFrom, addDays(today, 7));
    });

    testWidgets('a yes under "a bit", then "Fine": the yes is cleared, Continue gives the fine line', (tester) async {
      await checkIn(tester, HeadacheAnswer.aBit);
      final row = find
          .ancestor(of: find.text(redFlagQuestion(RedFlag.thunderclap)), matching: find.byType(Column))
          .first;
      await tap(tester, find.descendant(of: row, matching: find.text(yesLabel)));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.fine)));
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsNothing);
      await tap(tester, find.text(continueLabel));
      expect(location(tester), isNot(Routes.emergency));
      expect(find.text(fineLine), findsOneWidget);
    });

    testWidgets('in Romanian the check-in says first that its questions are in English', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: caffeineGoal()),
      );
      app.read(settingsProvider.notifier)
        ..setLanguage(Language.romanian)
        ..setAddress(Address.informal);
      await tester.pumpAndSettle();
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      expect(find.text(englishOnlyNoteRoInformal), findsOneWidget);
      app.read(settingsProvider.notifier).setAddress(Address.formal);
      await tester.pumpAndSettle();
      expect(find.text(englishOnlyNoteRoFormal), findsOneWidget);
    });

    testWidgets('stopping all at once: day 1 is inside the window', (tester) async {
      final record = caffeineGoal();
      final stopped = CutDownRecord(
        medicineAnswer: record.medicineAnswer,
        goal: CutDownGoal(
          kind: CutDownKind.caffeine,
          startedOn: addDays(today, -1),
          baseline: record.goal!.baseline,
          caffeineEnd: record.goal!.caffeineEnd,
          stopAll: true,
          stepOn: addDays(today, -1),
        ),
      );
      await checkInOn(tester, stopped, HeadacheAnswer.aBit);
      // G4: "a bit" asks the full list inside the window too.
      expect(find.text(_oldScreeningQuestion), findsNothing);
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      await answerAll(tester);
      expect(find.text(commonLine), findsOneWidget);
    });

    testWidgets('L10: there most days for more than a week is the GP line, even on day 1 of a step', (tester) async {
      await checkIn(tester, HeadacheAnswer.aBit);
      expect(find.text(overAWeekQuestion), findsOneWidget);
      await answerAll(tester, yes: overAWeekQuestion);
      expect(find.text(levelOneLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });

    testWidgets('L11: the pain-reliever question asks about 10 or more days in the last month', (tester) async {
      await checkIn(tester, HeadacheAnswer.aBit);
      expect(find.text('Have you needed a pain reliever on 10 or more days in the last month?'), findsOneWidget);
    });

    testWidgets('L8: a new medicine at the start is level 1, its own line, and no withdrawal line', (tester) async {
      await checkIn(tester, HeadacheAnswer.hard);
      await answerAll(tester, yes: redFlagQuestion(RedFlag.newMedicine));
      expect(find.text(newMedicineLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });

    for (final flag in [RedFlag.fever, RedFlag.vomiting, RedFlag.jawOrScalp, RedFlag.painfulRedEye]) {
      testWidgets('level 2: ${flag.name} is "see a doctor soon" and the step holds', (tester) async {
        await checkIn(tester, HeadacheAnswer.hard);
        await answerAll(tester, yes: redFlagQuestion(flag));
        expect(find.text(levelTwoLine), findsOneWidget);
        expect(find.text(stepHeldLine), findsOneWidget);
        expect(find.text(commonLine), findsNothing);
      });
    }

    for (final flag in [
      RedFlag.thunderclap,
      RedFlag.feverStiffNeckOrRash,
      RedFlag.confusionOrFainting,
      RedFlag.neurologicalSigns,
    ]) {
      testWidgets('level 3: the reworded ${flag.name} question goes to the emergency screen', (tester) async {
        final app = await checkIn(tester, HeadacheAnswer.hard);
        await answerAll(tester, yes: redFlagQuestion(flag));
        expect(location(tester), Routes.emergency);
        expect(app.read(safetyProvider).events.last.rule, headacheRedFlagStop.id);
      });
    }

    testWidgets('pregnancy: a headache is never put down to withdrawal', (tester) async {
      final profile = knownMedicines(demoProfile().copyWith(sex: Sex.female, pregnancy: Pregnancy.pregnant));
      await checkIn(tester, HeadacheAnswer.aBit, profile: profile);
      await answerAll(tester);
      expect(find.text(pregnancyHeadacheText), findsOneWidget);
      expect(find.text(pregnancyReliefText), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });
  });

  group('the card on Today', () {
    testWidgets('caffeine: the check-in after a step, a drink tapped, the next step taken', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(
          profile: knownMedicines(),
          record: caffeineGoal(stepOn: addDays(today, -1)),
        ),
      );
      expect(find.text(checkInDueLine, skipOffstage: false), findsOneWidget);
      await tap(tester, find.text('Filter coffee', skipOffstage: false));
      expect(find.text('Today: about 90 mg'), findsOneWidget);
      await tap(tester, find.text(takeOneBackLabel));
      expect(app.read(cutDownProvider).taps, isEmpty);
    });

    testWidgets('caffeine: a week on, the next step is offered and taken only on a yes', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(
          profile: knownMedicines(),
          record: caffeineGoal(stepOn: addDays(today, -8)),
        ),
      );
      expect(find.text(nextStepLabel, skipOffstage: false), findsOneWidget);
      expect(app.read(cutDownProvider).goal!.week, 1);
      await tap(tester, find.text(nextStepLabel, skipOffstage: false));
      final goal = app.read(cutDownProvider).goal!;
      expect(goal.week, 2);
      expect(goal.stepOn, today);
    });

    testWidgets('a count with optional cue chips; taking one back is an edit', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      await tap(tester, find.bySemanticsLabel(addOneLabel));
      expect(find.text(countToday(1)), findsOneWidget);
      await tap(tester, find.text(cueChipLabel(CueChip.tired)));
      expect(app.read(cutDownProvider).events.single.cues, {CueChip.tired});
      await tap(tester, find.bySemanticsLabel(takeOneBackLabel));
      expect(app.read(cutDownProvider).events, isEmpty);
      expect(app.read(cutDownProvider).edits[today], 1);
    });

    testWidgets('after 3 weeks at the goal the next step is offered, and taken only on a yes', (tester) async {
      final record = CutDownRecord(
        goal: CutDownGoal(
          kind: CutDownKind.sweets,
          startedOn: addDays(today, -28),
          usualPerWeek: 14,
          steps: [GoalStep(from: addDays(today, -28), weekly: 11)],
          end: const EndGoal.oneADay(),
        ),
      );
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: record),
      );
      expect(find.text(advanceLine(7), skipOffstage: false), findsOneWidget);
      expect(app.read(cutDownProvider).goal!.weeklyGoal, 11);
      await tap(tester, find.text(nextStepLabel, skipOffstage: false));
      expect(app.read(cutDownProvider).goal!.weeklyGoal, 7);
    });

    testWidgets('the lapse sheet: kind words, the lost-control chip, no celebration after the fact', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal(lostControl: [addDays(today, -5)])),
      );
      await tap(tester, find.text(moreThanPlannedLabel, skipOffstage: false));
      expect(find.text(lapseSubtitle), findsOneWidget);
      await tap(tester, find.text(lostControlChip));
      expect(find.text(lapseLostControlLine), findsOneWidget);
      // Celebration days are planned, never marked after a heavier day (04 S4).
      expect(find.descendant(of: find.byType(CutDownLapseSheet), matching: find.text(celebrationLabel)), findsNothing);
      await tap(tester, find.text(lapseBackLabel));
      expect(app.read(cutDownProvider).lostControlDays, contains(today));
      // Two lost-control tags in 14 days: counting pauses, with the GP line.
      expect(app.read(cutDownAccessProvider(CutDownKind.sweets)).form, CutDownForm.paused);
      expect(find.text(lostControlPauseLine, skipOffstage: false), findsOneWidget);
      expect(find.bySemanticsLabel(addOneLabel), findsNothing);
    });

    testWidgets('a celebration is marked in advance only: before the first tap of the day (H "Lapses")', (
      tester,
    ) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      // No tap yet today: the chip is there and marks the day.
      expect(find.text(celebrationLabel, skipOffstage: false), findsOneWidget);
      await tap(tester, find.text(celebrationLabel, skipOffstage: false));
      expect(app.read(cutDownProvider).celebrations, contains(today));
      // Marked before the tap, it stays after it, and can still be taken off.
      await tap(tester, find.bySemanticsLabel(addOneLabel));
      expect(find.text(celebrationLabel, skipOffstage: false), findsOneWidget);
      await tap(tester, find.text(celebrationLabel, skipOffstage: false));
      expect(app.read(cutDownProvider).celebrations, isNot(contains(today)));
      // After a tap it cannot be marked again for today: the chip goes.
      expect(find.text(celebrationLabel, skipOffstage: false), findsNothing);
      final controller = app.read(cutDownProvider.notifier);
      controller.toggleCelebration();
      expect(app.read(cutDownProvider).celebrations, isNot(contains(today)));
      // A past day never; a later day always.
      controller.toggleCelebration(addDays(today, -2));
      expect(app.read(cutDownProvider).celebrations, isNot(contains(addDays(today, -2))));
      controller.toggleCelebration(addDays(today, 3));
      expect(app.read(cutDownProvider).celebrations, contains(addDays(today, 3)));
    });

    testWidgets('a tap taken back still counts as the first tap: no celebration after it', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      await tap(tester, find.bySemanticsLabel(addOneLabel));
      await tap(tester, find.bySemanticsLabel(takeOneBackLabel));
      expect(app.read(cutDownProvider).events.where((e) => e.date == today), isEmpty);
      expect(find.text(celebrationLabel, skipOffstage: false), findsNothing);
    });

    testWidgets('two lost-control reports on one day are two tags: counting pauses', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      for (var i = 0; i < 2; i++) {
        expect(app.read(cutDownAccessProvider(CutDownKind.sweets)).form, isNot(CutDownForm.paused));
        await tap(tester, find.text(moreThanPlannedLabel, skipOffstage: false));
        await tap(tester, find.text(lostControlChip));
        await tap(tester, find.text(lapseBackLabel));
        // The toast goes before the sheet opens again.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
      expect(app.read(cutDownProvider).lostControlDays, [today, today]);
      expect(app.read(cutDownAccessProvider(CutDownKind.sweets)).form, CutDownForm.paused);
    });

    testWidgets('the counter chip is one tag for its tap: off takes it back', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      final controller = app.read(cutDownProvider.notifier)..count(1);
      controller.tagLatest(lostControl: true);
      controller.tagLatest(lostControl: true);
      expect(app.read(cutDownProvider).lostControlDays, [today]);
      controller.tagLatest(lostControl: false);
      expect(app.read(cutDownProvider).lostControlDays, isEmpty);
    });

    testWidgets('the cue reminder says only its time, opens the plan, and can be removed', (tester) async {
      final store = storeFor(
        record: sweetsGoal(),
        habit: Habit(cue: 'sit down for lunch', action: 'have sparkling water', startedOn: today),
      );
      unawaited(
        UserRecords(store).save(
          reminderRecord,
          const ReminderRecord(
            settings: ReminderSettings(
              cue: CueReminder(minute: 15 * 60, weekdays: {3}),
            ),
          ),
        ),
      );
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: store,
        now: DateTime(2026, 12, 16, 15, 10),
      );
      expect(find.text('Your 15:00 plan'), findsOneWidget);
      await tap(tester, find.text('Open my plan'));
      expect(location(tester), '/habit');
      expect(find.text(habitLinkLabel), findsNothing); // the plan was not made for the goal
      expect(app.read(reminderRecordProvider).settings.cue, isNotNull);
      final picker = await open(tester, Routes.cutDown, cutDown: allKinds, store: store);
      expect(find.text(cueSetLine(15 * 60)), findsOneWidget);
      await tap(tester, find.text(removeCueLabel));
      expect(picker.read(reminderRecordProvider).settings.cue, isNull);
    });

    // Review finding 14: a goal of a kind this build hides counts as no goal,
    // so the plan screen links to no cutting-down page it would not show.
    testWidgets('the plan links to its goal only when this build shows the goal\'s kind', (tester) async {
      final record = sweetsGoal();
      final store = storeFor(
        record: CutDownRecord(goal: record.goal!.copyWith(planIsGoal: true)),
        habit: Habit(cue: 'sit down for lunch', action: 'have sparkling water', startedOn: today),
      );
      await open(tester, Routes.habit(), cutDown: allKinds, store: store);
      expect(find.text(habitLinkLabel, skipOffstage: false), findsOneWidget);
      await open(tester, Routes.habit(), cutDown: const {CutDownKind.sweetDrinks}, store: store);
      expect(find.text(habitLinkLabel, skipOffstage: false), findsNothing);
    });

    testWidgets('stopping the goal removes its cue reminder and the card', (tester) async {
      final app = await open(
        tester,
        Routes.cutDown,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      app.read(reminderRecordProvider.notifier).setCue(const CueReminder(minute: 900, weekdays: {1}));
      await tap(tester, find.text(stopGoalLabel));
      expect(app.read(cutDownProvider).goal, isNull);
      expect(app.read(cutDownProvider).history.single.kind, CutDownKind.sweets);
      expect(app.read(reminderRecordProvider).settings.cue, isNull);
      expect(app.read(hasCutDownGoalProvider), isFalse);
    });
  });

  group('the record', () {
    testWidgets('a reload keeps the goal and today\'s count', (tester) async {
      final store = storeFor(record: sweetsGoal());
      await open(tester, Routes.today, cutDown: allKinds, store: store);
      await tap(tester, find.bySemanticsLabel(addOneLabel));
      final again = await open(tester, Routes.today, cutDown: allKinds, store: store);
      expect(again.read(cutDownProvider).goal!.weeklyGoal, 11);
      expect(again.read(cutDownProvider).events, hasLength(1));
      expect(find.text(countToday(1), skipOffstage: false), findsOneWidget);
    });

    testWidgets('Export holds it; "Delete all" clears it', (tester) async {
      final store = storeFor(record: caffeineGoal());
      final export = buildExport(store, demoNow);
      expect((export['records'] as Map)['nouri.cutDown'], isNotNull);
      final app = await open(tester, Routes.me, store: store);
      await tap(tester, find.text('Delete all my data on this phone'));
      await tap(tester, find.text('Delete'));
      expect(store.documents.containsKey('cutDown'), isFalse);
      expect(app.read(cutDownProvider).goal, isNull);
      expect(app.read(hasCutDownGoalProvider), isFalse);
    });

    test('every field survives the JSON round trip', () {
      final record = CutDownRecord(
        goal: CutDownGoal(
          kind: CutDownKind.caffeine,
          startedOn: today,
          words: 'my afternoon coffee',
          baseline: [
            DrinkAt.atSlot(CaffeineDrink.espresso, DaySlot.morning, size: CupSize.large),
            const DrinkAt(CaffeineDrink.energyDrink, minute: 900, volumeMl: 500, labelMgPer100Ml: 30),
          ],
          caffeineEnd: CaffeineEndGoal.lessCaffeine(150),
          week: 2,
          stepOn: today,
          offerFrom: addDays(today, 7),
          swap: 'Herbal tea',
          planIsGoal: true,
        ),
        queued: CutDownKind.sweets,
        events: [
          CountedEvent(date: today, minute: 600, cues: const {CueChip.bored}, lostControl: true, treatingLow: true),
        ],
        taps: [
          CaffeineTap(
            date: today,
            drink: const DrinkAt(CaffeineDrink.blackTea, minute: 480, brew: Brew.decaf),
          ),
        ],
        lostControlDays: [today],
        edits: {today: 2},
        celebrations: {today},
        nameDay: DateTime.utc(2026, 6, 29),
        doctorKnowsFor: const {MedicineClass.lithium},
        medicineAnswer: CaffeineMedicineAnswer.yesDoctorKnows,
        bedtimeMinute: 22 * 60,
        why: CaffeineWhy.sleep,
        queuedPlan: const QueuedPlan(cue: 'get home', action: 'make tea'),
        checkIns: [CheckInRecord(date: today, answer: HeadacheAnswer.hard)],
        maintenance: CutDownMaintenance(
          kind: CutDownKind.sweetDrinks,
          mode: MaintenanceMode.weeklyEstimate,
          since: today,
          end: EndGoal.onlyWhenOut(3),
          lastStep: 3,
          estimates: {today: 4},
        ),
        history: [CutDownHistory(kind: CutDownKind.fastFood, from: addDays(today, -40), to: today, reached: true)],
      );
      final store = MemoryUserDataRepository();
      unawaited(UserRecords(store).save(cutDownRecord, record));
      final back = UserRecords(store).load(cutDownRecord)!;
      expect(cutDownRecord.encode(back), cutDownRecord.encode(record));
      expect(back.goal!.baseline.last.mg, 150);
      expect(back.maintenance!.end, EndGoal.onlyWhenOut(3));
    });
  });

  group('review fixes: check-ins without a step, easing, reached and maintenance', () {
    Future<void> answerNo(WidgetTester tester) async {
      final rows = find.text(noLabel).evaluate().length;
      for (var i = 0; i < rows; i++) {
        await tap(tester, find.text(noLabel).at(i));
      }
      await tap(tester, find.text(continueLabel));
    }

    testWidgets('stopping all at once is the step: its check-ins count from the start', (tester) async {
      final app = await open(
        tester,
        Routes.cutDownKind(CutDownKind.caffeine),
        store: storeFor(profile: knownMedicines()),
      );
      await next(tester);
      await next(tester);
      for (final slot in ['Morning', 'Midday']) {
        await tap(tester, find.text(slot));
        await tap(tester, find.text(addDrinkLabel));
      }
      await next(tester);
      await tap(tester, find.text('Less coffee'));
      await next(tester);
      await tap(tester, find.text(stopAllLabel));
      await next(tester); // swap
      await next(tester); // environment
      await next(tester); // plan
      await tap(tester, find.text(startGoalLabel));
      final goal = app.read(cutDownProvider).goal!;
      expect(goal.stopAll, isTrue);
      expect(goal.stepOn, today);
    });

    testWidgets('after stopping all at once, the day-1 check-in is due', (tester) async {
      final record = caffeineGoal(stepOn: addDays(today, -1), week: 0);
      final stopped = CutDownRecord(
        medicineAnswer: record.medicineAnswer,
        goal: CutDownGoal(
          kind: CutDownKind.caffeine,
          startedOn: addDays(today, -1),
          baseline: record.goal!.baseline,
          caffeineEnd: record.goal!.caffeineEnd,
          stopAll: true,
          stepOn: addDays(today, -1),
        ),
      );
      await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: stopped),
      );
      expect(find.text(checkInDueLine, skipOffstage: false), findsOneWidget);
    });

    testWidgets('no step yet: a headache more than 7 days after the start reaches the GP line', (tester) async {
      final record = caffeineGoal(week: 0);
      final noStep = CutDownRecord(
        medicineAnswer: record.medicineAnswer,
        goal: CutDownGoal(
          kind: CutDownKind.caffeine,
          startedOn: addDays(today, -10),
          baseline: record.goal!.baseline,
          caffeineEnd: record.goal!.caffeineEnd,
        ),
      );
      await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: noStep),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      // Nothing about withdrawal before the answer.
      expect(find.textContaining('common'), findsNothing);
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.aBit)));
      // Before any step a headache is outside the withdrawal window
      // (headache-check.md L1): the full list, no screening question.
      expect(find.text(_oldScreeningQuestion), findsNothing);
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      await answerNo(tester);
      expect(find.text(levelOneLine), findsOneWidget);
      expect(find.text(commonLine), findsNothing);
    });

    testWidgets('G4: "a bit" on day 1 asks every red flag, and no screening question', (tester) async {
      await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: caffeineGoal()),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.aBit)));
      expect(find.text(_oldScreeningQuestion), findsNothing);
      for (final flag in redFlagQuestions(answer: HeadacheAnswer.veryBad, lithium: false, pregnancyAsked: false)) {
        expect(find.text(redFlagQuestion(flag), skipOffstage: false), findsOneWidget, reason: flag.name);
      }
    });

    testWidgets('"hard" asks the red flags too', (tester) async {
      await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: caffeineGoal()),
      );
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.hard)));
      expect(find.text(redFlagQuestion(RedFlag.thunderclap)), findsOneWidget);
      expect(find.text(redFlagQuestion(RedFlag.worseDayByDay)), findsOneWidget);
    });

    testWidgets('pregnancy: no check-in tied to a step, no withdrawal words, no step held', (tester) async {
      final profile = knownMedicines(demoProfile().copyWith(sex: Sex.female, pregnancy: Pregnancy.pregnant));
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(
          profile: profile,
          record: caffeineGoal(stepOn: addDays(today, -1)),
        ),
      );
      expect(find.text(checkInDueLine, skipOffstage: false), findsNothing);
      // No celebration day under the fixed limit.
      expect(find.text(celebrationLabel, skipOffstage: false), findsNothing);
      await tap(tester, find.text(somethingWrongLabel, skipOffstage: false));
      expect(find.textContaining('common'), findsNothing);
      expect(find.textContaining('passes'), findsNothing);
      await tap(tester, find.text(headacheAnswerLabel(HeadacheAnswer.aBit)));
      await answerNo(tester);
      expect(find.text(pregnancyHeadacheText), findsOneWidget);
      expect(find.text(stepHeldLine), findsNothing);
      expect(app.read(cutDownProvider).goal!.offerFrom, isNull);
    });

    testWidgets('"make it easier" goes up toward the usual, twice never back down, never above it', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      final controller = app.read(cutDownProvider.notifier);
      expect(app.read(cutDownProvider).goal!.weeklyGoal, 11);
      expect(controller.goBackOneStep(), isTrue);
      expect(app.read(cutDownProvider).goal!.weeklyGoal, 14);
      expect(controller.goBackOneStep(), isFalse);
      expect(app.read(cutDownProvider).goal!.weeklyGoal, 14);
      expect(app.read(cutDownProvider).goal!.offerFrom, nextOfferFrom(today));
    });

    testWidgets('reached: maintenance keeps the usual; drift restarts at the last step, sized from the usual', (
      tester,
    ) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      final controller = app.read(cutDownProvider.notifier);
      controller.reach(MaintenanceMode.weeklyEstimate);
      var m = app.read(cutDownProvider).maintenance!;
      expect(m.usualPerWeek, 14);
      expect(m.lastStep, 11);
      expect(app.read(cutDownProvider).goal, isNull);
      // Two weekly estimates above the end goal (7 a week): drift.
      final record = app.read(cutDownProvider);
      final drifted = CutDownMaintenance(
        kind: m.kind,
        mode: m.mode,
        since: m.since,
        end: m.end,
        lastStep: m.lastStep,
        usualPerWeek: m.usualPerWeek,
        estimates: {addDays(today, -7): 9, today: 10},
      );
      expect(maintenanceDrift(maintenance: drifted, record: record, counts: true, today: today), isTrue);
      expect(maintenanceDrift(maintenance: drifted, record: record, counts: false, today: today), isFalse);
      m = drifted;
      app.read(cutDownProvider.notifier).state = record.copyWith(maintenance: () => m);
      await tester.pumpAndSettle();
      expect(find.text(driftLine, skipOffstage: false), findsOneWidget);
      await tap(tester, find.text(restartLabel, skipOffstage: false));
      final goal = app.read(cutDownProvider).goal!;
      expect(goal.weeklyGoal, 11);
      expect(goal.usualPerWeek, 14);
    });

    testWidgets('a reached goal under a gate that now forbids counts asks nothing and offers no restart', (
      tester,
    ) async {
      final profile = demoProfile().copyWith(birthDate: DateTime.utc(2009, 1, 1));
      final record = CutDownRecord(
        maintenance: CutDownMaintenance(
          kind: CutDownKind.sweets,
          mode: MaintenanceMode.keepCounting,
          since: addDays(today, -21),
          end: const EndGoal.oneADay(),
          lastStep: 7,
          usualPerWeek: 14,
        ),
        events: [for (var d = 1; d <= 21; d++) CountedEvent(date: addDays(today, -d), minute: 600, count: 3)],
      );
      await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(profile: profile, record: record),
      );
      expect(find.text(maintenanceTag, skipOffstage: false), findsOneWidget);
      expect(find.text(driftLine, skipOffstage: false), findsNothing);
      expect(find.bySemanticsLabel(addOneLabel), findsNothing);
    });

    testWidgets('keep counting: the counter stays, and counted drift offers the restart', (tester) async {
      final record = CutDownRecord(
        maintenance: CutDownMaintenance(
          kind: CutDownKind.sweets,
          mode: MaintenanceMode.keepCounting,
          since: addDays(today, -14),
          end: const EndGoal.oneADay(),
          lastStep: 7,
          usualPerWeek: 14,
        ),
        events: [for (var d = 1; d <= 14; d++) CountedEvent(date: addDays(today, -d), minute: 600, count: 2)],
      );
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: record),
      );
      expect(find.text(countToday(0), skipOffstage: false), findsOneWidget);
      expect(find.text(driftLine, skipOffstage: false), findsOneWidget);
      await tap(tester, find.text(restartLabel, skipOffstage: false));
      expect(app.read(cutDownProvider).goal!.weeklyGoal, 7);
    });

    testWidgets('caffeine reached: kept counting, the drinks stay; no weekly count question', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(profile: knownMedicines(), record: caffeineGoal(week: 3)),
      );
      expect(maintenanceModes(CutDownKind.caffeine), isNot(contains(MaintenanceMode.weeklyEstimate)));
      app.read(cutDownProvider.notifier).reach(MaintenanceMode.keepCounting);
      await tester.pumpAndSettle();
      final m = app.read(cutDownProvider).maintenance!;
      expect(m.caffeineEnd, const CaffeineEndGoal.lessCoffee(2));
      expect(m.baseline, hasLength(4));
      expect(m.lastWeek, 3);
      expect(find.text('Filter coffee', skipOffstage: false), findsOneWidget);
      expect(find.bySemanticsLabel('Add one: Filter coffee', skipOffstage: false), findsOneWidget);
      app.read(cutDownProvider.notifier).restartAtLastStep();
      final goal = app.read(cutDownProvider).goal!;
      expect(goal.week, 3);
      expect(goal.caffeineEnd, const CaffeineEndGoal.lessCoffee(2));
      expect(goal.baseline, hasLength(4)); // The restart is a step: a check-in the same day is inside the window.
      expect(caffeineWithdrawalWindow(goal: goal, record: app.read(cutDownProvider), today: today), isTrue);
    });

    testWidgets('stop tracking removes the cue reminder', (tester) async {
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      app.read(reminderRecordProvider.notifier).setCue(const CueReminder(minute: 900, weekdays: {1, 2, 3}));
      app.read(cutDownProvider.notifier).reach(MaintenanceMode.stopTracking);
      expect(app.read(reminderRecordProvider).settings.cue, isNull);
      expect(app.read(hasCutDownGoalProvider), isFalse);
    });

    testWidgets('a goal of a kind this build hides is kept, not shown', (tester) async {
      final app = await open(tester, Routes.today, demo: false, store: storeFor(record: sweetsGoal()));
      expect(app.read(cutDownProvider).goal, isNotNull);
      expect(app.read(hasCutDownGoalProvider), isFalse);
      expect(find.byType(CutDownCard, skipOffstage: false), findsNothing);
    });

    testWidgets('a hidden goal is not named in Me and does not block a shown one', (tester) async {
      final store = storeFor(record: sweetsGoal());
      await open(tester, Routes.me, demo: false, store: store);
      expect(find.text(meRowEmpty, skipOffstage: false), findsOneWidget);
      expect(find.text('Sweets', skipOffstage: false), findsNothing);
      final app = await open(tester, Routes.cutDown, demo: false, store: store);
      expect(find.text(queueLabel), findsNothing);
      expect(find.text(startLabel), findsOneWidget);
      app
          .read(cutDownProvider.notifier)
          .start(CutDownGoal(kind: CutDownKind.caffeine, startedOn: today, baseline: caffeineGoal().goal!.baseline));
      final record = app.read(cutDownProvider);
      expect(record.goal!.kind, CutDownKind.caffeine);
      expect(record.history.single.kind, CutDownKind.sweets);
    });

    test('a bad field drops only itself, not the record', () {
      final good = cutDownRecord.encode(sweetsGoal());
      final data = {
        ...good,
        'events': 'nonsense',
        'checkIns': [
          {'date': 'x'},
        ],
        'celebrations': null,
      };
      final read = cutDownRecord.decode(data);
      expect(read.goal!.weeklyGoal, 11);
      expect(read.events, isEmpty);
      expect(read.checkIns, isEmpty);
    });
  });

  group('final review fixes', () {
    testWidgets('caffeine: "hard" pauses the next step for a week, then it is offered again', (tester) async {
      final app = await open(
        tester,
        Routes.cutDown,
        store: storeFor(
          profile: knownMedicines(),
          record: caffeineGoal(stepOn: addDays(today, -8)),
        ),
      );
      final controller = app.read(cutDownProvider.notifier);
      controller.recordCheckIn(HeadacheAnswer.hard);
      controller.hold();
      final record = app.read(cutDownProvider);
      final access = app.read(cutDownAccessProvider(CutDownKind.caffeine));
      bool offeredOn(DateTime day) =>
          caffeineProgress(goal: record.goal!, record: record, access: access, today: day).nextOffered;
      expect(record.goal!.offerFrom, addDays(today, 7));
      expect(offeredOn(today), isFalse);
      expect(offeredOn(addDays(today, 6)), isFalse);
      expect(offeredOn(addDays(today, 7)), isTrue);
      expect(offeredOn(addDays(today, 30)), isTrue);
    });

    testWidgets('caffeine: "hard" with "keep going" still waits a week, never longer', (tester) async {
      final app = await open(
        tester,
        Routes.cutDown,
        store: storeFor(
          profile: knownMedicines(),
          record: caffeineGoal(stepOn: addDays(today, -8)),
        ),
      );
      app.read(cutDownProvider.notifier).recordCheckIn(HeadacheAnswer.veryBad);
      expect(app.read(cutDownProvider).goal!.offerFrom, addDays(today, 7));
      app.read(cutDownProvider.notifier).recordCheckIn(HeadacheAnswer.fine);
      expect(app.read(cutDownProvider).goal!.offerFrom, addDays(today, 7));
    });

    testWidgets('fast food: each rung without a count needs its own 3 full weeks', (tester) async {
      final app = await open(tester, Routes.cutDown, cutDown: allKinds);
      final access = app.read(cutDownAccessProvider(CutDownKind.fastFood));
      final start = addDays(today, -49);
      CutDownGoal goal(DateTime stepOn) => CutDownGoal(
        kind: CutDownKind.fastFood,
        startedOn: start,
        usualPerWeek: 5,
        steps: [GoalStep(from: start, weekly: 4)],
        end: const EndGoal.aFewAWeek(),
        fastFoodStep: FastFoodStep.planReplacementNight,
        stepOn: stepOn,
      );
      bool advance(DateTime stepOn) {
        final g = goal(stepOn);
        return countProgress(
          goal: g,
          record: CutDownRecord(goal: g),
          access: access,
          today: today,
        ).advance;
      }

      expect(advance(addDays(today, -7)), isFalse, reason: 'one week on the rung');
      expect(advance(addDays(today, -14)), isFalse, reason: 'two weeks on the rung');
      expect(advance(addDays(today, -21)), isTrue, reason: 'three full weeks on the rung');
    });

    testWidgets('on insulin, a later step that cuts a drink a day or more says to tell the diabetes team', (
      tester,
    ) async {
      final profile = knownMedicines(
        demoProfile().copyWith(conditions: {Condition.diabetes}, medicines: const ['Lantus']),
      ).copyWith(noMedicines: false);
      final record = CutDownRecord(
        goal: CutDownGoal(
          kind: CutDownKind.sweetDrinks,
          startedOn: addDays(today, -28),
          usualPerWeek: 14,
          steps: [GoalStep(from: addDays(today, -28), weekly: 10)],
          end: const EndGoal.oneADay(),
        ),
      );
      final app = await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(profile: profile, record: record),
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.sweetDrinks)).notes, contains(CutDownNote.tellTeamBeforeCut));
      expect(find.text(advanceLine(7), skipOffstage: false), findsOneWidget);
      expect(find.text(tellTeamLine, skipOffstage: false), findsOneWidget);
    });

    testWidgets('without insulin the advance offer has no diabetes-team line', (tester) async {
      final record = CutDownRecord(
        goal: CutDownGoal(
          kind: CutDownKind.sweetDrinks,
          startedOn: addDays(today, -28),
          usualPerWeek: 14,
          steps: [GoalStep(from: addDays(today, -28), weekly: 10)],
          end: const EndGoal.oneADay(),
        ),
      );
      await open(
        tester,
        Routes.today,
        cutDown: allKinds,
        store: storeFor(record: record),
      );
      expect(find.text(advanceLine(7), skipOffstage: false), findsOneWidget);
      expect(find.text(tellTeamLine, skipOffstage: false), findsNothing);
    });

    testWidgets('the cue reminder can be removed from Reminders after the goal is reached', (tester) async {
      final store = storeFor(record: sweetsGoal());
      final app = await open(tester, Routes.reminders, cutDown: allKinds, store: store);
      expect(find.text('Before your moment: 15:00', skipOffstage: false), findsNothing);
      app.read(reminderRecordProvider.notifier).setCue(const CueReminder(minute: 900, weekdays: {1, 2, 3}));
      app.read(cutDownProvider.notifier).reach(MaintenanceMode.keepCounting);
      await tester.pumpAndSettle();
      expect(find.text('Before your moment: 15:00', skipOffstage: false), findsOneWidget);
      await tap(tester, find.text(removeCueLabel));
      expect(app.read(reminderRecordProvider).settings.cue, isNull);
    });

    testWidgets('kept maintenance shows the cue line and its remove button in the picker', (tester) async {
      final app = await open(
        tester,
        Routes.cutDown,
        cutDown: allKinds,
        store: storeFor(record: sweetsGoal()),
      );
      app.read(reminderRecordProvider.notifier).setCue(const CueReminder(minute: 900, weekdays: {1}));
      app.read(cutDownProvider.notifier).reach(MaintenanceMode.weeklyEstimate);
      await tester.pumpAndSettle();
      expect(find.text(cueSetLine(900)), findsOneWidget);
      await tap(tester, find.text(removeCueLabel));
      expect(app.read(reminderRecordProvider).settings.cue, isNull);
    });

    testWidgets('stopping the habit plan removes its cue reminder', (tester) async {
      final app = await open(
        tester,
        '/habit',
        store: storeFor(
          habit: Habit(cue: 'sit down for lunch', action: 'have water', startedOn: today),
        ),
      );
      app.read(reminderRecordProvider.notifier).setCue(const CueReminder(minute: 900, weekdays: {1}));
      await tap(tester, find.text('Stop this plan'));
      expect(app.read(habitProvider), isNull);
      expect(app.read(reminderRecordProvider).settings.cue, isNull);
    });

    testWidgets('a paused goal plans no cue reminder; it comes back when the pause ends', (tester) async {
      final store = storeFor(record: sweetsGoal(lostControl: [today, today]));
      final app = await open(tester, Routes.today, cutDown: allKinds, store: store);
      app
          .read(reminderRecordProvider.notifier)
          .setCue(const CueReminder(minute: 15 * 60, weekdays: {1, 2, 3, 4, 5, 6, 7}));
      expect(app.read(cutDownAccessProvider(CutDownKind.sweets)).form, CutDownForm.paused);
      expect(app.read(cutDownCuePausedProvider), isTrue);
      final schedule = app.read(reminderScheduleProvider);
      expect(schedule.settings.cue, isNull);
      for (var k = 0; k < 7; k++) {
        expect(schedule.plannedFor(addDays(today, k)).where((r) => r.isCue), isEmpty);
      }
      app.read(cutDownProvider.notifier).stop();
      app
          .read(reminderRecordProvider.notifier)
          .setCue(const CueReminder(minute: 15 * 60, weekdays: {1, 2, 3, 4, 5, 6, 7}));
      expect(app.read(cutDownCuePausedProvider), isFalse);
      expect(app.read(reminderScheduleProvider).settings.cue, isNotNull);
    });

    testWidgets('a pregnant adult gets the adult energy-drink lines, never the under-18 one', (tester) async {
      final profile = knownMedicines(demoProfile().copyWith(sex: Sex.female, pregnancy: Pregnancy.pregnant));
      final record = CutDownRecord(
        medicineAnswer: CaffeineMedicineAnswer.noneOfThese,
        goal: CutDownGoal(
          kind: CutDownKind.caffeine,
          startedOn: addDays(today, -3),
          baseline: [DrinkAt.atSlot(CaffeineDrink.energyDrink, DaySlot.morning)],
          caffeineEnd: CaffeineEndGoal.lessCaffeine(100),
        ),
      );
      final app = await open(
        tester,
        Routes.today,
        store: storeFor(profile: profile, record: record),
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.caffeine)).limit?.reason, CaffeineLimitReason.pregnancy);
      final drink = find.textContaining(drinkName(CaffeineDrink.energyDrink), skipOffstage: false);
      await tap(tester, drink);
      expect(app.read(cutDownProvider).taps, hasLength(1));
      expect(find.text(minorEnergyDrinkLine, skipOffstage: false), findsNothing);
    });

    test('swaps: no coffee under 18; condition limits and the tyramine rule add nothing to check', () {
      expect(sweetDrinkSwaps(dietDrinks: false, sparkling: true, coffee: false), isNot(contains(coffeeSwap)));
      expect(sweetDrinkSwaps(dietDrinks: false, sparkling: true), contains(coffeeSwap));
      for (final limits in [(true, false), (false, true)]) {
        final fast = fastFoodSwaps(dietDrinks: false, conditionLimits: limits.$1, tyramine: limits.$2);
        expect(fast, isNot(contains('Add a salad or vegetable side')));
        final sweets = sweetsSwaps(conditionLimits: limits.$1, tyramine: limits.$2);
        expect(sweets, isNot(contains('Nuts')));
      }
      expect(fastFoodSwaps(dietDrinks: false), contains('Add a salad or vegetable side'));
    });

    testWidgets('sweet drinks while pregnant: coffee as a swap names the caffeine it adds', (tester) async {
      final profile = knownMedicines(demoProfile().copyWith(sex: Sex.female, pregnancy: Pregnancy.pregnant));
      final app = await open(
        tester,
        Routes.cutDownKind(CutDownKind.sweetDrinks),
        cutDown: allKinds,
        store: storeFor(profile: profile),
      );
      expect(app.read(cutDownAccessProvider(CutDownKind.sweetDrinks)).flags, contains(CutDownFlag.swapCaffeineNamed));
      var guard = 0;
      while (find.text(coffeeSwap).evaluate().isEmpty && guard++ < 12) {
        await next(tester);
      }
      await tap(tester, find.text(coffeeSwap));
      expect(find.textContaining('This swap adds', skipOffstage: false), findsOneWidget);
    });
  });
}
