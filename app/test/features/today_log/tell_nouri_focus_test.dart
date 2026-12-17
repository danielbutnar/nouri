// Keyboard focus on Today (audit A11Y-14): the floating Tell Nouri bar is
// one Tab stop per round. It floats over the scrolling list; when it was
// sorted among the list's controls by position, Tab scrolled the list
// under it and reached the bar twice.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/today_log/widgets/tell_nouri_bar.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/router.dart';
import 'package:nouri/shell/responsive_frame.dart';

import '../../support/pump.dart';

/// Presses Tab through the page, from its first control to the first
/// control after it (the tab bar on a phone, the sidebar on a desktop, where
/// Tab starts in the sidebar), and counts the stops inside a [TellNouriBar].
Future<int> barStopsInOneRound(WidgetTester tester) async {
  var onPage = false;
  var barStops = 0;
  for (var i = 0; i < 80; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus!.context!;
    final navigation =
        focused.findAncestorWidgetOfExactType<NouriTabBar>() != null ||
        focused.findAncestorWidgetOfExactType<NouriSidebar>() != null;
    if (navigation && onPage) return barStops;
    if (navigation) continue;
    onPage = true;
    if (focused.findAncestorWidgetOfExactType<TellNouriBar>() != null) barStops++;
  }
  fail('Tab never left the page');
}

void main() {
  for (final (name, size) in [('phone', phone), ('desktop', const Size(1440, 900))]) {
    testWidgets('Tab reaches the Tell Nouri bar once per round ($name)', (tester) async {
      await pumpRoute(tester, Routes.today, size: size);
      expect(find.byType(TellNouriBar), findsOneWidget);
      expect(await barStopsInOneRound(tester), 1);
    });
  }
}
