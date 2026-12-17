// The real household (phase 5 spec, "Household"; 0014; 0013 Q11) in a build
// with a backend, on the in-memory household server from packages/sync
// (same access rules as firebase/firestore.rules): start, invite, join with
// consent, labels, leave, remove, eater cards, the shared list on Shop, and
// the default and demo builds left exactly as they were.
import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/household_state.dart';
import 'package:nouri/features/household/household_panel.dart';
import 'package:nouri/features/household/household_sync.dart';
import 'package:nouri/features/shop/shared_list.dart';
import 'package:nouri/features/shop/shop_state.dart';
import 'package:nouri/router.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import '../../support/sync_fakes.dart';

/// One person's phone in a family build with a backend, signed in as [uid].
List<Override> _phone(FakeFirebase firebase, MemoryHouseholdServer households, String uid) => [
  ...FakeDevice(firebase, demo: false, store: setUpStore()).overrides(),
  householdServiceProvider.overrideWithValue(households.as(uid)),
  householdPollInterval.overrideWithValue(null),
];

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

  testWidgets('leave: no reason asked; access ends; the household carries on for the others', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await _open(tester, _phone(firebase, households, 'b'), Routes.household);
    await _tap(tester, find.text('Leave the household'));
    expect(find.text('Leave the household?'), findsOneWidget);
    expect(find.textContaining('Nobody is told why'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing); // no reason field
    await _tap(tester, find.widgetWithText(NouriButton, 'Leave'));
    expect(find.text('Start a household'), findsWidgets);
    expect(await households.as('b').currentHouseholdId(), isNull);
    expect((await households.as('a').members(hid)).map((m) => m.name), ['Ana']);
  });

  testWidgets('the owner removes a member; open invites are cancelled', (tester) async {
    final hid = await anaHousehold();
    await bJoins(hid);
    await households.as('a').invite(hid);
    await _open(tester, _phone(firebase, households, 'a'), Routes.household);
    await _tap(tester, find.widgetWithText(NouriButton, 'Remove'));
    expect(find.text('Remove Bogdan?'), findsOneWidget);
    await _tap(tester, find.widgetWithText(NouriButton, 'Remove').last);
    expect(find.text('Bogdan'), findsNothing);
    expect(households.invites, isEmpty);
    expect(await households.as('b').currentHouseholdId(), isNull);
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
    expect(find.text(ticksWaitingText(1)), findsOneWidget);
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
    expect(find.text(ticksWaitingText(1)), findsNothing);
    expect(b.read(householdSyncProvider).ticksWaiting, 0);
  });

  testWidgets('a share that did not reach the household is taken back and the problem stays on screen', (tester) async {
    final hid = await anaHousehold();
    final a = await _open(tester, _phone(firebase, households, 'a'), Routes.shop);
    final first = a.read(shoppingSummaryProvider).toBuy.first;
    await _tap(tester, find.text('Choose what to share'));
    households.failWith = const HouseholdException(HouseholdErrorKind.offline);
    await tester.tap(find.bySemanticsLabel('Share ${first.line.name} with the household'));
    await tester.pumpAndSettle();
    expect(households.listOf(hid), isEmpty);
    expect(a.read(householdSyncProvider).list, isEmpty);
    expect(find.text('Only for me'), findsWidgets);
    expect(a.read(householdSyncProvider).problem, householdProblem(households.failWith!));
    // The section under the sheet says it too.
    Navigator.of(tester.element(find.text('What to share'))).pop();
    await tester.pumpAndSettle();
    expect(find.textContaining('No connection'), findsOneWidget);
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
    await _tap(tester, find.text('Delete from this phone'));
    expect(find.text('Mia, 5-9'), findsNothing);
    expect(a.read(userRecordsProvider).load(eaterCardsRecord), isEmpty);
  });

  test('basketWithShared: the household\'s ticks replace the person\'s own for shared lines only', () {
    expect(basketWithShared({'a', 'b'}, const {}), {'a', 'b'});
    expect(basketWithShared({'a', 'b'}, const {'b': false, 'c': true}), {'a', 'c'});
  });
}
