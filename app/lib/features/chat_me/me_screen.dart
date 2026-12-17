import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../../data/sync/sync_config.dart';
import '../../data/sync/sync_controller.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../ai/ai_settings.dart';
import '../account/account_card.dart';
import '../account/account_state.dart';
import '../conditions/adapts_entry.dart';
import '../conditions/approaches_state.dart';
import '../plan_recipe/plan_length_sheet.dart';
import '../plan_recipe/plan_state.dart';
import '../food_prefs/food_copy.dart';
import '../food_prefs/food_prefs_state.dart';
import '../household/household_sync.dart';
import '../household/pending_invite.dart';
import '../onboarding/profile_state.dart';
import '../onboarding/setup_copy.dart';
import '../onboarding/setup_flow.dart';
import '../reminders/reminder_copy.dart';
import '../reminders/reminders_state.dart';
import '../shop/shop_copy.dart';
import 'chat_state.dart';
import 'eating_check_in_state.dart';
import 'household_state.dart';
import 'me_state.dart';
import 'widgets/eating_check_in_actions.dart';
import 'widgets/member_avatar.dart';
import 'widgets/settings_rows.dart';
import 'widgets/sheets.dart';

/// Me: how Nouri talks to you, the defaults you can change, food and
/// health, and your data.
class MeScreen extends StatefulWidget {
  const MeScreen({super.key, this.focusAccount = false});

  /// Opens scrolled to the Account group ([Routes.meAccount]).
  final bool focusAccount;

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  final _account = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.focusAccount) _showAccount();
  }

  @override
  void didUpdateWidget(MeScreen old) {
    super.didUpdateWidget(old);
    if (widget.focusAccount && !old.focusAccount) _showAccount();
  }

  void _showAccount() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final target = _account.currentContext;
    if (target != null && target.mounted) Scrollable.ensureVisible(target);
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: NouriColors.paper,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenHeader(eyebrow: 'Settings and data', title: 'Me'),
            const SizedBox(height: NouriSpace.x16),
            const _ProfileCard(),
            const GroupLabel('How Nouri talks to you'),
            const _TalkCard(),
            const GroupLabel('Defaults you can change'),
            const _DefaultsCard(),
            const GroupLabel('Food and health'),
            const _FoodCard(),
            const AdaptsEntry(),
            GroupLabel('Account', key: _account),
            const AccountCard(),
            // A household invite opened before setup or sign-in (household/pending_invite.dart).
            const PendingInviteNote(),
            const GroupLabel('Data'),
            const _DataCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, NouriSpace.x32),
              child: Text(
                'Nouri is private. Everything stays on this phone until you choose to sync or share.',
                style: NouriText.caption.copyWith(color: NouriColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends ConsumerWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(householdProvider);
    final owner = members.firstWhere((m) => m.role == MemberRole.owner);
    final shared = sharedWith(members);
    final syncing = ref.watch(syncingHereProvider);
    // Signed out but still in a household (review round 2): not "only on this phone".
    final household = syncing ? null : ref.watch(lastHouseholdProvider);
    final where = syncing
        ? 'synced to your account'
        : household != null && !ref.watch(householdSyncProvider.select((v) => v.available))
        ? 'still a member of $household'
        : 'only on this phone';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Row(
          spacing: NouriSpace.x16,
          children: [
            MemberAvatar(member: owner, size: 56),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x2,
                children: [
                  Text(owner.name, style: NouriText.title),
                  Text(
                    shared == 0
                        ? 'Private and free · $where'
                        : 'Private and free · shared with $shared ${shared == 1 ? 'person' : 'people'}',
                    style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _reminderLabels = ['No reminders', '1 a day, at dinner', '2 a day, lunch and dinner', '3 a day, every meal'];

class _TalkCard extends ConsumerWidget {
  const _TalkCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final gates = ref.watch(gatesProvider);
    final reminders = ref.watch(remindersProvider);
    // An approach the person chose can ask for words only (0015; README §4
    // D5). The switch keeps the person's own choice, and says why numbers
    // are hidden now. Never in the family build: no approach is active there.
    final wordsOnly =
        settings.numbers && !ref.watch(numbersShownProvider) && ref.watch(adaptationProvider).active.isNotEmpty;
    // The 4.4 kind check-in hides numbers until the person brings them back
    // from the chat (round 3, finding F).
    final checkInOpen = ref.watch(eatingCheckInProvider.select((c) => c.open));
    final checkIn = settings.numbers && checkInOpen;
    return SettingsCard(
      rows: [
        if (gates.numbersAllowed)
          SettingsSwitchRow(
            title: 'Numbers',
            subtitle: checkIn
                ? 'Hidden for now, after what you wrote in the chat'
                : wordsOnly
                ? 'Words only for now, as set in How Nouri adapts to you'
                : 'kcal and protein as ranges, one tap down',
            value: settings.numbers,
            onTap: controller.toggleNumbers,
          )
        else
          // Kept off by a protection (0002 #3, 0003 part 4.1): a statement,
          // not a switch that does nothing.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NouriSpace.x2,
              children: [
                Text('Numbers: off', style: NouriText.bodyStrong),
                Text(
                  numbersLockReason(gates.numbersLocks),
                  style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                ),
              ],
            ),
          ),
        // The way back from the check-in, whatever day it is and whatever
        // opened it (round-3 review, F): the chat's card is only today's.
        if (checkInOpen)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: NouriSpace.x12),
            child: EatingCheckInActions(lang: 'en'),
          ),
        SettingsBlockRow(
          title: 'Language',
          note: const SettingsNote('Dish names stay Romanian'),
          child: NouriSegmented(
            segments: const [(Language.romanian, 'Română'), (Language.english, 'English')],
            selected: settings.language,
            onChanged: (language) {
              controller.setLanguage(language);
              ref
                  .read(toastProvider.notifier)
                  .show(
                    language == Language.romanian
                        ? 'Română: the tab bar switches now. The rest of the app is still in English.'
                        : 'English',
                  );
            },
          ),
        ),
        SettingsBlockRow(
          title: 'Form of address',
          note: Text(
            settings.address == Address.informal ? '„Ce ai mâncat azi?”' : '„Ce ați mâncat astăzi?”',
            style: NouriText.quote.copyWith(color: NouriColors.textSecondary),
          ),
          child: NouriSegmented(
            segments: const [(Address.informal, 'tu'), (Address.formal, 'dumneavoastră')],
            selected: settings.address,
            onChanged: controller.setAddress,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
          child: Row(
            spacing: NouriSpace.x12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x2,
                  children: [
                    Text('Reminders', style: NouriText.bodyStrong),
                    Text(
                      gates.maxReminders < maxReminders
                          ? '${_reminderLabels[reminders]} · one a day at most ${reminderCapReason(gates.numbersLocks)}'
                          : _reminderLabels[reminders],
                      style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                    ),
                  ],
                ),
              ),
              NouriStepper(
                value: '$reminders',
                decrementLabel: 'Fewer reminders',
                incrementLabel: 'More reminders',
                onDecrement: reminders > 0 ? () => controller.setReminders(reminders - 1) : null,
                onIncrement: reminders < gates.maxReminders ? () => controller.setReminders(reminders + 1) : null,
              ),
            ],
          ),
        ),
        SettingsTapRow(
          title: 'Take a break',
          subtitle: 'No reminders or check-ins for a while',
          trailing: const RowChevron(),
          onTap: () => showNouriSheet(context, const BreakSheet()),
        ),
        SettingsTapRow(
          title: 'Reminder times and pauses',
          subtitle: nextReminderLine(
            schedule: ref.watch(reminderScheduleProvider),
            now: ref.read(clockProvider)(),
            perDay: reminders,
          ),
          trailing: const RowChevron(),
          onTap: () => context.push(Routes.reminders),
        ),
        // Only where typed chat exists (review finding 9/18): the helper
        // reads nothing else.
        if (ref.watch(chatTypingProvider))
          SettingsTapRow(
            title: 'AI helper',
            subtitle: ref.watch(aiActiveProvider)
                ? 'On: reads your chat messages'
                : 'Off: Nouri reads messages on your phone',
            trailing: const RowChevron(),
            onTap: () => context.push(Routes.aiHelper),
          ),
      ],
    );
  }
}

const _bowlNames = {'small': 'Small', 'usual': 'Usual', 'large': 'Large'};

class _DefaultsCard extends ConsumerWidget {
  const _DefaultsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final planLength = ref.watch(planSettingsProvider.select((s) => s.length));
    final bowls = ref.watch(repositoryProvider).bowls;
    final members = ref.watch(householdProvider);
    final names = [for (final m in members) m.name];
    return SettingsCard(
      rows: [
        SettingsTapRow(
          title: 'Plan length',
          subtitle: '$planLength days, first $fixedDays fixed',
          trailing: Text('Change', style: NouriText.label.inButton.copyWith(color: NouriColors.paprika)),
          onTap: () => showNouriSheet(context, const PlanLengthSheet()),
        ),
        SettingsTapRow(
          title: 'Stores',
          subtitle: '${storeName(settings.store)} is the default · ${storeCount(settings.stores.length)}',
          trailing: const RowChevron(),
          onTap: () => context.push(Routes.stores),
        ),
        SettingsBlockRow(
          title: 'Your usual bowl',
          note: SettingsNote(settings.bowlLearned ? 'Learned from photos' : 'Your first photo sets it'),
          child: NouriSegmented(
            segments: [for (final bowl in bowls) (bowl.id, _bowlNames[bowl.id] ?? bowl.id)],
            selected: settings.usualBowl,
            onChanged: controller.setUsualBowl,
          ),
        ),
        SettingsTapRow(
          title: 'Household',
          subtitle: cooksForOthers(members)
              ? '${_nameList(names)} · pot portions'
              : ref.watch(firebaseConfigProvider.select((c) => c.enabled))
              // A build with accounts invites from the household screen (review round 1), once signed in (review
              // round 4: signed out, that screen only sends the person back to Me).
              ? (ref.watch(accountStatusProvider) is SignedIn
                    ? 'Just you · invite others from here'
                    : 'Just you · sign in to invite others')
              : 'Just you · inviting others comes with sync',
          trailing: const RowChevron(),
          onTap: () => context.push(Routes.household),
        ),
      ],
    );
  }
}

/// "You, Ana and Mihai".
String _nameList(List<String> names) =>
    names.length < 2 ? names.join() : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';

class _FoodCard extends ConsumerWidget {
  const _FoodCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(foodPreferencesProvider);
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final profile = ref.watch(profileProvider);
    final consented = profile.consent.conditionsAndMedicines;
    return SettingsCard(
      rows: [
        SettingsTapRow(
          title: 'Your answers',
          subtitle: 'What you told Nouri at setup. Change any of it',
          trailing: const RowChevron(),
          onTap: () => context.push(Routes.answers),
        ),
        SettingsTapRow(
          title: 'Food preferences',
          subtitle: preferencesSummary(preferences),
          trailing: const RowChevron(),
          onTap: () => context.push(Routes.food),
        ),
        SettingsTapRow(
          title: 'Avoid list',
          subtitle: avoidSummary(taxonomy, preferences),
          trailing: const RowChevron(),
          onTap: () => context.push(Routes.foodAvoid),
        ),
        SettingsTapRow(
          title: 'Medicines',
          subtitle: !consented
              ? 'Not kept. Allow it under Your answers'
              : profile.noMedicines
              ? 'None'
              : profile.medicines.isEmpty
              ? 'None added'
              : '${profile.medicines.length} added · ${profile.medicines.join(', ')}',
          trailing: const RowChevron(),
          onTap: () => context.push(
            consented
                ? Routes.setup(SetupStep.medicines, editing: true)
                : Routes.setup(SetupStep.consent, editing: true),
          ),
        ),
      ],
    );
  }
}

class _DataCard extends ConsumerWidget {
  const _DataCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncing = ref.watch(syncingHereProvider);
    final elsewhere = dataElsewhere(ref);
    return SettingsCard(
      rows: [
        // No Garmin connection exists yet: a plain statement, not a switch
        // that changes nothing (audit M4). Connecting will ask consent for
        // exactly what is read (0003 part 6).
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: NouriSpace.x2,
            children: [
              Text('Garmin: not connected', style: NouriText.bodyStrong),
              Text(
                'Connecting comes later and will ask first. Nothing is read now.',
                style: NouriText.caption.copyWith(color: NouriColors.textMuted),
              ),
            ],
          ),
        ),
        SettingsTapRow(
          title: 'Export my data',
          subtitle: 'A file you can read and keep, your backup',
          trailing: const NouriIcon(NouriIcons.download, size: 18, strokeWidth: 1.8, color: NouriColors.textMuted),
          onTap: () => showNouriSheet(context, const ExportSheet()),
        ),
        SettingsTapRow(
          title: syncing ? 'Delete all my data' : 'Delete all my data on this phone',
          subtitle: syncing ? 'Here, in your account and on your other devices' : dataElsewhereSubtitle(elsewhere),
          titleColor: NouriColors.paprikaText,
          trailing: const RowChevron(color: NouriColors.paprikaText),
          onTap: () => showNouriSheet(context, const DeleteSheet()),
        ),
      ],
    );
  }
}
