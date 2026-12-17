// Me › Reminders › On this phone (features/reminders/push_card.dart) and the
// push controller behind it (platform/push/push_controller.dart), on fakes:
// a signed-in device (test/support/sync_fakes.dart), a fake browser and a
// fake push Worker (test/support/push_fakes.dart).
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/sync/sync_controller.dart';
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/reminders/push_card.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/platform/push/push_browser.dart';
import 'package:nouri/platform/push/push_client.dart';
import 'package:nouri/platform/push/push_config.dart';
import 'package:nouri/platform/push/push_controller.dart';
import 'package:nouri/router.dart';
import 'package:nouri_sync/nouri_sync.dart' show AuthErrorKind, AuthException;

import '../../support/pump.dart';
import '../../support/push_fakes.dart';
import '../../support/seed.dart';
import '../../support/sync_fakes.dart';

const _config = PushConfig(
  url: 'https://push.example.invalid',
  vapidPublicKey: 'BNbXxUr3pBMZo4gm3qLk9kDLqZr2rI1XuF0e0x6bEhhwgSlIBK1E0nGr5WcG6bA0Ho1f8Ou0mKaV9bK2DlE7Z8s',
);

class _Phone {
  _Phone({FakePushBrowser? browser}) : browser = browser ?? FakePushBrowser();

  final server = FakeFirebase();
  late final device = FakeDevice(server);
  final FakePushBrowser browser;
  final worker = FakePushWorker();

  List<Override> overrides({bool push = true}) => [
    ...device.overrides(),
    if (push) ...[pushConfigProvider.overrideWithValue(_config), pushApiProvider.overrideWithValue(worker.api())],
    pushBrowserProvider.overrideWithValue(browser),
    pushDebounceProvider.overrideWithValue(const Duration(seconds: 1)),
  ];
}

Future<ProviderContainer> _open(
  WidgetTester tester,
  _Phone p, {
  bool push = true,
  String at = Routes.reminders,
  List<Override> extra = const [],
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      ...p.overrides(push: push),
      ...extra,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: NouriApp(initialLocation: at),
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

GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first));

final _get = find.widgetWithText(GestureDetector, 'Get reminders on this phone');

void main() {
  testWidgets('a build without a push Worker shows nothing new', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await _open(tester, p, push: false);
    expect(find.text('On this phone'), findsNothing);
    expect(find.byType(PushCard), findsNothing);
    expect(p.worker.calls, isEmpty);
  });

  testWidgets('the default build (no backend) shows nothing new and never builds a push client', (tester) async {
    await pumpRoute(tester, Routes.reminders);
    expect(find.byType(PushCard), findsNothing);
  });

  testWidgets('signed out: says to sign in first, asks for nothing', (tester) async {
    final p = _Phone();
    await _open(tester, p);
    expect(find.byType(PushCard), findsOneWidget);
    expect(find.textContaining('Sign in first'), findsOneWidget);
    expect(_get, findsNothing);
    expect(p.browser.permissionRequests, 0);
  });

  testWidgets('iPhone outside the Home Screen app: the install hint, no button', (tester) async {
    final p = _Phone(browser: FakePushBrowser(supported: false, standalone: false, needsHomeScreen: true));
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await _open(tester, p);
    expect(find.text(pushInstallHint), findsOneWidget);
    expect(_get, findsNothing);
    expect(p.browser.permissionRequests, 0);
  });

  testWidgets('a browser without push (and not an iPhone) is offered nothing', (tester) async {
    final p = _Phone(browser: FakePushBrowser(supported: false));
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await _open(tester, p);
    expect(find.byType(PushCard), findsNothing);
  });

  testWidgets('the permission is asked only on the tap; then settings and skips follow the schedule', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    final container = await _open(tester, p);
    // What goes to the server is named before anything is sent.
    expect(find.text(pushDataNotice), findsOneWidget);
    expect(p.browser.permissionRequests, 0);
    expect(p.worker.calls, isEmpty);

    await _tap(tester, _get);
    expect(p.browser.permissionRequests, 1);
    final subscribe = p.worker.on('/push/subscribe').single;
    final settings = subscribe.body['settings']! as Map<String, Object?>;
    expect(settings['timeZone'], 'Europe/Bucharest');
    expect(settings['budget'], container.read(reminderScheduleProvider).slotsOn(calendarDate(demoNow)).length);
    expect(find.text('Reminders on this phone: on'), findsOneWidget);

    // A change of settings goes out (debounced), once.
    container.read(reminderRecordProvider.notifier).toggleWinBack();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final sent = p.worker.on('/push/settings');
    expect(sent, isNotEmpty);
    expect((sent.last.body['settings']! as Map)['winBack'], isFalse);

    // "Not today": the skip "all" for today.
    container.read(reminderRecordProvider.notifier).notToday();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(p.worker.on('/push/skip').map((c) => c.body), anyElement(equals({'date': isoDate(demoNow), 'slot': 'all'})));

    // Turning it off unsubscribes this device.
    await _tap(tester, find.widgetWithText(GestureDetector, 'Turn off on this phone'));
    expect(p.worker.on('/push/unsubscribe').single.body, {'endpoint': FakePushBrowser.endpoint});
    expect(p.browser.subscription, isNull);
    expect(_get, findsOneWidget);
  });

  testWidgets('a logged meal sends that slot; a counted day sends capture', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    final container = await _open(tester, p);
    // Turning on sends what today already carries.
    await _tap(tester, _get);
    final today = container.read(todayProvider);
    final slots = {
      if (today.breakfast != null) 'breakfast',
      if (today.lunch != null) 'lunch',
      if (today.dinner != null) 'dinner',
    };
    final counted = container.read(reminderScheduleProvider).state.counted(calendarDate(demoNow));
    await container.read(pushControllerProvider.notifier).refresh();
    final skips = {for (final c in p.worker.on('/push/skip')) c.body['slot']};
    // The demo day has meals logged: each goes once, and the day's count with them.
    expect(skips, {...slots, if (counted) 'capture'});
    expect(slots, isNotEmpty);
    await container.read(pushControllerProvider.notifier).refresh();
    expect(p.worker.on('/push/skip'), hasLength(skips.length), reason: 'sent once');
  });

  testWidgets('under the emergency hold this phone takes itself off the Worker: no pause date, no skips '
      '(review round 1)', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    final container = await _open(tester, p, extra: [emergencyHoldProvider.overrideWithValue(true)]);
    // The Reminders screen offers nothing during the hold; reminders turned on before it are the case here.
    expect(await container.read(pushControllerProvider.notifier).enable(), PushEnableResult.on);
    await container.read(pushControllerProvider.notifier).refresh();
    expect(p.worker.on('/push/unsubscribe').single.body, {'endpoint': FakePushBrowser.endpoint});
    expect(p.worker.on('/push/skip'), isEmpty);
    expect(p.worker.on('/push/settings'), isEmpty);
    // What reached the Worker before (the subscribe on the tap) says only "0 a day", never a pause date.
    final sent = p.worker.on('/push/subscribe').single.body['settings']! as Map;
    expect(sent['budget'], 0);
    expect(sent['pausedUntil'], isNull);
    expect(container.read(pushControllerProvider).on, isTrue, reason: "the person's choice stands");
  });

  testWidgets('a denied permission says how to allow it; nothing is sent', (tester) async {
    final p = _Phone(browser: FakePushBrowser(answer: PushPermission.denied));
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await _open(tester, p);
    await _tap(tester, _get);
    expect(find.textContaining('Notifications are off for Nouri'), findsOneWidget);
    expect(p.worker.calls, isEmpty);
  });

  testWidgets('taps on a notification: Add a meal opens the add sheet, Not today records the rest day', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    final container = await _open(tester, p);
    p.browser.tapController.add(const PushTap(action: 'add', kind: 'capture', slot: 'dinner'));
    await tester.pumpAndSettle();
    expect(container.read(pushNavigationProvider)?.location, Routes.add(Routes.today));

    final day = isoDate(demoNow);
    p.browser.tapController.add(PushTap(action: 'not-today', kind: 'capture', slot: 'dinner', date: day));
    await tester.pumpAndSettle();
    expect(container.read(reminderScheduleProvider).state.notToday, contains(calendarDate(demoNow)));
    expect(find.text('Logged as a rest day. No prompts until tomorrow.'), findsOneWidget);
  });

  testWidgets('account deletion deletes the Worker copy first', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    final container = await _open(tester, p);
    await _tap(tester, _get);
    await container.read(syncControllerProvider.notifier).ready();
    final done = await container.read(syncControllerProvider.notifier).deleteAccount(removeLocal: false);
    await tester.pumpAndSettle();
    expect(done, SignInResult.done);
    expect(p.worker.on('/push/unsubscribe').last.body, {'everything': true});
    expect(p.browser.subscription, isNull);
    expect(container.read(syncControllerProvider.notifier).reminderServerMissed, isFalse);
  });

  testWidgets('account deletion goes ahead when the Worker cannot be reached; this phone stops reminders and the '
      'person is told (review round 4)', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    final container = await _open(tester, p);
    await _tap(tester, _get);
    final uid = (container.read(accountStatusProvider) as SignedIn).uid;
    await container.read(syncControllerProvider.notifier).ready();

    p.worker.offline = true;
    final done = await container.read(syncControllerProvider.notifier).deleteAccount(removeLocal: false);
    await tester.pumpAndSettle();
    expect(done, SignInResult.done);
    expect(p.server.deleted, contains(uid));
    expect(container.read(syncControllerProvider.notifier).reminderServerMissed, isTrue);
    // Signed out by the deletion: the browser's subscription goes, so the push service answers the Worker "gone".
    expect(p.browser.subscription, isNull);
  });

  testWidgets('"Delete all my data on this phone" tells the Worker about this phone only, and never waits for it '
      '(review round 2)', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await _open(tester, p, at: Routes.me);
    expect(p.device.store.documents.length, greaterThan(0));

    // Push never turned on, Worker unreachable: the phone's data is deleted all the same, nothing else is asked.
    p.worker.offline = true;
    await _tap(tester, find.text('Delete all my data on this phone'));
    await _tap(tester, find.widgetWithText(GestureDetector, 'Delete'));
    expect(find.textContaining("Couldn't reach Nouri's reminder server"), findsNothing);
    expect(p.device.store.documents.keys.where((k) => !k.startsWith('nouri-sync.')), isEmpty);
    expect(p.worker.on('/push/unsubscribe'), isEmpty);
  });

  testWidgets('with reminders on here: only this endpoint is unsubscribed, never {everything: true}', (tester) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await _open(tester, p);
    await _tap(tester, _get);
    expect(p.worker.subscribed, isTrue);
    _router(tester).go(Routes.me);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Delete all my data on this phone'));
    await _tap(tester, find.widgetWithText(GestureDetector, 'Delete'));
    expect(p.worker.on('/push/unsubscribe').single.body, {'endpoint': FakePushBrowser.endpoint});
    expect(p.browser.subscription, isNull);
  });

  testWidgets('offline with an expired ID token, "Get reminders" never stays on "Turning on…" (review round 2)', (
    tester,
  ) async {
    final p = _Phone();
    await p.device.auth.createAccount(email: 'ana@example.org', password: 'secret12');
    final app = await _open(tester, p);
    p.worker.idToken = () => throw const AuthException(AuthErrorKind.network, 'network');
    await _tap(tester, _get);
    expect(app.read(pushControllerProvider).busy, isFalse);
    expect(find.textContaining('Turning on'), findsNothing);
    p.worker.idToken = null;
    await _tap(tester, _get);
    expect(app.read(pushControllerProvider).on, isTrue);
  });

  test(
    'the consent text says what the Worker keeps with no phone left: the sent log, for KEEP_DAYS (review round 3)',
    () {
      final sender = File('../workers/push/src/sender.js').readAsStringSync();
      final keepDays = RegExp(r'export const KEEP_DAYS = (\d+);').firstMatch(sender)!.group(1);
      expect(pushDataNotice, contains('for up to $keepDays days'));
      expect(pushDataNotice, isNot(contains('keeps nothing')));
      // The section 5 items the card left out: the sent log and the start date.
      expect(pushDataNotice, contains('a list of the reminders it sent'));
      expect(pushDataNotice, contains('the date you started reminders'));
      expect(pushDataNotice, contains('Deleting your account, or all your data on every device, removes that too'));
    },
  );
}
