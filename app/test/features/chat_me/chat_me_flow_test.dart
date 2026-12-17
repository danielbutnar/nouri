// Taps every control on Chat, Emergency, Safe, Me and Household and checks
// what each one changes on screen and in the shared state.
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri/features/chat_me/household_state.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/emergency_screen.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/food_prefs/food_prefs_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/shop/stores_screen.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/water_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

/// Opens the app on [location] at phone size with [overrides]; returns the
/// provider container so tests can check shared state.
Future<ProviderContainer> _open(
  WidgetTester tester,
  String location, {
  List<Override> overrides = const [],
  UserDataRepository? store,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      ...testOverrides(store: store),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first));

/// The location on top: the last pushed page or tab.
String _location(WidgetTester tester) => _router(tester).routerDelegate.currentConfiguration.last.matchedLocation;

/// Opens [location] above [from], as the app does with `context.push`.
Future<void> _push(WidgetTester tester, String location) async {
  _router(tester).push(location).ignore();
  await tester.pumpAndSettle();
}

Finder _toast(String text) => find.descendant(of: find.byType(NouriToast), matching: find.text(text));

bool _switchOn(WidgetTester tester, Finder row) =>
    tester.widget<NouriSwitch>(find.descendant(of: row, matching: find.byType(NouriSwitch))).value;

Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(NouriTap)).first;

void main() {
  group('Chat', () {
    testWidgets('says it is an AI and that numbers come from the cards', (tester) async {
      await _open(tester, Routes.chat);
      expect(find.text('AI'), findsOneWidget);
      expect(find.text('AI assistant, not a person'), findsOneWidget);
      expect(
        find.text('Nouri asks short questions. Every number comes from your meal cards, never from the AI.'),
        findsOneWidget,
      );
      expect(find.text('Ciorbă de burtă'), findsOneWidget);
      expect(find.text('Lunch · large bowl · 13:20'), findsOneWidget);
      // The photo is a proposal: nothing is logged until the person says yes.
      expect(find.text('Your 13:20 photo looks like ciorbă de burtă, a large bowl. Put it on lunch?'), findsOneWidget);
      for (final answer in ['Yes', 'It was something else', 'Not a meal']) {
        expect(find.text(answer), findsOneWidget);
      }
      expect(find.text('1 slice'), findsNothing);
    });

    testWidgets('"Yes" logs the photo lunch; a bread answer then asks about tonight', (tester) async {
      final container = await _open(tester, Routes.chat);
      expect(container.read(todayProvider).lunch, isNull);
      await _tap(tester, find.text('Yes'));
      expect(find.text('On lunch. One question: bread with the soup?'), findsOneWidget);
      expect(container.read(todayProvider).lunch, isNotNull);
      await _tap(tester, find.text('1 slice'));
      expect(find.text('Noted: 1 slice of bread with the ciorbă.'), findsOneWidget);
      expect(find.text('Tonight is tocăniță de fasole. Cooking for all three of you?'), findsOneWidget);
      expect(find.text('2 slices'), findsNothing);
      final lunch = container.read(todayProvider).lunch!;
      expect(lunch.dishId, 'ciorba');
      expect(lunch.portion.id, 'large');
    });

    testWidgets('"It was something else" and "Not a meal" log nothing and skip the bread', (tester) async {
      var container = await _open(tester, Routes.chat);
      await _tap(tester, find.text('It was something else'));
      expect(find.text('Fine, it stays off your card. Add what it was from Today whenever you like.'), findsOneWidget);
      expect(container.read(todayProvider).lunch, isNull);
      expect(find.text('1 slice'), findsNothing);
      expect(find.text('Tonight is tocăniță de fasole. Cooking for all three of you?'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      container = await _open(tester, Routes.chat);
      await _tap(tester, find.text('Not a meal'));
      expect(find.text('Got it. It stays off your card.'), findsOneWidget);
      expect(container.read(todayProvider).lunch, isNull);
    });

    testWidgets('"2 slices" and "No bread" get their own replies', (tester) async {
      await _open(tester, Routes.chat);
      await _tap(tester, find.text('Yes'));
      await _tap(tester, find.text('2 slices'));
      expect(find.text('Noted: 2 slices of bread with the ciorbă.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _open(tester, Routes.chat);
      await _tap(tester, find.text('Yes'));
      await _tap(tester, find.text('No bread'));
      expect(find.text('No bread. Noted on your lunch card.'), findsOneWidget);
    });

    testWidgets('a lunch already logged is kept', (tester) async {
      final container = await _open(tester, Routes.chat);
      final small = container.read(repositoryProvider).bowls.first;
      container
          .read(todayProvider.notifier)
          .logLunch(LoggedMeal(dishId: 'ciorba', name: 'Ciorbă de burtă', portion: small, time: '13:20'));
      await tester.pumpAndSettle();
      // Already on Today: no confirm question, straight to the bread.
      expect(find.text('Yes'), findsNothing);
      expect(
        find.text('Your 13:20 photo is on lunch: ciorbă de burtă. One question: bread with the soup?'),
        findsOneWidget,
      );
      await _tap(tester, find.text('1 slice'));
      expect(container.read(todayProvider).lunch!.portion.id, 'small');
    });

    testWidgets('"Yes, for 3" and "Just me tonight" answer with the pot from the household', (tester) async {
      await _open(tester, Routes.chat);
      await _tap(tester, find.text('Yes'));
      await _tap(tester, find.text('1 slice'));
      await _tap(tester, find.text('Yes, for 3'));
      expect(find.text('Pot for 3 it is. I kept Mihai at half a portion.'), findsOneWidget);
      expect(find.text('Just me tonight'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await _open(tester, Routes.chat);
      await _tap(tester, find.text('Yes'));
      await _tap(tester, find.text('1 slice'));
      await _tap(tester, find.text('Just me tonight'));
      expect(find.text('Then it is a pot for 1,5: you eat tonight, the rest is lunch tomorrow.'), findsOneWidget);
    });

    testWidgets('the pot answer follows shares changed on Household', (tester) async {
      final container = await _open(tester, Routes.chat);
      container.read(householdProvider.notifier).more('mihai');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Yes'));
      await _tap(tester, find.text('1 slice'));
      await _tap(tester, find.text('Yes, for 3,5'));
      expect(find.text('Pot for 3,5 it is. I kept Mihai at one portion.'), findsOneWidget);
    });

    testWidgets('sending the coffee logs a snack, then water adds two glasses', (tester) async {
      final container = await _open(tester, Routes.chat);
      await _tap(tester, find.text('Send: “Coffee with milk at 16:00”'));
      expect(find.text('Coffee with milk at 16:00'), findsOneWidget);
      expect(
        find.text('Added to today as a snack. The milk is from your fridge, so nothing changes on the list.'),
        findsOneWidget,
      );
      expect(container.read(todayProvider).extras.single.name, 'Cafea cu lapte');
      expect(container.read(todayProvider).extras.single.time, '16:00');

      final water = container.read(todayWaterProvider);
      await _tap(tester, find.text('Send: “Two glasses of water”'));
      expect(container.read(todayWaterProvider), water + 500);
      expect(find.text('Added. Water on Today now shows 7 of 7–8 glasses.'), findsOneWidget);
      expect(find.textContaining('Send:'), findsNothing);
    });

    testWidgets('the red-flag demo opens the emergency screen', (tester) async {
      await _open(tester, Routes.chat);
      await _tap(tester, find.text('Demo: send a red-flag message'));
      expect(_location(tester), Routes.emergency);
      expect(find.text('Chest pain with trouble breathing needs a doctor now.'), findsOneWidget);
    });

    testWidgets('Back returns to the opener, or to Today', (tester) async {
      await _open(tester, Routes.me);
      await _push(tester, Routes.chat);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.me);

      await tester.pumpWidget(const SizedBox());
      await _open(tester, Routes.chat);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.today);
    });
  });

  group('Emergency', () {
    testWidgets('Call 112 dials 112', (tester) async {
      final calls = <Uri>[];
      await _open(
        tester,
        Routes.emergency,
        store: emergencyStore(),
        overrides: [
          dialerProvider.overrideWithValue((number) async {
            calls.add(number);
            return true;
          }),
        ],
      );
      await _tap(tester, find.text('Call 112'));
      expect(calls, [Uri.parse('tel:112')]);
    });

    testWidgets('"I\'m safe now" appears after a delay and opens the follow-up', (tester) async {
      await _open(tester, Routes.emergency, store: emergencyStore());
      expect(find.text('A button to say you are safe appears in a few seconds'), findsOneWidget);
      expect(find.text("I'm safe now"), findsNothing);
      await tester.pump(NouriDurations.safeButtonDelay);
      await tester.pumpAndSettle();
      expect(find.text("I'm safe now"), findsOneWidget);
      await _tap(tester, find.text("I'm safe now"));
      expect(_location(tester), Routes.safe);
      expect(find.text("Glad you're safe."), findsOneWidget);
    });

    testWidgets('shows what to do while waiting and pauses everything else', (tester) async {
      final container = await _open(tester, Routes.emergency, store: emergencyStore());
      expect(find.text('WHILE YOU WAIT'), findsOneWidget);
      expect(find.text("Sit down and stay still. Don't drive yourself."), findsOneWidget);
      expect(find.text('Unlock the door so help can get in.'), findsOneWidget);
      expect(find.text('Keep the phone with you, on speaker.'), findsOneWidget);
      expect(container.read(todayProvider).paused, isTrue);
    });

    testWidgets('cannot be backed away from, by the system or the browser, and hides any toast', (tester) async {
      final container = await _open(tester, Routes.chat);
      container.read(toastProvider.notifier).show('Added: Un măr');
      await tester.pump();
      await _tap(tester, find.text('Demo: send a red-flag message'));
      expect(container.read(toastProvider), isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_location(tester), Routes.emergency);

      // A new location, as the browser's back button sets one, is refused too.
      _router(tester).go(Routes.today);
      await tester.pumpAndSettle();
      expect(_location(tester), Routes.emergency);
      expect(find.text('Call 112'), findsOneWidget);
    });

    testWidgets('a typed address or a bookmark cannot make up an emergency', (tester) async {
      final container = await _open(tester, Routes.emergency);
      expect(_location(tester), Routes.today);
      expect(find.byType(EmergencyScreen), findsNothing);
      expect(container.read(emergencyHoldProvider), isFalse);
      expect(container.read(safetyProvider).events, isEmpty);
      expect(container.read(todayProvider).paused, isFalse);
    });

    testWidgets('after "I\'m safe now" the browser\'s history cannot open it again', (tester) async {
      final container = await _open(tester, Routes.chat);
      await _tap(tester, find.text('Demo: send a red-flag message'));
      expect(container.read(safetyProvider).events, hasLength(1));
      await tester.pump(NouriDurations.safeButtonDelay);
      await tester.pumpAndSettle();
      await _tap(tester, find.text("I'm safe now"));
      expect(_location(tester), Routes.safe);

      // Browser back from the safe screen sets the emergency address again.
      _router(tester).go(Routes.emergency);
      await tester.pumpAndSettle();
      expect(_location(tester), Routes.today);
      expect(container.read(emergencyHoldProvider), isFalse);
      expect(container.read(safetyProvider).events, hasLength(1));
    });

    testWidgets('opened without a hold (a page the browser restores from its history), it leaves for Today', (
      tester,
    ) async {
      // The browser's back and forward restore pushed pages without asking
      // the app's redirect, so the screen itself checks for a hold.
      final container = ProviderContainer(overrides: testOverrides());
      addTearDown(container.dispose);
      final router = GoRouter(
        initialLocation: Routes.emergency,
        routes: [
          GoRoute(path: Routes.today, builder: (_, _) => const Text('Today')),
          GoRoute(path: Routes.emergency, builder: (_, _) => const EmergencyScreen()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: WidgetsApp.router(routerConfig: router, color: NouriColors.paper),
        ),
      );
      await tester.pumpAndSettle();
      expect(router.routerDelegate.currentConfiguration.uri.path, Routes.today);
      expect(find.text('Call 112'), findsNothing);
      expect(container.read(todayProvider).paused, isFalse);
      expect(container.read(safetyProvider).events, isEmpty);
    });
  });

  group('Safe', () {
    testWidgets('Tell Ana shows the note; the person sends it from their own messages', (tester) async {
      final opened = <Uri>[];
      final container = await _open(
        tester,
        Routes.safe,
        store: safeStore(),
        overrides: [
          dialerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );
      expect(find.text('No reminders until tomorrow. Nothing to log today.'), findsOneWidget);
      expect(find.text('Let Ana know?'), findsOneWidget);
      await _tap(tester, find.text('Tell Ana'));
      expect(find.text('A note for Ana'), findsOneWidget);
      expect(find.text('You send it yourself. Nouri shares nothing.'), findsOneWidget);
      expect(container.read(toldHouseholdProvider), isFalse);
      await _tap(tester, find.text('Open my messages'));
      expect(opened.single.scheme, 'sms');
      expect(find.text('Your note to Ana is ready for you to send. Nouri sends nothing itself.'), findsOneWidget);
      expect(find.text('Tell Ana'), findsNothing);
      expect(container.read(toldHouseholdProvider), isTrue);
    });

    testWidgets('Back to Today goes to Today', (tester) async {
      await _open(tester, Routes.safe, store: safeStore());
      await _tap(tester, find.text('Back to Today'));
      expect(_location(tester), Routes.today);
    });
  });

  group('Me', () {
    testWidgets('Numbers switches on and off; Garmin is shown as not connected', (tester) async {
      final container = await _open(tester, Routes.me);
      expect(_switchOn(tester, _row('Numbers')), isTrue);
      await _tap(tester, _row('Numbers'));
      expect(_switchOn(tester, _row('Numbers')), isFalse);
      expect(container.read(settingsProvider).numbers, isFalse);

      await tester.scrollUntilVisible(
        find.text('Garmin: not connected'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Connecting comes later and will ask first. Nothing is read now.'), findsOneWidget);
      expect(container.read(settingsProvider).garmin, isFalse);
    });

    testWidgets('Română switches the tab labels, English switches them back', (tester) async {
      await _open(tester, Routes.me);
      expect(find.text('Today'), findsOneWidget);
      await _tap(tester, find.text('Română'));
      for (final label in ['Azi', 'Plan', 'Listă', 'Eu']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Today'), findsNothing);
      // Part of the app is in Romanian since phase 3, so the toast says so, in Romanian.
      expect(
        _toast('Română: bara de jos și o parte din ecrane trec acum în română; restul aplicației e încă în engleză.'),
        findsOneWidget,
      );

      await _tap(tester, find.text('English'));
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Eu'), findsNothing);
      expect(_toast('English'), findsOneWidget);
    });

    testWidgets('the form of address changes the example', (tester) async {
      await _open(tester, Routes.me);
      expect(find.text('„Ce ai mâncat azi?”'), findsOneWidget);
      await _tap(tester, find.text('dumneavoastră'));
      expect(find.text('„Ce ați mâncat astăzi?”'), findsOneWidget);
      await _tap(tester, find.text('tu'));
      expect(find.text('„Ce ai mâncat azi?”'), findsOneWidget);
    });

    testWidgets('reminders go from 0 to 3, 1 a day by default', (tester) async {
      final container = await _open(tester, Routes.me);
      expect(find.text('1 a day, at dinner'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Fewer reminders'));
      expect(find.text('No reminders'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Fewer reminders'));
      expect(container.read(settingsProvider).reminders, 0);
      for (final label in ['1 a day, at dinner', '2 a day, lunch and dinner', '3 a day, every meal']) {
        await _tap(tester, find.bySemanticsLabel('More reminders'));
        expect(find.text(label), findsOneWidget);
      }
      await _tap(tester, find.bySemanticsLabel('More reminders'));
      expect(container.read(settingsProvider).reminders, 3);
    });

    testWidgets('a reminder cap says why, and only when a gate holds it (verify round 4)', (tester) async {
      Future<void> me(Profile profile) =>
          _open(tester, Routes.me, store: storeWith((records) => records.save(profileRecord, profile)));

      // Reported binge eating: the eating protections hold it to one a day.
      await me(
        demoProfile().copyWith(
          consent: const Consent(conditionsAndMedicines: true),
          conditions: const {Condition.bingeEating},
        ),
      );
      expect(
        find.text('1 a day, at dinner · one a day at most because of what you told Nouri about eating'),
        findsOneWidget,
      );

      // Under 18.
      await me(demoProfile().copyWith(birthDate: DateTime.utc(2010, 1, 1)));
      expect(find.text('1 a day, at dinner · one a day at most under 18'), findsOneWidget);

      // Ungated: the plain label.
      await me(demoProfile());
      expect(find.text('1 a day, at dinner'), findsOneWidget);
      expect(find.textContaining('one a day at most'), findsNothing);
    });

    testWidgets('Plan length opens the plan length sheet over Me and applies', (tester) async {
      final container = await _open(tester, Routes.me);
      expect(find.text('7 days, first 3 fixed'), findsOneWidget);
      await _tap(tester, find.text('Plan length'));
      expect(find.text('HOW MANY DAYS'), findsOneWidget);
      await _tap(tester, find.text('14'));
      await _tap(tester, find.text('Apply to plan'));
      expect(find.text('HOW MANY DAYS'), findsNothing);
      expect(container.read(planSettingsProvider).length, 14);
      expect(find.text('14 days, first 3 fixed'), findsOneWidget);
      expect(_location(tester), Routes.me);
    });

    testWidgets('Stores opens the store list, and Back returns to Me', (tester) async {
      await _open(tester, Routes.me);
      expect(find.text('Lidl is the default · 3 stores'), findsOneWidget);
      await _tap(tester, find.text('Stores'));
      expect(find.byType(StoresScreen), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.me);
    });

    testWidgets('the usual bowl can be changed', (tester) async {
      final container = await _open(tester, Routes.me);
      expect(container.read(settingsProvider).usualBowl, 'large');
      await _tap(tester, find.text('Small'));
      expect(container.read(settingsProvider).usualBowl, 'small');
      await _tap(tester, find.text('Usual'));
      expect(container.read(settingsProvider).usualBowl, 'usual');
    });

    testWidgets('Household opens the household, and Back returns to Me', (tester) async {
      await _open(tester, Routes.me);
      expect(find.text('You, Ana and Mihai · pot portions'), findsOneWidget);
      await _tap(tester, find.text('Household'));
      expect(_location(tester), Routes.household);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.me);
    });

    testWidgets('Food preferences and the avoid list open from Me, and Back returns', (tester) async {
      await _open(tester, Routes.me);
      expect(find.text('2 dislikes'), findsOneWidget);
      await _tap(tester, find.text('Food preferences'));
      expect(_location(tester), Routes.food);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.me);
      await _tap(tester, find.text('Avoid list'));
      expect(_location(tester), Routes.foodAvoid);
      expect(find.text('ALLERGENS AND INTOLERANCES'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.me);
    });

    testWidgets('Medicines shows what setup kept, and asks for consent first', (tester) async {
      await _open(tester, Routes.me);
      expect(find.text('Not kept. Allow it under Your answers'), findsOneWidget);
      await _tap(tester, find.text('Medicines'));
      expect(find.text('What may Nouri keep?'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(find.text('Medicines'), findsOneWidget);
    });

    testWidgets('Export my data copies everything as text', (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await _open(tester, Routes.me);
      await _tap(tester, find.text('Numbers'));
      await _tap(tester, find.text('Export my data'));
      await _tap(tester, find.text('Copy all as text'));
      expect(_toast('Copied. Paste it into a note or an email to keep it.'), findsOneWidget);
      expect(copied.single, contains('"format": "nouri-export"'));
      expect(copied.single, contains('"nouri.settings"'));
    });

    testWidgets('Export my data downloads one readable JSON file of every nouri.* record', (tester) async {
      final saved = <(String, String)>[];
      await _open(
        tester,
        Routes.me,
        overrides: [
          fileSaverProvider.overrideWithValue((name, text) async {
            saved.add((name, text));
            return true;
          }),
        ],
      );
      await _tap(tester, find.text('Numbers'));
      await _tap(tester, find.text('Export my data'));
      expect(find.textContaining('nouri-export-2026-12-16.json'), findsOneWidget);
      await _tap(tester, find.text('Download the file'));
      expect(_toast('Download started: nouri-export-2026-12-16.json'), findsOneWidget);
      final (name, text) = saved.single;
      expect(name, 'nouri-export-2026-12-16.json');
      final json = jsonDecode(text) as Map<String, Object?>;
      expect(json['format'], 'nouri-export');
      expect(json['formatVersion'], 1);
      final records = json['records']! as Map<String, Object?>;
      expect(records.keys, everyElement(startsWith('nouri.')));
      expect(records.keys, containsAll(['nouri.profile', 'nouri.settings', 'nouri.today']));
      expect(json['recordCount'], records.length);
    });

    testWidgets('a refused copy says so and keeps the sheet open', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') throw PlatformException(code: 'copy_fail');
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await _open(tester, Routes.me);
      await _tap(tester, find.text('Export my data'));
      await _tap(tester, find.text('Copy all as text'));
      expect(_toast("This phone didn't allow the copy. Download the file instead."), findsOneWidget);
      expect(tester.widget<NouriToast>(find.byType(NouriToast)).failed, isTrue, reason: 'no success tick');
      expect(find.text('Download the file'), findsOneWidget);
    });

    testWidgets('a phone that cannot save the file says so and keeps the sheet open', (tester) async {
      await _open(tester, Routes.me, overrides: [fileSaverProvider.overrideWithValue((name, text) async => false)]);
      await _tap(tester, find.text('Export my data'));
      await _tap(tester, find.text('Download the file'));
      expect(_toast("This phone couldn't save the file. Copy it as text instead."), findsOneWidget);
      expect(tester.widget<NouriToast>(find.byType(NouriToast)).failed, isTrue, reason: 'no success tick');
      expect(find.text('Copy all as text'), findsOneWidget, reason: 'the sheet stays open with the copy');
      expect(find.textContaining('Download started'), findsNothing);
    });

    testWidgets('Delete all my data asks first; Keep keeps it, Delete empties this phone', (tester) async {
      final store = demoStore();
      final container = await _open(tester, Routes.me, store: store);
      await _tap(tester, find.text('Numbers'));
      expect(store.keys, containsAll(['today', 'settings']));

      await _tap(tester, find.text('Delete all my data on this phone'));
      expect(find.text('Delete all my data?'), findsOneWidget);
      await _tap(tester, find.text('Keep my data'));
      expect(find.text('Delete all my data?'), findsNothing);
      expect(store.keys, containsAll(['today', 'settings']));
      expect(container.read(settingsProvider).numbers, isFalse);

      await _tap(tester, find.text('Delete all my data on this phone'));
      await _tap(tester, find.text('Delete'));
      expect(find.text('Delete all my data?'), findsNothing);
      expect(_toast('Deleted. Nothing of yours is left on this phone.'), findsOneWidget);
      expect(store.keys, isEmpty);
      // Every slice is back to its first-run state, and setup starts again.
      expect(container.read(settingsProvider).numbers, isTrue);
      expect(container.read(profileProvider).isComplete, isFalse);
      // No dislikes are shown as the person's once their data is gone.
      expect(container.read(foodPreferencesProvider), FoodPreferences.none);
      expect(container.read(todayWaterProvider), 0);
      expect(container.read(todayProvider).breakfast, isNull);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('1 of 15'), findsOneWidget);
    });

    testWidgets('the profile counts who the plan is shared with', (tester) async {
      final container = await _open(tester, Routes.me);
      expect(find.text('Private and free · shared with 2 people'), findsOneWidget);
      container.read(householdProvider.notifier).toggleSharing('ana');
      await tester.pumpAndSettle();
      expect(find.text('Private and free · shared with 1 person'), findsOneWidget);
    });
  });

  group('Household', () {
    testWidgets('steppers change each share and the pot', (tester) async {
      final container = await _open(tester, Routes.household);
      expect(find.text('Tocăniță de fasole for 3'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Half a serving more in the pot (You)'));
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Tocăniță de fasole for 3,5'), findsOneWidget);
      expect(find.textContaining("Tonight's recipe and the shopping list scale to 3,5 portions."), findsOneWidget);

      await _tap(tester, find.bySemanticsLabel('Half a serving fewer in the pot (Ana)'));
      expect(container.read(householdProvider).firstWhere((m) => m.id == 'ana').portions, 0.5);
      await _tap(tester, find.bySemanticsLabel('Half a serving fewer in the pot (Ana)'));
      expect(container.read(householdProvider).firstWhere((m) => m.id == 'ana').portions, 0.5);

      for (var i = 0; i < 6; i++) {
        await _tap(tester, find.bySemanticsLabel('Half a serving more in the pot (Mihai)'));
      }
      expect(container.read(householdProvider).firstWhere((m) => m.id == 'mihai').portions, 3);
      expect(find.text('Tocăniță de fasole for 5,5'), findsOneWidget);
    });

    testWidgets('switches choose who sees the plan and list; the owner has none', (tester) async {
      final container = await _open(tester, Routes.household);
      expect(find.byType(NouriSwitch), findsNWidgets(2));
      await _tap(tester, find.bySemanticsLabel('Ana sees the plan and list'));
      expect(container.read(householdProvider).firstWhere((m) => m.id == 'ana').seesPlan, isFalse);
      await _tap(tester, find.bySemanticsLabel('Mihai sees the plan and list'));
      expect(container.read(householdProvider).firstWhere((m) => m.id == 'mihai').seesPlan, isFalse);
      await _tap(tester, find.bySemanticsLabel('Ana sees the plan and list'));
      expect(container.read(householdProvider).firstWhere((m) => m.id == 'ana').seesPlan, isTrue);
    });

    testWidgets('the eater card closes and opens', (tester) async {
      await _open(tester, Routes.household);
      expect(find.text('Loves pui cu orez'), findsOneWidget);
      await _tap(tester, find.text('Mihai, 12'));
      expect(find.text('Loves pui cu orez'), findsNothing);
      await _tap(tester, find.text('Mihai, 12'));
      expect(find.text('Papanași on Sundays'), findsOneWidget);
    });

    testWidgets('Back returns to the recipe that opened it', (tester) async {
      await _open(tester, Routes.recipe('fasole'));
      await _push(tester, Routes.household);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.recipe('fasole'));
    });

    testWidgets('Back goes to Me when nothing opened it', (tester) async {
      await _open(tester, Routes.household);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.me);
    });
  });

  testWidgets('every control on these screens is at least 44 px and labelled', (tester) async {
    for (final route in [Routes.chat, Routes.emergency, Routes.safe, Routes.me, Routes.household]) {
      await _open(
        tester,
        route,
        store: switch (route) {
          Routes.emergency => emergencyStore(),
          Routes.safe => safeStore(),
          _ => null,
        },
      );
      await tester.pump(NouriDurations.safeButtonDelay);
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.pumpWidget(const SizedBox());
    }
  });
}
