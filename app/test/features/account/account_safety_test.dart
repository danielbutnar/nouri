// F2, account safety gaps, through Me › Account on fake repositories
// (test/support/sync_fakes.dart): a shared phone (another account's data is
// never synced into the one signing in; remove it or keep it on this phone
// only) and the first sync of a phone that has answers of its own (which to
// keep is asked once). Each sheet is checked for its semantics labels and
// tap targets.
import 'dart:convert';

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

const _everyday = SyncConsent(everyday: true);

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

Future<void> _signInByEmail(WidgetTester tester, String email) async {
  await _tap(tester, find.text('Sign in with email and password'));
  await _type(tester, 'Email', email);
  await _type(tester, 'Password', 'secret12');
  await _tap(tester, find.text('Sign in').last);
}

String? _name(FakeDevice device) {
  final text = device.store.read('profile');
  return text == null ? null : ((jsonDecode(text) as Map)['data'] as Map)['name'] as String?;
}

void _rename(FakeDevice device, String name) {
  final env = jsonDecode(device.store.read('profile')!) as Map<String, Object?>;
  env['data'] = {...(env['data'] as Map).cast<String, Object?>(), 'name': name};
  device.store.documents['profile'] = jsonEncode(env);
}

/// [email]'s account with a synced phone whose profile name is [name]; the phone signs out afterwards.
Future<void> _accountWithData(FakeFirebase server, String email, String name) async {
  final other = FakeDevice(server);
  final app = other.container();
  addTearDown(app.dispose);
  app.read(syncControllerProvider);
  await other.auth.createAccount(email: email, password: 'secret12');
  _rename(other, name);
  final sync = app.read(syncControllerProvider.notifier);
  await sync.ready();
  expect(await sync.turnOn(_everyday), SyncActionResult.done);
  await sync.signOut(removeData: false);
}

Future<void> _checkSemantics(WidgetTester tester, List<String> buttons) async {
  for (final label in buttons) {
    final node = find.bySemanticsLabel(label);
    expect(node, findsOneWidget, reason: label);
    expect(
      tester.getSemantics(node),
      isSemantics(label: label, isButton: true, hasTapAction: true, hasEnabledState: true, isEnabled: true),
      reason: '$label is one enabled button',
    );
    expect(tester.getSemantics(node).hint, isNotEmpty, reason: '$label says what it does');
  }
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}

void main() {
  late FakeFirebase server;
  setUp(() => server = FakeFirebase());

  String uidOf(String email) => server.accounts[email]!.uid;

  group('a shared phone', () {
    /// This phone: Ana synced here and signed out keeping her data.
    Future<(FakeDevice, ProviderContainer)> anasPhone(WidgetTester tester) async {
      final device = FakeDevice(server);
      final app = await _open(tester, device);
      await device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
      final sync = app.read(syncControllerProvider.notifier);
      await sync.ready();
      await sync.turnOn(_everyday);
      await sync.signOut(removeData: false);
      await tester.pumpAndSettle();
      return (device, app);
    }

    testWidgets('signing in as someone else asks first; "Keep it" keeps sync off and pushes nothing', (tester) async {
      final semantics = tester.ensureSemantics();
      await _accountWithData(server, 'mihai@example.org', 'Mihai');
      final (device, app) = await anasPhone(tester);
      final mihaiBefore = {...server.records(uidOf('mihai@example.org'))};
      await _signInByEmail(tester, 'mihai@example.org');

      // Not the consent step: the choice about the other account's data comes first.
      expect(find.byType(SyncConsentSheet), findsNothing);
      expect(find.byType(ForeignDataSheet), findsOneWidget);
      expect(find.text("This phone has another account's data"), findsOneWidget);
      expect(find.text('Nouri never puts it into your account.'), findsOneWidget);
      await _checkSemantics(tester, ["Remove this phone's data", 'Keep it on this phone only']);
      // Each choice is read with what it does.
      expect(
        tester.getSemantics(find.bySemanticsLabel("Remove this phone's data")).hint,
        startsWith('Deletes everything Nouri keeps on this phone.'),
      );
      await _tap(tester, find.text('Keep it on this phone only'));

      expect(find.byType(ForeignDataSheet), findsNothing);
      expect(find.text("Kept on this phone only. Sync stays off while it's here."), findsOneWidget);
      await tester.ensureVisible(find.text("Another account's data is on this phone"));
      expect(find.text('Sync stays off until you choose what happens to it'), findsOneWidget);
      expect(find.text('Sync is off'), findsNothing);
      await app.read(syncControllerProvider.notifier).syncNow();
      await tester.pumpAndSettle();
      expect(server.records(uidOf('mihai@example.org')), mihaiBefore);
      expect(_name(device), isNot('Mihai'));
      semantics.dispose();
    });

    testWidgets('"Remove this phone\'s data", then sync: Mihai\'s data comes in its place; Ana\'s stays hers', (
      tester,
    ) async {
      await _accountWithData(server, 'mihai@example.org', 'Mihai');
      final (device, app) = await anasPhone(tester);
      final ana = uidOf('ana@example.org');
      final anaBefore = {...server.records(ana)};
      await _signInByEmail(tester, 'mihai@example.org');
      await _tap(tester, find.text('Keep it on this phone only'));
      await tester.pump(const Duration(seconds: 5)); // The toast goes.
      await tester.pumpAndSettle();
      // Later, from the card.
      await _tap(tester, find.text("Another account's data is on this phone"));
      expect(find.byType(ForeignDataSheet), findsOneWidget);
      await _tap(tester, find.text("Remove this phone's data"));

      // The consent step, saying the data goes whatever is chosen there.
      expect(find.byType(SyncConsentSheet), findsOneWidget);
      expect(find.textContaining("This phone's data is removed first, whatever you choose here"), findsOneWidget);
      await _tap(tester, find.text('Turn on sync'));
      await tester.pumpAndSettle();

      expect(app.read(syncControllerProvider).foreignData, isFalse);
      expect(app.read(syncControllerProvider).active, isTrue);
      expect(_name(device), 'Mihai');
      expect(server.records(ana), anaBefore);
      expect(find.text('Sync is on. Your data is coming from your account.'), findsOneWidget);
    });

    testWidgets('"Remove", then "Not now": removed anyway, sync off, setup starts again', (tester) async {
      final (device, app) = await anasPhone(tester);
      await device.auth.createAccount(email: 'mihai@example.org', password: 'secret12');
      await app.read(syncControllerProvider.notifier).ready();
      await tester.pumpAndSettle();
      await _tap(tester, find.text("Another account's data is on this phone"));
      await _tap(tester, find.text("Remove this phone's data"));
      await _tap(tester, find.text('Not now'));
      await tester.pumpAndSettle();
      expect(app.read(syncControllerProvider).foreignData, isFalse);
      expect(app.read(syncControllerProvider).active, isFalse);
      expect(device.store.keys, isEmpty);
      expect(server.records(uidOf('mihai@example.org')), isEmpty);
      expect(find.text('Removed from this phone. Sync is off; you can switch it on in Me.'), findsOneWidget);
    });

    testWidgets('deleting the account here does not offer to delete the other account\'s data', (tester) async {
      final (device, app) = await anasPhone(tester);
      await device.auth.createAccount(email: 'mihai@example.org', password: 'secret12');
      await app.read(syncControllerProvider.notifier).ready();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Delete my account'));
      expect(find.text('Delete your account?'), findsOneWidget);
      expect(find.text('Also delete my data on this phone'), findsNothing);
    });
  });

  group('first sync of a phone with its own answers', () {
    /// Ana's account, synced from another phone; this phone went through setup itself with another name.
    Future<(FakeDevice, ProviderContainer)> secondPhone(WidgetTester tester) async {
      await _accountWithData(server, 'ana@example.org', 'Ana');
      final device = FakeDevice(server);
      _rename(device, 'Ana on this phone');
      final app = await _open(tester, device);
      await _signInByEmail(tester, 'ana@example.org');
      expect(find.byType(SyncConsentSheet), findsOneWidget);
      await _tap(tester, find.text('Turn on sync'));
      return (device, app);
    }

    testWidgets('asks which to keep; "Use my account\'s data" takes the account\'s answers', (tester) async {
      final semantics = tester.ensureSemantics();
      final (device, app) = await secondPhone(tester);
      expect(find.byType(FirstSyncSheet), findsOneWidget);
      expect(find.text('Your account already has data'), findsOneWidget);
      expect(find.textContaining('Recommended when this phone is new'), findsOneWidget);
      await _checkSemantics(tester, ["Use my account's data", "Keep this phone's answers"]);
      expect(app.read(syncControllerProvider).active, isFalse, reason: 'nothing changes before the choice');
      await _tap(tester, find.text("Use my account's data"));

      expect(find.byType(FirstSyncSheet), findsNothing);
      expect(find.byType(SyncConsentSheet), findsNothing);
      expect(find.text('Sync is on. Your other devices get it next.'), findsOneWidget);
      expect(_name(device), 'Ana');
      expect(jsonDecode(server.records(uidOf('ana@example.org'))['profile']!)['name'], 'Ana');
      semantics.dispose();
    });

    testWidgets('"Keep this phone\'s answers" keeps them and sends them to the account', (tester) async {
      final (device, _) = await secondPhone(tester);
      await _tap(tester, find.text("Keep this phone's answers"));
      expect(_name(device), 'Ana on this phone');
      expect(jsonDecode(server.records(uidOf('ana@example.org'))['profile']!)['name'], 'Ana on this phone');
    });

    testWidgets('closing the question changes nothing and goes back to the consent step', (tester) async {
      final (device, app) = await secondPhone(tester);
      await _tap(tester, find.bySemanticsLabel('Close').last);
      expect(find.byType(FirstSyncSheet), findsNothing);
      expect(find.byType(SyncConsentSheet), findsOneWidget);
      expect(find.text('Turn on sync'), findsOneWidget);
      expect(app.read(syncControllerProvider).active, isFalse);
      expect(_name(device), 'Ana on this phone');
      expect(jsonDecode(server.records(uidOf('ana@example.org'))['profile']!)['name'], 'Ana');
    });
  });
}
