// The account at setup (slice S5b; phase 5 spec S5.1–S5.7) in a build with a
// backend, on the fake Firebase of test/support/sync_fakes.dart: the Start
// choice, a restore from an account and what it asks afterwards, the end-of-
// setup Account step, failures, a waiting invite, and that the default build
// is unchanged.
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
import 'package:nouri/features/household/pending_invite.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/onboarding/setup_restore.dart';
import 'package:nouri/features/onboarding/steps/about_steps.dart';
import 'package:nouri/features/onboarding/steps/account_steps.dart';
import 'package:nouri/router.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import '../../support/sync_fakes.dart';

const _email = 'ana@example.org';
const _password = 'secret12';
const _code = 'ABCDEFGHJKMNPQRSTVWXYZ2345';

/// A's phone: a finished setup (a woman with a pregnancy answer, the eating questions answered negative, both
/// consents) synced to [server] with [kinds].
Future<void> _accountA(FakeFirebase server, Set<HealthKind> kinds, {bool syncOn = true, DateTime? born}) async {
  final store = storeWith((records) {
    records.save(
      profileRecord,
      demoProfile().copyWith(
        name: 'Ana',
        birthDate: born,
        sex: Sex.female,
        pregnancy: Pregnancy.none,
        heightCm: 165,
        weightKg: 60,
        consent: const Consent(body: true, conditionsAndMedicines: true),
        goals: {Goal.strength},
      ),
    );
    records.save(settingsRecord, demoSettings().copyWith(numbers: true));
  });
  final a = FakeDevice(server, demo: false, store: store).container();
  addTearDown(a.dispose);
  await a.read(authRepositoryProvider).createAccount(email: _email, password: _password);
  if (!syncOn) return;
  await a.read(syncControllerProvider.notifier).ready();
  expect(
    await a.read(syncControllerProvider.notifier).turnOn(SyncConsent(everyday: true, health: kinds)),
    SyncActionResult.done,
  );
}

Future<ProviderContainer> _open(WidgetTester tester, FakeDevice device, {String location = '/setup/language'}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: device.overrides());
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

String _at(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) => _tap(tester, find.text(text));

Future<void> _type(WidgetTester tester, String label, String text) async {
  final field = find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// Language (English) → Start.
Future<void> _toStart(WidgetTester tester) async {
  await _tapText(tester, 'English');
  await _tapText(tester, 'Continue');
  expect(find.text('Have you used Nouri before?'), findsOneWidget);
}

/// Start → "I already use Nouri" → email sign-in. The restore sheet is open afterwards (or the page says why not).
Future<void> _signInAtStart(WidgetTester tester, {String email = _email}) async {
  await _tapText(tester, 'I already use Nouri on another device');
  expect(find.text('Sign in to bring your data'), findsOneWidget);
  await _tapText(tester, 'Sign in with email');
  await _type(tester, 'Email', email);
  await _type(tester, 'Password', _password);
  await _tap(tester, find.widgetWithText(NouriButton, 'Sign in'));
}

void main() {
  late FakeFirebase server;
  setUp(() => server = FakeFirebase());

  test('W1: without accounts the steps are exactly the default build\'s', () {
    final profile = Profile(birthDate: DateTime.utc(1990), consent: const Consent(body: true));
    final steps = stepsFor(profile);
    expect(steps, isNot(contains(SetupStep.start)));
    expect(steps, isNot(contains(SetupStep.account)));
    expect(steps.first, SetupStep.language);
    expect(steps[1], SetupStep.welcome);
    final withAccounts = stepsFor(profile, accounts: true);
    expect(withAccounts, [
      SetupStep.language,
      SetupStep.start,
      ...steps.skip(1).take(steps.length - 2),
      SetupStep.account,
      SetupStep.done,
    ]);
  });

  test('stepsAfterRestore: Consent always, then only what is missing (S5.4 example)', () {
    // Everyday only: sex, body, pregnancy, eating, avoid, conditions, medicines, limits asked; the eating questions
    // were answered elsewhere, so they are not asked.
    final restored = Profile(
      name: 'Ana',
      birthDate: DateTime.utc(1990, 5, 1),
      consent: const Consent(body: true, conditionsAndMedicines: true),
      eatingAnswered: true,
      completedOn: DateTime.utc(2026, 12, 16),
    );
    expect(stepsAfterRestore(restored, HealthKind.values.toSet()), [
      SetupStep.language,
      SetupStep.start,
      SetupStep.consent,
      SetupStep.sex,
      SetupStep.body,
      SetupStep.pregnancy,
      SetupStep.eating,
      SetupStep.avoid,
      SetupStep.conditions,
      SetupStep.medicines,
      SetupStep.limits,
      SetupStep.done,
    ]);
    // Every kind: only Consent; a restored profile without a birth date asks it.
    final full = restored.copyWith(sex: Sex.male, eatingScreen: demoProfile().eatingScreen);
    expect(stepsAfterRestore(full, const {}), [SetupStep.language, SetupStep.start, SetupStep.consent, SetupStep.done]);
    final noDate = Profile.fromJson({...full.toJson(), 'birthDate': null});
    expect(stepsAfterRestore(noDate, const {}), contains(SetupStep.birthDate));
    // Never answered anywhere: the eating questions are asked.
    final never = Profile.fromJson({...full.toJson(), 'eatingScreen': null, 'eatingAnswered': false});
    expect(stepsAfterRestore(never, const {}), contains(SetupStep.eatingQuestions));
  });

  testWidgets('the default build never shows Start or Account, and their addresses lead on', (tester) async {
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository(), emulator: true);
    final c = ProviderContainer(overrides: [...device.overrides()]);
    addTearDown(c.dispose);
    expect(c.read(setupAccountsProvider), isTrue);
    await tester.pumpWidget(Container());
    // The default build: no Firebase config.
    final plain = await _openDefault(tester, Routes.setup(SetupStep.start));
    expect(_at(tester), '/setup/welcome');
    expect(plain.read(setupStepsProvider), isNot(contains(SetupStep.start)));
    _router(tester).go(Routes.setup(SetupStep.account));
    await tester.pumpAndSettle();
    // Account leads to You're set, which without a birth date leads to the birth date (FSD-1).
    expect(_at(tester), '/setup/birthDate');
  });

  testWidgets('W2: New to Nouri → … → Account → Later: nothing reaches the server', (tester) async {
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device);
    await _toStart(tester);
    expect(find.text('New to Nouri'), findsOneWidget);
    await _tapText(tester, 'New to Nouri');
    expect(_at(tester), '/setup/welcome');
    // Back returns to Start.
    await _tap(tester, find.bySemanticsLabel('Back'));
    expect(_at(tester), '/setup/start');
    await _tapText(tester, 'New to Nouri');
    // The rest of setup as on the default build, to the Account step.
    c.read(profileProvider.notifier).save(Profile.fromJson({...demoProfile().toJson(), 'completedOn': null}));
    c.read(setupPassedProvider.notifier).add(SetupStep.numbers);
    _router(tester).go(Routes.setup(SetupStep.reminders));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Continue');
    expect(_at(tester), '/setup/account');
    expect(find.text('Keep your data in an account?'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Use email'), findsOneWidget);
    await _tapText(tester, 'Later (Me › Account)');
    expect(_at(tester), '/setup/done');
    await _tapText(tester, 'Start using Nouri');
    expect(_at(tester), '/today');
    expect(server.accounts, isEmpty);
    expect(server.data, isEmpty);
    expect(c.read(accountStatusProvider), isA<LocalOnly>());
    expect(c.read(setupRestoreProvider), isNull);
  });

  testWidgets(
    'W3: I already use Nouri → sign in → restore (everyday only): only the missing steps, protections stated',
    (tester) async {
      await _accountA(server, const {});
      final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
      final c = await _open(tester, device);
      await _toStart(tester);
      await _signInAtStart(tester);
      // The restore sheet, pre-set from the account: everyday on, every kind off in the account.
      expect(find.text('Bring your data to this phone?'), findsOneWidget);
      expect(find.textContaining('Off in your account'), findsNWidgets(4));
      expect(server.records(server.accounts[_email]!.uid).keys, contains('profile'));
      await _tapText(tester, 'Bring my data');
      // Consent is always shown, pre-set from the account, with the line that says so.
      expect(_at(tester), '/setup/consent');
      expect(find.text(consentFromAccountNote), findsOneWidget);
      final profile = c.read(profileProvider);
      expect(profile.name, 'Ana');
      expect(profile.birthDate, DateTime.utc(1990, 5, 1));
      expect(profile.consent.body, isTrue);
      expect(profile.sex, isNull, reason: 'body does not sync');
      expect(profile.answersElsewhere, isTrue);
      expect(c.read(setupDoneProvider), isFalse, reason: 'the restored completedOn does not end setup here');
      expect(c.read(setupStepsProvider), [
        SetupStep.language,
        SetupStep.start,
        SetupStep.consent,
        SetupStep.sex,
        SetupStep.body,
        SetupStep.pregnancy,
        SetupStep.eating,
        SetupStep.avoid,
        SetupStep.conditions,
        SetupStep.medicines,
        SetupStep.limits,
        SetupStep.done,
      ]);
      // W10: a reload, Today and a join link each land back in setup.
      _router(tester).go(Routes.today);
      await tester.pumpAndSettle();
      expect(_at(tester), '/setup/consent');
      // Back from Consent: the "already restored" Start, without "Bring my data here" (S5.9 R11).
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_at(tester), '/setup/start');
      expect(find.text('Signed in as $_email. Your data is on this phone.'), findsOneWidget);
      expect(find.text('Bring my data here'), findsNothing);
      await _tapText(tester, 'Continue');
      expect(_at(tester), '/setup/consent');
      await _tapText(tester, 'Continue');
      expect(_at(tester), '/setup/sex');
      expect(find.text(askedAgainNote), findsOneWidget);
      // Through the asked steps, skipping what may be skipped; Pregnancy is required.
      for (var i = 0; i < 12 && _at(tester) != '/setup/done'; i++) {
        if (_at(tester) == '/setup/pregnancy') {
          await _tapText(tester, 'None of these');
          await _tapText(tester, 'Continue');
        } else if (find.text('Skip').evaluate().isNotEmpty) {
          await _tapText(tester, 'Skip');
        } else {
          await _tapText(tester, 'Continue');
        }
      }
      expect(_at(tester), '/setup/done');
      expect(find.text('From your account'), findsOneWidget);
      expect(
        find.text('Nouri is for people 16 and over: checked with the birth date in your account.'),
        findsOneWidget,
      );
      expect(find.textContaining('You answered the eating questions on another device'), findsWidgets);
      await _tapText(tester, 'Start using Nouri');
      expect(_at(tester), '/today');
      expect(c.read(setupRestoreProvider), isNull);
      expect(c.read(setupDoneProvider), isTrue);
      // The protections of answers kept elsewhere: numbers off, one reminder.
      expect(c.read(numbersShownProvider), isFalse);
      expect(c.read(gatesProvider).maxReminders, 1);
      // No first-sync question was asked, and this phone syncs.
      expect(c.read(syncControllerProvider).active, isTrue);
    },
  );

  testWidgets('W4: every kind: Consent, then You\'re set with "Your eating answers came from your account"', (
    tester,
  ) async {
    await _accountA(server, HealthKind.values.toSet());
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device);
    await _toStart(tester);
    await _signInAtStart(tester);
    expect(find.textContaining('On in your account'), findsWidgets);
    await _tapText(tester, 'Bring my data');
    expect(c.read(setupStepsProvider), [SetupStep.language, SetupStep.start, SetupStep.consent, SetupStep.done]);
    await _tapText(tester, 'Continue');
    expect(_at(tester), '/setup/done');
    expect(find.text('Your eating answers came from your account. Nouri shows no score or result.'), findsOneWidget);
    // The language chosen here (English) is the account's too: no language line.
    expect(find.textContaining('Your other devices switch to it too'), findsNothing);
    await _tapText(tester, 'Start using Nouri');
    expect(_at(tester), '/today');
    expect(c.read(profileProvider).pregnancy, Pregnancy.none);
  });

  testWidgets('W7: the language chosen on this phone survives the restore and is stated', (tester) async {
    await _accountA(server, HealthKind.values.toSet());
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device);
    await _tapText(tester, 'Română');
    await _tapText(tester, 'Continue');
    await _signInAtStart(tester);
    await _tapText(tester, 'Bring my data');
    expect(c.read(settingsProvider).language, Language.romanian);
    await _tapText(tester, 'Continue');
    expect(find.textContaining('Nouri is in Română on this phone'), findsOneWidget);
  });

  testWidgets('W5 d: offline restore changes nothing here; Try again restores', (tester) async {
    await _accountA(server, const {});
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device);
    await _toStart(tester);
    await _signInAtStart(tester);
    expect(find.text('Bring your data to this phone?'), findsOneWidget);
    server.offline = true;
    await _tapText(tester, 'Bring my data');
    expect(_at(tester), '/setup/start');
    expect(find.text("Couldn't reach your account"), findsOneWidget);
    expect(c.read(setupRestoreProvider)!.stage, RestoreStage.failed);
    // Only Language's settings and this setup's own state are on the phone.
    expect(device.store.keys.toSet(), {'settings', 'setupRestore'});
    expect(c.read(profileProvider).isComplete, isFalse);
    // A reload resumes on the failure screen.
    final again = await _open(tester, device, location: Routes.today);
    expect(_at(tester), '/setup/start');
    expect(find.text("Couldn't reach your account"), findsOneWidget);
    server.offline = false;
    await _tapText(tester, 'Try again');
    expect(_at(tester), '/setup/consent');
    expect(again.read(profileProvider).name, 'Ana');
  });

  testWidgets('W5 b: an account with sync off has nothing to bring; Set up this phone continues signed in', (
    tester,
  ) async {
    await _accountA(server, const {}, syncOn: false);
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device);
    await _toStart(tester);
    await _signInAtStart(tester);
    expect(find.text('Your account has no Nouri data yet'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    await _tapText(tester, 'Set up this phone');
    expect(_at(tester), '/setup/welcome');
    expect(c.read(setupRestoreProvider)!.stage, RestoreStage.declined);
    expect(c.read(syncControllerProvider).deviceOn, isFalse);
    // W12: under 16 after a Start sign-in: the too-young screen, this phone's records deleted, signed out.
    await _tapText(tester, 'Continue');
    await _type(tester, 'Day', '1');
    await _type(tester, 'Month', '5');
    await _type(tester, 'Year', '2012');
    await _tapText(tester, 'Continue');
    expect(find.byType(TooYoungScreen), findsOneWidget);
    expect(c.read(accountStatusProvider), isA<LocalOnly>());
    expect(c.read(setupRestoreProvider), isNull);
    expect(c.read(profileProvider).birthDate, isNull);
  });

  testWidgets('a restored birth date under 16 is caught before any step (case j)', (tester) async {
    // The account's profile says 2012 (as if changed on another device).
    await _accountA(server, const {}, born: DateTime.utc(2012, 5, 1));
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device);
    await _toStart(tester);
    await _signInAtStart(tester);
    await _tapText(tester, 'Bring my data');
    expect(find.byType(TooYoungScreen), findsOneWidget);
    expect(c.read(accountStatusProvider), isA<LocalOnly>());
    expect(c.read(profileProvider).isComplete, isFalse);
    expect(c.read(setupRestoreProvider), isNull);
    _router(tester).go(Routes.today);
    await tester.pumpAndSettle();
    expect(_at(tester), startsWith('/setup/'));
  });

  testWidgets('f: a join link opened before setup waits through a restore and opens after You\'re set', (tester) async {
    await _accountA(server, HealthKind.values.toSet());
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device, location: Routes.join(_code));
    expect(_at(tester), '/setup/language');
    await tester.pumpAndSettle();
    expect(c.read(pendingInviteProvider), _code);
    await _toStart(tester);
    expect(find.text(startInviteNote), findsOneWidget);
    await _signInAtStart(tester);
    await _tapText(tester, 'Bring my data');
    expect(c.read(pendingInviteProvider), _code, reason: 'the restore never consumes the invite');
    await _tapText(tester, 'Continue');
    await _tapText(tester, 'Start using Nouri');
    expect(_at(tester), Routes.join(_code));
  });

  testWidgets('f: New + Later keeps the invite: the Account step says so and You\'re set opens the join screen', (
    tester,
  ) async {
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device, location: Routes.join(_code));
    await _toStart(tester);
    await _tapText(tester, 'New to Nouri');
    c.read(profileProvider.notifier).save(Profile.fromJson({...demoProfile().toJson(), 'completedOn': null}));
    c.read(setupPassedProvider.notifier).add(SetupStep.numbers);
    _router(tester).go(Routes.setup(SetupStep.account));
    await tester.pumpAndSettle();
    expect(find.text(accountInviteNote), findsOneWidget);
    await _tapText(tester, 'Later (Me › Account)');
    await _tapText(tester, 'Start using Nouri');
    expect(_at(tester), Routes.join(_code));
    expect(c.read(pendingInviteProvider), _code);
  });

  testWidgets('Account step: sign in with email, the consent sheet with every kind off, Not now → You\'re set', (
    tester,
  ) async {
    final device = FakeDevice(server, demo: false, store: MemoryUserDataRepository());
    final c = await _open(tester, device);
    await _toStart(tester);
    await _tapText(tester, 'New to Nouri');
    c.read(profileProvider.notifier).save(Profile.fromJson({...demoProfile().toJson(), 'completedOn': null}));
    c.read(setupPassedProvider.notifier).add(SetupStep.numbers);
    _router(tester).go(Routes.setup(SetupStep.account));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Use email');
    await _tap(tester, find.text('New account'));
    await _type(tester, 'Email', 'new@example.org');
    await _type(tester, 'Password', _password);
    await _tap(tester, find.widgetWithText(NouriButton, 'Create the account'));
    expect(find.text('Sync between your devices?'), findsOneWidget);
    await _tapText(tester, 'Not now');
    expect(_at(tester), '/setup/done');
    expect(c.read(accountStatusProvider), isA<SignedIn>());
    expect(c.read(syncControllerProvider).active, isFalse);
    // Nothing was stored for the account before consent.
    expect(server.records(server.accounts['new@example.org']!.uid), isEmpty);
  });
}

/// The default build (no backend) on an empty phone.
Future<ProviderContainer> _openDefault(WidgetTester tester, String location) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: testOverrides(store: MemoryUserDataRepository()));
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}
