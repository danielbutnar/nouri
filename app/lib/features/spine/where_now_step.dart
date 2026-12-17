// "Where you are now" (spine gap SG-2): an optional setup step after the
// eating questions. Picture-tile frequencies for the past 7 days, the
// evenings the person cooked, and where their main meal usually is. At most
// about a minute of taps, skippable, editable from Me.
//
// Evidence: research/behaviour/03 S8 (assess before proposing changes; C for
// COM-B matching, B for tailoring); 01 S11 (keep the way to the first log
// short); 0013 Q3 (cooking evenings set the stepper's start). Days only,
// never amounts (0003 part 4.1); under the gate the habit-goal tiles are
// not asked (engine baselineItemsAsked).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../design/design.dart';
import '../onboarding/setup_flow.dart';
import '../onboarding/widgets/setup_page.dart';
import 'spine_copy.dart';
import 'spine_state.dart';

class WhereNowStep extends ConsumerStatefulWidget {
  const WhereNowStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<WhereNowStep> createState() => _WhereNowStepState();
}

class _WhereNowStepState extends ConsumerState<WhereNowStep> {
  late final BaselineAnswers? _stored = ref.read(baselineAnswersProvider);
  late final Map<BaselineItem, Days> _days = {...?_stored?.days};
  late MainMealAnswer? _mainMeal = _stored?.mainMeal;

  void _save() {
    final today = ref.read(currentDateProvider);
    ref
        .read(baselineAnswersProvider.notifier)
        .save(
          // A new value, not copyWith: a chip tapped off clears its answer.
          BaselineAnswers(
            answeredOn: today,
            days: Map.of(_days),
            when: _stored?.when ?? const {},
            where: _stored?.where ?? const {},
            mainMeal: _mainMeal,
          ),
        );
    continueFrom(context, ref, SetupStep.whereNow, editing: widget.editing);
  }

  void _skip() => continueFrom(context, ref, SetupStep.whereNow, editing: widget.editing);

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(baselineItemsAskedProvider);
    return SetupPage(
      step: SetupStep.whereNow,
      editing: widget.editing,
      eyebrow: 'Optional',
      title: 'Where you are now',
      lead: 'In the past 7 days, on how many days did you have these? A rough guess is fine.',
      why:
          'Nouri starts from how you eat now, not from a diet. Your answers set where the first steps begin, '
          'and what you log over the next two weeks fills in the rest. Days only, never amounts.',
      onContinue: _save,
      onSkip: _skip,
      children: [
        for (final item in items) ...[
          Text(baselineQuestions[item]!, style: NouriText.label),
          const SizedBox(height: NouriSpace.x8),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final days
                  in item == BaselineItem.homeCookedMains ? [for (var n = 0; n <= 7; n++) Days.exactly(n)] : Days.bands)
                NouriChoiceChip(
                  label: bandLabel(days),
                  selected: _days[item] == days,
                  onTap: () => setState(() => _days[item] == days ? _days.remove(item) : _days[item] = days),
                ),
            ],
          ),
          const SizedBox(height: NouriSpace.x16),
        ],
        Text('Your main meal is usually', style: NouriText.label),
        const SizedBox(height: NouriSpace.x8),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final answer in MainMealAnswer.values)
              NouriChoiceChip(
                label: mainMealLabels[answer]!,
                selected: _mainMeal == answer,
                onTap: () => setState(() => _mainMeal = _mainMeal == answer ? null : answer),
              ),
          ],
        ),
      ],
    );
  }
}
