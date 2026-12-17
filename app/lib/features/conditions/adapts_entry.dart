// Me › "How Nouri adapts to you": the one way in to the condition
// approaches (0015 decision 2 and criterion 3; research/behaviour/conditions/
// README.md §7.1 "settings at any time" and §7.4). Behaviour evidence: the
// person chooses their own adaptations (conditions/other-and-model.md
// [O20], grade A for psychotherapy) and sees why each one is there ([O24],
// grade C).
//
// Shown only when this build switches on an approach for a condition the
// person reported, with the "conditions and medicines" consent on
// (conditions_flags.dart). In the family build nothing shows: no label, no
// card, no space (0015 decision 6; 0003 part 2.3).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/me_state.dart';
import '../chat_me/widgets/settings_rows.dart';
import 'approaches_state.dart';
import 'conditions_copy.dart';
import 'conditions_flags.dart';

class AdaptsEntry extends ConsumerWidget {
  const AdaptsEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(availableConditionsProvider);
    if (available.isEmpty) return const SizedBox.shrink();
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final active = ref.watch(adaptationProvider).active;
    final subtitle = active.isEmpty
        ? ConditionsCopy.nothingOn
        : ConditionsCopy.onFor([for (final a in active) a.approach.name], [for (final a in active) a.approach.nameRo]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(ConditionsCopy.group.of(language)),
        SettingsCard(
          rows: [
            SettingsTapRow(
              title: ConditionsCopy.title.of(language),
              subtitle: subtitle.of(language),
              trailing: const RowChevron(),
              onTap: () => context.push(Routes.adapts),
            ),
          ],
        ),
      ],
    );
  }
}

/// The approach for [condition] (one of the 11 in [allApproaches]: the flag
/// allows no other).
ConditionApproach approachOf(Condition condition) => approachFor(condition)!;
