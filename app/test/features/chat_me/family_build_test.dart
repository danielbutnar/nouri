// The family build (no NOURI_DEMO): what a real person sees after setting
// Nouri up. No made-up household (Ana, Mihai), no typing box in the chat
// until typed words are checked for red flags (0003 part 2, 0005), and no
// "sent" message that was not sent (audit S2).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/chat_screen.dart';
import 'package:nouri/features/chat_me/chat_state.dart';
import 'package:nouri/features/chat_me/household_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/recipe_state.dart';
import 'package:nouri/features/today_log/today_screen.dart';
import 'package:nouri/features/today_log/widgets/tell_nouri_bar.dart';
import 'package:nouri/features/voice/dictation.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

/// Opens the family build on [location] at phone size.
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
      ...testOverrides(store: store ?? setUpStore(), demo: false),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      // A new app each time, as a page load is.
      key: UniqueKey(),
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

String _location(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

/// Text anywhere in the tree, on screen or not.
Finder _anyText(Pattern pattern) => find.textContaining(pattern, skipOffstage: false);

void main() {
  group('chat without a typing box (0003 part 2, 0005 gate)', () {
    testWidgets('no field, no send, no suggested messages, no red-flag demo', (tester) async {
      final app = await _open(tester, Routes.chat);
      expect(app.read(chatTypingProvider), isFalse);
      expect(find.byType(DictationField), findsNothing);
      expect(find.byType(EditableText), findsNothing);
      expect(find.bySemanticsLabel('Send'), findsNothing);
      expect(find.text(ChatDemo.coffee), findsNothing);
      expect(find.text(ChatDemo.water), findsNothing);
      expect(find.text('Demo: send a red-flag message'), findsNothing);
      expect(find.text(dictationHintText), findsNothing);
    });

    testWidgets('keeps the 112 line, says typing arrives later, and shows no demo conversation', (tester) async {
      final opened = <Uri>[];
      await _open(
        tester,
        Routes.chat,
        overrides: [
          dialerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );
      expect(find.text(ChatCopy.typingLater), findsOneWidget);
      expect(find.text(ChatCopy.typingFooter), findsOneWidget);
      expect(find.textContaining('Typing to Nouri arrives later'), findsWidgets);
      expect(find.textContaining('photo'), findsNothing, reason: 'no made-up lunch photo');
      expect(find.textContaining('Cooking for all'), findsNothing);
      await _tap(tester, find.bySemanticsLabel('Need help now? Call 112'));
      expect(opened.single, Uri.parse('tel:112'));
    });

    testWidgets('"More than planned?" still opens the lapse sheet', (tester) async {
      await _open(tester, Routes.chat);
      await _tap(tester, find.text('More than planned?'));
      expect(find.textContaining('Slips are part of every change'), findsOneWidget);
    });

    testWidgets('"Add a meal on Today" opens the Add sheet over Today', (tester) async {
      await _open(tester, Routes.chat);
      await _tap(tester, find.text('Add a meal on Today'));
      expect(_location(tester), Routes.add(Routes.today));
    });

    testWidgets('the Today bar says typing comes later and opens the chat', (tester) async {
      await _open(tester, Routes.today);
      expect(tester.widget<TellNouriBar>(find.byType(TellNouriBar)).typing, isFalse);
      expect(find.text('Tell Nouri · typing comes later'), findsOneWidget);
      expect(find.text('Tell Nouri what you ate…'), findsNothing);
      await _tap(tester, find.text('Tell Nouri · typing comes later'));
      expect(find.byType(ChatScreen), findsOneWidget);
    });
  });

  group('a household of one (0014: individual first)', () {
    testWidgets('household is just the person, named from setup; pots are for 1', (tester) async {
      final app = await _open(tester, Routes.today);
      final members = app.read(householdProvider);
      expect(members.single.role, MemberRole.owner);
      expect(potPortions(members), 1);
      expect(servingsForPot(members), 1);
      expect(potText(members), '1 portion');
    });

    testWidgets('no Ana, Mihai, pot for 3 or "shared with" anywhere a new person looks', (tester) async {
      for (final location in [Routes.today, Routes.me, Routes.household, Routes.chat, Routes.recipe('fasole')]) {
        await _open(tester, location);
        for (final Pattern made in ['Ana', 'Mihai', 'pot for 3', RegExp(r'shared with \d'), 'Tell Ana', 'all three']) {
          expect(_anyText(made), findsNothing, reason: '"$made" on $location');
        }
      }
    });

    testWidgets('Me says the person is on their own, and Household shows an honest empty state', (tester) async {
      await _open(tester, Routes.me);
      expect(find.text('Private and free · only on this phone'), findsOneWidget);
      expect(_anyText('Just you · inviting others comes with sync'), findsOneWidget);
      await _tap(tester, find.text('Household'));
      expect(_location(tester), Routes.household);
      expect(find.text('JUST YOU FOR NOW'), findsOneWidget);
      expect(find.textContaining('Inviting others comes with sync'), findsOneWidget);
      expect(find.text('Plans and shops · 1 portion a meal'), findsOneWidget);
      expect(find.byType(NouriStepper), findsNothing);
      expect(find.byType(NouriSwitch), findsNothing);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.me);
    });

    testWidgets('a name from setup is the household\'s one member', (tester) async {
      final store = storeWith(
        (records) => unawaited(records.save(profileRecord, demoProfile().copyWith(name: 'Daniel'))),
      );
      final app = await _open(tester, Routes.household, store: store);
      expect(app.read(householdProvider).single.name, 'Daniel');
      expect(find.text('Daniel'), findsOneWidget);
    });

    testWidgets('Today and the recipe cook one portion', (tester) async {
      // 16 December is a free evening of the real plan (three cooking
      // evenings a week), so the recipe is opened directly.
      final app = await _open(tester, Routes.today);
      expect(find.text('A free evening'), findsOneWidget);
      await _open(tester, Routes.recipe('carbonara'));
      expect(app.read(servingsProvider('carbonara')), isNot(0));
      await tester.scrollUntilVisible(
        find.text('Cooking for you: 1 portion'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Cooking for you: 1 portion'), findsOneWidget);
      // The label-check note (carbonara has cured meat) moves the stepper
      // further down, so it is scrolled to as well.
      await tester.ensureVisible(find.text('1 serving', skipOffstage: false));
      await tester.pumpAndSettle();
      expect(find.text('1 serving'), findsOneWidget);
    });
  });

  group('after an emergency: tell someone, honestly (audit S2)', () {
    testWidgets('offers a note the person sends from their own messages or email', (tester) async {
      final opened = <Uri>[];
      final app = await _open(
        tester,
        Routes.safe,
        store: safeStore(base: setUpStore()),
        overrides: [
          dialerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );
      expect(find.text('Let someone you trust know?'), findsOneWidget);
      await _tap(tester, find.text('Tell someone'));
      expect(find.text('A note to send'), findsOneWidget);
      expect(find.text('Send it to someone you trust, yourself. Nouri shares nothing.'), findsOneWidget);
      await _tap(tester, find.text('Open my email'));
      expect(opened.single.scheme, 'mailto');
      expect(opened.single.queryParameters['body'], householdNote());
      expect(find.text('Your note is ready for you to send. Nouri sends nothing itself.'), findsOneWidget);
      expect(find.textContaining(' got '), findsNothing);
      expect(find.textContaining('sent'), findsNothing);
      expect(app.read(toldHouseholdProvider), isTrue);
    });

    testWidgets('when the phone cannot open the app, nothing is marked as done', (tester) async {
      final app = await _open(
        tester,
        Routes.safe,
        store: safeStore(base: setUpStore()),
        overrides: [dialerProvider.overrideWithValue((uri) async => false)],
      );
      await _tap(tester, find.text('Tell someone'));
      await _tap(tester, find.text('Open my messages'));
      expect(
        find.descendant(
          of: find.byType(NouriToast),
          matching: find.text("Your phone couldn't open it. Copy the note instead."),
        ),
        findsOneWidget,
      );
      expect(app.read(toldHouseholdProvider), isFalse);
      expect(find.textContaining('ready for you to send'), findsNothing);
      expect(find.text('Copy the note'), findsOneWidget, reason: 'the sheet stays open');
    });

    testWidgets('a refused copy is not reported as a copy, and nothing is marked as done', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') throw PlatformException(code: 'copy_fail');
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      final app = await _open(tester, Routes.safe, store: safeStore(base: setUpStore()));
      await _tap(tester, find.text('Tell someone'));
      await _tap(tester, find.text('Copy the note'));
      expect(
        find.descendant(
          of: find.byType(NouriToast),
          matching: find.text("Your phone didn't allow the copy. Write the note yourself."),
        ),
        findsOneWidget,
      );
      expect(tester.widget<NouriToast>(find.byType(NouriToast)).failed, isTrue, reason: 'no success tick');
      expect(find.textContaining('Copied'), findsNothing);
      expect(app.read(toldHouseholdProvider), isFalse);
    });

    test('the links carry the note and no recipient', () {
      final sms = smsLink(householdNote());
      expect(sms.scheme, 'sms');
      expect(sms.path, isEmpty);
      expect(Uri.decodeComponent(sms.toString()), contains(householdNote()));
      final mail = mailLink(householdNote());
      expect(mail.scheme, 'mailto');
      expect(mail.path, isEmpty);
      expect(mail.queryParameters['subject'], 'Checking in');
    });
  });

  testWidgets('a reload on a pushed screen opens it again (its address is shown); Back goes to its tab', (
    tester,
  ) async {
    for (final (tab, route, screen) in [
      (Routes.me, Routes.reminders, 'HOW MANY A DAY'),
      (Routes.me, Routes.household, 'JUST YOU FOR NOW'),
      (Routes.today, Routes.chat, ChatCopy.typingFooter),
    ]) {
      await _open(tester, tab);
      final router = GoRouter.of(tester.element(find.byType(Navigator).first));
      router.push(route).ignore();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.toString(), route, reason: 'the address shows $route');
      // Reload: a new app opened on the address the browser shows.
      await _open(tester, router.routeInformationProvider.value.uri.toString());
      expect(_location(tester), route);
      expect(_anyText(screen), findsWidgets, reason: route);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), tab, reason: 'Back from a reloaded $route');
    }
  });

  // Review finding 9/18: the AI helper reads only typed chat, which the
  // family build does not have.
  group('no AI helper while typing is off', () {
    testWidgets('Me shows no AI helper row', (tester) async {
      await _open(tester, Routes.me);
      await tester.scrollUntilVisible(find.text('Reminder times and pauses'), 200);
      expect(find.text('AI helper'), findsNothing);
    });

    testWidgets('the AI helper address leads to Me', (tester) async {
      await _open(tester, Routes.aiHelper);
      expect(_location(tester), Routes.me);
      expect(find.text('Send my messages to the AI helper'), findsNothing);
    });

    testWidgets('with typing on (the demo build), the row and the page are there', (tester) async {
      await _open(tester, Routes.aiHelper, overrides: [chatTypingProvider.overrideWithValue(true)]);
      expect(_location(tester), Routes.aiHelper);
      await _open(tester, Routes.me, overrides: [chatTypingProvider.overrideWithValue(true)]);
      await tester.scrollUntilVisible(find.text('AI helper'), 200);
      expect(find.text('AI helper'), findsOneWidget);
    });
  });

  testWidgets('Today\'s screen keeps its tab address', (tester) async {
    await _open(tester, Routes.today);
    expect(find.byType(TodayScreen), findsOneWidget);
  });

  group('goldens at 390 x 844', () {
    for (final (name, location) in [
      ('family_chat', Routes.chat),
      ('family_household', Routes.household),
      ('family_safe', Routes.safe),
    ]) {
      testWidgets(name, (tester) async {
        await _open(tester, location, store: location == Routes.safe ? safeStore(base: setUpStore()) : null);
        await precacheImages(tester);
        await expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));
      }, tags: ['golden']);
    }

    // Me scrolled to the end of the "how Nouri talks to you" card: no AI
    // helper row after "Reminder times and pauses" (review finding 9/18).
    testWidgets('family_me', (tester) async {
      await _open(tester, Routes.me);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      await precacheImages(tester);
      await expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/family_me.png'));
    }, tags: ['golden']);
  });
}
