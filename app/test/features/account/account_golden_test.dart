// Goldens of Me › Account in a build with a backend (slice S5a, docs/phases/phase-5-sync.md S5.7 "Goldens"): the
// card with one switch per health kind, the consent sheet with its kinds, the one-kind confirm and the migration
// notice. On the fake Firebase of test/support/sync_fakes.dart.
// Regenerate: flutter test --update-goldens test/features/account/account_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/sync/sync_controller.dart';
import 'package:nouri/features/account/account_sheets.dart';
import 'package:nouri/router.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/pump.dart';
import '../../support/sync_fakes.dart';

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

Future<ProviderContainer> _open(WidgetTester tester, FakeDevice device) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: device.overrides());
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const NouriApp(initialLocation: Routes.me),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _syncing(ProviderContainer app, FakeDevice device, SyncConsent consent) async {
  await device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
  await app.read(syncControllerProvider.notifier).ready();
  await app.read(syncControllerProvider.notifier).turnOn(consent);
}

/// Scrolls so [finder] sits near the top of the screen.
Future<void> _showAtTop(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
  final dy = tester.getTopLeft(finder).dy - 120;
  position.jumpTo((position.pixels + dy).clamp(0, position.maxScrollExtent));
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

void main() {
  testWidgets('sync_consent_kinds: Me › Account with body and food on', (tester) async {
    final device = FakeDevice(FakeFirebase());
    final app = await _open(tester, device);
    await _syncing(app, device, const SyncConsent(everyday: true, health: {HealthKind.body, HealthKind.food}));
    await tester.pumpAndSettle();
    await _showAtTop(tester, find.text('Health answers, kind by kind'));
    await _golden(tester, 'sync_consent_kinds');
  });

  testWidgets('sync_consent_sheet: the consent step, every kind off', (tester) async {
    final device = FakeDevice(FakeFirebase());
    final app = await _open(tester, device);
    await device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await app.read(syncControllerProvider.notifier).ready();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Sync is off'));
    expect(find.byType(SyncConsentSheet), findsOneWidget);
    final sheetScroll = find.descendant(of: find.byType(SyncConsentSheet), matching: find.byType(Scrollable)).first;
    final position = tester.state<ScrollableState>(sheetScroll).position;
    position.jumpTo(position.maxScrollExtent * 0.35);
    await tester.pumpAndSettle();
    await _golden(tester, 'sync_consent_sheet');
  });

  testWidgets('sync_consent_add_kind: the one-kind confirm', (tester) async {
    final device = FakeDevice(FakeFirebase());
    final app = await _open(tester, device);
    await _syncing(app, device, const SyncConsent(everyday: true));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Conditions, medicines and eating answers'));
    expect(find.byType(AddHealthKindSheet), findsOneWidget);
    await _golden(tester, 'sync_consent_add_kind');
  });

  testWidgets('sync_consent_migrated: the one-time notice after the single switch', (tester) async {
    final server = FakeFirebase();
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _syncing(app, device, const SyncConsent(everyday: true));
    final account = server.account(server.accounts.values.first.uid);
    account.doc = {
      'createdAt': DateTime.utc(2026, 12, 1),
      'syncConsentAt': account.doc!['syncConsentAt'],
      'healthSyncConsent': true,
    };
    await app.read(syncControllerProvider.notifier).syncNow();
    await tester.pumpAndSettle();
    await _showAtTop(tester, find.text(healthKindsNotice));
    await _golden(tester, 'sync_consent_migrated');
  });
}
