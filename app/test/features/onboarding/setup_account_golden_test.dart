// Goldens of the account at setup (slice S5b; spec S5.7 "Goldens") at 390 x 844, in a build with a backend on the
// fake Firebase (test/support/sync_fakes.dart). The default build's setup goldens (onboarding_golden_test.dart) stay
// as they are: that build has neither step.
//   flutter test --update-goldens test/features/onboarding/setup_account_golden_test.dart
@Tags(['golden'])
library;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/data/sync/sync_controller.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/router.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import '../../support/sync_fakes.dart';

const _email = 'ana@example.org';
const _code = 'ABCDEFGHJKMNPQRSTVWXYZ2345';

Future<void> _account(FakeFirebase server, Set<HealthKind> kinds) async {
  final store = storeWith((records) {
    records.save(
      profileRecord,
      demoProfile().copyWith(name: 'Ana', consent: const Consent(body: true, conditionsAndMedicines: true)),
    );
    records.save(settingsRecord, demoSettings());
  });
  final a = FakeDevice(server, demo: false, store: store).container();
  addTearDown(a.dispose);
  await a.read(authRepositoryProvider).createAccount(email: _email, password: 'secret12');
  await a.read(syncControllerProvider.notifier).ready();
  await a.read(syncControllerProvider.notifier).turnOn(SyncConsent(everyday: true, health: kinds));
}

Future<ProviderContainer> _open(WidgetTester tester, FakeDevice device, String location) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: device.overrides());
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
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String label, String text) async {
  final field = find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
    matching: find.byType(EditableText),
  );
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// Language → Start → I already use Nouri → email: the restore sheet is open.
Future<void> _toRestoreSheet(WidgetTester tester) async {
  await _tap(tester, find.text('English'));
  await _tap(tester, find.text('Continue'));
  await _tap(tester, find.text('I already use Nouri on another device'));
  await _tap(tester, find.text('Sign in with email'));
  await _type(tester, 'Email', _email);
  await _type(tester, 'Password', 'secret12');
  await _tap(tester, find.widgetWithText(NouriButton, 'Sign in'));
}

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

void main() {
  late FakeFirebase server;
  setUp(() => server = FakeFirebase());

  testWidgets('setup_start', (tester) async {
    await _open(tester, FakeDevice(server, demo: false, store: MemoryUserDataRepository()), '/setup/start');
    await _golden(tester, 'setup_start');
  });

  testWidgets('setup_start_invite', (tester) async {
    await _open(tester, FakeDevice(server, demo: false, store: MemoryUserDataRepository()), Routes.join(_code));
    GoRouter.of(tester.element(find.byType(Navigator).first)).go('/setup/start');
    await tester.pumpAndSettle();
    await _golden(tester, 'setup_start_invite');
  });

  for (final invite in [false, true]) {
    final name = invite ? 'setup_account_invite' : 'setup_account';
    testWidgets(name, (tester) async {
      final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
      final c = await _open(tester, device, invite ? Routes.join(_code) : '/setup/language');
      c.read(profileProvider.notifier).save(Profile.fromJson({...demoProfile().toJson(), 'completedOn': null}));
      GoRouter.of(tester.element(find.byType(Navigator).first)).go(Routes.setup(SetupStep.account));
      await tester.pumpAndSettle();
      await _golden(tester, name);
    });
  }

  testWidgets('sync_consent_restore', (tester) async {
    await _account(server, {HealthKind.body});
    await _open(tester, FakeDevice(server, demo: false, store: MemoryUserDataRepository()), '/setup/language');
    await _toRestoreSheet(tester);
    // Body is on in the account; switching it off says it is deleted from the account.
    await _tap(tester, find.text('Body'));
    await _golden(tester, 'sync_consent_restore');
  });

  testWidgets('setup_restore_failed', (tester) async {
    await _account(server, const {});
    await _open(tester, FakeDevice(server, demo: false, store: MemoryUserDataRepository()), '/setup/language');
    await _toRestoreSheet(tester);
    server.offline = true;
    await _tap(tester, find.text('Bring my data'));
    await _golden(tester, 'setup_restore_failed');
  });

  testWidgets('setup_done_restored', (tester) async {
    await _account(server, const {});
    final c = await _open(
      tester,
      FakeDevice(server, demo: false, store: MemoryUserDataRepository()),
      '/setup/language',
    );
    await _toRestoreSheet(tester);
    await _tap(tester, find.text('Bring my data'));
    // Everyday only: the body, food and conditions steps are asked here; the person answers or skips them.
    c.read(profileProvider.notifier).save(c.read(profileProvider).copyWith(sex: Sex.male));
    expect(c.read(settingsProvider).language, Language.english);
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(Routes.setup(SetupStep.done));
    await tester.pumpAndSettle();
    await _golden(tester, 'setup_done_restored');
  });
}
