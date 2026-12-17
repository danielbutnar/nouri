// The binge-eating questions in the eating step
// (research/behaviour/conditions/binge-screen.md, "Reconciled decision" and
// §2 "Setup"): Q2 and Q3 only after "yes" to Q1, only the gate value is
// stored, no result is shown, "Not now" keeps what was there, a retake after
// setup never relaxes, and a Romanian-language person is told the questions
// are in English for now.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/onboarding/steps/health_steps.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _chip(String label) => find.widgetWithText(NouriChoiceChip, label);

/// Opens the eating step over [profile] (a finished setup unless
/// [setupDone] is false), in [language].
Future<(ProviderContainer, MemoryUserDataRepository)> _open(
  WidgetTester tester, {
  EatingScreen? screen,
  bool setupDone = true,
  Language language = Language.english,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final base = demoProfile();
  final profile = Profile(
    birthDate: base.birthDate,
    sex: base.sex,
    eatingScreen: screen,
    completedOn: setupDone ? base.completedOn : null,
  );
  final store = storeWith((records) {
    unawaited(records.save(profileRecord, profile));
    unawaited(records.save(settingsRecord, demoSettings().copyWith(language: language)));
  });
  final c = ProviderContainer(overrides: testOverrides(store: store, demo: false));
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: NouriApp(initialLocation: Routes.setup(SetupStep.eatingQuestions, editing: setupDone)),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(EatingQuestionsStep), findsOneWidget);
  return (c, store);
}

/// The history, the five SCOFF items and the ARFID question: "No" unless
/// [sick] (SCOFF item 1 "Yes").
Future<void> _answerScoffNo(WidgetTester tester, {bool sick = false}) async {
  await _tap(tester, _chip('No').first);
  for (var i = 1; i <= 6; i++) {
    await _tap(tester, (i == 1 && sick ? _chip('Yes') : _chip('No')).at(i));
  }
}

/// Q1 is the eighth question with a "Yes" chip and the eighth with "No".
Finder _q1(String label) => _chip(label).at(7);

NouriButton _save(WidgetTester tester) => tester.widget<NouriButton>(find.widgetWithText(NouriButton, 'Save'));

Future<void> _pressSave(WidgetTester tester) => _tap(tester, find.widgetWithText(NouriButton, 'Save'));

void main() {
  testWidgets('Q2 and Q3 appear only after "yes" to losing control, and Save waits for them', (tester) async {
    await _open(tester);
    expect(find.text(bingeLostControlQuestion), findsOneWidget);
    expect(find.text(bingeUpsetQuestion), findsNothing);
    expect(find.text(bingeHowOftenQuestion), findsNothing);
    await _answerScoffNo(tester);
    expect(_save(tester).onPressed, isNull, reason: 'Q1 not answered yet');

    await _tap(tester, _q1('Yes'));
    expect(find.text(bingeUpsetQuestion), findsOneWidget);
    expect(find.text(bingeHowOftenQuestion), findsOneWidget);
    expect(_save(tester).onPressed, isNull, reason: 'Q2 and Q3 not answered yet');
    await _tap(tester, _chip('No').at(8));
    expect(_save(tester).onPressed, isNull, reason: 'Q3 not answered yet');
    await _tap(tester, _chip('Less than once a month'));
    expect(_save(tester).onPressed, isNotNull);

    // Changing Q1 away from "yes" hides and clears the follow-ups.
    await _tap(tester, _q1('No'));
    expect(find.text(bingeUpsetQuestion), findsNothing);
    expect(find.text(bingeHowOftenQuestion), findsNothing);
    await _tap(tester, _q1('Yes'));
    expect(_save(tester).onPressed, isNull, reason: 'the follow-ups were cleared');
    // Each follow-up was cleared on its own: answering Q3 alone is not enough.
    await _tap(tester, _chip('Less than once a month'));
    expect(_save(tester).onPressed, isNull, reason: 'Q2 was cleared too');
    final upsetChips = tester.widgetList<NouriChoiceChip>(_chip('No')).skip(8);
    expect(upsetChips.any((c) => c.selected), isFalse, reason: 'no stale Q2 answer is shown');
  });

  testWidgets('says the last questions are Nouri\'s own and asks up to ten', (tester) async {
    await _open(tester);
    expect(find.textContaining('Up to ten questions'), findsOneWidget);
    expect(find.textContaining("The last three are Nouri's own questions, not a standard screen."), findsOneWidget);
    expect(find.textContaining('Romanian version'), findsNothing);
  });

  for (final (name, answer, expected) in [
    ('no', (WidgetTester t) => _tap(t, _q1('No')), BingeScreen.negative),
    ('rather not say', (WidgetTester t) => _tap(t, _chip("I'd rather not say").at(1)), BingeScreen.declined),
    (
      'yes and upset',
      (WidgetTester t) async {
        await _tap(t, _q1('Yes'));
        await _tap(t, _chip('Yes').at(8));
        await _tap(t, _chip('Less than once a month'));
      },
      BingeScreen.positive,
    ),
    (
      'yes, not upset, weekly',
      (WidgetTester t) async {
        await _tap(t, _q1('Yes'));
        await _tap(t, _chip('No').at(8));
        await _tap(t, _chip('Once a week or more'));
      },
      BingeScreen.positive,
    ),
    (
      'yes, not upset, less than monthly',
      (WidgetTester t) async {
        await _tap(t, _q1('Yes'));
        await _tap(t, _chip('No').at(8));
        await _tap(t, _chip('Less than once a month'));
      },
      BingeScreen.negative,
    ),
  ]) {
    testWidgets('during setup, Q1 $name stores only ${expected.name}, and no result is shown', (tester) async {
      final (c, store) = await _open(tester, setupDone: false);
      await _answerScoffNo(tester);
      await answer(tester);
      await _tap(tester, find.widgetWithText(NouriButton, 'Continue'));
      expect(c.read(profileProvider).eatingScreen!.binge, expected);
      final stored = storedJson(store, 'profile')!['data']! as Map<String, Object?>;
      final eating = stored['eatingScreen']! as Map<String, Object?>;
      expect(eating['binge'], expected.name);
      expect(eating.keys, unorderedEquals(['takenOn', 'positive', 'history', 'restrictsForOtherReasons', 'binge']));
      for (final word in ['binge', 'Binge', 'positive', 'negative', 'score', 'disorder']) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
    });
  }

  testWidgets('T1: "yes" to making yourself sick makes the gate positive even with Q1 "no"', (tester) async {
    final (c, _) = await _open(tester);
    await _answerScoffNo(tester, sick: true);
    await _tap(tester, _q1('No'));
    await _pressSave(tester);
    expect(c.read(profileProvider).eatingScreen!.binge, BingeScreen.positive);
  });

  testWidgets('after setup, a retake never relaxes the binge gate', (tester) async {
    final (c, _) = await _open(
      tester,
      screen: EatingScreen(
        takenOn: DateTime.utc(2026, 12, 1),
        positive: false,
        history: EatingDisorderHistory.no,
        restrictsForOtherReasons: false,
        binge: BingeScreen.declined,
      ),
    );
    await _answerScoffNo(tester);
    await _tap(tester, _q1('No'));
    await _pressSave(tester);
    expect(c.read(profileProvider).eatingScreen!.binge, BingeScreen.declined);
  });

  testWidgets('"Not now" stores nothing and keeps an earlier answer', (tester) async {
    final earlier = EatingScreen(
      takenOn: DateTime.utc(2026, 12, 1),
      positive: false,
      history: EatingDisorderHistory.no,
      restrictsForOtherReasons: false,
      binge: BingeScreen.negative,
    );
    final (c, _) = await _open(tester, screen: earlier);
    await _tap(tester, find.text('Not now: keep numbers and weight goals off'));
    expect(c.read(profileProvider).eatingScreen, earlier);
  });

  testWidgets('in Romanian, says plainly the questions are in English for now, with "Not now"', (tester) async {
    await _open(tester, language: Language.romanian);
    expect(find.textContaining('their Romanian version is not written yet'), findsOneWidget);
    expect(find.text(bingeLostControlQuestion), findsOneWidget);
    expect(find.text('Not now: keep numbers and weight goals off'), findsOneWidget);
  });
}
