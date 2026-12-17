// Reminders on this phone by web push (0012 "Delivery"; docs/design/
// push-worker.md section 11). Off unless the build sets NOURI_PUSH_URL and
// NOURI_VAPID_PUBLIC_KEY and has sign-in (NOURI_FIREBASE): the default build
// reads nothing here, registers no service worker and sends nothing.
//
// When on for this device, it keeps the Worker in step with the engine
// (push_settings.dart): settings on every change (debounced) and on app open
// at most once a day; a skip when the day is counted, when a meal is logged,
// and on "Not today". Taps on a notification come back from web/push-sw.js
// and open Today, the add sheet, or record "Not today".
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';
import '../../data/sync/sync_config.dart';
import '../../data/sync/sync_storage.dart';
import '../../design/design.dart';
import '../../features/account/account_state.dart';
import '../../features/account/firebase_auth_repository.dart';
import '../../features/reminders/reminders_state.dart';
import '../../features/today_log/today_log_state.dart';
import '../../router.dart';
import 'push_api.dart';
import 'push_browser.dart';
import 'push_client.dart';
import 'push_config.dart';
import 'push_settings.dart';

/// The browser's push side. Tests override it.
final pushBrowserProvider = Provider<PushBrowser>((ref) => platformPushBrowser());

/// The Worker's routes for the signed-in person, or null when the build has no push Worker or no sign-in. Tests
/// override it.
final pushApiProvider = Provider<PushApi?>((ref) {
  final config = ref.watch(pushConfigProvider);
  if (!config.enabled || !ref.watch(firebaseConfigProvider).enabled) return null;
  final auth = ref.watch(authRepositoryProvider);
  if (auth is! FirebaseAuthRepository) return null;
  final api = PushApi(baseUrl: config.url, idToken: () => auth.client.idToken());
  ref.onDispose(api.close);
  return api;
});

/// How long after a change the settings go out (several taps in a row make one call).
final pushDebounceProvider = Provider<Duration>((ref) => const Duration(seconds: 2));

/// What the Reminders screen shows about push on this device.
@immutable
class PushState {
  const PushState({
    this.available = false,
    this.supported = false,
    this.needsInstall = false,
    this.signedIn = false,
    this.on = false,
    this.busy = false,
    this.problem,
  });

  /// The build has a push Worker and sign-in.
  final bool available;

  /// This browser can do web push.
  final bool supported;

  /// An iPhone or iPad outside the Home Screen app.
  final bool needsInstall;
  final bool signedIn;

  /// This device gets reminders by push.
  final bool on;
  final bool busy;

  /// The last attempt's outcome when it did not work.
  final PushEnableResult? problem;

  /// Whether the Reminders screen offers anything about push here.
  bool get offered => available && (supported || needsInstall);

  PushState copyWith({bool? on, bool? busy, PushEnableResult? problem, bool clearProblem = false, bool? signedIn}) =>
      PushState(
        available: available,
        supported: supported,
        needsInstall: needsInstall,
        signedIn: signedIn ?? this.signedIn,
        on: on ?? this.on,
        busy: busy ?? this.busy,
        problem: clearProblem ? null : (problem ?? this.problem),
      );

  @override
  bool operator ==(Object other) =>
      other is PushState &&
      other.available == available &&
      other.supported == supported &&
      other.needsInstall == needsInstall &&
      other.signedIn == signedIn &&
      other.on == on &&
      other.busy == busy &&
      other.problem == problem;

  @override
  int get hashCode => Object.hash(available, supported, needsInstall, signedIn, on, busy, problem);
}

/// Where a tap on a notification asks the app to go (app.dart listens). [seq] makes each tap a change.
typedef PushNavigation = ({String location, int seq});

final pushNavigationProvider = NotifierProvider<PushNavigationNotifier, PushNavigation?>(PushNavigationNotifier.new);

class PushNavigationNotifier extends Notifier<PushNavigation?> {
  @override
  PushNavigation? build() => null;

  void go(String location) => state = (location: location, seq: (state?.seq ?? 0) + 1);
}

/// "Delete all my data" and account deletion call this first (F1's pre-deletion hook,
/// `SyncAccount.deleteEverything(beforeDelete:)`): null in a build without push.
final pushBeforeDeleteProvider = Provider<Future<void> Function()?>((ref) {
  if (ref.watch(pushApiProvider) == null) return null;
  return () => ref.read(pushControllerProvider.notifier).deleteEverything();
});

final pushControllerProvider = NotifierProvider<PushController, PushState>(PushController.new);

class PushController extends Notifier<PushState> {
  PushClient? _client;
  Timer? _debounce;
  AppLifecycleListener? _lifecycle;

  @override
  PushState build() {
    final api = ref.watch(pushApiProvider);
    if (api == null) return const PushState();
    final config = ref.watch(pushConfigProvider);
    final browser = ref.watch(pushBrowserProvider);
    final storage = ref.watch(syncStorageProvider);
    final client = _client = PushClient(
      api: api,
      browser: browser,
      vapidPublicKey: config.vapidPublicKey,
      store: JsonPushStore(
        readText: () => storage.readAccount('push'),
        writeText: (value) => storage.writeAccount('push', value),
      ),
    );
    final status = ref.read(accountStatusProvider);
    final uid = status is SignedIn ? status.uid : null;
    ref.listen(accountStatusProvider, (previous, next) {
      if (previous is SignedIn && (next is! SignedIn || next.uid != previous.uid)) {
        if (client.deviceFor(previous.uid) != null) unawaited(client.signedOut());
      }
      final now = next is SignedIn ? next.uid : null;
      state = state.copyWith(signedIn: now != null, on: now != null && client.deviceFor(now) != null);
    });
    ref.listen(reminderScheduleProvider, (_, _) => _schedule());
    ref.listen(todayProvider.select(_mealsLogged), (_, _) => _schedule());
    final taps = browser.taps.listen(_onTap);
    _lifecycle = AppLifecycleListener(onResume: _schedule, onShow: _schedule);
    ref.onDispose(() {
      taps.cancel();
      _debounce?.cancel();
      _lifecycle?.dispose();
    });
    final on = uid != null && client.deviceFor(uid) != null;
    // App open: the daily settings refresh, and any skip still to send.
    if (on) scheduleMicrotask(() => unawaited(refresh()));
    return PushState(
      available: true,
      supported: browser.supported,
      needsInstall: browser.needsHomeScreen && !browser.standalone,
      signedIn: uid != null,
      on: on,
    );
  }

  static Set<CaptureSlot> _mealsLogged(TodayState day) => {
    if (day.breakfast != null) CaptureSlot.breakfast,
    if (day.lunch != null) CaptureSlot.lunch,
    if (day.dinner != null) CaptureSlot.dinner,
  };

  String? get _uid => switch (ref.read(accountStatusProvider)) {
    final SignedIn s => s.uid,
    _ => null,
  };

  DateTime get _today => calendarDate(ref.read(clockProvider)());

  Map<String, Object?> _settings() => pushSettingsFor(
    ref.read(reminderScheduleProvider),
    today: _today,
    timeZone: ref.read(pushBrowserProvider).timeZone,
  );

  Set<String> _skips() {
    final schedule = ref.read(reminderScheduleProvider);
    final today = _today;
    return pushSkipsFor(
      counted: schedule.state.counted(today),
      mealsLogged: _mealsLogged(ref.read(todayProvider)),
      notToday: schedule.state.notToday.contains(today),
    );
  }

  void _schedule() {
    if (!state.on) return;
    _debounce?.cancel();
    _debounce = Timer(ref.read(pushDebounceProvider), () => unawaited(refresh()));
  }

  /// Sends what changed (settings, skips) now.
  Future<void> refresh() async {
    final client = _client;
    final uid = _uid;
    if (client == null || uid == null || !state.on) return;
    final still = await client.refresh(
      uid: uid,
      settings: _settings(),
      skips: _skips(),
      today: isoDate(_today),
      held: pushHeld(ref.read(reminderScheduleProvider)),
    );
    if (!still && ref.mounted) state = state.copyWith(on: false);
  }

  /// "Get reminders on this phone" (a tap): the permission request happens here and nowhere else.
  Future<PushEnableResult> enable() async {
    final client = _client;
    final uid = _uid;
    if (client == null || uid == null) return PushEnableResult.failed;
    state = state.copyWith(busy: true, clearProblem: true);
    PushEnableResult result;
    try {
      result = await client.enable(uid: uid, settings: _settings(), today: isoDate(_today));
    } on Object {
      // Never left "Turning on…" (review round 2).
      result = PushEnableResult.failed;
    }
    if (!ref.mounted) return result;
    state = state.copyWith(
      busy: false,
      on: result == PushEnableResult.on,
      problem: result == PushEnableResult.on ? null : result,
    );
    if (result == PushEnableResult.on) await refresh();
    return result;
  }

  /// Reminders off on this device. False when the Worker could not be reached (nothing changed).
  Future<bool> disable() async {
    final client = _client;
    final uid = _uid;
    if (client == null || uid == null) return true;
    state = state.copyWith(busy: true, clearProblem: true);
    bool done;
    try {
      done = await client.disable(uid: uid);
    } on Object {
      done = false;
    }
    if (!ref.mounted) return done;
    state = state.copyWith(busy: false, on: !done && state.on);
    return done;
  }

  /// Everything the Worker holds for the person, before a deletion. Throws when the Worker cannot be reached.
  Future<void> deleteEverything() async {
    final client = _client;
    if (client == null || _uid == null) return;
    await client.deleteEverything();
    if (ref.mounted) state = state.copyWith(on: false);
  }

  /// "Delete all my data" while syncing (everywhere): true when it may go ahead (nothing on the Worker, or it was
  /// deleted there first, on every device).
  Future<bool> beforeDeleteAll() async {
    try {
      await deleteEverything();
      return true;
    } on Object {
      return false;
    }
  }

  /// "Delete all my data" on this phone only: this device leaves the Worker (best effort), never the person's other
  /// devices. False when the Worker could not be told; the delete goes ahead anyway (review round 2).
  Future<bool> beforeDeleteHere() async {
    final client = _client;
    final uid = _uid;
    if (client == null || uid == null) return true;
    bool told;
    try {
      told = await client.forgetThisDevice(uid: uid);
    } on Object {
      told = false;
    }
    if (ref.mounted) state = state.copyWith(on: false);
    return told;
  }

  void _onTap(PushTap tap) {
    final today = isoDate(_today);
    switch (tap.action) {
      case 'add':
        ref.read(reminderRecordProvider.notifier).answer();
        ref.read(pushNavigationProvider.notifier).go(Routes.add(Routes.today));
      case 'not-today':
        if (tap.date == today) {
          ref.read(reminderRecordProvider.notifier).notToday();
          ref
              .read(toastProvider.notifier)
              .show('Logged as a rest day. No prompts until tomorrow.', bottom: ToastOffset.today);
        }
        ref.read(pushNavigationProvider.notifier).go(Routes.today);
      default:
        ref.read(pushNavigationProvider.notifier).go(Routes.today);
    }
  }
}
