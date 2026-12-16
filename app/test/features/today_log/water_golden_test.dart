// Goldens at 390 x 844 for the water page: the demo day (5 glasses, a man
// in the EU), its lower half, and a clinician's fluid limit; and Today's
// week cards, where the water card opens the page.
// Regenerate: flutter test --update-goldens test/features/today_log/water_golden_test.dart
@Tags(['golden'])
library;

import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<void> _open(WidgetTester tester, UserDataRepository store) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store),
      child: const NouriApp(initialLocation: Routes.water),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

void main() {
  testWidgets('water', (tester) async {
    await _open(tester, demoStore());
    await _golden(tester, 'water');
  });

  testWidgets('water, week and reasons', (tester) async {
    await _open(tester, demoStore());
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -330));
    await tester.pumpAndSettle();
    await _golden(tester, 'water_week');
  });

  testWidgets('today, the week cards with water', (tester) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(),
        child: const NouriApp(initialLocation: Routes.today),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await precacheImages(tester);
    await _golden(tester, 'today_week_water');
  });

  testWidgets('water under a clinician limit', (tester) async {
    final store = demoStore();
    unawaited(
      UserRecords(store, clock: () => demoNow).save(
        profileRecord,
        demoProfile().copyWith(
          consent: const Consent(conditionsAndMedicines: true),
          conditions: const {Condition.heartFailure},
          limits: const [ClinicianLimit(LimitKind.fluid, '1.5 litres a day')],
        ),
      ),
    );
    await _open(tester, store);
    await _golden(tester, 'water_clinician_limit');
  });
}
