// The frame around the screens on wider windows (shell/responsive_frame.dart):
// phone, tablet and desktop navigation, standalone setup and emergency
// screens, and the screens seeing the column as their window.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/router.dart';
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
}
