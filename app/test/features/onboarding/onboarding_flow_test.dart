// First-run setup (0002 #5, 0003): taps through every step as a person
// would, and checks what is stored, what each answer switches on, and that
// the safety steps cannot be skipped.
import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/me_screen.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/onboarding/answers_screen.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/onboarding/steps/about_steps.dart';
import 'package:nouri/features/today_log/today_screen.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

/// Opens the app on [store] (default: a new, empty phone).
Future<ProviderContainer> open(
  WidgetTester tester, {
  MemoryUserDataRepository? store,
  String location = Routes.today,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: testOverrides(store: store ?? MemoryUserDataRepository()));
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

String location(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) => tap(tester, find.text(text));

Future<void> next(WidgetTester tester) => tapText(tester, 'Continue');

/// Types [text] into the field labelled [label].
Future<void> type(WidgetTester tester, String label, String text) async {
  final field = find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
    matching: find.byType(TextField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// The step's main button, to check whether it is enabled.
NouriButton button(WidgetTester tester, String label) =>
    tester.widget<NouriButton>(find.widgetWithText(NouriButton, label));

/// Answers the eating questions: [yes] of the five SCOFF items "Yes", and
/// "No" to losing control (the binge-eating questions' Q1).
Future<void> answerEatingQuestions(
  WidgetTester tester, {
  int yes = 0,
  String history = 'No',
  bool restricts = false,
}) async {
  await tapText(tester, history);
  final yesChips = find.widgetWithText(NouriChoiceChip, 'Yes');
  final noChips = find.widgetWithText(NouriChoiceChip, 'No');
  // The history question has its own "Yes"/"No": the SCOFF items follow it.
  for (var i = 0; i < 5; i++) {
    await tap(tester, (i < yes ? yesChips : noChips).at(i + 1));
  }
  await tap(tester, (restricts ? yesChips : noChips).at(6));
  await tap(tester, noChips.at(7));
}

/// Taps from the first step to the birth date: English, a name.
Future<void> startSetup(WidgetTester tester, {String name = 'Daniel'}) async {
  expect(find.text('Language'), findsOneWidget);
  await tapText(tester, 'English');
  await next(tester);
  await type(tester, 'What should Nouri call you? (optional)', name);
  await next(tester);
}

Future<void> enterBirthDate(
  WidgetTester tester,
  String day,
  String month,
  String year, {
  String done = 'Continue',
}) async {
  await type(tester, 'Day', day);
  await type(tester, 'Month', month);
  await type(tester, 'Year', year);
  await tapText(tester, done);
}

void main() {
  group('first run', () {
    testWidgets('a new phone opens setup, and no address skips it', (tester) async {
      await open(tester);
      expect(location(tester), '/setup/language');
      for (final address in [Routes.today, Routes.me, Routes.plan, Routes.recipe('fasole')]) {
        await open(tester, location: address);
        expect(location(tester), '/setup/language', reason: address);
      }
    });

    testWidgets('a whole setup, then the app uses the answers', (tester) async {
      final store = MemoryUserDataRepository();
      final c = await open(tester, store: store);
      await startSetup(tester);
      await enterBirthDate(tester, '1', '5', '1990');

      // Consent: both kinds switched on.
      expect(find.text('What may Nouri keep?'), findsOneWidget);
      await tapText(tester, 'Height and weight');
      await tapText(tester, 'Conditions, medicines and limits');
      await next(tester);

      await tapText(tester, 'Male');
      await next(tester);
      await type(tester, 'Height', '180');
      await type(tester, 'Weight', '80,5');
      await next(tester);
      await tapText(tester, 'Romania');
      await type(tester, 'City or town (optional)', 'Cluj-Napoca');
      await next(tester);

      // Male at birth: no pregnancy question.
      expect(find.text('How do you eat?'), findsOneWidget);
      await tapText(tester, 'No meat, but fish');
      await tapText(tester, 'Orthodox fasts, strict');
      await next(tester);

      expect(find.text('Foods you avoid'), findsOneWidget);
      await next(tester);

      await tapText(tester, 'ADHD');
      await next(tester);
      await type(tester, 'Add a medicine', 'Euthyrox 50');
      await tapText(tester, 'Add');
      expect(find.text('Euthyrox 50'), findsOneWidget);
      await next(tester);
      await tapText(tester, 'No limits');

      expect(find.text('A few questions about eating'), findsOneWidget);
      expect(button(tester, 'Continue').onPressed, isNull, reason: 'every question needs an answer');
      await answerEatingQuestions(tester);
      await next(tester);

      // A screened adult with a height and weight whose binge-eating answers
      // clear the gate (0003 part 4.1; audit prepass BC-1) is offered weight
      // loss; the "no" path of the last question is what answerEatingQuestions
      // taps.
      expect(find.text('Lose body fat'), findsOneWidget);
      expect(find.textContaining('Weight-loss goals are off'), findsNothing);
      await tapText(tester, 'Strength');
      await tapText(tester, 'Energy');
      await next(tester);

      expect(button(tester, 'Continue').onPressed, isNull, reason: 'numbers need a choice');
      await tapText(tester, 'Yes, show numbers');
      await next(tester);
      await tapText(tester, 'Active job or daily exercise');
      await tapText(tester, 'Yes');
      await next(tester);
      expect(find.textContaining('In your first two weeks'), findsNothing, reason: '1 a day needs no note');
      await tapText(tester, '2 a day, lunch and dinner');
      // 0012 taper: the choice is kept, and weeks 1–2 still send one a day.
      expect(
        find.text(
          'In your first two weeks Nouri sends just one a day, so reminders stay light while you settle in. '
          'Your choice starts after that.',
        ),
        findsOneWidget,
      );
      await next(tester);

      expect(find.text("You're set, Daniel"), findsOneWidget);
      expect(find.text('Numbers are on, as ranges one tap down.'), findsOneWidget);
      await tapText(tester, 'Start using Nouri');
      expect(find.byType(TodayScreen), findsOneWidget);

      final profile = c.read(profileProvider);
      expect(profile.isComplete, isTrue);
      expect(profile.name, 'Daniel');
      expect(profile.birthDate, DateTime.utc(1990, 5, 1));
      expect(profile.heightCm, 180);
      expect(profile.weightKg, 80.5);
      expect(profile.country, 'RO');
      expect(profile.city, 'Cluj-Napoca');
      expect(profile.eatingPattern, EatingPattern.pescatarian);
      expect(profile.fasting, Fasting.orthodoxStrict);
      expect(profile.conditions, {Condition.adhd});
      expect(profile.medicines, ['Euthyrox 50']);
      expect(profile.noLimits, isTrue);
      expect(profile.goals, {Goal.strength});
      expect(profile.whys, {Why.energy});
      expect(profile.activity, Activity.active);
      expect(profile.trains, isTrue);
      expect(c.read(settingsProvider).numbers, isTrue);
      expect(c.read(settingsProvider).reminders, 2);
      expect(c.read(numbersShownProvider), isTrue);

      // Stored on the device, without the SCOFF answers.
      final stored = storedJson(store, 'profile')!['data']! as Map<String, Object?>;
      expect(
        (stored['eatingScreen']! as Map).keys,
        unorderedEquals(['takenOn', 'positive', 'history', 'restrictsForOtherReasons', 'binge']),
      );

      // Me shows the person, their medicine and their answers.
      await tapText(tester, 'Me');
      expect(find.byType(MeScreen), findsOneWidget);
      expect(find.text('Daniel'), findsOneWidget);
      expect(find.text('1 added · Euthyrox 50'), findsOneWidget);
      await tapText(tester, 'Your answers');
      expect(find.byType(AnswersScreen), findsOneWidget);
      expect(find.text('1 May 1990'), findsOneWidget);
      expect(find.text('180 cm · 80,5 kg'), findsOneWidget);
      expect(find.text('Romania · Cluj-Napoca'), findsOneWidget);
      expect(find.text('ADHD'), findsOneWidget);
      expect(find.textContaining('Answered 16 December 2026'), findsOneWidget);
    });

    testWidgets('every step has a way back, says why it asks, and only safety steps cannot be skipped', (tester) async {
      await open(tester);
      await startSetup(tester);
      // Birth date: required.
      expect(find.text('Skip'), findsNothing);
      expect(find.textContaining('Why Nouri asks:'), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Back'));
      expect(location(tester), '/setup/welcome');
      expect(find.byType(TextField), findsOneWidget);
      await next(tester);
      await enterBirthDate(tester, '1', '5', '1990');
      await next(tester); // consent, nothing switched on
      // Sex: skippable.
      expect(find.text('Skip'), findsOneWidget);
      await tapText(tester, 'Skip');
      // Without consent: no height and weight, straight to where you live.
      expect(find.text('Where do you live?'), findsOneWidget);
      await tapText(tester, 'Skip');
      // Sex skipped: pregnancy is still asked, and cannot be skipped.
      expect(find.text('Does any of these apply now?'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.bySemanticsLabel('Back'), findsOneWidget);
      await tapText(tester, 'None of these');
      await next(tester);
      await tapText(tester, 'Skip'); // how you eat
      await next(tester); // avoid list
      // Without consent: no conditions, medicines or limits.
      expect(find.text('A few questions about eating'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      await answerEatingQuestions(tester);
      await next(tester);
      // No height and weight: not offered even though the binge-eating
      // answers clear the gate, and the reason is the missing body size.
      expect(find.text('Lose body fat'), findsNothing);
      expect(find.textContaining('without your height and weight'), findsOneWidget);
      await tapText(tester, 'Skip');
      expect(find.text('Skip'), findsNothing, reason: 'numbers need an answer');
      await tapText(tester, 'No numbers');
      await next(tester);
      await tapText(tester, 'Skip'); // activity
      await next(tester); // reminders: 1 pre-selected
      await tapText(tester, 'Start using Nouri');
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets('under 16: Nouri says it is for 16 and over and keeps nothing', (tester) async {
      final store = MemoryUserDataRepository();
      final c = await open(tester, store: store);
      await startSetup(tester, name: 'Ioana');
      expect(c.read(profileProvider).name, 'Ioana');
      await enterBirthDate(tester, '17', '12', '2010');
      expect(find.byType(TooYoungScreen), findsOneWidget);
      // The name typed a step before is not kept either.
      expect(c.read(profileProvider).name, '');
      expect(find.text('Nouri is for people 16 and over'), findsOneWidget);
      expect(c.read(profileProvider).birthDate, isNull);
      expect(storedJson(store, 'profile')?['data'], isNot(containsPair('birthDate', anything)));
      // There is no way into the app.
      await open(tester, store: store, location: Routes.today);
      expect(location(tester), '/setup/language');
    });

    testWidgets('a mistyped date is caught, the 16th birthday lets you in', (tester) async {
      final c = await open(tester);
      await startSetup(tester);
      await enterBirthDate(tester, '31', '2', '2000');
      expect(find.textContaining('That date does not look right'), findsOneWidget);
      await enterBirthDate(tester, '16', '12', '2010');
      expect(find.text('What may Nouri keep?'), findsOneWidget);
      expect(c.read(gatesProvider).ageGroup, AgeGroup.minor);
    });

    testWidgets('a reload in the middle resumes with the answers kept', (tester) async {
      final store = MemoryUserDataRepository();
      await open(tester, store: store);
      await startSetup(tester, name: 'Ana');
      await open(tester, store: store);
      expect(location(tester), '/setup/language');
      await next(tester);
      expect(find.text('Ana'), findsOneWidget);
    });
  });

  group('protections', () {
    /// Runs setup to the goals step with [birthYear] and eating answers.
    Future<ProviderContainer> toGoals(
      WidgetTester tester, {
      String birthYear = '1990',
      int scoffYes = 0,
      String history = 'No',
      String sex = 'Male',
      String? pregnancy,
    }) async {
      final c = await open(tester);
      await startSetup(tester);
      await enterBirthDate(tester, '1', '5', birthYear);
      await tapText(tester, 'Height and weight');
      await next(tester);
      await tapText(tester, sex);
      await next(tester);
      await type(tester, 'Height', '170');
      await type(tester, 'Weight', '70');
      await next(tester);
      await tapText(tester, 'Skip'); // place
      if (pregnancy != null) {
        await tapText(tester, pregnancy);
        await next(tester);
      }
      await tapText(tester, 'Skip'); // how you eat
      await next(tester); // avoid
      await answerEatingQuestions(tester, yes: scoffYes, history: history);
      await next(tester);
      return c;
    }

    testWidgets('a positive screen: no weight loss, numbers locked off, a kind GP note, never a result', (
      tester,
    ) async {
      final c = await toGoals(tester, scoffYes: 2);
      expect(find.text('Lose body fat'), findsNothing);
      expect(find.textContaining('because of what you told Nouri about eating'), findsOneWidget);
      await tapText(tester, 'Everyday health');
      await next(tester);
      expect(find.text('Numbers stay off'), findsOneWidget);
      expect(find.text('Yes, show numbers'), findsNothing);
      await next(tester);
      await tapText(tester, 'Skip'); // activity
      // At most 1 reminder a day under this gate (0012).
      expect(find.text('2 a day, lunch and dinner'), findsNothing);
      await next(tester);
      expect(find.textContaining('your GP can help'), findsOneWidget);
      for (final word in ['SCOFF result', 'positive', 'score', 'eating disorder']) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
      await tapText(tester, 'Start using Nouri');
      expect(c.read(numbersShownProvider), isFalse);

      // Me shows why, and offers no switch that would do nothing.
      await tapText(tester, 'Me');
      expect(find.text('Numbers: off'), findsOneWidget);
      expect(find.text('Numbers'), findsNothing);
    });

    testWidgets('"rather not say" gets the same protections as yes, without a GP note', (tester) async {
      final c = await toGoals(tester, history: "I'd rather not say");
      expect(find.text('Lose body fat'), findsNothing);
      expect(c.read(gatesProvider).numbersAllowed, isFalse);
      await tapText(tester, 'Everyday health');
      await next(tester);
      await next(tester); // numbers: kept off
      await tapText(tester, 'Skip'); // activity
      expect(find.text('2 a day, lunch and dinner'), findsNothing);
      await next(tester);
      expect(find.text('Start using Nouri'), findsOneWidget);
      expect(find.textContaining('your GP can help'), findsNothing);
    });

    testWidgets('the eating questions can be declined: numbers and weight loss stay off, nothing else', (tester) async {
      final c = await open(tester);
      await startSetup(tester);
      await enterBirthDate(tester, '1', '5', '1990');
      await tapText(tester, 'Height and weight');
      await next(tester);
      await tapText(tester, 'Male');
      await next(tester);
      await type(tester, 'Height', '180');
      await type(tester, 'Weight', '80');
      await next(tester);
      await tapText(tester, 'Skip'); // place
      await tapText(tester, 'Skip'); // how you eat
      await next(tester); // avoid
      expect(find.text('A few questions about eating'), findsOneWidget);
      await tapText(tester, 'Not now: keep numbers and weight goals off');
      expect(find.text('What do you want from Nouri?'), findsOneWidget);
      expect(c.read(profileProvider).eatingScreen, isNull);
      expect(find.text('Lose body fat'), findsNothing);
      // Not answered (SG-21): answering them, from Me, Your answers, is what
      // brings the goal back, and the reason says so.
      expect(
        find.textContaining(
          'Weight-loss goals are off until all the eating questions are answered (you can answer them in Me, '
          'under "Your answers")',
        ),
        findsOneWidget,
      );
      await tapText(tester, 'Skip');
      expect(
        find.text(
          'Numbers stay off until all the eating questions are answered. You can answer them in Me, under '
          '"Your answers".',
        ),
        findsOneWidget,
      );
      await next(tester);
      await tapText(tester, 'Skip'); // activity
      // Declining is not the eating-disorder gate: reminders are the person's choice (0012).
      expect(find.text('3 a day, every meal'), findsOneWidget);
      await next(tester);
      expect(find.textContaining('your GP can help'), findsNothing);
      await tapText(tester, 'Start using Nouri');
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets('reported binge eating alone: the protections say why, and the conditions note says so', (
      tester,
    ) async {
      // Verify round 1: every eating answer "No", only the chip ticked.
      final store = storeWith(
        (records) => records.save(
          profileRecord,
          demoProfile().copyWith(
            consent: const Consent(body: true, conditionsAndMedicines: true),
            heightCm: 170,
            weightKg: 70,
            conditions: const {Condition.bingeEating},
          ),
        ),
      );
      final c = await open(tester, store: store, location: Routes.setup(SetupStep.conditions, editing: true));
      expect(c.read(gatesProvider).weightLossAllowed, isFalse);
      expect(find.textContaining('No condition changes your plan yet'), findsNothing);
      expect(find.textContaining("Binge eating also switches on Nouri's eating protections"), findsOneWidget);
      expect(find.textContaining('reminders held to one a day'), findsOneWidget);
      // Verify round 4: the note names the drinks change for heart, kidney
      // and liver disease (hydration rule 2).
      expect(
        find.textContaining('Heart failure, kidney disease and liver disease change one thing: Nouri sets no drinks'),
        findsOneWidget,
      );

      // Verify round 3: the setup reminders step says why only 0 or 1.
      await open(tester, store: store, location: Routes.setup(SetupStep.reminders, editing: true));
      expect(find.textContaining('2 a day'), findsNothing);
      expect(
        find.text('Nouri keeps it to one a day because of what you told Nouri about eating, or none if you prefer.'),
        findsOneWidget,
      );

      await open(tester, store: store, location: Routes.setup(SetupStep.goals, editing: true));
      expect(find.text('Lose body fat'), findsNothing);
      expect(find.textContaining('your answers about eating'), findsNothing);
      expect(find.textContaining('because of what you told Nouri about eating'), findsOneWidget);

      await open(tester, store: store, location: Routes.setup(SetupStep.numbers, editing: true));
      expect(find.textContaining('your answers about eating'), findsNothing);
      expect(find.textContaining('because of what you told Nouri about eating'), findsOneWidget);
    });

    testWidgets('the done screen never says "nothing changes" when binge eating set the protections', (tester) async {
      // Verify round 2: only the chip ticked, every eating answer "No".
      Future<void> done(Set<Condition> conditions) async {
        final store = storeWith(
          (records) => records.save(
            profileRecord,
            demoProfile().copyWith(
              consent: const Consent(body: true, conditionsAndMedicines: true),
              heightCm: 170,
              weightKg: 70,
              conditions: conditions,
            ),
          ),
        );
        await open(tester, store: store, location: Routes.setup(SetupStep.done, editing: true));
      }

      await done(const {Condition.bingeEating});
      expect(find.textContaining('Nothing changes because of it yet'), findsNothing);
      expect(find.textContaining('Binge eating switches on the eating protections'), findsOneWidget);
      expect(find.textContaining('reminders held to one a day'), findsOneWidget);
      expect(find.textContaining('your GP can help'), findsWidgets);

      // Control: another condition still changes nothing yet.
      await done(const {Condition.depression});
      expect(find.textContaining('Nothing changes because of it yet'), findsOneWidget);
      expect(find.textContaining('Binge eating switches on'), findsNothing);
      expect(find.textContaining('no drinks target'), findsNothing);

      // Verify round 4: heart, kidney or liver disease drop the drinks
      // target (hydration rule 2), so the line says so.
      for (final fluid in [Condition.heartFailure, Condition.kidneyDisease, Condition.liverDisease]) {
        await done({fluid});
        expect(find.textContaining('Nothing changes because of it yet'), findsNothing);
        expect(find.textContaining('Nouri sets no drinks target of its own'), findsOneWidget);
      }
      await done(const {Condition.bingeEating, Condition.kidneyDisease});
      expect(find.textContaining('Binge eating switches on'), findsOneWidget);
      expect(find.textContaining('Nouri sets no drinks target of its own'), findsOneWidget);
    });

    testWidgets('16 and 17: numbers off for age, no weight loss', (tester) async {
      await toGoals(tester, birthYear: '2009');
      expect(find.text('Lose body fat'), findsNothing);
      expect(find.textContaining('Weight-loss goals are off under 18'), findsOneWidget);
      await tapText(tester, 'Skip');
      expect(find.textContaining('Numbers stay off under 18'), findsOneWidget);
    });

    testWidgets('pregnancy: no weight loss, and an honest note about the example meals', (tester) async {
      await toGoals(tester, sex: 'Female', pregnancy: 'Pregnant');
      expect(find.text('Lose body fat'), findsNothing);
      expect(find.textContaining('during pregnancy'), findsOneWidget);
    });
  });

  group('editing from Me', () {
    Future<ProviderContainer> openAnswers(WidgetTester tester, {Profile? profile}) async {
      final store = storeWith((records) {
        if (profile != null) records.save(profileRecord, profile);
      });
      final c = await open(tester, store: store, location: Routes.me);
      await tapText(tester, 'Your answers');
      return c;
    }

    testWidgets('eating answers without the binge-eating questions are prompted, and answering clears it', (
      tester,
    ) async {
      // Saved before the binge-eating questions existed: no binge value.
      final old = demoProfile();
      final c = await openAnswers(
        tester,
        profile: old.copyWith(
          eatingScreen: EatingScreen(
            takenOn: old.eatingScreen!.takenOn,
            positive: false,
            history: EatingDisorderHistory.no,
            restrictsForOtherReasons: false,
          ),
        ),
      );
      expect(c.read(profileProvider).eatingScreen!.binge, BingeScreen.notAvailable);
      // Not screened until they are answered (SG-21).
      expect(c.read(gatesProvider).numbersLocks, {NumbersLock.notScreened});
      expect(c.read(gatesProvider).deficitBlocks, contains(DeficitBlock.notScreened));
      expect(find.textContaining('the last three are not answered yet'), findsOneWidget);
      await tapText(tester, 'Questions about eating');
      await answerEatingQuestions(tester);
      await tapText(tester, 'Save');
      expect(c.read(profileProvider).eatingScreen!.binge, BingeScreen.negative);
      expect(find.textContaining('the last three are not answered yet'), findsNothing);
      expect(find.textContaining('take them again'), findsOneWidget);
      expect(c.read(gatesProvider).numbersLocks, isEmpty);
    });

    testWidgets('a changed name shows on Me and the household; Back leaves without saving', (tester) async {
      final c = await openAnswers(tester);
      await tapText(tester, 'Name');
      expect(find.text('Save'), findsOneWidget);
      expect(find.textContaining(' of '), findsNothing, reason: 'no setup progress when editing');
      await type(tester, 'What should Nouri call you? (optional)', 'Mara');
      await tap(tester, find.bySemanticsLabel('Back'));
      expect(c.read(profileProvider).name, '');
      await tapText(tester, 'Name');
      await type(tester, 'What should Nouri call you? (optional)', 'Mara');
      await tapText(tester, 'Save');
      expect(find.byType(AnswersScreen), findsOneWidget);
      expect(find.text('Mara'), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Back'));
      expect(find.text('Mara'), findsOneWidget);
    });

    testWidgets('switching consent off deletes what it covered', (tester) async {
      final c = await openAnswers(
        tester,
        profile: demoProfile().copyWith(consent: const Consent(body: true), heightCm: 170, weightKg: 70),
      );
      expect(find.text('170 cm · 70 kg'), findsOneWidget);
      await tapText(tester, 'What Nouri may keep');
      await tapText(tester, 'Height and weight');
      await tapText(tester, 'Save');
      expect(find.text('Removed from this phone: height and weight.'), findsOneWidget);
      expect(c.read(profileProvider).heightCm, isNull);
      expect(find.text('Height and weight'), findsNothing);
    });

    // 0003 part 6 (2026-12-17): the reported condition goes with its
    // consent or its untick; its protections stay only as an eating answer
    // the person confirms on screen, else 0003 part 4.1's declined route.
    Profile reportedBingeEating() => demoProfile().copyWith(
      consent: const Consent(body: true, conditionsAndMedicines: true),
      heightCm: 170,
      weightKg: 70,
      conditions: const {Condition.bingeEating},
    );

    testWidgets('the consent screen says before consent what happens to binge eating when it is switched off', (
      tester,
    ) async {
      await openAnswers(tester, profile: reportedBingeEating());
      await tapText(tester, 'What Nouri may keep');
      expect(find.textContaining('Switching one off later deletes what it covered'), findsOneWidget);
      expect(
        find.textContaining('Nouri first asks whether to keep its eating protections as an eating answer'),
        findsOneWidget,
      );
      expect(find.textContaining('including an eating answer you choose to keep'), findsOneWidget);
    });

    testWidgets('withdrawing the conditions consent asks; keeping them records an eating answer only', (tester) async {
      final c = await openAnswers(tester, profile: reportedBingeEating());
      expect(c.read(gatesProvider).maxReminders, 1);
      await tapText(tester, 'What Nouri may keep');
      await tapText(tester, 'Conditions, medicines and limits');
      await tapText(tester, 'Save');
      expect(find.text('Keep the eating protections?'), findsOneWidget);
      expect(find.textContaining('Nouri records "Yes" to "Have you ever had an eating disorder?"'), findsOneWidget);
      await tapText(tester, 'Keep them as an eating answer');
      expect(
        find.text(
          'Removed from this phone: conditions, medicines and limits. '
          'The eating protections stay on, kept as an eating answer.',
        ),
        findsOneWidget,
      );
      final profile = c.read(profileProvider);
      expect(profile.conditions, isEmpty);
      expect(profile.consent.conditionsAndMedicines, isFalse);
      expect(profile.eatingScreen!.history, EatingDisorderHistory.yes);
      expect(profile.toJson().toString().contains('bingeEating'), isFalse);
      final gates = c.read(gatesProvider);
      expect(gates.numbersAllowed, isFalse);
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.suggestGp, isTrue);
      expect(gates.maxReminders, 1);

      // Another step saved while consent is off: nothing more is asked, still kept.
      c.read(profileProvider.notifier).save(c.read(profileProvider).copyWith(goals: {Goal.loseWeight}));
      expect(c.read(gatesProvider).weightLossAllowed, isFalse);
    });

    testWidgets('closing the question saves nothing: binge eating and the consent stay as they were', (tester) async {
      final c = await openAnswers(tester, profile: reportedBingeEating());
      await tapText(tester, 'What Nouri may keep');
      await tapText(tester, 'Conditions, medicines and limits');
      await tapText(tester, 'Save');
      await tap(tester, find.bySemanticsLabel('Close'));
      expect(find.text('Keep the eating protections?'), findsNothing);
      final profile = c.read(profileProvider);
      expect(profile.conditions, {Condition.bingeEating});
      expect(profile.consent.conditionsAndMedicines, isTrue);
      expect(find.text('What may Nouri keep?'), findsOneWidget, reason: 'still on the consent step');
    });

    testWidgets('unticking after setup and letting them go: nothing is kept, and answering again is the way back', (
      tester,
    ) async {
      final c = await openAnswers(tester, profile: reportedBingeEating());
      await tapText(tester, 'Conditions');
      await tapText(tester, 'Binge eating');
      await tapText(tester, 'Save');
      expect(find.text('Keep the eating protections?'), findsOneWidget);
      expect(find.textContaining('Your earlier eating answers are cleared too'), findsOneWidget);
      await tapText(tester, 'Let them go');
      expect(
        find.text(
          'Binge eating is not kept. Numbers and weight-loss goals stay off until you answer the eating questions.',
        ),
        findsOneWidget,
      );
      final profile = c.read(profileProvider);
      expect(profile.conditions, isEmpty);
      expect(profile.eatingScreen, isNull);
      var gates = c.read(gatesProvider);
      expect(gates.numbersLocks, {NumbersLock.notScreened});
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.suggestGp, isFalse);

      // The way out 0003 part 4.1 allows: the eating questions, answered again.
      await tapText(tester, 'Questions about eating');
      await answerEatingQuestions(tester);
      await tapText(tester, 'Save');
      gates = c.read(gatesProvider);
      expect(gates.numbersAllowed, isTrue);
      // Answered again with the binge-eating questions clearing the gate:
      // nothing holds weight loss any more (prepass BC-1).
      expect(gates.deficitBlocks, isEmpty);
    });

    testWidgets('a "rather not say" to the binge-eating questions is kept on letting go, and the sheet says so', (
      tester,
    ) async {
      final c = await openAnswers(
        tester,
        profile: reportedBingeEating().copyWith(
          eatingScreen: EatingScreen(
            takenOn: DateTime.utc(2026, 12, 1),
            positive: false,
            history: EatingDisorderHistory.no,
            restrictsForOtherReasons: false,
            binge: BingeScreen.declined,
          ),
        ),
      );
      await tapText(tester, 'Conditions');
      await tapText(tester, 'Binge eating');
      await tapText(tester, 'Save');
      expect(find.text('Keep the eating protections?'), findsOneWidget);
      expect(find.textContaining('Your "Rather not say" answer still keeps numbers off'), findsOneWidget);
      expect(find.textContaining('Your earlier eating answers are cleared too'), findsNothing);
      await tapText(tester, 'Let them go');
      final profile = c.read(profileProvider);
      expect(profile.conditions, isEmpty);
      expect(profile.eatingScreen?.binge, BingeScreen.declined);
    });

    testWidgets('a positive binge-eating screen already keeps the protections: nothing is asked', (tester) async {
      final c = await openAnswers(
        tester,
        profile: reportedBingeEating().copyWith(
          eatingScreen: EatingScreen(
            takenOn: DateTime.utc(2026, 12, 1),
            positive: false,
            history: EatingDisorderHistory.no,
            restrictsForOtherReasons: false,
            binge: BingeScreen.positive,
          ),
        ),
      );
      await tapText(tester, 'Conditions');
      await tapText(tester, 'Binge eating');
      await tapText(tester, 'Save');
      expect(find.text('Keep the eating protections?'), findsNothing);
      expect(find.text('Your eating answers keep the eating protections on.'), findsOneWidget);
      final profile = c.read(profileProvider);
      expect(profile.conditions, isEmpty);
      expect(profile.eatingScreen?.binge, BingeScreen.positive);
    });

    testWidgets('a positive screen already keeps the protections: nothing is asked, and the toast says why', (
      tester,
    ) async {
      final c = await openAnswers(
        tester,
        profile: reportedBingeEating().copyWith(
          eatingScreen: EatingScreen(
            takenOn: DateTime.utc(2026, 12, 1),
            positive: true,
            history: EatingDisorderHistory.no,
            restrictsForOtherReasons: false,
          ),
        ),
      );
      await tapText(tester, 'Conditions');
      await tapText(tester, 'Binge eating');
      await tapText(tester, 'Save');
      expect(find.text('Keep the eating protections?'), findsNothing);
      expect(find.text('Your eating answers keep the eating protections on.'), findsOneWidget);
      expect(c.read(profileProvider).conditions, isEmpty);
      expect(c.read(gatesProvider).numbersAllowed, isFalse);
      expect(c.read(gatesProvider).suggestGp, isTrue);
    });

    testWidgets('taking the eating questions again never lifts a protection', (tester) async {
      final positive = demoProfile().copyWith(
        eatingScreen: EatingScreen(
          takenOn: DateTime.utc(2026, 9, 1),
          positive: true,
          history: EatingDisorderHistory.no,
          restrictsForOtherReasons: false,
        ),
      );
      final c = await openAnswers(tester, profile: positive);
      await tapText(tester, 'Questions about eating');
      await answerEatingQuestions(tester);
      await tapText(tester, 'Save');
      expect(c.read(profileProvider).eatingScreen!.positive, isTrue);
      expect(c.read(profileProvider).eatingScreen!.takenOn, DateTime.utc(2026, 12, 16));
      expect(c.read(gatesProvider).numbersAllowed, isFalse);
      // The kind GP note stays reachable after setup.
      expect(find.byType(AnswersScreen), findsOneWidget);
      expect(find.textContaining('your GP can help'), findsOneWidget);
    });

    testWidgets('under 16 when editing the date: nothing is changed', (tester) async {
      final c = await openAnswers(tester);
      await tapText(tester, 'Date of birth');
      await enterBirthDate(tester, '1', '1', '2015', done: 'Save');
      expect(find.byType(TooYoungScreen), findsOneWidget);
      expect(find.textContaining('Nouri has not saved that date. Your answers are as they were.'), findsOneWidget);
      await tapText(tester, 'Change the date');
      expect(find.text('When were you born?'), findsOneWidget);
      expect(c.read(profileProvider).birthDate, DateTime.utc(1990, 5, 1));
    });

    testWidgets('choosing Română says plainly what is still English', (tester) async {
      // Audit pre-pass FSD-5 / BPS-5: the language step said so only inside "Why".
      await open(tester);
      expect(find.textContaining('Only the tab bar is in Romanian so far'), findsNothing);
      await tapText(tester, 'Română');
      expect(find.textContaining('Only the tab bar is in Romanian so far'), findsOneWidget);
      expect(find.textContaining('tu or dumneavoastră will apply to those screens as they arrive'), findsOneWidget);
    });

    testWidgets('under 16 when editing the date: the answers can be deleted from there', (tester) async {
      // Audit pre-pass FSD-7: someone who says they are under 16 had no way
      // to act on it; Nouri kept every stored answer.
      final c = await openAnswers(tester);
      await tapText(tester, 'Date of birth');
      await enterBirthDate(tester, '1', '1', '2015', done: 'Save');
      expect(find.textContaining("If you are under 16, Nouri can't keep them"), findsOneWidget);
      await tapText(tester, 'Delete my data');
      expect(find.text('Delete all my data?'), findsOneWidget);
      await tapText(tester, 'Delete');
      expect(c.read(profileProvider).isComplete, isFalse);
      expect(location(tester), '/setup/language');
    });
  });
}
