// No web push off the web (and in the VM tests): Android and desktop keep
// local reminders (platform/notifications), so nothing here is offered.
import 'push_api.dart';
import 'push_browser.dart';

PushBrowser platformPushBrowser() => const UnsupportedPushBrowser();

class UnsupportedPushBrowser implements PushBrowser {
  const UnsupportedPushBrowser();

  @override
  bool get supported => false;

  @override
  bool get standalone => false;

  @override
  bool get needsHomeScreen => false;

  @override
  PushPermission get permission => PushPermission.denied;

  @override
  String get timeZone => 'UTC';

  @override
  Future<PushPermission> requestPermission() async => PushPermission.denied;

  @override
  Future<PushSubscriptionInfo?> current() async => null;

  @override
  Future<PushSubscriptionInfo> subscribe(String vapidPublicKey) => throw UnsupportedError('No web push here.');

  @override
  Future<bool> unsubscribe() async => false;

  @override
  Stream<PushTap> get taps => const Stream.empty();
}
