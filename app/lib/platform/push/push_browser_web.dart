// Web push in the browser (docs/design/push-worker.md section 11): the
// notification permission, the dedicated push service worker
// (web/push-sw.js, registered with its own scope so it never controls a
// page and cannot collide with an offline worker at the app's root), and
// its PushManager subscription. Taps on a reminder come back from the
// service worker as messages, or, when the tap opened a new window, in the
// page address (`?nouri-push=…`), which is read once and removed.
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'push_api.dart';
import 'push_browser.dart';

PushBrowser platformPushBrowser() => WebPushBrowser();

/// The service worker file (app/web/push-sw.js) and its scope, both relative to the app's base address (`/nouri/`).
const pushWorkerScript = 'push-sw.js';
const pushWorkerScope = 'push-sw/';

/// The page-address parameter a tap that opened a new window carries.
const pushTapParameter = 'nouri-push';

@JS('Intl.DateTimeFormat')
extension type _DateTimeFormat._(JSObject _) implements JSObject {
  external factory _DateTimeFormat();
  external _ResolvedOptions resolvedOptions();
}

extension type _ResolvedOptions._(JSObject _) implements JSObject {
  external String? get timeZone;
}

class WebPushBrowser implements PushBrowser {
  WebPushBrowser() {
    if (!_hasWorkers) return;
    web.window.navigator.serviceWorker.addEventListener(
      'message',
      ((web.MessageEvent event) {
        final tap = _tapFrom(event.data);
        if (tap != null) _emit(tap);
      }).toJS,
    );
    // Messages from a service worker are held until the page says it listens.
    web.window.navigator.serviceWorker.startMessages();
    final launched = _launchTap();
    if (launched != null) _emit(launched);
  }

  /// Taps that came before anyone listened (the launch tap above all) wait for the first listener.
  late final StreamController<PushTap> _taps = StreamController<PushTap>.broadcast(onListen: _flush);
  final List<PushTap> _waiting = [];

  void _emit(PushTap tap) => _taps.hasListener ? _taps.add(tap) : _waiting.add(tap);

  void _flush() {
    final waiting = [..._waiting];
    _waiting.clear();
    scheduleMicrotask(() => waiting.forEach(_taps.add));
  }

  static bool get _hasWorkers => web.window.navigator.has('serviceWorker');

  @override
  bool get supported => _hasWorkers && globalContext.has('PushManager') && globalContext.has('Notification');

  @override
  bool get standalone {
    final media = web.window.matchMedia('(display-mode: standalone)').matches;
    final apple = web.window.navigator.getProperty<JSAny?>('standalone'.toJS);
    return media || (apple != null && apple.isA<JSBoolean>() && (apple as JSBoolean).toDart);
  }

  @override
  bool get needsHomeScreen {
    final agent = web.window.navigator.userAgent;
    final iPadAsMac = agent.contains('Macintosh') && web.window.navigator.maxTouchPoints > 1;
    return RegExp('iPhone|iPad|iPod').hasMatch(agent) || iPadAsMac;
  }

  @override
  PushPermission get permission {
    if (!globalContext.has('Notification')) return PushPermission.denied;
    return _permissionOf(web.Notification.permission);
  }

  static PushPermission _permissionOf(String value) => switch (value) {
    'granted' => PushPermission.granted,
    'denied' => PushPermission.denied,
    _ => PushPermission.prompt,
  };

  @override
  String get timeZone {
    try {
      final zone = _DateTimeFormat().resolvedOptions().timeZone;
      return zone == null || zone.isEmpty ? 'UTC' : zone;
    } on Object {
      return 'UTC';
    }
  }

  @override
  Future<PushPermission> requestPermission() async {
    if (!globalContext.has('Notification')) return PushPermission.denied;
    final answer = await web.Notification.requestPermission().toDart;
    return _permissionOf(answer.toDart);
  }

  String get _base => web.document.baseURI;

  Future<web.ServiceWorkerRegistration> _registration() async {
    final container = web.window.navigator.serviceWorker;
    final scope = Uri.parse(_base).resolve(pushWorkerScope).toString();
    final existing = await container.getRegistration(scope).toDart;
    if (existing != null && existing.scope == scope) return existing;
    final script = Uri.parse(_base).resolve(pushWorkerScript).toString();
    final registration = await container.register(script.toJS, web.RegistrationOptions(scope: scope)).toDart;
    return registration;
  }

  @override
  Future<PushSubscriptionInfo?> current() async {
    if (!supported) return null;
    final registration = await _registration();
    final subscription = await registration.pushManager.getSubscription().toDart;
    return subscription == null ? null : _info(subscription);
  }

  @override
  Future<PushSubscriptionInfo> subscribe(String vapidPublicKey) async {
    final registration = await _registration();
    final key = _fromBase64Url(vapidPublicKey);
    final subscription = await registration.pushManager
        .subscribe(web.PushSubscriptionOptionsInit(userVisibleOnly: true, applicationServerKey: key.toJS))
        .toDart;
    return _info(subscription);
  }

  @override
  Future<bool> unsubscribe() async {
    if (!supported) return false;
    final registration = await _registration();
    final subscription = await registration.pushManager.getSubscription().toDart;
    if (subscription == null) return false;
    return (await subscription.unsubscribe().toDart).toDart;
  }

  @override
  Stream<PushTap> get taps => _taps.stream;

  static PushSubscriptionInfo _info(web.PushSubscription subscription) {
    final json = subscription.toJSON();
    final keys = json.keys;
    String key(String name) => (keys.getProperty<JSString?>(name.toJS))?.toDart ?? '';
    return PushSubscriptionInfo(endpoint: json.endpoint, p256dh: key('p256dh'), auth: key('auth'));
  }

  static Uint8List _fromBase64Url(String text) {
    final padded = text.padRight(text.length + (4 - text.length % 4) % 4, '=');
    return base64Url.decode(padded);
  }

  static PushTap? _tapFrom(JSAny? data) {
    if (data == null || !data.isA<JSObject>()) return null;
    final object = data as JSObject;
    String? field(String name) {
      final value = object.getProperty<JSAny?>(name.toJS);
      return value != null && value.isA<JSString>() ? (value as JSString).toDart : null;
    }

    if (field('type') != 'nouri-push-tap') return null;
    return PushTap(action: field('action') ?? 'open', kind: field('kind'), slot: field('slot'), date: field('date'));
  }

  /// A tap that opened this window: `?nouri-push=<action>&date=…&slot=…&kind=…` before the `#` route. Read once,
  /// then removed from the address so a reload does not repeat it.
  static PushTap? _launchTap() {
    final location = web.window.location;
    final query = Uri.splitQueryString(location.search.startsWith('?') ? location.search.substring(1) : '');
    final action = query[pushTapParameter];
    if (action == null) return null;
    final rest = {...query}..removeWhere((k, _) => k == pushTapParameter || k == 'date' || k == 'slot' || k == 'kind');
    final search = rest.isEmpty ? '' : '?${Uri(queryParameters: rest).query}';
    web.window.history.replaceState(null, '', '${location.pathname}$search${location.hash}');
    return PushTap(action: action, kind: query['kind'], slot: query['slot'], date: query['date']);
  }
}
