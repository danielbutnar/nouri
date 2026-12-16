import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/storage/records.dart';
import 'data/storage/user_data_repository.dart';
import 'platform/notifications/reminder_delivery.dart';
import 'platform/notifications/reminder_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [
        userDataProvider.overrideWithValue(await _openStorage()),
        reminderNotificationsProvider.overrideWithValue(platformNotifications()),
      ],
      child: const NouriApp(),
    ),
  );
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
