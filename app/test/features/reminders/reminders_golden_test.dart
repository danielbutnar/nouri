// Goldens at 390 x 844 of the screens added in pass 2 for reminders, the
// account section and voice: Me › Reminders, the reminder banner on Today,
// the sign-in sheet, and the chat with a typed message.
// Regenerate: flutter test --update-goldens test/features/reminders
@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<void> _golden(String name) => expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

Future<void> _openAt(WidgetTester tester, String location, DateTime now) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(now: now),
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

void main() {
  testWidgets('reminders', (tester) async {
    await pumpRoute(tester, Routes.reminders);
    await _golden('reminders');
  });

  testWidgets('reminders, end', (tester) async {
    await pumpRoute(tester, Routes.reminders);
    await tester.ensureVisible(find.text('Pause all reminders for a week'));
    await tester.pumpAndSettle();
    await _golden('reminders_end');
  });

  testWidgets('today with the dinner reminder due', (tester) async {
    await _openAt(tester, Routes.today, DateTime(2026, 12, 16, 19, 45));
    await _golden('today_reminder');
  });

  testWidgets('sign-in sheet', (tester) async {
    await pumpRoute(tester, Routes.me);
    await _tap(tester, find.text('Sign in with Google'));
    await _golden('sign_in_sheet');
  });

  testWidgets('chat with a typed message', (tester) async {
    await pumpRoute(tester, Routes.chat);
    await tester.enterText(find.byType(EditableText), 'Am mâncat sarmale');
    await tester.pump();
    await _tap(tester, find.bySemanticsLabel('Send'));
    await _golden('chat_typed');
  });
}
