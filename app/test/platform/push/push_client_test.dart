// The device side of the push path (platform/push/push_client.dart) against a
// fake browser and a fake Worker (test/support/push_fakes.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri_sync/nouri_sync.dart' show AuthErrorKind, AuthException;
import 'package:nouri/platform/push/push_api.dart';
import 'package:nouri/platform/push/push_browser.dart';
import 'package:nouri/platform/push/push_client.dart';

import '../../support/push_fakes.dart';

const settings = <String, Object?>{'timeZone': 'Europe/Bucharest', 'budget': 1};
const changed = <String, Object?>{'timeZone': 'Europe/Bucharest', 'budget': 2};
const day = '2026-12-17';
const nextDay = '2026-12-18';

void main() {
  late FakePushBrowser browser;
  late FakePushWorker worker;
  late MemoryPushStore store;
  late PushClient client;

  void fresh() {
    browser = FakePushBrowser();
    worker = FakePushWorker();
    store = MemoryPushStore();
    client = PushClient(api: worker.api(), browser: browser, store: store, vapidPublicKey: 'vapid');
  }

  setUp(fresh);

  Future<PushEnableResult> enable() => client.enable(uid: 'u1', settings: settings, today: day);

  group('the ID token cannot be had (review round 2)', () {
    test('offline with an expired token: every call answers as offline, never with an AuthException', () async {
      worker.idToken = () => throw const AuthException(AuthErrorKind.network, 'network');
      expect(await enable(), PushEnableResult.offline);
      worker.idToken = null;
      expect(await enable(), PushEnableResult.on);
      worker.idToken = () => throw const AuthException(AuthErrorKind.network, 'network');
      expect(await client.disable(uid: 'u1'), isFalse);
      await expectLater(
        client.deleteEverything(),
        throwsA(isA<PushException>().having((e) => e.kind, 'kind', PushErrorKind.network)),
      );
      expect(await client.refresh(uid: 'u1', settings: changed, skips: const {}, today: nextDay), isTrue);
    });
    test('signed out meanwhile or the session refused: unauthenticated', () async {
      worker.idToken = () => throw StateError('Not signed in.');
      await expectLater(
        client.deleteEverything(),
        throwsA(isA<PushException>().having((e) => e.kind, 'kind', PushErrorKind.unauthenticated)),
      );
      worker.idToken = () => throw const AuthException(AuthErrorKind.accountGone, 'USER_NOT_FOUND');
      await expectLater(
        client.deleteEverything(),
        throwsA(isA<PushException>().having((e) => e.kind, 'kind', PushErrorKind.unauthenticated)),
      );
    });
  });

  test(
    'forgetThisDevice: only this endpoint leaves the Worker; offline, the browser subscription goes anyway',
    () async {
      expect(await enable(), PushEnableResult.on);
      expect(await client.forgetThisDevice(uid: 'u1'), isTrue);
      expect(worker.on('/push/unsubscribe').single.body, {'endpoint': FakePushBrowser.endpoint});
      expect(browser.subscription, isNull);
      expect(store.value, isNull);
      fresh();
      expect(await enable(), PushEnableResult.on);
      worker.offline = true;
      expect(await client.forgetThisDevice(uid: 'u1'), isFalse);
      expect(browser.subscription, isNull);
      expect(store.value, isNull);
    },
  );

  test('enable asks for the permission, subscribes the browser, and sends subscription and settings', () async {
    expect(await enable(), PushEnableResult.on);
    expect(browser.permissionRequests, 1);
    expect(browser.subscribes, 1);
    final call = worker.on('/push/subscribe').single;
    expect(call.auth, 'Bearer id-token');
    expect(call.body['settings'], settings);
    expect(call.body['subscription'], {
      'endpoint': FakePushBrowser.endpoint,
      'keys': {'p256dh': browser.subscription!.p256dh, 'auth': browser.subscription!.auth},
    });
    expect(client.deviceFor('u1')?.endpoint, FakePushBrowser.endpoint);
    expect(client.deviceFor('someone-else'), isNull);
  });

  test('a permission already granted is not asked again; a refusal sends nothing', () async {
    browser.permission = PushPermission.granted;
    expect(await enable(), PushEnableResult.on);
    expect(browser.permissionRequests, 0);

    fresh();
    browser.answer = PushPermission.denied;
    expect(await enable(), PushEnableResult.denied);
    expect(worker.calls, isEmpty);
    expect(browser.subscribes, 0);
    expect(store.value, isNull);
  });

  test('on an iPhone outside the Home Screen app nothing is asked: the install hint instead', () async {
    browser
      ..needsHomeScreen = true
      ..standalone = false
      ..supported = false;
    expect(await enable(), PushEnableResult.needsInstall);
    expect(browser.permissionRequests, 0);
    browser
      ..standalone = true
      ..supported = true;
    expect(await enable(), PushEnableResult.on);
  });

  test('offline: nothing stored, so the person can try again', () async {
    worker.offline = true;
    expect(await enable(), PushEnableResult.offline);
    expect(store.value, isNull);
    worker.offline = false;
    expect(await enable(), PushEnableResult.on);
    // The browser's existing subscription is reused.
    expect(browser.subscribes, 1);
  });

  test('settings go when they change, and otherwise at most once a day', () async {
    await enable();
    await client.refresh(uid: 'u1', settings: settings, skips: const {}, today: day);
    expect(worker.on('/push/settings'), isEmpty, reason: 'sent with the subscription already');
    await client.refresh(uid: 'u1', settings: changed, skips: const {}, today: day);
    expect(worker.on('/push/settings').single.body, {'settings': changed});
    await client.refresh(uid: 'u1', settings: changed, skips: const {}, today: day);
    expect(worker.on('/push/settings'), hasLength(1));
    await client.refresh(uid: 'u1', settings: changed, skips: const {}, today: nextDay);
    expect(worker.on('/push/settings'), hasLength(2), reason: 'a new day refreshes seenAt');
  });

  test('each skip goes once a day; a failed one is tried again later', () async {
    await enable();
    await client.refresh(uid: 'u1', settings: settings, skips: {'dinner'}, today: day);
    await client.refresh(uid: 'u1', settings: settings, skips: {'dinner', 'capture'}, today: day);
    expect(
      [for (final c in worker.on('/push/skip')) c.body],
      [
        {'date': day, 'slot': 'dinner'},
        {'date': day, 'slot': 'capture'},
      ],
    );
    worker.offline = true;
    await client.refresh(uid: 'u1', settings: settings, skips: {'dinner', 'capture', 'all'}, today: day);
    worker.offline = false;
    await client.refresh(uid: 'u1', settings: settings, skips: {'dinner', 'capture', 'all'}, today: day);
    expect(worker.on('/push/skip').last.body, {'date': day, 'slot': 'all'});
    expect(worker.on('/push/skip'), hasLength(3));
    // A new day starts with none sent.
    await client.refresh(uid: 'u1', settings: settings, skips: {'dinner'}, today: nextDay);
    expect(worker.on('/push/skip').last.body, {'date': nextDay, 'slot': 'dinner'});
  });

  test('a Worker that forgot the person gets the subscription again; with none left the device is off', () async {
    await enable();
    worker.subscribed = false;
    expect(await client.refresh(uid: 'u1', settings: changed, skips: const {}, today: day), isTrue);
    expect(worker.on('/push/subscribe'), hasLength(2));
    expect(worker.on('/push/subscribe').last.body['settings'], changed);

    worker.subscribed = false;
    browser.subscription = null;
    expect(await client.refresh(uid: 'u1', settings: settings, skips: const {}, today: day), isFalse);
    expect(client.deviceFor('u1'), isNull);
  });

  test('a hold takes this device off the Worker and nothing else is sent; it comes back when the hold ends '
      '(review round 1)', () async {
    await enable();
    expect(await client.refresh(uid: 'u1', settings: changed, skips: {'dinner'}, today: day, held: true), isTrue);
    expect(worker.on('/push/unsubscribe').single.body, {'endpoint': FakePushBrowser.endpoint});
    expect(worker.on('/push/settings'), isEmpty);
    expect(worker.on('/push/skip'), isEmpty);
    expect(browser.unsubscribes, 0, reason: 'the browser subscription and the choice stay');
    expect(client.deviceFor('u1')?.held, isTrue);
    // Still held the next day: nothing at all (another device refreshing cannot reach this one: it is not there).
    await client.refresh(uid: 'u1', settings: changed, skips: const {}, today: nextDay, held: true);
    expect(worker.calls.where((c) => c.path != '/push/subscribe'), hasLength(1));
    // The hold ends: subscribed again with the current settings.
    await client.refresh(uid: 'u1', settings: changed, skips: const {}, today: nextDay);
    expect(worker.on('/push/subscribe'), hasLength(2));
    expect(worker.on('/push/subscribe').last.body['settings'], changed);
    expect(client.deviceFor('u1')?.held, isFalse);
  });

  test('a hold that cannot reach the Worker is tried again on the next refresh', () async {
    await enable();
    worker.offline = true;
    await client.refresh(uid: 'u1', settings: settings, skips: const {}, today: day, held: true);
    expect(client.deviceFor('u1')?.held, isFalse);
    worker.offline = false;
    await client.refresh(uid: 'u1', settings: settings, skips: const {}, today: day, held: true);
    expect(client.deviceFor('u1')?.held, isTrue);
  });

  test('turning off unsubscribes this device at the Worker, then in the browser', () async {
    await enable();
    worker.offline = true;
    expect(await client.disable(uid: 'u1'), isFalse);
    expect(client.deviceFor('u1'), isNotNull, reason: 'nothing changed');
    worker.offline = false;
    expect(await client.disable(uid: 'u1'), isTrue);
    expect(worker.on('/push/unsubscribe').last.body, {'endpoint': FakePushBrowser.endpoint});
    expect(browser.subscription, isNull);
    expect(client.deviceFor('u1'), isNull);
  });

  test('deleteEverything asks the Worker first and throws when it cannot be reached', () async {
    await enable();
    worker.offline = true;
    await expectLater(client.deleteEverything(), throwsA(isA<PushException>()));
    expect(client.deviceFor('u1'), isNotNull);
    expect(browser.subscription, isNotNull);
    worker.offline = false;
    await client.deleteEverything();
    expect(worker.on('/push/unsubscribe').last.body, {'everything': true});
    expect(browser.subscription, isNull);
    expect(store.value, isNull);
  });

  test('deleteEverything also clears what other devices left when this one never subscribed', () async {
    await client.deleteEverything();
    expect(worker.on('/push/unsubscribe').single.body, {'everything': true});
  });

  test('sign-out removes the browser subscription without a call', () async {
    await enable();
    final calls = worker.calls.length;
    await client.signedOut();
    expect(worker.calls, hasLength(calls));
    expect(browser.subscription, isNull);
    expect(store.value, isNull);
  });
}
