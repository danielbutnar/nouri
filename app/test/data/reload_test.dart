// Reloads the whole app (a new ProviderScope on the same device store) after
// tapping through it, as a person reloading the PWA would, and checks what
// is still there. Also the first Today after setup and a midnight turnover
// while the app is open. (First-run setup itself: onboarding tests.)
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/emergency_screen.dart';
import 'package:nouri/features/chat_me/safe_screen.dart';
import 'package:nouri/features/today_log/today_screen.dart';
import 'package:nouri/router.dart';

import '../features/today_log/today_log_test.dart' show tapLabel, tapOn, tapText, water;
import '../support/pump.dart';
import '../support/seed.dart';

/// Opens (or reopens) the app on [store] at [location], as a page load does:
/// the family build, or with [demo] the demo build (NOURI_DEMO).
Future<void> _load(
  WidgetTester tester,
  UserDataRepository store,
  String location, {
  DateTime Function()? clock,
  bool demo = false,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        clockProvider.overrideWithValue(clock ?? () => demoNow),
        userDataProvider.overrideWithValue(store),
        demoContentProvider.overrideWithValue(demo),
      ],
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

/// When the mockup's lunch photo is taken.
final _lunchTime = DateTime(2026, 12, 16, 13, 20);

void main() {
  late MemoryUserDataRepository store;

  // A phone where setup was just finished.
  setUp(() => store = setUpStore());

  testWidgets('after setup: an empty day, nothing logged, no water yet', (tester) async {
    // At 13:20, so the empty lunch card has come (audit pre-pass FSD-8).
    await _load(tester, store, Routes.today, clock: () => _lunchTime);
    expect(find.text('WEDNESDAY 16 DECEMBER'), findsOneWidget);
    expect(find.text('Ovăz cu iaurt și fructe'), findsNothing, reason: 'the demo breakfast is not user data');
    expect(find.text('Add it if you like. A photo is enough.'), findsWidgets);
    expect(water(tester), '0');
    expect(
      store.keys,
      unorderedEquals(['profile', 'plan']),
      reason: 'only the setup answers and the plan Nouri made (kept so it stays the same) are stored',
    );
  });

  testWidgets('a logged meal and the water count survive a reload', (tester) async {
    // The photo is stamped with the clock and goes on its slot (audit
    // pre-pass FSD-4, BC-3): at 13:20, lunch at 13:20, sides kept (BC-8).
    await _load(tester, store, Routes.today, clock: () => _lunchTime);
    await tapLabel(tester, 'One more glass');
    await tapLabel(tester, 'One more glass');
    await tapLabel(tester, 'Add a meal');
    await tapText(tester, 'Take a photo');
    await tapLabel(tester, 'Take photo');
    await tapText(tester, "That's right");
    await tapText(tester, 'Confirm: large bowl');
    await tapText(tester, 'Back to Today');
    expect(find.text('Large bowl · from your photo · 13:20 · with bread, hot pepper'), findsOneWidget);

    await _load(tester, store, Routes.today, clock: () => _lunchTime);
    expect(find.text('Ciorbă de burtă'), findsOneWidget);
    expect(find.text('Large bowl · from your photo · 13:20 · with bread, hot pepper'), findsOneWidget);
    expect(water(tester), '2');
  });

  testWidgets('"Not today" survives a reload and ends the next day', (tester) async {
    await _load(tester, store, Routes.today);
    await tapText(tester, 'Not today');
    await tester.pump(NouriDurations.toast);
    await tester.pumpAndSettle();

    await _load(tester, store, Routes.today);
    expect(find.text('A rest day. It counts as a complete day; no prompts until tomorrow.'), findsOneWidget);
    expect(find.text('Not today'), findsNothing);

    await _load(tester, store, Routes.today, clock: () => DateTime(2026, 12, 17, 7));
    expect(find.text('THURSDAY 17 DECEMBER'), findsOneWidget);
    expect(find.textContaining('A rest day.'), findsNothing);
    expect(find.text('Not today'), findsOneWidget);
  });

  testWidgets('demo build: a reload cannot skip the emergency screen; "I\'m safe now" ends it', (tester) async {
    await _load(tester, store, Routes.chat, demo: true);
    await tapText(tester, 'Demo: send a red-flag message');
    expect(find.byType(EmergencyScreen), findsOneWidget);

    // Reloading on any address opens the emergency screen again.
    for (final location in [Routes.today, Routes.me, Routes.chat]) {
      await _load(tester, store, location, demo: true);
      expect(find.byType(EmergencyScreen), findsOneWidget, reason: 'reload at $location');
      expect(find.byType(TodayScreen), findsNothing);
    }

    await tester.pump(NouriDurations.safeButtonDelay);
    await tester.pumpAndSettle();
    await tapText(tester, "I'm safe now");
    expect(find.byType(SafeScreen), findsOneWidget);
    await tapText(tester, 'Tell Ana');
    // The clipboard answers at once, as a phone does.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tapText(tester, 'Copy the note');
    expect(find.text('Your note to Ana is ready for you to send. Nouri sends nothing itself.'), findsOneWidget);

    await _load(tester, store, Routes.today, demo: true);
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.textContaining('Prompts paused until tomorrow'), findsOneWidget);
    await _load(tester, store, Routes.safe, demo: true);
    expect(find.text('Your note to Ana is ready for you to send. Nouri sends nothing itself.'), findsOneWidget);
  });

  testWidgets('plan length, shop ticks and the language survive a reload', (tester) async {
    await _load(tester, store, Routes.planLength);
    await tapLabel(tester, '14 days');
    await tapText(tester, 'Apply to plan');
    await _load(tester, store, Routes.shop);
    // The real list for days 1 to 3 of the new plan: tick its first line.
    final lines = find.bySemanticsLabel(RegExp(r'^In the basket: '));
    expect(lines, findsWidgets);
    await tapOn(tester, lines);
    final ticked = find.textContaining(RegExp(r'^1 of [1-9][0-9]* in the basket$'));
    expect(ticked, findsOneWidget);
    final progress = (ticked.evaluate().single.widget as Text).data!;
    await _load(tester, store, Routes.me);
    await tapText(tester, 'Română');

    await _load(tester, store, Routes.plan);
    expect(find.bySemanticsLabel(RegExp(r', (fixed|draft)$')), findsNWidgets(14));
    expect(find.text('Azi'), findsOneWidget, reason: 'the tab bar is in Romanian');
    await _load(tester, store, Routes.shop);
    // The Shop is in Romanian too now (phase 3, Romanian copy): the same tick, in its words.
    expect(find.text(progress.replaceFirst(' of ', ' din ').replaceFirst(' in the basket', ' în coș')), findsOneWidget);
  });

  testWidgets('an open app turns to the new day at midnight', (tester) async {
    var now = DateTime(2026, 12, 16, 23, 58);
    await _load(tester, store, Routes.today, clock: () => now);
    await tapLabel(tester, 'One more glass');
    expect(water(tester), '1');

    // The midnight timer fires (2 min 1 s after 23:58) and finds a new date.
    now = DateTime(2026, 12, 17, 0, 0, 1);
    await tester.pump(const Duration(minutes: 2, seconds: 1));
    await tester.pumpAndSettle();
    expect(water(tester), '0');
    await tester.fling(find.byType(ListView), const Offset(0, 2000), 3000);
    await tester.pumpAndSettle();
    expect(find.text('THURSDAY 17 DECEMBER'), findsOneWidget);
  });

  testWidgets('the first Today after setup matches its golden', (tester) async {
    await _load(tester, store, Routes.today);
    await precacheImages(tester);
    await expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/today_first_run.png'));
  }, tags: ['golden']);
}
