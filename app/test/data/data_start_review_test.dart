// Independent review of the phase 3 start-up fixes (review findings 10 and
// 11): the edges the builder's tests left open. While a data file cannot be
// read, "I'm safe now" still leads to the calm follow-up ("If it comes back,
// call 112", 0003 part 2) instead of the failure sentence; leaving it shows
// the failure screen again, with no error from a screen that needs the
// catalogue; a second hold opens the emergency screen again; "Try again"
// that fails again keeps the failure screen; a hold survives a successful
// "Try again".
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/catalog.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/emergency_screen.dart';
import 'package:nouri/features/chat_me/safe_screen.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/router.dart';

import '../support/pump.dart' show phone;
import '../support/seed.dart';

/// The app's data files: failing while [failing], each load counted.
class _Bundle extends CachingAssetBundle {
  bool failing = true;
  int loads = 0;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    if (failing) throw FlutterError('Unable to load asset: $key');
    return rootBundle.load(key);
  }
}

Future<void> _pump(WidgetTester tester, {required MemoryUserDataRepository store, required AssetBundle bundle}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...testOverrides(store: store, demo: false),
        dataAssetBundleProvider.overrideWithValue(bundle),
      ],
      child: const NouriApp(initialLocation: Routes.today),
    ),
  );
  await _frames(tester);
}

Future<void> _frames(WidgetTester tester, [int count = 20]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(NouriApp)), listen: false);

/// Waits for the delayed "I'm safe now" button and taps it.
Future<void> _safeNow(WidgetTester tester) async {
  await tester.pump(NouriDurations.safeButtonDelay);
  await _frames(tester, 5);
  await tester.tap(find.text("I'm safe now"));
  await _frames(tester, 10);
}

final _failure = find.textContaining('Nouri could not read');

void main() {
  testWidgets('"I\'m safe now" while the data cannot be read shows the follow-up, then the failure screen', (
    tester,
  ) async {
    final bundle = _Bundle();
    await _pump(tester, store: emergencyStore(), bundle: bundle);
    expect(find.byType(EmergencyScreen), findsOneWidget);

    await _safeNow(tester);
    expect(_container(tester).read(emergencyHoldProvider), isFalse);
    expect(find.byType(SafeScreen), findsOneWidget, reason: 'the 112 follow-up is not skipped');
    expect(find.textContaining('call 112'), findsOneWidget);
    expect(_failure, findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Back to Today'));
    await _frames(tester, 10);
    expect(_failure, findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // A second hold opens the emergency screen again.
    _container(tester).read(safetyProvider.notifier).hold(chestPainStop);
    await _frames(tester, 10);
    expect(find.byType(EmergencyScreen), findsOneWidget);
    expect(_failure, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Try again" that fails again keeps the failure screen', (tester) async {
    final bundle = _Bundle();
    await _pump(tester, store: demoStore(), bundle: bundle);
    final before = bundle.loads;
    await tester.tap(find.text('Try again'));
    await _frames(tester, 10);
    expect(bundle.loads, greaterThan(before));
    expect(_failure, findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a hold stays through a successful "Try again"; after it the app opens', (tester) async {
    final bundle = _Bundle();
    await _pump(tester, store: demoStore(), bundle: bundle);
    _container(tester).read(safetyProvider.notifier).hold(chestPainStop);
    await _frames(tester, 5);
    expect(find.byType(EmergencyScreen), findsOneWidget);

    bundle.failing = false;
    _container(tester).invalidate(publicDataProvider);
    await _frames(tester, 30);
    expect(_container(tester).read(appDataProvider).hasValue, isTrue);
    expect(find.byType(EmergencyScreen), findsOneWidget);

    await _safeNow(tester);
    expect(find.byType(SafeScreen), findsOneWidget);
    await tester.tap(find.text('Back to Today'));
    await _frames(tester, 20);
    expect(_failure, findsNothing);
    expect(find.byType(SafeScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
