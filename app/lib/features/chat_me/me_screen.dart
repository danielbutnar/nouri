import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../plan_recipe/plan_length_sheet.dart';
import '../plan_recipe/plan_state.dart';
import 'household_state.dart';
import 'me_state.dart';
import 'widgets/member_avatar.dart';
import 'widgets/settings_rows.dart';
import 'widgets/sheets.dart';

/// Me: how Nouri talks to you, the defaults you can change, food and
/// health, and your data.
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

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
            const GroupLabel('Data'),
            const _DataCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, NouriSpace.x32),
              child: Text(
                'Nouri is private. Only your household sees what you choose to share.',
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
                    'Private and free · shared with $shared ${shared == 1 ? 'person' : 'people'}',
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
    return SettingsCard(
      rows: [
        SettingsSwitchRow(
          title: 'Numbers',
          subtitle: 'kcal and protein as ranges, one tap down',
          value: settings.numbers,
          onTap: controller.toggleNumbers,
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
                        ? 'Română: the tab bar switches now. Full translation in the app.'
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
                      _reminderLabels[settings.reminders],
                      style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                    ),
                  ],
                ),
              ),
              NouriStepper(
                value: '${settings.reminders}',
                decrementLabel: 'Fewer reminders',
                incrementLabel: 'More reminders',
                onDecrement: settings.reminders > 0 ? controller.fewerReminders : null,
                onIncrement: settings.reminders < maxReminders ? controller.moreReminders : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

const _storeNames = {Store.lidl: 'Lidl', Store.kaufland: 'Kaufland', Store.auchan: 'Auchan'};
const _bowlNames = {'small': 'Small', 'usual': 'Usual', 'large': 'Large'};

class _DefaultsCard extends ConsumerWidget {
  const _DefaultsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final planLength = ref.watch(planSettingsProvider.select((s) => s.length));
    final bowls = ref.watch(repositoryProvider).bowls;
    final names = [for (final m in ref.watch(householdProvider)) m.name];
    return SettingsCard(
      rows: [
        SettingsTapRow(
          title: 'Plan length',
          subtitle: '$planLength days, first $fixedDays fixed',
          trailing: Text('Change', style: NouriText.label.inButton.copyWith(color: NouriColors.paprika)),
          onTap: () => showNouriSheet(context, const PlanLengthSheet()),
        ),
        SettingsBlockRow(
          title: 'Store for prices',
          note: const SettingsNote('Used by the shopping list'),
          child: NouriSegmented(
            segments: [for (final store in Store.values) (store, _storeNames[store]!)],
            selected: settings.store,
            onChanged: controller.setStore,
          ),
        ),
        SettingsBlockRow(
          title: 'Your usual bowl',
          note: const SettingsNote('Learned from photos'),
          child: NouriSegmented(
            segments: [for (final bowl in bowls) (bowl.id, _bowlNames[bowl.id] ?? bowl.id)],
            selected: settings.usualBowl,
            onChanged: controller.setUsualBowl,
          ),
        ),
        SettingsTapRow(
          title: 'Household',
          subtitle: '${_nameList(names)} · pot portions',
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

class _FoodCard extends ConsumerStatefulWidget {
  const _FoodCard();

  @override
  ConsumerState<_FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends ConsumerState<_FoodCard> {
  bool _medicinesOpen = false;

  @override
  Widget build(BuildContext context) {
    final avoid = ref.watch(settingsProvider.select((s) => s.avoid));
    final controller = ref.read(settingsProvider.notifier);
    return SettingsCard(
      rows: [
        SettingsBlockRow(
          title: 'Dislikes',
          note: const SettingsNote('Tap to avoid or allow'),
          child: Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final dislike in dislikes)
                NouriChoiceChip(
                  label: dislike.label,
                  tone: ChipTone.paprika,
                  selected: avoid.contains(dislike.id),
                  onTap: () => controller.toggleAvoid(dislike.id),
                ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsTapRow(
              title: 'Medicines',
              subtitle: '1 added · Vitamina D3',
              trailing: RowChevron(turns: _medicinesOpen ? 0.25 : 0),
              onTap: () => setState(() => _medicinesOpen = !_medicinesOpen),
            ),
            if (_medicinesOpen)
              Padding(
                padding: const EdgeInsets.only(bottom: NouriSpace.x16),
                child: Text(
                  'Vitamina D3, 1 capsule with breakfast. Nouri reminds you with your breakfast prompt and never suggests doses.',
                  style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DataCard extends ConsumerWidget {
  const _DataCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garmin = ref.watch(settingsProvider.select((s) => s.garmin));
    final toast = ref.read(toastProvider.notifier);
    return SettingsCard(
      rows: [
        SettingsSwitchRow(
          title: 'Garmin',
          subtitle: 'Steps and activity on Today',
          value: garmin,
          onTap: ref.read(settingsProvider.notifier).toggleGarmin,
        ),
        SettingsTapRow(
          title: 'Export my data',
          trailing: const NouriIcon(NouriIcons.download, size: 18, strokeWidth: 1.8, color: NouriColors.textMuted),
          onTap: () => toast.show('Export ready: nouri-date.json, 84 KB'),
        ),
        SettingsTapRow(
          title: 'Delete all my data on this phone',
          subtitle: 'Kept only here; nothing is stored anywhere else',
          titleColor: NouriColors.paprikaText,
          trailing: const RowChevron(color: NouriColors.paprikaText),
          onTap: () => showNouriSheet(context, const DeleteSheet()),
        ),
      ],
    );
  }
}
