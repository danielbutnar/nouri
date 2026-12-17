// The record format versions this app knows, per key, for the sync policy
// (packages/sync policy.dart: a key without a known version is never
// synced, and a server record newer than this is left alone). Taken from
// each slice's own RecordType, so raising a version there raises it here.
// test/data/sync/record_versions_test.dart fails when a RecordType is added
// without being listed.
import '../../features/account/account_state.dart';
import '../../features/ai/ai_settings.dart';
import '../../features/ai/typed_chat_state.dart';
import '../../features/chat_me/chat_state.dart';
import '../../features/chat_me/eating_check_in_state.dart';
import '../../features/conditions/approaches_state.dart';
import '../../features/chat_me/household_state.dart';
import '../../features/chat_me/me_state.dart';
import '../../features/chat_me/safety_state.dart';
import '../../features/food_prefs/food_prefs_state.dart';
import '../../features/habits/habit_state.dart';
import '../../features/household/household_sync.dart';
import '../../features/household/pending_invite.dart';
import '../../features/onboarding/profile_state.dart';
import '../../features/onboarding/setup_restore.dart';
import '../../features/plan_recipe/plan_state.dart';
import '../../features/reminders/reminders_state.dart';
import '../../features/shop/shop_state.dart';
import '../../features/today_log/day_notes_state.dart';
import '../../features/today_log/today_log_state.dart';
import '../../features/today_log/water_state.dart';
import '../../features/voice/dictation.dart';
import '../../platform/notifications/reminder_delivery.dart';
import '../storage/records.dart';

/// Every record type the app stores.
final List<RecordType<Object?>> appRecordTypes = [
  accountInterestRecord,
  aiSettingsRecord,
  typedChatRecord,
  eatingCheckInRecord,
  numbersHoldRecord,
  approachesRecord,
  chatRecord,
  householdRecord,
  eaterCardsRecord,
  householdOutboxRecord,
  pendingInviteRecord,
  setupRestoreRecord,
  settingsRecord,
  safetyRecord,
  foodPreferencesRecord,
  habitRecord,
  profileRecord,
  planRecord,
  reminderRecord,
  shopRecord,
  dayNotesRecord,
  todayRecord(const []),
  waterRecord,
  dictationHintRecord,
  deliveryRecord,
];

/// `{key: version}` for [appRecordTypes].
final Map<String, int> appRecordVersions = {for (final type in appRecordTypes) type.key: type.version};
