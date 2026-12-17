// The one-tap caffeine medicine question (research/behaviour/habits.md
// "Goal structure" step 1): "Do you take clozapine, lithium, theophylline
// or an MAO inhibitor?". Only the answer is kept, never a medicine name.
//
// The answer is Art. 9 medicine data, so it is asked only under the
// "conditions and medicines" consent (0003 part 6; phase 8 safety review):
// without it, Nouri first asks for the consent, with what switching it off
// later does, and stores nothing until the person says yes. Until then the
// plan waits (CutDownForm.waitsForDoctor), which is the protective default.
//
// Used in caffeine setup and on the card when a goal restarted from
// maintenance asks again.
import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/design.dart';
import '../onboarding/profile_state.dart';
import 'cut_down_copy.dart';
import 'cut_down_state.dart';

class CaffeineMedicineQuestion extends ConsumerWidget {
  const CaffeineMedicineQuestion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consented = ref.watch(profileProvider.select((p) => p.consent.conditionsAndMedicines));
    final answer = ref.watch(cutDownProvider.select((r) => r.medicineAnswer));
    final controller = ref.read(cutDownProvider.notifier);
    final secondary = NouriText.body.copyWith(color: NouriColors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x12,
      children: [
        Text(medicineQuestion, style: secondary),
        if (!consented) ...[
          const NouriNote(text: medicineConsentLine),
          NouriButton(
            label: medicineConsentLabel,
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () {
              final profile = ref.read(profileProvider);
              ref
                  .read(profileProvider.notifier)
                  .save(profile.copyWith(consent: profile.consent.copyWith(conditionsAndMedicines: true)));
            },
          ),
        ] else ...[
          for (final a in CaffeineMedicineAnswer.values)
            NouriChoiceChip(
              label: medicineAnswerLabel(a),
              selected: answer == a,
              onTap: () => controller.setMedicineAnswer(a),
            ),
          const NouriNote(text: medicineNote),
        ],
      ],
    );
  }
}
