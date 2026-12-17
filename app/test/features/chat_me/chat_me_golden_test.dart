// Goldens of Chat, Emergency, Safe, Me and Household in the states mockup
// A's boards show, plus states the boards do not. Compare with
// docs/design/v2/A/reference/boards-4.png and boards-5.png.
// Regenerate: flutter test --update-goldens test/features/chat_me
@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

Future<void> _scrollBy(WidgetTester tester, double dy) async {
  final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
  position.jumpTo((position.pixels + dy).clamp(0, position.maxScrollExtent));
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

void main() {
  testWidgets('chat board: bread answered', (tester) async {
    await pumpRoute(tester, Routes.chat);
    await _tap(tester, find.text('Yes'));
    await _tap(tester, find.text('1 slice'));
    await _golden(tester, 'chat_answered');
  });

  testWidgets('chat, the whole conversation', (tester) async {
    await pumpRoute(tester, Routes.chat);
    await _tap(tester, find.text('Yes'));
    await _tap(tester, find.text('No bread'));
    await _tap(tester, find.text('Just me tonight'));
    await _tap(tester, find.text('Send: “Coffee with milk at 16:00”'));
    await _tap(tester, find.text('Send: “Two glasses of water”'));
    await _golden(tester, 'chat_all');
  });

  testWidgets('emergency, safe button shown', (tester) async {
    await pumpRoute(tester, Routes.emergency, store: emergencyStore());
    await tester.pump(NouriDurations.safeButtonDelay);
    await tester.pumpAndSettle();
    await _golden(tester, 'emergency_safe_shown');
  });

  testWidgets('safe, the note for Ana', (tester) async {
    await pumpRoute(tester, Routes.safe, store: safeStore());
    await _tap(tester, find.text('Tell Ana'));
    await _golden(tester, 'safe_tell_sheet');
  });

  testWidgets('safe, Ana told', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await pumpRoute(tester, Routes.safe, store: safeStore());
    await _tap(tester, find.text('Tell Ana'));
    await _tap(tester, find.text('Copy the note'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await _golden(tester, 'safe_told');
  });

  testWidgets('me, middle', (tester) async {
    await pumpRoute(tester, Routes.me);
    await _scrollBy(tester, 560);
    await _golden(tester, 'me_middle');
  });

  testWidgets('me, end', (tester) async {
    await pumpRoute(tester, Routes.me);
    await _scrollBy(tester, 2000);
    await _golden(tester, 'me_end');
  });

  testWidgets('me in Romanian, formal, numbers off', (tester) async {
    await pumpRoute(tester, Routes.me);
    await _tap(tester, find.text('Numbers'));
    await _tap(tester, find.text('Română'));
    await _tap(tester, find.text('dumneavoastră'));
    await tester.pump(NouriDurations.toast);
    await tester.pumpAndSettle();
    await _golden(tester, 'me_romanian');
  });

  testWidgets('me, delete sheet', (tester) async {
    await pumpRoute(tester, Routes.me);
    await _tap(tester, find.text('Delete all my data on this phone'));
    await _golden(tester, 'me_delete');
  });

  testWidgets('household, end', (tester) async {
    await pumpRoute(tester, Routes.household);
    await _scrollBy(tester, 2000);
    await _golden(tester, 'household_end');
  });
}
