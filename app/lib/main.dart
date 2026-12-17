import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart' show FirebaseConfig;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/storage/records.dart';
import 'data/storage/user_data_repository.dart';
import 'data/sync/sync_config.dart';
import 'data/sync/sync_controller.dart';
import 'data/sync/sync_storage.dart';
import 'data/sync/syncing_repository.dart';
import 'platform/notifications/reminder_delivery.dart';
import 'platform/notifications/reminder_notifications.dart';
import 'platform/push/push_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = FirebaseConfig.fromEnvironment();
  if (!config.enabled) {
    // The default build: local-only, exactly as before phase 5.
    runApp(
      ProviderScope(
        overrides: [
          userDataProvider.overrideWithValue(await _openStorage()),
          reminderNotificationsProvider.overrideWithValue(platformNotifications()),
        ],
        child: const NouriApp(),
      ),
    );
    return;
  }
  final (preferences, records) = await _openDevice();
  final storage = preferences == null ? SyncStorage.memory(records) : SyncStorage.device(preferences, records);
  final container = ProviderContainer(
    overrides: [
      firebaseConfigProvider.overrideWithValue(config),
      syncStorageProvider.overrideWithValue(storage),
      reminderNotificationsProvider.overrideWithValue(platformNotifications()),
      userDataProvider.overrideWith(
        (ref) => SyncingUserDataRepository(
          records,
          onWrite: (key) => ref.read(syncControllerProvider.notifier).onLocalWrite(key),
        ),
      ),
    ],
  );
  // Starts sync for a person who is signed in and has it on (app open).
  container.read(syncControllerProvider);
  // Reminders by web push, when the build has a push Worker (NOURI_PUSH_URL); otherwise it does nothing.
  container.read(pushControllerProvider);
  runApp(UncontrolledProviderScope(container: container, child: const NouriApp()));
}

/// The device store (0009, local-first). If the browser refuses storage
/// (some private modes), Nouri still runs, keeping data in memory only.
Future<UserDataRepository> _openStorage() async {
  try {
    return await LocalUserDataRepository.open();
  } on Object catch (error) {
    debugPrint('Nouri: device storage is not available ($error); nothing will be kept after a reload.');
    return MemoryUserDataRepository();
  }
}

/// [_openStorage] for a build with sync: the same device store also keeps the sync metadata and the session, under
/// their own prefixes (data/sync/sync_storage.dart).
Future<(SharedPreferencesWithCache?, UserDataRepository)> _openDevice() async {
  try {
    final preferences = await LocalUserDataRepository.openDevicePreferences();
    return (preferences, LocalUserDataRepository(preferences));
  } on Object catch (error) {
    debugPrint('Nouri: device storage is not available ($error); nothing will be kept after a reload.');
    return (null, MemoryUserDataRepository());
  }
}
