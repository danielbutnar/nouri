// The real eating-questions step tells an open 4.4 check-in it was answered
// again (round 3, finding F; round-3 review, item 6). The other F tests call
// answered() themselves; this one taps through EatingQuestionsStep, so
// removing that call from the step's save fails it.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/eating_check_in_state.dart';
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

/// Answers every question "No", as a person would.
Future<void> _answerAllNo(WidgetTester tester) async {
  await _tap(tester, find.widgetWithText(NouriChoiceChip, 'No').first);
  final noChips = find.widgetWithText(NouriChoiceChip, 'No');
  // The history question has its own "No": the SCOFF items and the
  // restriction question follow it, then losing control (binge Q1).
  for (var i = 1; i <= 7; i++) {
    await _tap(tester, noChips.at(i));
  }
}

void main() {
  testWidgets('answering the real eating questions with a check-in open lets numbers back with one tap', (
    tester,
  ) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(overrides: testOverrides(store: setUpStore(), demo: false));
    addTearDown(c.dispose);
    c.read(eatingCheckInProvider.notifier).open('purging');
    expect(c.read(eatingCheckInProvider).rescreened, isFalse);
    expect(c.read(numbersShownProvider), isFalse);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: NouriApp(initialLocation: Routes.setup(SetupStep.eatingQuestions, editing: true)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EatingQuestionsStep), findsOneWidget);
    await _answerAllNo(tester);
    await _tap(tester, find.widgetWithText(NouriButton, 'Save'));

    expect(c.read(eatingCheckInProvider).rescreened, isTrue, reason: 'the step told the check-in');
    expect(c.read(numbersShownProvider), isFalse, reason: 'nothing ends it by itself');
    expect(c.read(eatingCheckInProvider.notifier).close(gates: c.read(gatesProvider)), isTrue);
    expect(c.read(numbersShownProvider), isTrue);
  });
}
