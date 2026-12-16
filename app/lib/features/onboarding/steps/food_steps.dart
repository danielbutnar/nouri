// Setup steps about food and life stage: pregnancy, eating pattern and
// fasting, and the avoid list (the food preferences picker, food_prefs/).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../../router.dart';
import '../../food_prefs/widgets/food_picker.dart';
import '../profile_state.dart';
import '../setup_copy.dart';
import '../setup_flow.dart';
import '../widgets/setup_page.dart';

class PregnancyStep extends ConsumerStatefulWidget {
  const PregnancyStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<PregnancyStep> createState() => _PregnancyStepState();
}

class _PregnancyStepState extends ConsumerState<PregnancyStep> {
  late Pregnancy? _choice = ref.read(profileProvider).pregnancy;

  void _save() {
    ref.read(profileProvider.notifier).save(ref.read(profileProvider).copyWith(pregnancy: _choice));
    continueFrom(context, ref, SetupStep.pregnancy, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.pregnancy,
      editing: widget.editing,
      title: 'Does any of these apply now?',
      why:
          'pregnancy and breastfeeding change energy, folate, iodine and food safety, and Nouri never plans '
          'weight loss then. Trying to get pregnant changes folate advice.',
      onContinue: _choice == null ? null : _save,
      children: [
        OptionList(
          options: [for (final p in Pregnancy.values) (value: p, label: pregnancyLabels[p]!, detail: null)],
          selected: _choice,
          onChanged: (p) => setState(() => _choice = p),
        ),
        if (_choice != null && _choice != Pregnancy.none) ...[
          const SizedBox(height: NouriSpace.x16),
          const NouriNote(
            text:
                "Nouri's example meals do not yet leave out the foods to avoid in pregnancy (such as liver, raw "
                'or cold-smoked fish and unpasteurised cheese). Until they do, your midwife or doctor is the '
                'guide for what to avoid.',
            leading: NouriIcon(NouriIcons.warning, size: 18, strokeWidth: 1.8, color: NouriColors.textNote),
          ),
        ],
      ],
    );
  }
}

class EatingStep extends ConsumerStatefulWidget {
  const EatingStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<EatingStep> createState() => _EatingStepState();
}

class _EatingStepState extends ConsumerState<EatingStep> {
  late EatingPattern? _pattern = ref.read(profileProvider).eatingPattern;
  late Fasting? _fasting = ref.read(profileProvider).fasting;

  void _save() {
    ref
        .read(profileProvider.notifier)
        .save(ref.read(profileProvider).copyWith(eatingPattern: _pattern, fasting: _fasting));
    continueFrom(context, ref, SetupStep.eating, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.eating,
      editing: widget.editing,
      title: 'How do you eat?',
      why:
          'your eating pattern sets which nutrients to look after (B12, iron, iodine, calcium), and fasting days '
          'change which foods fit each day. Nouri plans around your choice and never judges it.',
      onContinue: _pattern == null && _fasting == null ? null : _save,
      onSkip: () => continueFrom(context, ref, SetupStep.eating, editing: widget.editing),
      children: [
        OptionList(
          options: [for (final p in EatingPattern.values) (value: p, label: eatingPatternLabels[p]!, detail: null)],
          selected: _pattern,
          onChanged: (p) => setState(() => _pattern = p),
        ),
        const StepLabel('Do you fast?'),
        OptionList(
          options: [for (final f in Fasting.values) (value: f, label: fastingLabels[f]!, detail: null)],
          selected: _fasting,
          onChanged: (f) => setState(() => _fasting = f),
        ),
      ],
    );
  }
}

class AvoidStep extends ConsumerWidget {
  const AvoidStep({super.key, required this.editing});

  final bool editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SetupPage(
      step: SetupStep.avoid,
      editing: editing,
      title: 'Foods you avoid',
      lead: 'Allergies, intolerances and anything you never eat. Likes and dislikes are on the other tab.',
      why:
          'Nouri never plans an avoided food or anything made with it. You choose the reason; Nouri never asks '
          'for proof. Nothing to add? Just continue.',
      onContinue: () => continueFrom(context, ref, SetupStep.avoid, editing: editing),
      fullWidth: FoodPicker(initialMode: FoodPickerMode.avoid, onOpenGroup: (id) => context.push(Routes.foodGroup(id))),
      children: const [],
    );
  }
}
