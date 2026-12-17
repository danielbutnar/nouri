// Me › Account in a build with a backend (NOURI_FIREBASE=emulator or live),
// on fake repositories (test/support/sync_fakes.dart): every state of the
// card and every flow of its sheets. The other device, where a flow needs
// one, is a second app state on the same fake Firebase.
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/data/sync/sync_controller.dart';
import 'package:nouri/features/account/account_card.dart';
import 'package:nouri/features/account/account_sheets.dart';
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/features/account/google_sign_in.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri/features/chat_me/widgets/sheets.dart';
import 'package:nouri/features/today_log/water_state.dart';
import 'package:nouri/router.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import '../../support/sync_fakes.dart';

const _everyday = SyncConsent(everyday: true);

Future<ProviderContainer> _open(WidgetTester tester, FakeDevice device, {List<Override> extra = const []}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [...device.overrides(), ...extra]);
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

/// Signs [device] up and turns sync on, outside the UI.
Future<void> _signedUpSyncing(ProviderContainer app, FakeDevice device, {SyncConsent consent = _everyday}) async {
  await device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
  await app.read(syncControllerProvider.notifier).ready();
  await app.read(syncControllerProvider.notifier).turnOn(consent);
}

void main() {
  test('the switch summaries name every kind of data the policy puts behind each switch (review of A3)', () {
    final health = healthSummary.toLowerCase();
    // Profile health fields (packages/sync policy.dart) and the health records.
    for (final word in ['height', 'weight', 'pregnancy', 'conditions', 'medicines', 'limits', 'eating answers']) {
      expect(health, contains(word));
    }
    for (final word in ['fasting', 'food preferences', 'allergies', 'day notes', 'chat']) {
      expect(health, contains(word));
    }
    // F1: sex (and the reference sex) and the eating pattern are health fields now; they are named there, not in
    // the everyday summary.
    for (final word in ['sex', 'eating pattern']) {
      expect(health, contains(word));
      expect(everydaySummary.toLowerCase(), isNot(contains(word)));
    }
    final everyday = everydaySummary.toLowerCase();
    // The profile's everyday part goes to the account too.
    for (final word in ['name', 'birth date', 'place', 'goals', 'meals', 'plan', 'shopping', 'household']) {
      expect(everyday, contains(word));
    }
    for (final word in ['settings', 'water', 'habits', 'reminders']) {
      expect(everyday, contains(word));
    }
  });

  late FakeFirebase server;
  setUp(() => server = FakeFirebase());

  String uid() => server.accounts.values.first.uid;

  testWidgets('not signed in: honest copy, both sign-in rows, no "no server yet"', (tester) async {
    await _open(tester, FakeDevice(server));
    await tester.ensureVisible(find.text('On this phone only'));
    expect(
      find.text('Not signed in. Sign in to sync your data between your devices. Nouri works fully without it.'),
      findsOneWidget,
    );
    expect(find.textContaining('no server yet'), findsNothing);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('Sign in with email and password'), findsOneWidget);
    // Review round 4: where sign-in and the data go, said before either sign-in row is used (0003 part 6).
    expect(find.text(signInWhere), findsOneWidget);
    expect(signInWhere, contains('processed in the US by Google'));
    expect(signInWhere, contains('stored in the EU, in Warsaw'));
  });

  testWidgets('the email sign-in and create-account sheets say where sign-in is processed, before submit '
      '(review round 4)', (tester) async {
    await _open(tester, FakeDevice(server));
    await _tap(tester, find.text('Sign in with email and password'));
    expect(find.text(signInWhere), findsWidgets);
    await _tap(tester, find.text('New account'));
    expect(find.textContaining('processed in the US by Google'), findsWidgets);
  });

  testWidgets('create an account with email: consent step, sync on, status and the verify nudge', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _tap(tester, find.text('Sign in with email and password'));
    expect(find.text('Sign in with email'), findsOneWidget);
    await _tap(tester, find.text('New account'));
    expect(find.text('Create an account'), findsOneWidget);
    await _type(tester, 'Email', 'ana@example.org');
    await _type(tester, 'Password', 'secret12');
    await _tap(tester, find.text('Create the account'));

    // The consent step is its own sheet, with both switches and the plain facts.
    expect(find.byType(SyncConsentSheet), findsOneWidget);
    expect(find.text('Sync between your devices?'), findsOneWidget);
    expect(find.textContaining('stored in the EU, in Warsaw'), findsOneWidget);
    expect(find.textContaining('processed in the US by Google'), findsOneWidget);
    expect(find.textContaining('keeps no backups'), findsOneWidget);
    expect(find.textContaining('Your export file'), findsOneWidget);
    expect(find.textContaining('That deletes the copy in your account'), findsOneWidget);
    expect(server.account(uid()).stored, isNull, reason: 'nothing stored before the person says yes');
    await _tap(tester, find.text('Turn on sync'));

    expect(find.byType(SyncConsentSheet), findsNothing);
    expect(find.text('Sync is on. Your other devices get it next.'), findsOneWidget);
    expect(server.account(uid()).stored, _everyday);
    expect(server.records(uid()).keys, contains('water'));
    expect(app.read(syncControllerProvider).phase, SyncPhase.idle);
    await tester.ensureVisible(find.text('Sync'));
    expect(find.textContaining('Synced at'), findsOneWidget);
    expect(find.text('ana@example.org'), findsOneWidget);
    expect(find.text('Signed in with email and password'), findsOneWidget);
    expect(find.text('Confirm your email'), findsOneWidget);
    expect(server.sentVerifications, 1);
    // Delete says where.
    expect(find.text('Delete all my data'), findsOneWidget);
    expect(find.text('Here, in your account and on your other devices'), findsOneWidget);
  });

  testWidgets('sign-in errors are plain, and forgot password says the same for any email', (tester) async {
    final device = FakeDevice(server);
    await _open(tester, device);
    await device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await device.auth.signOut();
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Sign in with email and password'));
    await _tap(tester, find.text('Sign in').last);
    expect(find.text('Check the email address.'), findsOneWidget);
    await _type(tester, 'Email', 'ana@example.org');
    await _type(tester, 'Password', 'wrong-one');
    await _tap(tester, find.text('Sign in').last);
    expect(find.text("That email and password don't match an account."), findsOneWidget);
    server.offline = true;
    await _tap(tester, find.text('Sign in').last);
    expect(find.text("No connection. Try again when you're online."), findsOneWidget);
    server.offline = false;

    await _tap(tester, find.text('Forgot your password?'));
    expect(find.text('Reset your password'), findsOneWidget);
    await _tap(tester, find.text('Send the link'));
    expect(find.textContaining('If there is an account for ana@example.org'), findsOneWidget);
    expect(server.sentResets, 1);
    await _type(tester, 'Email', 'nobody@example.org');
    await _tap(tester, find.text('Send the link'));
    expect(find.textContaining('If there is an account for nobody@example.org'), findsOneWidget);
    await _tap(tester, find.text('Back to sign in'));
    expect(find.text('Sign in with email'), findsOneWidget);
    // An existing email cannot be signed up twice.
    await _tap(tester, find.text('New account'));
    await _type(tester, 'Email', 'ana@example.org');
    await _type(tester, 'Password', 'secret12');
    await _tap(tester, find.text('Create the account'));
    expect(find.text('There is already an account with this email. Sign in instead.'), findsOneWidget);
  });

  testWidgets('verify-email nudge: not yet, send again, then confirmed', (tester) async {
    final device = FakeDevice(server);
    await _open(tester, device);
    await device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Confirm your email'));
    expect(find.byType(VerifyEmailSheet), findsOneWidget);
    await _tap(tester, find.text("I've opened the link"));
    expect(find.textContaining('Not confirmed yet.'), findsOneWidget);
    await _tap(tester, find.text('Send the link again'));
    expect(find.text('Sent again to ana@example.org.'), findsOneWidget);
    expect(server.sentVerifications, 2);
    server.accounts['ana@example.org']!.verified = true;
    await _tap(tester, find.text("I've opened the link"));
    expect(find.byType(VerifyEmailSheet), findsNothing);
    expect(find.text('Email confirmed. Thank you.'), findsOneWidget);
    expect(find.text('Confirm your email'), findsNothing);
  });

  testWidgets('Google in the emulator build: a labelled test account chooser; "Not now" leaves sync off', (
    tester,
  ) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _tap(tester, find.text('Sign in with Google'));
    expect(find.byType(EmulatorAccountSheet), findsOneWidget);
    expect(find.text('Emulator build only'), findsOneWidget);
    expect(find.textContaining('No real Google account is used'), findsOneWidget);
    await _tap(tester, find.text(emulatorTestAccounts.first));
    expect(find.byType(SyncConsentSheet), findsOneWidget);
    await _tap(tester, find.text('Not now'));
    expect(app.read(syncControllerProvider).active, isFalse);
    expect(find.text('Signed in with Google'), findsOneWidget);
    expect(find.text('Confirm your email'), findsNothing);
    await tester.ensureVisible(find.text('Sync is off'));
    await _tap(tester, find.text('Sync is off'));
    expect(find.byType(SyncConsentSheet), findsOneWidget);
    // Health needs everyday on: switching everyday off switches both off and disables the button.
    await _tap(tester, find.text('Health answers'));
    await _tap(tester, find.text('Everyday data'));
    expect(find.text('Needs everyday data on'), findsOneWidget);
    await _tap(tester, find.text('Turn on sync'));
    expect(find.byType(SyncConsentSheet), findsOneWidget, reason: 'nothing to turn on');
    expect(server.account(uid()).stored, isNull);
  });

  testWidgets('a typed test email in the chooser', (tester) async {
    final device = FakeDevice(server);
    await _open(tester, device);
    await _tap(tester, find.text('Sign in with Google'));
    await _type(tester, 'Another test email', 'Zoe.Test@Example.com');
    await _tap(tester, find.text('Continue with this email'));
    expect(device.auth.status, isA<SignedIn>().having((s) => s.email, 'email', 'zoe.test@example.com'));
  });

  testWidgets('a live build without a Google client id says Google is not set up', (tester) async {
    final device = FakeDevice(server, emulator: false, google: null);
    await _open(tester, device);
    await _tap(tester, find.text('Sign in with Google'));
    expect(find.text('Google sign-in is not set up in this version of Nouri.'), findsOneWidget);
    expect(device.auth.status, isA<LocalOnly>());
  });

  testWidgets('status row: syncing, offline, error, and "Sync now"', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    final now = DateTime(2026, 12, 16, 14, 5);
    expect(syncStatusLine(const SyncState(phase: SyncPhase.syncing), now), 'Syncing…');
    expect(syncStatusLine(const SyncState(phase: SyncPhase.offline), now), "Offline. It syncs when you're back online");
    expect(syncStatusLine(const SyncState(phase: SyncPhase.error), now), "Couldn't sync. It tries again by itself");
    expect(syncStatusLine(SyncState(phase: SyncPhase.idle, lastSynced: now), now), 'Synced at 14:05');
    expect(
      syncStatusLine(SyncState(phase: SyncPhase.idle, lastSynced: now), DateTime(2026, 12, 17)),
      'Synced at Wed 16 Dec, 14:05',
    );
    expect(syncStatusLine(const SyncState(phase: SyncPhase.idle), now), 'Not synced yet');

    server.offline = true;
    await _tap(tester, find.text('Sync now'));
    expect(find.text("Offline. It syncs when you're back online"), findsOneWidget);
    server.offline = false;
    server.account(uid()).records.failWith = const FirestoreException(FirestoreErrorKind.permissionDenied, 'DENIED');
    await _tap(tester, find.text('Sync now'));
    expect(find.text("Couldn't sync. It tries again by itself"), findsOneWidget);
    server.account(uid()).records.failWith = null;
    await _tap(tester, find.text('Sync now'));
    expect(find.textContaining('Synced at'), findsOneWidget);
  });

  testWidgets('health answers: switching on asks first; switching off removes them from the account', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Health answers'));
    expect(find.text('Sync health answers too?'), findsOneWidget);
    expect(find.textContaining('They are health data'), findsOneWidget);
    await _tap(tester, find.text('Sync health answers'));
    expect(server.account(uid()).stored, const SyncConsent(everyday: true, health: true));
    expect(server.records(uid()).keys, contains('foodPreferences'));
    await _tap(tester, find.text('Health answers'));
    expect(
      find.text('Health answers no longer sync. They are deleted from your account and kept on your devices.'),
      findsOneWidget,
    );
    expect(server.records(uid()).keys, isNot(contains('foodPreferences')));
    expect(device.store.read('foodPreferences'), isNotNull);
  });

  testWidgets('switching everyday data off confirms, then deletes the account copy', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Everyday data'));
    expect(find.text('Switch sync off?'), findsOneWidget);
    await _tap(tester, find.text('Keep sync on'));
    expect(server.records(uid()), isNotEmpty);
    await _tap(tester, find.text('Everyday data'));
    server.offline = true;
    server.account(uid()).failWith = const FirestoreException(FirestoreErrorKind.network, 'network');
    await _tap(tester, find.text('Switch off'));
    expect(find.text("No connection. Nothing changed; try again when you're online."), findsOneWidget);
    server.offline = false;
    server.account(uid()).failWith = null;
    await _tap(tester, find.text('Switch off'));
    expect(find.text('Sync is off. The copy in your account is deleted.'), findsOneWidget);
    expect(server.records(uid()), isEmpty);
    expect(find.text('Sync is off'), findsOneWidget);
  });

  for (final remove in [false, true]) {
    testWidgets('sign out ${remove ? 'and remove' : 'keeping'} this phone\'s data', (tester) async {
      final device = FakeDevice(server);
      final app = await _open(tester, device);
      await _signedUpSyncing(app, device);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Sign out'));
      expect(find.text('Sign out?'), findsOneWidget);
      expect(find.textContaining('What was synced stays in your account'), findsOneWidget);
      await _tap(tester, find.text(remove ? 'Sign out and remove my data' : 'Sign out, keep my data here'));
      expect(device.auth.status, isA<LocalOnly>());
      expect(device.store.keys.isEmpty, remove);
      if (!remove) {
        expect(find.text('Signed out. Your data stays here.'), findsOneWidget);
        expect(find.text('Sign in with Google'), findsOneWidget);
      }
    });
  }

  testWidgets('signed out keeping the data: Me says "only on this phone", and Delete deletes on this phone '
      '(review round 1)', (tester) async {
    final device = FakeDevice(server, demo: false);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    await app.read(syncControllerProvider.notifier).signOut(removeData: false);
    await tester.pumpAndSettle();
    expect(find.text('Private and free · only on this phone'), findsOneWidget);
    expect(find.text('Delete all my data on this phone'), findsOneWidget);
    expect(find.text('On this phone only; what was synced stays in your account'), findsOneWidget);
    await _tap(tester, find.text('Delete all my data on this phone'));
    expect(find.textContaining('What was synced stays in your account'), findsOneWidget);
    await _tap(tester, find.text('Delete'));
    expect(find.text('Deleted. Nothing of yours is left on this phone.'), findsOneWidget);
    expect(device.store.keys, isEmpty);
    // Sync stays off for this phone: signing in again asks first.
    expect(app.read(syncControllerProvider).deviceOn, isFalse);
    expect(server.records(uid()), isNotEmpty, reason: 'the account copy is not touched');
  });

  testWidgets('delete the account: confirm with the password, honest 180-day text, then everywhere', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    final id = uid();
    await _tap(tester, find.text('Delete my account'));
    expect(find.text('Delete your account?'), findsOneWidget);
    expect(find.textContaining('within 180 days'), findsOneWidget);
    await _tap(tester, find.text('Delete'));
    expect(find.text('Type your password to confirm it is you.'), findsOneWidget);
    await _type(tester, 'Your password, to confirm it is you', 'wrong-one');
    await _tap(tester, find.text('Delete'));
    expect(find.text("That password isn't right."), findsOneWidget);
    expect(server.deleted, isEmpty);
    await _tap(tester, find.text('Keep it'));
    expect(find.text('Delete your account?'), findsNothing);

    await _tap(tester, find.text('Delete my account'));
    await _type(tester, 'Your password, to confirm it is you', 'secret12');
    await _tap(tester, find.text('Also delete my data on this phone'));
    await _tap(tester, find.text('Delete'));
    expect(server.deleted, contains(id));
    expect(server.records(id), isEmpty);
    expect(find.text('Your account is deleted.'), findsWidgets);
    expect(device.auth.status, isA<LocalOnly>());
    // Delete with "also on this phone": setup starts again, like "Delete all my data".
    expect(device.store.keys, isEmpty);
  });

  testWidgets('delete a Google account: confirming with a different Google account deletes nothing', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await device.auth.signInWithGoogle(AuthClient.fakeGoogleIdToken(email: emulatorTestAccounts.first));
    await app.read(syncControllerProvider.notifier).ready();
    await app.read(syncControllerProvider.notifier).turnOn(_everyday);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Delete my account'));
    expect(find.text('To confirm it is you, choose your Google account again.'), findsOneWidget);
    await _tap(tester, find.text('Delete'));
    await _tap(tester, find.text(emulatorTestAccounts.last).last);
    expect(find.text('That is a different account. Use the one you are signed in with.'), findsOneWidget);
    expect(server.deleted, isEmpty);
    await _tap(tester, find.text('Delete'));
    await _tap(tester, find.text(emulatorTestAccounts.first).last);
    expect(server.deleted, isNotEmpty);
    await tester.ensureVisible(find.textContaining('Google removes sign-in data from its backups within 180 days'));
    await _tap(tester, find.text('Got it'));
    expect(find.textContaining('within 180 days'), findsNothing);
  });

  testWidgets('another device deleted the account: this one says so and removes the synced copy', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    expect(device.store.read('water'), isNotNull);
    // Elsewhere: the account and its data are deleted.
    await server.account(uid()).deleteEverything();
    server.deleted.add(uid());
    await _tap(tester, find.text('Sync now'));
    // The synced profile is gone too, so setup starts again; the toast says why, and Me keeps the note.
    expect(find.text(accountGoneToast), findsOneWidget);
    expect(device.store.read('water'), isNull);
    expect(device.store.read('profile'), isNull);
    expect(app.read(syncControllerProvider).notice, AccountNotice.accountGone);
    expect(noticeText(AccountNotice.accountGone), contains('anything that was never synced is still here'));
  });

  testWidgets('a sign-in that ended elsewhere: data stays, sign in again', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    server.revoked.add(device.auth);
    await _tap(tester, find.text('Sync now'));
    await tester.ensureVisible(find.textContaining('Your sign-in on this phone ended'));
    expect(find.text(sessionEndedToast), findsOneWidget);
    expect(find.text('Sign in with email and password'), findsOneWidget);
    expect(device.store.read('water'), isNotNull);
  });

  testWidgets('switched off on another device: this one says so and keeps its copy', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    await server.account(uid()).writeConsent(SyncConsent.off);
    await _tap(tester, find.text('Sync now'));
    await tester.ensureVisible(find.textContaining('Sync was switched off on another device'));
    expect(find.text('Sync is off'), findsOneWidget);
  });

  testWidgets('export pulls first while syncing, so the file has the other device\'s latest', (tester) async {
    final device = FakeDevice(server);
    String? saved;
    final app = await _open(
      tester,
      device,
      extra: [
        fileSaverProvider.overrideWithValue((name, text) async {
          saved = text;
          return true;
        }),
      ],
    );
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    // The other device adds water and syncs.
    final other = FakeDevice(server, store: MemoryUserDataRepository());
    final b = other.container();
    addTearDown(b.dispose);
    b.read(syncControllerProvider);
    await other.auth.signInWithEmail(email: 'ana@example.org', password: 'secret12');
    await b.read(syncControllerProvider.notifier).ready();
    await b.read(syncControllerProvider.notifier).turnOn(_everyday);
    b.read(waterLogProvider.notifier).addMl(750);
    await tester.pumpAndSettle();
    await b.read(syncControllerProvider.notifier).syncNow();
    final expected = b.read(waterLogProvider).days.values.first;
    expect(server.records(uid())['water'], contains('$expected'));

    await _tap(tester, find.text('Export my data'));
    expect(find.byType(ExportSheet), findsOneWidget);
    expect(find.textContaining('with the latest from your other devices'), findsOneWidget);
    await _tap(tester, find.text('Download the file'));
    final records = (jsonDecode(saved!) as Map)['records'] as Map;
    expect(((records['nouri.water'] as Map)['data'] as Map)['days'], containsPair('2026-12-16', expected));
    expect(records.keys.where((k) => !(k as String).startsWith('nouri.')), isEmpty);
  });

  testWidgets('export offline still works and says the other devices may be missing', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    server.offline = true;
    await _tap(tester, find.text('Export my data'));
    expect(find.textContaining("Couldn't reach your account"), findsOneWidget);
    expect(find.text('Download the file'), findsOneWidget);
  });

  testWidgets('delete all my data while syncing deletes it everywhere', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Delete all my data'));
    expect(find.textContaining('from your account and from your other devices when they next sync'), findsOneWidget);
    await _tap(tester, find.text('Delete'));
    expect(device.store.keys, isEmpty);
    expect(server.records(uid()), isEmpty);
    expect(server.account(uid()).records.docs.values.every((d) => d.deleted), isTrue);
  });

  testWidgets('coming back to the app asks for a sync', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    for (final t in device.pending) {
      t.cancel();
    }
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(device.pending, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(device.pending, isNotEmpty);
  });

  testWidgets('a save while syncing is pushed after the quiet period, never during the save', (tester) async {
    final device = FakeDevice(server);
    final app = await _open(tester, device);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    final before = server.records(uid())['water'];
    app.read(waterLogProvider.notifier).addMl(250);
    await tester.pumpAndSettle();
    expect(server.records(uid())['water'], before, reason: 'the save itself does not wait for the network');
    final timer = device.pending.lastWhere((t) => t.duration == const Duration(seconds: 3));
    timer.fire();
    await tester.pumpAndSettle();
    expect(server.records(uid())['water'], isNot(before));
  });

  testWidgets('Me says the data is synced to the account (family build)', (tester) async {
    final device = FakeDevice(server, demo: false);
    final app = await _open(tester, device);
    expect(find.text('Private and free · only on this phone'), findsOneWidget);
    await _signedUpSyncing(app, device);
    await tester.pumpAndSettle();
    expect(find.text('Private and free · synced to your account'), findsOneWidget);
  });

  testWidgets('config off (the default build): local-only, whatever the rest of the app has', (tester) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const NouriApp(initialLocation: Routes.me),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(authRepositoryProvider), isA<LocalOnlyAuthRepository>());
    expect(container.read(syncControllerProvider).configured, isFalse);
    await tester.ensureVisible(find.text('On this phone only'));
    expect(find.text('Not signed in. Nouri has no server yet, so your data stays on this phone.'), findsOneWidget);
    expect(find.text('Delete all my data on this phone'), findsOneWidget);
  });
}
