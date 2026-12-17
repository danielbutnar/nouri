// Audit pre-pass FSD-1: setup cannot end without the age step. A profile with
// only `completedOn` never reaches Today, a typed `#/setup/done` lands on the
// birth date, Back after the under-16 screen never reaches a later step, and
// "Start using Nouri" opens the first unanswered required step.
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/onboarding/steps/about_steps.dart';
import 'package:nouri/router.dart';

import '../../support/seed.dart';
import 'onboarding_flow_test.dart';

MemoryUserDataRepository _with(Profile profile) {
  final store = MemoryUserDataRepository();
  final records = UserRecords(store, clock: () => demoNow);
  records.save(profileRecord, profile);
  return store;
}

GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first));

void main() {
  test('firstUnanswered: the birth date first, then pregnancy, the eating questions and numbers', () {
    final today = demoNow;
    final all = stepsFor(Profile.empty);
    expect(firstUnanswered(all, Profile.empty.copyWith(completedOn: today), const {}, today), SetupStep.birthDate);
    final under16 = Profile(birthDate: DateTime.utc(2012, 5, 1));
    expect(firstUnanswered(all, under16, const {}, today), SetupStep.birthDate);
    final adult = Profile(birthDate: DateTime.utc(1990, 5, 1));
    expect(firstUnanswered(stepsFor(adult), adult, const {}, today), SetupStep.pregnancy);
    final male = adult.copyWith(sex: Sex.male);
    expect(firstUnanswered(stepsFor(male), male, const {}, today), SetupStep.eatingQuestions);
    // Declining the eating questions ("Not now") counts as moving on; the numbers choice is still needed.
    expect(firstUnanswered(stepsFor(male), male, {SetupStep.eatingQuestions}, today), SetupStep.numbers);
    expect(firstUnanswered(stepsFor(male), male, {SetupStep.eatingQuestions, SetupStep.numbers}, today), isNull);
    final screened = demoProfile().copyWith();
    expect(firstUnanswered(stepsFor(screened), screened, {SetupStep.numbers}, today), isNull);
  });

  testWidgets('a profile with only completedOn never reaches Today: the birth date is asked', (tester) async {
    final container = await open(tester, store: _with(Profile.empty.copyWith(completedOn: DateTime.utc(2026, 12, 16))));
    // The profile says "complete", but no age: numbers stay locked whatever the setting.
    expect(container.read(gatesProvider).numbersLocks, contains(NumbersLock.ageUnknown));
    expect(container.read(numbersShownProvider), isFalse);
    expect(container.read(settingsProvider).numbers, isTrue);
    expect(location(tester), startsWith('/setup/'));
    _router(tester).go(Routes.today);
    await tester.pumpAndSettle();
    expect(location(tester), startsWith('/setup/'));
    _router(tester).go(Routes.setup(SetupStep.done));
    await tester.pumpAndSettle();
    expect(location(tester), '/setup/birthDate');
    expect(container.read(profileProvider.notifier).complete(), isFalse);
  });

  testWidgets('a typed #/setup/done with no birth date lands on the birth date', (tester) async {
    final container = await open(tester, location: Routes.setup(SetupStep.done));
    expect(location(tester), '/setup/birthDate');
    for (final step in [SetupStep.consent, SetupStep.numbers, SetupStep.done, SetupStep.reminders]) {
      _router(tester).go(Routes.setup(step));
      await tester.pumpAndSettle();
      expect(location(tester), '/setup/birthDate', reason: step.name);
    }
    expect(container.read(profileProvider).isComplete, isFalse);
  });

  testWidgets('You\'re set with a birth date but skipped steps sends to the first unanswered one', (tester) async {
    // A woman's profile with a date but no pregnancy answer, the eating questions or the numbers choice.
    final container = await open(
      tester,
      store: _with(Profile(birthDate: DateTime.utc(1990, 5, 1))),
      location: Routes.setup(SetupStep.done),
    );
    expect(location(tester), '/setup/done');
    await tapText(tester, 'Start using Nouri');
    expect(location(tester), '/setup/pregnancy');
    expect(container.read(profileProvider).isComplete, isFalse);
  });

  testWidgets('Back after the under-16 screen never reaches a later step; setup cannot end', (tester) async {
    final container = await open(tester);
    await startSetup(tester);
    await enterBirthDate(tester, '1', '5', '1990');
    expect(location(tester), '/setup/consent');
    await next(tester); // consent -> sex
    expect(location(tester), '/setup/sex');
    await tap(tester, find.bySemanticsLabel('Back'));
    await tap(tester, find.bySemanticsLabel('Back'));
    expect(location(tester), '/setup/birthDate');
    await enterBirthDate(tester, '1', '5', '2012');
    expect(find.byType(TooYoungScreen), findsOneWidget);
    expect(container.read(profileProvider).birthDate, isNull);
    // What the browser's back button and a typed address do: go to an earlier entry of the history.
    for (final step in [SetupStep.consent, SetupStep.sex, SetupStep.done]) {
      _router(tester).go(Routes.setup(step));
      await tester.pumpAndSettle();
      expect(location(tester), '/setup/birthDate', reason: step.name);
    }
    _router(tester).go(Routes.today);
    await tester.pumpAndSettle();
    expect(location(tester), startsWith('/setup/'));
    expect(container.read(profileProvider).isComplete, isFalse);
  });

  testWidgets('a full setup still ends on Today', (tester) async {
    final container = await open(tester);
    await startSetup(tester);
    await enterBirthDate(tester, '1', '5', '1990');
    // Consent (nothing), Sex: male, then skip to the eating questions, numbers and the rest.
    await next(tester);
    await tapText(tester, 'Male');
    await next(tester);
    for (var i = 0; i < 12 && location(tester) != '/setup/done'; i++) {
      final here = location(tester);
      if (here == '/setup/eatingQuestions') {
        await answerEatingQuestions(tester);
        await next(tester);
      } else if (here == '/setup/numbers') {
        await tapText(tester, 'No numbers');
        await next(tester);
      } else if (find.text('Skip').evaluate().isNotEmpty) {
        await tapText(tester, 'Skip');
      } else {
        await next(tester);
      }
    }
    expect(location(tester), '/setup/done');
    await tapText(tester, 'Start using Nouri');
    expect(location(tester), '/today');
    expect(container.read(profileProvider).isComplete, isTrue);
    expect(container.read(numbersShownProvider), isFalse);
  });
}
