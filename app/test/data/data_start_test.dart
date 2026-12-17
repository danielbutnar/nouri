// The family build's start while its data files load or fail (phase 3
// review findings 10 and 11): Today works once a slow data bundle arrives,
// also on a device that delivers reminder notifications (Android, iOS,
// macOS, Windows, Linux), where the reminders read today's log before the
// catalogue exists; the emergency screen holds whatever the data state
// (0003 part 2); a data file that cannot be read offers "Try again", and
// Export and Delete stay reachable (0003 part 6).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/catalog.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/emergency_screen.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/chat_me/widgets/sheets.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/platform/notifications/reminder_delivery.dart';
import 'package:nouri/platform/notifications/reminder_notifications.dart';
import 'package:nouri/router.dart';

import '../support/pump.dart' show phone;
import '../support/seed.dart';

/// A device that delivers reminders (as on Android or the desktops).
class _DeliveringNotifications implements ReminderNotifications {
  final scheduled = <Reminder, String>{};

  @override
  bool get delivers => true;

  @override
  bool get schedulesAhead => true;

  @override
  Future<void> initialize({
    required void Function(NotificationAnswer answer) onAnswer,
    VoidCallback? onStoredAnswers,
  }) async {}

  @override
  Future<List<NotificationAnswer>> takeBackgroundAnswers() async => const [];

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool?> isAllowed() async => true;

  @override
  Future<bool> openSettings() async => true;

  @override
  Future<void> schedule(Reminder reminder, String message) async => scheduled[reminder] = message;

  @override
  Future<void> cancel(Reminder reminder) async => scheduled.remove(reminder);

  @override
  Future<void> cancelAllExcept(Iterable<Reminder> keep) async {
    final ids = {for (final r in keep) notificationId(r)};
    scheduled.removeWhere((r, _) => !ids.contains(notificationId(r)));
  }
}

/// The app's data files, held back until [release]; or failing until
/// [heal]. Each load is counted.
class _GatedBundle extends CachingAssetBundle {
  _GatedBundle({this.failing = false});

  final _gate = Completer<void>();
  bool failing;
  int loads = 0;

  void release() => _gate.complete();

  @override
  Future<ByteData> load(String key) async {
    loads++;
    if (failing) throw FlutterError('Unable to load asset: $key');
    await _gate.future;
    return rootBundle.load(key);
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required MemoryUserDataRepository store,
  required AssetBundle bundle,
  String location = Routes.today,
  ReminderNotifications? notifications,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...testOverrides(store: store, demo: false),
        dataAssetBundleProvider.overrideWithValue(bundle),
        if (notifications != null) reminderNotificationsProvider.overrideWithValue(notifications),
      ],
      child: NouriApp(initialLocation: location),
    ),
  );
  await _frames(tester);
}

/// Lets the loading spinner and the plan's slices run (they never settle).
Future<void> _frames(WidgetTester tester, [int count = 20]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(NouriApp)), listen: false);

void main() {
  group('finding 10: Today after a slow start', () {
    testWidgets('a delivering device and a slow data bundle: Today works once the data is in', (tester) async {
      final device = _DeliveringNotifications();
      final bundle = _GatedBundle();
      await _pump(tester, store: demoStore(), bundle: bundle, notifications: device);
      // The reminders started before the catalogue: they read today's log.
      expect(find.text('Getting your recipes ready'), findsOneWidget);
      bundle.release();
      await _frames(tester, 40);
      expect(tester.takeException(), isNull);
      final app = _container(tester);
      // Today's stored log (the demo breakfast) is read, not an error.
      expect(app.read(todayProvider).breakfast, isNotNull);
      expect(find.textContaining('Getting your recipes ready'), findsNothing);
      // The reminders were handed to the device from today's log.
      expect(device.scheduled, isNotEmpty);
    });

    test("today's log is read without the catalogue", () {
      final container = ProviderContainer(
        overrides: [
          ...testOverrides(store: demoStore(), demo: false),
          dataAssetBundleProvider.overrideWithValue(_GatedBundle()),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(todayProvider).breakfast, isNotNull);
    });
  });

  group('finding 11: emergency, retry, export and delete whatever the data state', () {
    testWidgets('a stored hold and a failing data bundle still show the emergency screen', (tester) async {
      await _pump(tester, store: emergencyStore(), bundle: _GatedBundle(failing: true));
      expect(find.byType(EmergencyScreen), findsOneWidget);
      expect(find.textContaining('Nouri could not read'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a stored hold while the data is still loading shows the emergency screen', (tester) async {
      await _pump(tester, store: emergencyStore(), bundle: _GatedBundle());
      expect(find.byType(EmergencyScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a hold set while the data cannot be read opens the emergency screen', (tester) async {
      await _pump(tester, store: demoStore(), bundle: _GatedBundle(failing: true));
      expect(find.textContaining('Nouri could not read'), findsOneWidget);
      _container(tester).read(safetyProvider.notifier).hold(chestPainStop);
      await _frames(tester, 5);
      expect(find.byType(EmergencyScreen), findsOneWidget);
    });

    testWidgets('"Try again" reads the data files again and opens the app', (tester) async {
      final bundle = _GatedBundle(failing: true)..release();
      await _pump(tester, store: demoStore(), bundle: bundle);
      expect(find.textContaining('Nouri could not read'), findsOneWidget);
      final before = bundle.loads;
      bundle.failing = false;
      await tester.tap(find.text('Try again'));
      await _frames(tester, 40);
      expect(bundle.loads, greaterThan(before));
      expect(find.textContaining('Nouri could not read'), findsNothing);
      expect(_container(tester).read(appDataProvider).hasValue, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Export and Delete stay reachable when the data cannot be read', (tester) async {
      final store = demoStore();
      await _pump(tester, store: store, bundle: _GatedBundle(failing: true));
      await tester.tap(find.text('Export my data'));
      await _frames(tester, 5);
      expect(find.byType(ExportSheet), findsOneWidget);
      expect(find.text('Copy all as text'), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await _frames(tester, 5);
      expect(find.byType(ExportSheet), findsNothing);

      await tester.tap(find.text('Delete all my data on this phone'));
      await _frames(tester, 5);
      expect(find.byType(DeleteSheet), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await _frames(tester, 5);
      expect(store.documents, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the failure screen in Romanian', (tester) async {
      final store = storeWith(
        (records) => records.save(settingsRecord, demoSettings().copyWith(language: Language.romanian)),
      );
      await _pump(tester, store: store, bundle: _GatedBundle(failing: true));
      // The same sentence as in English (review finding 5): it names "Try
      // again", the button under it, before closing the app.
      expect(
        find.text(
          'Nouri nu a putut citi rețetele și datele despre alimente. Încearcă din nou sau închide aplicația și '
          'deschide-o din nou; nimic din ce e al tău nu s-a pierdut.',
        ),
        findsOneWidget,
      );
      expect(find.text('Încearcă din nou'), findsOneWidget);
      expect(find.text('Exportă datele mele'), findsOneWidget);
      expect(find.text('Șterge toate datele mele'), findsOneWidget);
    });

    testWidgets('the failure screen in English', (tester) async {
      await _pump(tester, store: demoStore(), bundle: _GatedBundle(failing: true));
      expect(
        find.text(
          'Nouri could not read its recipes and food data. Try again, or close the app and open it again; '
          'nothing of yours is lost.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  // Review finding 4: the router is not shown on the failure screen, so its
  // back button dispatcher does not listen; the system back (Android) with a
  // sheet open used to leave the app (SystemNavigator.pop) with the sheet
  // still open.
  group('finding 4: the system back on the failure screen', () {
    testWidgets('closes the Export and the Delete sheet, not the app', (tester) async {
      final pops = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') pops.add(call);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      final store = demoStore();
      await _pump(tester, store: store, bundle: _GatedBundle(failing: true));

      for (final (button, sheet) in [
        ('Export my data', find.byType(ExportSheet)),
        ('Delete all my data on this phone', find.byType(DeleteSheet)),
      ]) {
        await tester.tap(find.text(button));
        await _frames(tester, 5);
        expect(sheet, findsOneWidget, reason: button);
        await tester.binding.handlePopRoute();
        await _frames(tester, 5);
        expect(sheet, findsNothing, reason: button);
        expect(pops, isEmpty, reason: '$button: the back closed the sheet and did not leave the app');
        expect(find.textContaining('Nouri could not read'), findsOneWidget);
      }
      // Closing the Delete sheet by back deleted nothing.
      expect(store.documents, isNotEmpty);

      // With no sheet open, back leaves the app as on any first screen.
      await tester.binding.handlePopRoute();
      await _frames(tester, 2);
      expect(pops, hasLength(1));
      expect(tester.takeException(), isNull);
    });

    // The Android build targets SDK 36, where the back is predictive by
    // default: the engine takes the back only once the framework says it can
    // handle one (SystemNavigator.setFrameworkHandlesBack), and then sends a
    // back gesture (startBackGesture, commitBackGesture), not popRoute.
    testWidgets('the predictive back gesture closes an open sheet too', (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final store = demoStore();
      await _pump(tester, store: store, bundle: _GatedBundle(failing: true));
      bool? handlesBack() =>
          calls
                  .lastWhere(
                    (c) => c.method == 'SystemNavigator.setFrameworkHandlesBack',
                    orElse: () => const MethodCall('none', false),
                  )
                  .arguments
              as bool?;

      for (final (button, sheet) in [
        ('Export my data', find.byType(ExportSheet)),
        ('Delete all my data on this phone', find.byType(DeleteSheet)),
      ]) {
        await tester.tap(find.text(button));
        await _frames(tester, 5);
        expect(sheet, findsOneWidget, reason: button);
        // The engine is told the app takes this back, so the system does not close it.
        expect(handlesBack(), isTrue, reason: button);
        await _backGesture(tester, 'startBackGesture', const {
          'touchOffset': [5.0, 300.0],
          'progress': 0.0,
          'swipeEdge': 0,
        });
        await _backGesture(tester, 'commitBackGesture');
        await _frames(tester, 5);
        expect(sheet, findsNothing, reason: button);
        expect(calls.where((c) => c.method == 'SystemNavigator.pop'), isEmpty, reason: button);
        // With the sheet closed the system takes the back again.
        expect(handlesBack(), isFalse, reason: button);
      }
      expect(store.documents, isNotEmpty);
      expect(tester.takeException(), isNull);
    });
  });
}

/// A back gesture message from the engine (flutter/backgesture).
Future<void> _backGesture(WidgetTester tester, String method, [Object? arguments]) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.backGesture.name,
    SystemChannels.backGesture.codec.encodeMethodCall(MethodCall(method, arguments)),
    (_) {},
  );
}
