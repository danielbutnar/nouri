// The frame around the screens on wider windows (shell/responsive_frame.dart):
// phone, tablet and desktop navigation, standalone setup and emergency
// screens, and the screens seeing the column as their window.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/emergency_screen.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/router.dart';
import 'package:nouri/shell/app_shell.dart';
import 'package:nouri/shell/responsive_frame.dart';

import '../support/pump.dart';
import '../support/seed.dart';

const tablet = Size(768, 1024);
const desktop = Size(1440, 900);

Future<void> openAt(WidgetTester tester, String location, Size size, {UserDataRepository? store}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store),
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('breakpoints', () {
    expect(NouriLayout.sizeFor(390), NouriLayoutSize.phone);
    expect(NouriLayout.sizeFor(599), NouriLayoutSize.phone);
    expect(NouriLayout.sizeFor(600), NouriLayoutSize.tablet);
    expect(NouriLayout.sizeFor(1023), NouriLayoutSize.tablet);
    expect(NouriLayout.sizeFor(1024), NouriLayoutSize.desktop);
  });

  testWidgets('a phone keeps the bottom tab bar and no side navigation', (tester) async {
    await openAt(tester, Routes.today, phone);
    expect(find.byType(NouriTabBar), findsOneWidget);
    expect(find.byType(NouriRail), findsNothing);
    expect(find.byType(NouriSidebar), findsNothing);
  });

  testWidgets('a tablet shows the rail, no tab bar, and screens see a 600 px window', (tester) async {
    await openAt(tester, Routes.today, tablet);
    expect(find.byType(NouriRail), findsOneWidget);
    expect(find.byType(NouriTabBar), findsNothing);
    final screen = tester.element(find.text('Today').last);
    expect(MediaQuery.sizeOf(screen).width, NouriLayout.tabletColumn);
  });

  testWidgets('a desktop shows the sidebar; its tabs and Add a meal navigate', (tester) async {
    await openAt(tester, Routes.today, desktop);
    expect(find.byType(NouriSidebar), findsOneWidget);
    final screen = tester.element(find.text('Today').last);
    expect(MediaQuery.sizeOf(screen).width, NouriLayout.desktopColumn);

    await tester.tap(find.descendant(of: find.byType(NouriSidebar), matching: find.text('Plan')));
    await tester.pumpAndSettle();
    expect(find.text('Your plan'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(NouriSidebar), matching: find.text('Add a meal')));
    await tester.pumpAndSettle();
    expect(find.text('Take a photo'), findsOneWidget);
  });

  testWidgets('a recipe page keeps the sidebar, with no tab selected', (tester) async {
    await openAt(tester, Routes.recipe('fasole'), desktop);
    expect(find.byType(NouriSidebar), findsOneWidget);
    expect(find.text('Start cooking'), findsOneWidget);
  });

  testWidgets('setup has no navigation around it on any width', (tester) async {
    for (final size in [tablet, desktop]) {
      await openAt(tester, Routes.today, size, store: MemoryUserDataRepository());
      expect(find.text('Language'), findsWidgets);
      expect(find.byType(NouriSidebar), findsNothing);
      expect(find.byType(NouriRail), findsNothing);
    }
  });

  testWidgets('crossing a breakpoint keeps the page and its state', (tester) async {
    await openAt(tester, Routes.plan, phone);
    expect(find.text('Your plan'), findsOneWidget);
    tester.view.physicalSize = desktop;
    await tester.pumpAndSettle();
    expect(find.byType(NouriSidebar), findsOneWidget);
    expect(find.text('Your plan'), findsOneWidget);
    tester.view.physicalSize = phone;
    await tester.pumpAndSettle();
    expect(find.byType(NouriTabBar), findsOneWidget);
    expect(find.text('Your plan'), findsOneWidget);
  });

  testWidgets('screen readers find the side navigation beside the page', (tester) async {
    // The routes' modal barriers block the semantics of everything painted
    // before them; without a boundary round the column that hid the rail
    // and the sidebar from screen readers.
    final semantics = tester.ensureSemantics();
    for (final size in [tablet, desktop]) {
      await openAt(tester, Routes.today, size);
      expect(find.bySemanticsLabel('Navigation'), findsOneWidget, reason: '$size');
      expect(find.bySemanticsLabel('Add a meal'), findsWidgets, reason: '$size');
      final nav = find.byType(size == desktop ? NouriSidebar : NouriRail);
      for (final label in ['Today', 'Plan', 'Shop', 'Me']) {
        expect(
          find.descendant(of: nav, matching: find.bySemanticsLabel(label)),
          findsOneWidget,
          reason: '$label at $size',
        );
      }
    }
    semantics.dispose();
  });

  testWidgets('Tab leaves the page for the navigation and comes back', (tester) async {
    await openAt(tester, Routes.today, desktop);
    var reachedNavigation = false;
    var backOnPage = false;
    for (var i = 0; i < 60 && !backOnPage; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      final inNavigation = focused?.findAncestorWidgetOfExactType<NouriSidebar>() != null;
      if (inNavigation) reachedNavigation = true;
      if (reachedNavigation && !inNavigation) backOnPage = true;
    }
    expect(reachedNavigation, isTrue);
    expect(backOnPage, isTrue);
  });

  // WCAG 2.4.3: focus follows the reading order, the navigation on the left
  // first (Add, then the four tabs), then the page, then round again.
  for (final (name, size, navigationType) in [('desktop', desktop, NouriSidebar), ('tablet', tablet, NouriRail)]) {
    testWidgets('Tab starts in the navigation, then the page, then round again ($name)', (tester) async {
      await openAt(tester, Routes.today, size);
      bool inNavigation(FocusNode node) =>
          node.context?.findAncestorWidgetOfExactType<NouriSidebar>() != null ||
          node.context?.findAncestorWidgetOfExactType<NouriRail>() != null;
      // Each stop's rect and whether it is in the navigation, read as it
      // is reached (the page's list builds lazily and drops what scrolls away).
      final stops = <({Rect rect, bool navigation})>[];
      FocusNode? first;
      for (var i = 0; i < 60; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final focused = FocusManager.instance.primaryFocus!;
        if (focused == first) break;
        first ??= focused;
        stops.add((rect: focused.rect, navigation: inNavigation(focused)));
      }
      expect(stops.length, lessThan(60), reason: 'Tab comes back round to Add');
      expect(find.byType(navigationType), findsOneWidget);
      // Add and the four tabs, top to bottom, before anything on the page.
      final navigation = stops.take(1 + shellTabs.length).toList();
      expect(navigation.every((stop) => stop.navigation), isTrue);
      for (var i = 1; i < navigation.length; i++) {
        expect(navigation[i].rect.top, greaterThan(navigation[i - 1].rect.top));
      }
      // The first is Add.
      final plus = find.descendant(
        of: find.byType(navigationType),
        matching: find.byWidgetPredicate((w) => w is NouriIcon && w.icon == NouriIcons.plus),
      );
      final addButton = find.ancestor(of: plus, matching: find.byType(NouriTap)).first;
      expect(tester.getRect(addButton).contains(navigation.first.rect.center), isTrue);
      // Then the page, all of it, and then round to Add again.
      final page = stops.skip(navigation.length).toList();
      expect(page, isNotEmpty);
      expect(page.any((stop) => stop.navigation), isFalse);
      expect(page.length, greaterThan(5));
    });
  }

  testWidgets('Shift+Tab from the start goes to the end of the page, then the navigation', (tester) async {
    await openAt(tester, Routes.today, desktop);
    bool inSidebar() =>
        FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<NouriSidebar>() != null;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus is FocusScopeNode, isFalse);
    expect(inSidebar(), isFalse);
    // Back through the page, then the navigation's last tab.
    var reached = false;
    for (var i = 0; i < 40 && !reached; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      reached = inSidebar();
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(reached, isTrue);
    expect(FocusManager.instance.primaryFocus!.rect.top, greaterThan(300), reason: 'Me, the last tab, comes first');
  });

  bool focusInSidebar() =>
      FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<NouriSidebar>() != null;

  testWidgets('a sheet opened from the sidebar keeps Tab in a loop, never behind it', (tester) async {
    await openAt(tester, Routes.today, desktop);
    await tester.tap(find.descendant(of: find.byType(NouriSidebar), matching: find.text('Add a meal')));
    await tester.pumpAndSettle();
    expect(find.byType(NouriSheet), findsOneWidget);
    final seen = <FocusNode>{};
    for (var i = 0; i < 25; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusInSidebar(), isFalse, reason: 'Tab ${i + 1}');
      expect(FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<NouriSheet>(), isNotNull);
      seen.add(FocusManager.instance.primaryFocus!);
    }
    expect(seen.length, lessThan(25), reason: 'it comes round');
    // Shift+Tab too.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    for (var i = 0; i < 25; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusInSidebar(), isFalse, reason: 'Shift+Tab ${i + 1}');
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  });

  for (final route in [Routes.add(Routes.today), Routes.planLength]) {
    testWidgets('a sheet opened by its address ($route, as on a reload): Tab goes into it and stays', (tester) async {
      await openAt(tester, route, desktop);
      expect(find.byType(NouriSheet), findsOneWidget);
      for (var i = 0; i < 20; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final focused = FocusManager.instance.primaryFocus!.context!;
        expect(focused.findAncestorWidgetOfExactType<NouriSheet>(), isNotNull, reason: 'Tab ${i + 1}');
      }
    });
  }

  testWidgets('a page chosen in the sidebar by keyboard: Tab goes on into that page', (tester) async {
    await openAt(tester, Routes.today, desktop);
    final plan = find.descendant(of: find.byType(NouriSidebar), matching: find.text('Plan'));
    Focus.of(tester.element(plan)).requestFocus();
    await tester.pumpAndSettle();
    expect(focusInSidebar(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.widget<NouriSidebar>(find.byType(NouriSidebar)).currentIndex, Routes.tabs.indexOf(Routes.plan));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focusInSidebar(), isFalse);
    expect(FocusManager.instance.primaryFocus is FocusScopeNode, isFalse);
  });

  testWidgets('a page chosen with the mouse right after one chosen by keyboard starts at the top', (tester) async {
    await openAt(tester, Routes.today, desktop);
    final plan = find.descendant(of: find.byType(NouriSidebar), matching: find.text('Plan'));
    Focus.of(tester.element(plan)).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(NouriSidebar), matching: find.text('Shop')));
    await tester.pumpAndSettle();
    expect(tester.widget<NouriSidebar>(find.byType(NouriSidebar)).currentIndex, Routes.tabs.indexOf(Routes.shop));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focusInSidebar(), isTrue);
  });

  testWidgets('the rail and the sidebar fit a short window (a phone on its side)', (tester) async {
    await openAt(tester, Routes.today, const Size(844, 390));
    expect(find.byType(NouriRail), findsOneWidget);
    expect(tester.takeException(), isNull);
    await openAt(tester, Routes.today, const Size(1100, 330));
    expect(find.byType(NouriSidebar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('food pages opened from setup have no navigation until setup is done', (tester) async {
    await openAt(tester, Routes.food, desktop, store: MemoryUserDataRepository());
    expect(find.byType(NouriSidebar), findsNothing);
  });

  testWidgets('the emergency screen has no navigation around it', (tester) async {
    for (final size in [tablet, desktop]) {
      // Since pass 2 the emergency address opens only while a hold is recorded
      // (without one it leads to Today), so the test starts from a held day.
      await openAt(tester, Routes.emergency, size, store: emergencyStore());
      expect(find.byType(EmergencyScreen), findsOneWidget);
      expect(find.byType(NouriSidebar), findsNothing);
      expect(find.byType(NouriRail), findsNothing);
    }
  });

  // Audit A11Y-2: a red flag raised in chat pushes the emergency screen over
  // the page; the frame must drop the navigation then too, not only when the
  // emergency address is opened directly.
  for (final (name, size) in [('tablet', tablet), ('desktop', desktop)]) {
    testWidgets('a red flag raised on a page drops the navigation, as on a phone ($name)', (tester) async {
      await openAt(tester, Routes.chat, size);
      expect(size == desktop ? find.byType(NouriSidebar) : find.byType(NouriRail), findsOneWidget);
      final container = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      container.read(safetyProvider.notifier).hold(chestPainStop);
      await tester.pumpAndSettle();
      expect(find.byType(EmergencyScreen), findsOneWidget);
      expect(find.byType(NouriSidebar), findsNothing);
      expect(find.byType(NouriRail), findsNothing);
    });
  }
}
