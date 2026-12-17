// The real household (phase 5 spec, "Household"; 0014; 0013 Q11) in a build
// with a backend, on the in-memory household server from packages/sync
// (same access rules as firebase/firestore.rules): start, invite, join with
// consent, labels, leave, remove, eater cards, the shared list on Shop, and
// the default and demo builds left exactly as they were.
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri/features/chat_me/household_state.dart';
import 'package:nouri/features/household/household_panel.dart';
import 'package:nouri/features/household/household_sync.dart';
import 'package:nouri/features/household/pending_invite.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/shop/shared_list.dart';
import 'package:nouri/features/shop/shop_state.dart';
import 'package:nouri/data/sync/sync_controller.dart';
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/router.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import '../../support/sync_fakes.dart';

/// One person's phone in a family build with a backend, signed in as [uid] ([store]: this phone's storage, to open
/// the same phone again as after closing Nouri).
List<Override> _phone(
  FakeFirebase firebase,
  MemoryHouseholdServer households,
  String uid, {
  MemoryUserDataRepository? store,
}) => [
  ...FakeDevice(firebase, demo: false, store: store ?? setUpStore()).overrides(),
  householdServiceProvider.overrideWithValue(households.as(uid)),
  householdPollInterval.overrideWithValue(null),
];

/// Closes the app (as closing Nouri): the widget tree and the container go; the storage stays.
Future<void> _close(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(const SizedBox());
  container.dispose();
  await tester.pump();
}

Future<ProviderContainer> _open(WidgetTester tester, List<Override> overrides, String location) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: overrides);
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

/// [finder]'s widget lies inside the phone's screen.
void _onScreen(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder.first);
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  expect(rect.top >= 0 && rect.bottom <= size.height, isTrue, reason: '$finder at $rect, screen $size');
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

GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first));

bool _enabled(WidgetTester tester, String label) =>
    tester.widget<NouriButton>(find.widgetWithText(NouriButton, label).first).onPressed != null;

void main() {
  late FakeFirebase firebase;
  late MemoryHouseholdServer households;
  setUp(() {
    firebase = FakeFirebase();
    households = MemoryHouseholdServer();
  });

  /// "a" owns a household named Acasă; returns its id.
  Future<String> anaHousehold() => households
      .as('a')
      .create(
        name: 'Acasă',
        me: const MemberProfile(name: 'Ana', initials: 'A'),
      );

  Future<void> bJoins(String hid) async {
    final invite = await households.as('a').invite(hid);
    await households
        .as('b')
        .join(
          invite.code,
          me: const MemberProfile(name: 'Bogdan', initials: 'B'),
        );
  }

  testWidgets('default build: the household screen and Shop are as before, and nothing reaches a server', (
    tester,
  ) async {
    final container = await _open(tester, testOverrides(store: setUpStore(), demo: false), Routes.household);
    expect(container.read(householdServiceProvider), isNull);
    expect(find.text('JUST YOU FOR NOW'), findsOneWidget);
    expect(find.textContaining('Inviting others comes with sync'), findsOneWidget);
    expect(find.text('Start a household'), findsNothing);
    expect(container.read(sharedTicksProvider), isEmpty);
    _router(tester).go(Routes.shop);
    await tester.pumpAndSettle();
    expect(find.byType(SharedListSection), findsNothing);
    // The join link in a build without accounts explains instead of failing.
    _router(tester).go(Routes.join('A' * 26));
    await tester.pumpAndSettle();
    // This build has no accounts at all, so it does not send the person to sign in (review of A4).
    expect(find.textContaining('no accounts yet'), findsOneWidget);
    expect(find.textContaining('sign in first'), findsNothing);
  });

  testWidgets('demo build: mockup A\'s household stays, with no network household', (tester) async {
    final container = await _open(tester, testOverrides(), Routes.household);
    expect(container.read(householdServiceProvider), isNull);
    expect(container.read(householdProvider).map((m) => m.name), containsAll(['Ana', 'Mihai']));
    expect(find.text('Start a household'), findsNothing);
  });

  testWidgets('start a household: consent first (never pre-ticked), then the person is its owner', (tester) async {
    await _open(tester, _phone(firebase, households, 'a'), Routes.household);
    expect(find.text('Start a household'), findsWidgets);
    // No shared plan screen exists, so none is promised (review round 2).
    expect(find.textContaining('Share a shopping list with the people you eat with'), findsOneWidget);
    expect(find.textContaining('list and plan'), findsNothing);
    await _type(tester, 'Household name', 'Acasă');
    await _tap(tester, find.widgetWithText(NouriButton, 'Start a household'));
    expect(find.text('Start "Acasă"'), findsOneWidget);
    expect(find.text(householdShares), findsOneWidget);
    expect(find.text(householdNeverShares), findsOneWidget);
    expect(_enabled(tester, 'Start the household'), isFalse);
    await _tap(tester, find.text('I agree to share this with the household'));
    expect(_enabled(tester, 'Start the household'), isTrue);
    await _tap(tester, find.text('Start the household'));

    final hid = households.householdIds.single;
    expect(await households.as('a').currentHouseholdId(), hid);
    expect(find.text('Me (you)'), findsOneWidget);
    expect(find.text('No labels shared'), findsOneWidget);
    expect(find.text('Invite someone'), findsOneWidget);
    expect(find.text('ACASĂ · 1 PERSON'), findsOneWidget);
  });

  testWidgets('invite: a grouped code and a /#/join/ link, valid 7 days', (tester) async {
    await anaHousehold();
    await _open(tester, _phone(firebase, households, 'a'), Routes.household);
    await _tap(tester, find.text('Invite someone'));
    final invite = households.invites.values.single;
    expect(find.text(groupedInviteCode(invite.code)), findsOneWidget);
    expect(find.textContaining('/#/join/${invite.code}'), findsOneWidget);
    expect(find.text('Copy the link'), findsOneWidget);
    expect(find.text('Copy the code'), findsOneWidget);
    // A browser that refuses the clipboard: no "select it yourself" (the text cannot be selected); typing the code
    // is the way (review round 1).
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') throw PlatformException(code: 'denied');
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await _tap(tester, find.text('Copy the link'));
    expect(find.textContaining('The other person can type the code instead'), findsOneWidget);
    expect(find.textContaining('Select the text'), findsNothing);
    expect(invite.expiresAt.difference(DateTime.now().toUtc()).inHours, closeTo(7 * 24, 1));
  });

  testWidgets('join from a link: consent screen, own name, then the members with their labels', (tester) async {
    final hid = await anaHousehold();
    await households.as('a').updateMe(hid, const MemberProfile(name: 'Ana', initials: 'A', labels: ['No peanuts']));
    final invite = await households.as('a').invite(hid);
    await _open(tester, _phone(firebase, households, 'b'), Routes.join(invite.code));

    expect(find.text('Join a household'), findsOneWidget);
    expect(find.text(householdShares), findsOneWidget);
    expect(find.text(householdNeverShares), findsOneWidget);
    expect(find.text(householdWhere), findsOneWidget);
    // Review round 4: where it is kept, before the yes (0003 part 6).
    expect(householdWhere, contains('stored in the EU, in Warsaw'));
    expect(householdWhere, contains('processed in the US by Google'));
    // Nothing is written before the person agrees and names themself.
    expect(_enabled(tester, 'Join the household'), isFalse);
    await _type(tester, 'Your name in the household', 'Bogdan');
    await _tap(tester, find.text('I agree to share this with the household'));
    await _tap(tester, find.text('Join the household'));

    expect(_router(tester).routerDelegate.currentConfiguration.last.matchedLocation, Routes.household);
    expect(find.text('Ana'), findsWidgets);
    expect(find.text('No peanuts'), findsOneWidget);
    expect(find.text('Bogdan (you)'), findsOneWidget);
    expect((await households.as('a').members(hid)).map((m) => m.name), ['Ana', 'Bogdan']);
    // An adult who joined cannot remove anyone.
    expect(find.text('Remove'), findsNothing);
  });

  testWidgets('a wrong or used-up code says so and offers no join', (tester) async {
    await _open(tester, _phone(firebase, households, 'b'), Routes.join('B' * 26));
    expect(find.textContaining('This invite does not work'), findsOneWidget);
    expect(find.text('Join the household'), findsNothing);
  });

  testWidgets('a second invite link opened in the same tab joins the household of that link (review round 2)', (
    tester,
  ) async {
    final hidA = await anaHousehold();
    final hidC = await households
        .as('c')
        .create(
          name: 'Casa C',
          me: const MemberProfile(name: 'Cara', initials: 'C'),
        );
    final codeA = (await households.as('a').invite(hidA)).code;
    final codeC = (await households.as('c').invite(hidC)).code;
    await _open(tester, _phone(firebase, households, 'b'), Routes.join('B' * 26));
    expect(find.textContaining('This invite does not work'), findsOneWidget);
    // A good link after a bad one is checked again, not left saying "does not work".
    _router(tester).go(Routes.join(codeA));
    await tester.pumpAndSettle();
    expect(find.textContaining('This invite does not work'), findsNothing);
    await _tap(tester, find.text('I agree to share this with the household'));
    // Then the person opens another link in the same tab: the agreement and the invite are for the new link only.
    _router(tester).go(Routes.join(codeC));
    await tester.pumpAndSettle();
    expect(_enabled(tester, 'Join the household'), isFalse);
    await _type(tester, 'Your name in the household', 'Bogdan');
    await _tap(tester, find.text('I agree to share this with the household'));
    await _tap(tester, find.text('Join the household'));
    expect(await households.as('b').currentHouseholdId(), hidC);
    expect((await households.as('a').members(hidA)).map((m) => m.name), ['Ana']);
  });

  testWidgets('labels: neutral options first, chosen by the member, seen by the others', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await _open(tester, _phone(firebase, households, 'b'), Routes.household);
    await _tap(tester, find.widgetWithText(NouriButton, 'Labels'));
    expect(find.text('What the household sees'), findsOneWidget);
    // The neutral labels come before the specific ones.
    final neutral = tester.getTopLeft(find.text('Personal rule')).dy;
    final specific = tester.getTopLeft(find.text('No peanuts')).dy;
    expect(neutral, lessThan(specific));
    await _tap(tester, find.text('Personal rule'));
    await _tap(tester, find.text('Save'));
    expect((await households.as('a').members(hid)).last.labels, ['Personal rule']);
    expect(find.text('Personal rule'), findsOneWidget);
  });

  testWidgets('a label no longer offered ("Fasting days") is shown and taken off at the next save (review round 2)', (
    tester,
  ) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    households.putLegacyLabels(hid, 'b', ['Fasting days', 'No fish']);
    await _open(tester, _phone(firebase, households, 'b'), Routes.household);
    await _tap(tester, find.widgetWithText(NouriButton, 'Labels'));
    expect(find.textContaining('Fasting days: no longer offered'), findsOneWidget);
    await _tap(tester, find.text('Save'));
    expect((await households.as('a').members(hid)).last.labels, ['No fish']);
  });

  testWidgets('signed out while in a household: the sheet says so, and Me and Household never say nothing is shared '
      '(review round 2)', (tester) async {
    await anaHousehold();
    // A phone really signed in (the household service follows the sign-in, as in the app).
    final device = FakeDevice(firebase, demo: false, store: setUpStore());
    await device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    final first = await _open(tester, [
      ...device.overrides(),
      householdServiceProvider.overrideWith(
        (ref) => ref.watch(accountStatusProvider) is SignedIn ? households.as('a') : null,
      ),
      householdPollInterval.overrideWithValue(null),
    ], Routes.me);
    await _tap(tester, find.text('Sign out'));
    expect(find.textContaining('You stay a member of Acasă'), findsOneWidget);
    expect(find.text('Leave the household first'), findsOneWidget);
    await _tap(tester, find.text('Sign out, keep my data here'));
    expect(find.textContaining('still a member of Acasă'), findsOneWidget);
    expect(find.textContaining('only on this phone'), findsNothing);
    _router(tester).go(Routes.household);
    await tester.pumpAndSettle();
    expect(find.textContaining('You are still a member of Acasă'), findsOneWidget);
    expect(find.textContaining('nothing is shared with anyone'), findsNothing);
    await _close(tester, first);
  });

  testWidgets('a build with accounts, signed out and in no household: sign in first, not "comes with sync" '
      '(review round 3)', (tester) async {
    final device = FakeDevice(firebase, demo: false, store: setUpStore());
    await _open(tester, [
      ...device.overrides(),
      householdServiceProvider.overrideWith(
        (ref) => ref.watch(accountStatusProvider) is SignedIn ? households.as('a') : null,
      ),
      householdPollInterval.overrideWithValue(null),
    ], Routes.household);
    expect(find.textContaining('comes with sync'), findsNothing);
    expect(find.textContaining('To start or join a household, sign in first (Me › Account)'), findsOneWidget);
    await _tap(tester, find.widgetWithText(NouriButton, 'Go to Me'));
    expect(_router(tester).routerDelegate.currentConfiguration.uri.path, Routes.me);
    // Review round 4: Me opens at the Account group, with the sign-in rows on screen (not two screens below).
    _onScreen(tester, find.text('Sign in with Google'));
    _onScreen(tester, find.text('Sign in with email and password'));
    // And Me's Household row does not promise inviting from a screen that sends the person back here.
    _router(tester).go(Routes.me);
    await tester.pumpAndSettle();
    expect(find.text('Just you · invite others from here'), findsNothing);
    expect(find.text('Just you · sign in to invite others'), findsOneWidget);
  });

  testWidgets('the join screen\'s "Go to Me" opens Me at the Account group (review round 4)', (tester) async {
    final device = FakeDevice(firebase, demo: false, store: setUpStore());
    await _open(tester, [
      ...device.overrides(),
      householdServiceProvider.overrideWith(
        (ref) => ref.watch(accountStatusProvider) is SignedIn ? households.as('a') : null,
      ),
      householdPollInterval.overrideWithValue(null),
    ], Routes.meAccount);
    _onScreen(tester, find.text('Sign in with Google'));
  });

  testWidgets('leave: no reason asked; access ends; the household carries on for the others', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await _open(tester, _phone(firebase, households, 'b'), Routes.household);
    await _tap(tester, find.text('Leave the household'));
    expect(find.text('Leave the household?'), findsOneWidget);
    expect(find.textContaining('Nobody is told why'), findsOneWidget);
    // Review round 2: the sheet says the shared eater cards go too, and names no shared plan (there is no screen).
    expect(find.textContaining('Any eater cards you shared leave the household too'), findsOneWidget);
    expect(find.textContaining('plan'), findsNothing);
    expect(find.byType(EditableText), findsNothing); // no reason field
    await _tap(tester, find.widgetWithText(NouriButton, 'Leave'));
    expect(find.text('Start a household'), findsWidgets);
    expect(await households.as('b').currentHouseholdId(), isNull);
    expect((await households.as('a').members(hid)).map((m) => m.name), ['Ana']);
  });

  testWidgets('the owner removes a member, who cannot come back with an open invite (F1)', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    final open = await households.as('a').invite(hid);
    await households.as('b').invite(hid);
    final ana = await _open(tester, _phone(firebase, households, 'a'), Routes.household);
    // The row's button says whom it removes (review round 1).
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Remove Bogdan from the household'), findsOneWidget);
    semantics.dispose();
    await _tap(tester, find.widgetWithText(NouriButton, 'Remove'));
    expect(find.text('Remove Bogdan?'), findsOneWidget);
    expect(find.textContaining('Any eater cards Bogdan shared leave the household too'), findsOneWidget);
    expect(find.textContaining('shared list and plan'), findsNothing);
    await _tap(tester, find.widgetWithText(NouriButton, 'Remove').last);
    expect(find.text('Bogdan'), findsNothing);
    // Bogdan's own invite went; Ana's stay open for others but do not let Bogdan back in.
    expect(households.invites.keys, contains(open.code));
    expect(households.invites.values.map((i) => i.createdBy), everyElement('a'));
    expect(households.removedFrom(hid), {'b'});
    expect(await households.as('b').currentHouseholdId(), isNull);
    await _close(tester, ana);
    // Bogdan opens a working invite: he is told honestly that he cannot join this household again, never "it expired,
    // ask for a new one", and is offered no join (review round 2).
    final bogdan = await _open(tester, _phone(firebase, households, 'b'), Routes.join(open.code));
    expect(find.textContaining("You can't join this household again"), findsOneWidget);
    expect(find.textContaining('Ask for a new one'), findsNothing);
    expect(find.text('Join the household'), findsNothing);
    await _close(tester, bogdan);
    await expectLater(
      households
          .as('b')
          .join(
            open.code,
            me: const MemberProfile(name: 'Bogdan', initials: 'B'),
          ),
      throwsA(isA<HouseholdException>()),
    );
  });

  testWidgets('Delete all my data in a household: Me says what stays; while syncing it leaves the household '
      '(review round 1)', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await households.as('b').shareEater(hid, const EaterCardData(id: 'ion', nickname: 'Ion', ageBand: '10-15'));
    final device = FakeDevice(firebase, demo: false, store: setUpStore());
    final app = await _open(tester, [
      ...device.overrides(),
      householdServiceProvider.overrideWithValue(households.as('b')),
      householdPollInterval.overrideWithValue(null),
    ], Routes.me);
    await device.auth.createAccount(email: 'bogdan@example.org', password: 'secret12');
    await app.read(syncControllerProvider.notifier).ready();
    await app.read(householdSyncProvider.notifier).refresh();
    await tester.pumpAndSettle();
    // Signed in, sync off: on this phone only, and the account and household stay.
    expect(find.text('Delete all my data on this phone'), findsOneWidget);
    expect(find.text('On this phone only; your account and household stay'), findsOneWidget);
    await app.read(syncControllerProvider.notifier).turnOn(const SyncConsent(everyday: true));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Delete all my data'));
    expect(find.textContaining('If you are in a household, you leave it'), findsOneWidget);
    await _tap(tester, find.widgetWithText(NouriButton, 'Delete'));
    expect((await households.as('a').members(hid)).map((m) => m.name), ['Ana']);
    expect(households.eatersOf(hid), isEmpty);
    expect(await households.as('b').currentHouseholdId(), isNull);
    expect(device.store.keys, isEmpty);
  });

  testWidgets('eater card: kept on this phone until the cook confirms the person agreed', (tester) async {
    final hid = await anaHousehold();
    final a = await _open(tester, _phone(firebase, households, 'a'), Routes.household);
    await _tap(tester, find.text('Add an eater card'));
    await _type(tester, 'Name or nickname', 'Mia');
    await _type(tester, 'Allergies (comma between)', 'peanuts');
    await _tap(tester, find.text('Save on this phone'));
    expect(find.text('Mia, 5-9'), findsOneWidget);
    expect(find.text('Only on this phone'), findsOneWidget);
    expect(households.eatersOf(hid), isEmpty);
    expect(a.read(userRecordsProvider).load(eaterCardsRecord)!.single.allergies, ['peanuts']);
    // The pot counts her.
    expect(a.read(householdProvider).map((m) => m.role), [MemberRole.owner, MemberRole.eaterCard]);
    // Each card's buttons say whose card they act on (review round 1).
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel("Share Mia's card with the household"), findsOneWidget);
    expect(find.bySemanticsLabel("Delete Mia's card from this phone"), findsOneWidget);
    semantics.dispose();

    await _tap(tester, find.text('Share with the household'));
    expect(find.textContaining('or their parent agreed'), findsWidgets);
    expect(_enabled(tester, 'Share the card'), isFalse);
    await _tap(tester, find.text('Mia or their parent agreed'));
    await _tap(tester, find.text('Share the card'));
    expect(households.eatersOf(hid).values.single.nickname, 'Mia');
    expect(find.text('Shared with the household'), findsOneWidget);
    await _tap(tester, find.text('Stop sharing'));
    expect(households.eatersOf(hid), isEmpty);
    expect(find.text('Only on this phone'), findsOneWidget);
  });

  for (final (band, adult) in [('16+', true), ('10-15', false), ('0-4', false)]) {
    testWidgets('sharing a $band eater card: ${adult ? 'only the person themself' : 'the person or their parent'} '
        'can agree (review round 3)', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: ShareEaterSheet(
                card: EaterCardData(id: 'x', nickname: 'Radu', ageBand: band, allergies: const ['peanuts']),
              ),
            ),
          ),
        ),
      );
      if (adult) {
        expect(find.text('Radu agreed to share this'), findsOneWidget);
        expect(find.textContaining('parent'), findsNothing);
        expect(find.textContaining('only they can agree'), findsOneWidget);
      } else {
        expect(find.text('Radu or their parent agreed'), findsOneWidget);
      }
    });
  }

  testWidgets('eater cards never sync to the account: device-only in the policy', (tester) async {
    expect(nouriKeyRules['eaterCards']!.syncClass, SyncClass.deviceOnly);
  });

  testWidgets('shared list: private by default; a shared line shows for B; B\'s tick reaches A with no name', (
    tester,
  ) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    final a = await _open(tester, _phone(firebase, households, 'a'), Routes.shop);
    expect(find.text('Shared with Acasă'), findsOneWidget);
    expect(find.textContaining('Nothing shared yet'), findsOneWidget);
    final own = a.read(shoppingSummaryProvider).toBuy;
    final first = own.first;
    await _tap(tester, find.text('Choose what to share'));
    // Every line starts on the private shelf.
    expect(find.text('Only for me'), findsNWidgets(own.length));
    await tester.tap(find.bySemanticsLabel('Share ${first.line.name} with the household'));
    await tester.pumpAndSettle();
    final stored = households.listOf(hid)[first.line.id]!;
    expect(stored.name, first.line.name);
    expect(stored.price, first.priceBani);
    expect(stored.ticked, isFalse);

    // B ticks it (another phone).
    await households.as('b').setTicked(hid, first.line.id, true);
    await households.as('b').setTicked(hid, first.line.id, true);
    await a.read(householdSyncProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(a.read(householdSyncProvider).list.single.ticked, isTrue);
    // The tick counts on A's own list too, and nothing names who ticked.
    expect(a.read(shoppingSummaryProvider).inBasket, contains(first.line.id));
    expect(find.textContaining('Bogdan'), findsNothing);

    // Hide prices: the shared line's price is gone; A's own lines keep theirs.
    await households.as('b').setHidePrices(hid, true);
    await a.read(householdSyncProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(a.read(householdSyncProvider).hidePrices, isTrue);
  });

  testWidgets('a removed member sees no shared list any more', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await households.as('a').putListItem(hid, const SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate'));
    final b = await _open(tester, _phone(firebase, households, 'b'), Routes.shop);
    expect(find.text('Lapte'), findsOneWidget);
    await households.as('a').remove(hid, 'b');
    await b.read(householdSyncProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(find.text('Lapte'), findsNothing);
    expect(b.read(sharedTicksProvider), isEmpty);
  });

  testWidgets('removed while the screen is open, and after a restart: the person is told, until they dismiss it '
      '(review round 3)', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    final store = setUpStore();
    var b = await _open(tester, _phone(firebase, households, 'b', store: store), Routes.household);
    expect(b.read(householdSyncProvider).inHousehold, isTrue);
    await households.as('a').remove(hid, 'b');
    await b.read(householdSyncProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(find.textContaining('The owner of Acasă removed you from it'), findsOneWidget);
    expect(find.text('Start a household'), findsWidgets);
    // Shop says it too, where the shared section was.
    _router(tester).go(Routes.shop);
    await tester.pumpAndSettle();
    expect(find.textContaining('removed you from it'), findsOneWidget);
    // After closing Nouri and opening it again, still told.
    await _close(tester, b);
    b = await _open(tester, _phone(firebase, households, 'b', store: store), Routes.household);
    expect(find.textContaining('removed you from it'), findsOneWidget);
    await _tap(tester, find.widgetWithText(NouriButton, 'OK'));
    expect(find.textContaining('removed you from it'), findsNothing);
    await b.read(householdSyncProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(find.textContaining('removed you from it'), findsNothing, reason: 'dismissed once, for good');
    // Leaving on one's own is not a removal: no such note.
    final other = await households
        .as('c')
        .create(
          name: 'Alta',
          me: const MemberProfile(name: 'Carol', initials: 'C'),
        );
    final invite = await households.as('c').invite(other);
    await households
        .as('b')
        .join(
          invite.code,
          me: const MemberProfile(name: 'Bogdan', initials: 'B'),
        );
    await households.as('b').leave(other);
    await b.read(householdSyncProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(find.textContaining('removed you'), findsNothing);
  });

  testWidgets('a tick without a connection waits on this phone, says so, and reaches the household later', (
    tester,
  ) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await households.as('a').putListItem(hid, const SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate'));
    final b = await _open(tester, _phone(firebase, households, 'b'), Routes.shop);
    households.failWith = const HouseholdException(HouseholdErrorKind.offline);
    await _tap(tester, find.bySemanticsLabel('Bought (shared): Lapte'));
    // Shown as ticked, and honestly as not yet sent (0013 Q11: ticks work offline).
    expect(b.read(householdSyncProvider).list.single.ticked, isTrue);
    expect(find.text(waitingText(1)), findsOneWidget);
    expect(households.listOf(hid)['x']!.ticked, isFalse);
    // A read while still offline keeps the tick on screen.
    await b.read(householdSyncProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(b.read(householdSyncProvider).list.single.ticked, isTrue);
    // Back online: the phone tries again by itself within a few seconds (no 30 s poll here, no screen change), and
    // the read sends the tick first (review of A4).
    households.failWith = null;
    await tester.pump(const Duration(seconds: 4));
    expect(households.listOf(hid)['x']!.ticked, isFalse);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(households.listOf(hid)['x']!.ticked, isTrue);
    expect(find.text(waitingText(1)), findsNothing);
    expect(b.read(householdSyncProvider).waiting, 0);
  });

  testWidgets('a share the household refused is taken back and the problem stays on screen', (tester) async {
    final hid = await anaHousehold();
    final a = await _open(tester, _phone(firebase, households, 'a'), Routes.shop);
    final first = a.read(shoppingSummaryProvider).toBuy.first;
    await _tap(tester, find.text('Choose what to share'));
    // Not a lost connection (that waits, below): the server answered with an error.
    households.failWith = const HouseholdException(HouseholdErrorKind.failed);
    await tester.tap(find.bySemanticsLabel('Share ${first.line.name} with the household'));
    await tester.pumpAndSettle();
    expect(households.listOf(hid), isEmpty);
    expect(a.read(householdSyncProvider).list, isEmpty);
    expect(find.text('Only for me'), findsWidgets);
    expect(a.read(householdSyncProvider).problem, householdProblem(households.failWith!));
    // The section under the sheet says it too.
    Navigator.of(tester.element(find.text('What to share'))).pop();
    await tester.pumpAndSettle();
    expect(find.text(householdProblem(households.failWith!)), findsOneWidget);
    expect(a.read(householdSyncProvider).waiting, 0);
    expect(a.read(userRecordsProvider).load(householdOutboxRecord), isNull);
  });

  testWidgets('a "Stop sharing" that fails says so in the household', (tester) async {
    final hid = await anaHousehold();
    await households.as('a').shareEater(hid, const EaterCardData(id: 'm', nickname: 'Mia', ageBand: '5-9'));
    final a = await _open(tester, _phone(firebase, households, 'a'), Routes.household);
    households.failWith = const HouseholdException(HouseholdErrorKind.offline);
    await _tap(tester, find.text('Stop sharing'));
    expect(households.eatersOf(hid), hasLength(1));
    expect(a.read(householdSyncProvider).problem, isNotNull);
    expect(find.textContaining('No connection'), findsOneWidget);
  });

  testWidgets('an eater card kept on this phone can be deleted from it', (tester) async {
    await anaHousehold();
    final a = await _open(tester, _phone(firebase, households, 'a'), Routes.household);
    await _tap(tester, find.text('Add an eater card'));
    await _type(tester, 'Name or nickname', 'Mia');
    await _tap(tester, find.text('Save on this phone'));
    expect(find.text('Mia, 5-9'), findsOneWidget);
    // Deleting asks first, like every other destructive step (F3); "Keep it" keeps the card.
    await _tap(tester, find.text('Delete from this phone'));
    expect(find.text("Delete Mia's card?"), findsOneWidget);
    expect(find.textContaining('this is its only copy'), findsOneWidget);
    await _tap(tester, find.text('Keep it'));
    expect(find.text('Mia, 5-9'), findsOneWidget);
    expect(a.read(userRecordsProvider).load(eaterCardsRecord), hasLength(1));
    await _tap(tester, find.text('Delete from this phone'));
    await _tap(tester, find.widgetWithText(NouriButton, 'Delete'));
    expect(find.text("Delete Mia's card?"), findsNothing);
    expect(find.text('Mia, 5-9'), findsNothing);
    expect(a.read(userRecordsProvider).load(eaterCardsRecord), isEmpty);
  });

  testWidgets('a tick made offline survives closing Nouri and goes out when it is next open and online (F3)', (
    tester,
  ) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await households.as('a').putListItem(hid, const SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate'));
    final store = setUpStore();
    final b = await _open(tester, _phone(firebase, households, 'b', store: store), Routes.shop);
    households.failWith = const HouseholdException(HouseholdErrorKind.offline);
    await _tap(tester, find.bySemanticsLabel('Bought (shared): Lapte'));
    expect(find.text(waitingText(1)), findsOneWidget);
    expect(waitingText(1), isNot(contains('Keep Nouri open')));
    // Stored on the phone, for this account and household only, as a value (not a flip).
    final stored = b.read(userRecordsProvider).load(householdOutboxRecord)!;
    expect((stored.uid, stored.hid), ('b', hid));
    expect((stored.changes['x']! as TickChange).ticked, isTrue);
    await _close(tester, b);

    // Opened again, still offline: the tick is shown and still waits.
    final again = await _open(tester, _phone(firebase, households, 'b', store: store), Routes.shop);
    expect(again.read(householdSyncProvider).waiting, 1);
    expect(find.text(waitingText(1)), findsOneWidget);
    expect(find.textContaining("hasn't been read yet"), findsOneWidget);
    expect(households.listOf(hid)['x']!.ticked, isFalse);
    await _close(tester, again);

    // Opened online: sent at the first read, and the stored copy is gone.
    households.failWith = null;
    final online = await _open(tester, _phone(firebase, households, 'b', store: store), Routes.shop);
    expect(households.listOf(hid)['x']!.ticked, isTrue);
    expect(online.read(householdSyncProvider).waiting, 0);
    expect(online.read(householdSyncProvider).list.single.ticked, isTrue);
    expect(find.textContaining('for a connection'), findsNothing);
    expect(online.read(userRecordsProvider).load(householdOutboxRecord), isNull);
  });

  testWidgets('a share made offline waits on the phone, keeps a tick made on it, and goes out after a restart', (
    tester,
  ) async {
    final hid = await anaHousehold();
    final store = setUpStore();
    final a = await _open(tester, _phone(firebase, households, 'a', store: store), Routes.shop);
    final first = a.read(shoppingSummaryProvider).toBuy.first;
    await _tap(tester, find.text('Choose what to share'));
    households.failWith = const HouseholdException(HouseholdErrorKind.offline);
    await tester.tap(find.bySemanticsLabel('Share ${first.line.name} with the household'));
    await tester.pumpAndSettle();
    // Shown as shared, and honestly as waiting.
    expect(a.read(householdSyncProvider).sharedIds, {first.line.id});
    expect(households.listOf(hid), isEmpty);
    Navigator.of(tester.element(find.text('What to share'))).pop();
    await tester.pumpAndSettle();
    expect(find.text(waitingText(1)), findsOneWidget);
    // Ticking the waiting item folds into the share: one change per item.
    await _tap(tester, find.bySemanticsLabel('Bought (shared): ${first.line.name}'));
    final stored = a.read(userRecordsProvider).load(householdOutboxRecord)!;
    expect(stored.changes.keys, [first.line.id]);
    expect((stored.changes[first.line.id]! as ShareChange).item.ticked, isTrue);
    await _close(tester, a);

    households.failWith = null;
    final again = await _open(tester, _phone(firebase, households, 'a', store: store), Routes.shop);
    final sent = households.listOf(hid)[first.line.id]!;
    expect((sent.name, sent.ticked, sent.price), (first.line.name, true, first.priceBani));
    expect(again.read(householdSyncProvider).waiting, 0);
    expect(find.text('Shared with Acasă'), findsOneWidget);
  });

  testWidgets('"Stop sharing" made offline waits too, and waiting changes never go out as another account', (
    tester,
  ) async {
    final hid = await anaHousehold();
    await households.as('a').putListItem(hid, const SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate'));
    final store = setUpStore();
    final a = await _open(tester, _phone(firebase, households, 'a', store: store), Routes.shop);
    households.failWith = const HouseholdException(HouseholdErrorKind.offline);
    await a.read(householdSyncProvider.notifier).unshare('x');
    await tester.pumpAndSettle();
    expect(a.read(householdSyncProvider).list, isEmpty);
    expect(a.read(householdSyncProvider).waiting, 1);
    await _close(tester, a);

    // Another account on this phone: A's waiting change is not sent as B.
    households.failWith = null;
    await bJoins(hid);
    final b = await _open(tester, _phone(firebase, households, 'b', store: store), Routes.shop);
    expect(b.read(householdSyncProvider).waiting, 0);
    expect(households.listOf(hid)['x']!.deleted, isFalse);
    expect(find.text('Lapte'), findsOneWidget);
    await _close(tester, b);

    // A again: still waiting, sent now.
    final a2 = await _open(tester, _phone(firebase, households, 'a', store: store), Routes.shop);
    // Deleted, not a tombstone that keeps the name readable (review round 3).
    expect(households.listOf(hid).containsKey('x'), isFalse);
    expect(a2.read(householdSyncProvider).list, isEmpty);
    expect(a2.read(householdSyncProvider).waiting, 0);
  });

  testWidgets('changes waiting for a household the person has left are dropped, not sent to the new one', (
    tester,
  ) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await households.as('a').putListItem(hid, const SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate'));
    final store = setUpStore();
    final b = await _open(tester, _phone(firebase, households, 'b', store: store), Routes.shop);
    households.failWith = const HouseholdException(HouseholdErrorKind.offline);
    await b.read(householdSyncProvider.notifier).tick('x', true);
    await _close(tester, b);
    households.failWith = null;
    await households.as('b').leave(hid);
    final other = await households
        .as('b')
        .create(
          name: 'Alta',
          me: const MemberProfile(name: 'Bogdan', initials: 'B'),
        );
    await households.as('b').putListItem(other, const SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate'));
    final again = await _open(tester, _phone(firebase, households, 'b', store: store), Routes.shop);
    expect(households.listOf(other)['x']!.ticked, isFalse);
    expect(households.listOf(hid)['x']!.ticked, isFalse);
    expect(again.read(householdSyncProvider).waiting, 0);
    expect(again.read(userRecordsProvider).load(householdOutboxRecord), isNull);
  });

  testWidgets('coming back to the Shop tab reads the household again', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await _open(tester, [
      ..._phone(firebase, households, 'b'),
      householdReturnReadGap.overrideWithValue(Duration.zero),
    ], Routes.shop);
    expect(find.textContaining('Nothing shared yet'), findsOneWidget);
    // Another member shares an item while B looks at Me (no poll in tests, no app resume).
    _router(tester).go(Routes.me);
    await tester.pumpAndSettle();
    await households.as('a').putListItem(hid, const SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate'));
    final calls = households.calls;
    _router(tester).go(Routes.shop);
    await tester.pumpAndSettle();
    expect(households.calls, greaterThan(calls));
    expect(find.text('Lapte'), findsOneWidget);
  });

  testWidgets('switching tabs back and forth quickly costs no reads (Spark quota)', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await _open(tester, [
      ..._phone(firebase, households, 'b'),
      householdReturnReadGap.overrideWithValue(const Duration(hours: 1)),
    ], Routes.shop);
    final calls = households.calls;
    for (var i = 0; i < 3; i++) {
      _router(tester).go(Routes.me);
      await tester.pumpAndSettle();
      _router(tester).go(Routes.shop);
      await tester.pumpAndSettle();
    }
    expect(households.calls, calls);
  });

  testWidgets('a join link opened before setup is kept, and the consent screen opens when setup is done (F3)', (
    tester,
  ) async {
    final hid = await anaHousehold();
    final invite = await households.as('a').invite(hid);
    final c = await _open(tester, [
      ...FakeDevice(firebase, demo: false, store: MemoryUserDataRepository()).overrides(),
      householdServiceProvider.overrideWithValue(households.as('b')),
      householdPollInterval.overrideWithValue(null),
    ], Routes.join(invite.code));
    // Setup comes first; the invite is kept on the phone meanwhile.
    expect(_router(tester).routerDelegate.currentConfiguration.uri.path, startsWith('/setup/'));
    expect(c.read(pendingInviteProvider), invite.code);
    expect(c.read(userRecordsProvider).load(pendingInviteRecord), invite.code);
    // Setup reaches its last step and the person taps "Start using Nouri".
    c.read(profileProvider.notifier).save(Profile.fromJson({...demoProfile().toJson(), 'completedOn': null}));
    // The numbers choice was made on the way (audit FSD-1: You're set ends setup only once it was).
    c.read(setupPassedProvider.notifier).add(SetupStep.numbers);
    _router(tester).go(Routes.setup(SetupStep.done));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Start using Nouri'));
    expect(_router(tester).routerDelegate.currentConfiguration.uri.path, Routes.join(invite.code));
    expect(find.text('Join a household'), findsOneWidget);
    expect(find.text(householdShares), findsOneWidget);
    expect(_enabled(tester, 'Join the household'), isFalse);
    expect(await households.as('a').members(hid), hasLength(1));
    await _type(tester, 'Your name in the household', 'Bogdan');
    await _tap(tester, find.text('I agree to share this with the household'));
    await _tap(tester, find.text('Join the household'));
    expect((await households.as('a').members(hid)).map((m) => m.name), ['Ana', 'Bogdan']);
    // Used: forgotten.
    expect(c.read(pendingInviteProvider), isNull);
    expect(c.read(userRecordsProvider).load(pendingInviteRecord), isNull);
  });

  testWidgets('a kept invite waits on Me until the person signs in; "Not now" forgets it', (tester) async {
    final hid = await anaHousehold();
    final invite = await households.as('a').invite(hid);
    var signedIn = false;
    final c = await _open(tester, [
      ...FakeDevice(firebase, demo: false, store: MemoryUserDataRepository()).overrides(),
      householdServiceProvider.overrideWith((ref) => signedIn ? households.as('b') : null),
      householdPollInterval.overrideWithValue(null),
    ], Routes.join(invite.code));
    c.read(profileProvider.notifier).save(demoProfile());
    await tester.pumpAndSettle();
    // Not signed in: the join screen says so and keeps the invite.
    expect(find.textContaining('Nouri keeps this invite on this phone'), findsOneWidget);
    expect(c.read(pendingInviteProvider), invite.code);
    _router(tester).go(Routes.me);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Open the invite'));
    expect(find.textContaining('Sign in above to use it'), findsOneWidget);
    // Signs in: the invite opens with its consent screen.
    signedIn = true;
    c.invalidate(householdServiceProvider);
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing is shared until you agree on the next screen'), findsOneWidget);
    await _tap(tester, find.text('Open the invite'));
    expect(find.text(householdShares), findsOneWidget);
    await _tap(tester, find.text('Not now'));
    expect(c.read(pendingInviteProvider), isNull);
    expect(await households.as('a').members(hid), hasLength(1));
    _router(tester).go(Routes.me);
    await tester.pumpAndSettle();
    expect(find.text('Open the invite'), findsNothing);
  });

  testWidgets('export: signed in, the file gets a household section read fresh from the household', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await households.as('a').putListItem(hid, const SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate'));
    String? saved;
    await _open(tester, [
      ..._phone(firebase, households, 'b'),
      fileSaverProvider.overrideWithValue((name, text) async {
        saved = text;
        return true;
      }),
    ], Routes.me);
    // Changed on the server after B's phone last read it: the export reads again.
    await households.as('a').setTicked(hid, 'x', true);
    await _tap(tester, find.text('Export my data'));
    await _tap(tester, find.text('Download the file'));
    final file = jsonDecode(saved!) as Map<String, Object?>;
    expect(file['formatVersion'], exportFormatVersion);
    final section = file['household']! as Map<String, Object?>;
    expect((section['household']! as Map)['name'], 'Acasă');
    expect([for (final m in section['members']! as List) (m as Map)['name']], ['Ana', 'Bogdan']);
    expect(((section['list']! as List).single as Map)['ticked'], isTrue);
    expect(section['pantry'], isEmpty);
    expect(section['eaterCards'], isEmpty);
  });

  testWidgets('export offline: the file says the household could not be read, and the sheet says so', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    String? saved;
    await _open(tester, [
      ..._phone(firebase, households, 'b'),
      fileSaverProvider.overrideWithValue((name, text) async {
        saved = text;
        return true;
      }),
    ], Routes.me);
    households.failWith = const HouseholdException(HouseholdErrorKind.offline);
    await _tap(tester, find.text('Export my data'));
    expect(find.textContaining("Couldn't read your household"), findsOneWidget);
    await _tap(tester, find.text('Download the file'));
    final section = (jsonDecode(saved!) as Map)['household'] as Map;
    expect(section['readFailed'], isTrue);
  });

  test('waiting changes: a tick folds into a waiting share; otherwise the last change wins; the record reads back', () {
    const item = SharedListItem(id: 'x', name: 'Lapte', category: 'Lactate', price: 699);
    expect((mergeListChange(const ShareChange(item), const TickChange(true)) as ShareChange).item.ticked, isTrue);
    expect(mergeListChange(const TickChange(true), const UnshareChange()), isA<UnshareChange>());
    expect(mergeListChange(const UnshareChange(), const ShareChange(item)), isA<ShareChange>());
    const outbox = HouseholdOutbox(
      uid: 'b',
      hid: 'h',
      changes: {'x': ShareChange(item), 'y': TickChange(false), 'z': UnshareChange()},
    );
    final back = householdOutboxRecord.decode(householdOutboxRecord.encode(outbox));
    expect((back.uid, back.hid), ('b', 'h'));
    expect((back.changes['x']! as ShareChange).item, item);
    expect((back.changes['y']! as TickChange).ticked, isFalse);
    expect(back.changes['z'], isA<UnshareChange>());
  });

  test('the waiting changes and a kept invite never sync: device-only in the policy', () {
    expect(nouriKeyRules['householdOutbox']!.syncClass, SyncClass.deviceOnly);
    expect(nouriKeyRules['pendingInvite']!.syncClass, SyncClass.deviceOnly);
  });

  test('basketWithShared: the household\'s ticks replace the person\'s own for shared lines only', () {
    expect(basketWithShared({'a', 'b'}, const {}), {'a', 'b'});
    expect(basketWithShared({'a', 'b'}, const {'b': false, 'c': true}), {'a', 'c'});
  });
}
