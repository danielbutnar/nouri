import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump.dart';

void main() {
  testWidgets('desktop today', (tester) async {
    await pumpRoute(tester, '/today', size: const Size(1440, 900));
    tester.binding.handleViewFocusChanged(
      ViewFocusEvent(viewId: tester.view.viewId, state: ViewFocusState.focused, direction: ViewFocusDirection.forward),
    );
    await tester.pump();
    for (final node in FocusManager.instance.rootScope.descendants) {
      final ro = node.context?.findRenderObject();
      if (ro != null && !ro.attached) debugPrint('DETACHED ${node.debugLabel} ${node.context?.widget.runtimeType} ${node.context}');
    }
  });
}
