// Review finding: only the chat screen opened the emergency screen, so a
// level-3 hold set while the person was elsewhere (a helper reply that
// arrives after they left the chat) left them on Today with no 112 screen.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/features/chat_me/emergency_screen.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';

String _top(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first)).state.matchedLocation;

void main() {
  for (final from in [Routes.today, Routes.me, Routes.chat]) {
    testWidgets('a hold set while on $from opens the emergency screen there', (tester) async {
      await pumpRoute(tester, from);
      final c = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      c.read(safetyProvider.notifier).hold(stopForRule('L3.overdose', message: 'x'));
      await tester.pumpAndSettle();
      expect(c.read(emergencyHoldProvider), isTrue);
      expect(_top(tester), Routes.emergency);
      expect(find.byType(EmergencyScreen), findsOneWidget);
    });
  }
}
