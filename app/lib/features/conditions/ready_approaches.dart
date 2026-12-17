// The end of setup: one link per condition approach that is ready, to its
// preview (audit FSD-9). The Done step says "Nothing changes because of it
// yet", which stays true: the link only opens the preview, and nothing
// starts until the person presses Start there (0015 decision 2;
// research/behaviour/conditions/README.md §7.1-§7.2, the person chooses
// their own adaptations, other-and-model.md [O20], grade A for
// psychotherapy). Pointing to it at the end of setup, rather than leaving it
// to be found in Me, is a design choice (grade C).
//
// Shown only for an approach this build switches on, that the person
// reported, under the "conditions and medicines" consent
// (availableConditionsProvider), and not already chosen. In the family
// build nothing shows: no label, no card, no space (0015 decision 6).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/me_state.dart';
import '../chat_me/widgets/settings_rows.dart';
import '../onboarding/profile_state.dart';
import 'adapts_entry.dart';
import 'approaches_state.dart';
import 'conditions_copy.dart';
import 'conditions_flags.dart';

class ReadyApproaches extends ConsumerWidget {
  const ReadyApproaches({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(approachesProvider).choices;
    final ready = [
      for (final condition in ref.watch(availableConditionsProvider))
        if (!chosen.containsKey(condition)) condition,
    ];
    if (ready.isEmpty) return const SizedBox.shrink();
    final language = ref.watch(settingsProvider.select((s) => s.language));
    return Padding(
      padding: const EdgeInsets.only(top: NouriSpace.x16),
      child: SettingsCard(
        rows: [
          for (final condition in ready)
            SettingsTapRow(
              title: ConditionsCopy.ready(approachOf(condition).name, approachOf(condition).nameRo).of(language),
              trailing: const RowChevron(),
              // Setup ends here as "Start using Nouri" would end it, then
              // the preview opens; the approach is not started.
              onTap: () {
                ref.read(profileProvider.notifier).complete();
                context.go(Routes.adaptsPreview(condition));
              },
            ),
        ],
      ),
    );
  }
}
