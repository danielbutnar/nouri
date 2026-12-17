// The last setup steps: goals and "why" (after the eating questions, so a
// weight-loss goal is only offered when it is safe; 0003 part 4.1), numbers
// on or off (0002 #3), activity, reminders (0012), and a summary of what
// Nouri will do with the answers.
import '../../spine/spine_copy.dart';
import '../../spine/spine_state.dart';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../../router.dart';
import '../../chat_me/me_state.dart';
import '../../conditions/ready_approaches.dart';
import '../../reminders/reminders_screen.dart';
import '../profile_state.dart';
import '../setup_copy.dart';
import '../setup_flow.dart';
import '../widgets/setup_page.dart';

class GoalsStep extends ConsumerStatefulWidget {
  const GoalsStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<GoalsStep> createState() => _GoalsStepState();
}

class _GoalsStepState extends ConsumerState<GoalsStep> {
  late final Set<Goal> _goals = ref.read(gatesProvider).allowedGoals(ref.read(profileProvider).goals);
  late final Set<Why> _whys = {...ref.read(profileProvider).whys};

  void _save() {
    final profile = ref.read(profileProvider);
    // A weight-loss goal chosen before it was withheld stays stored, so it
    // can come back once the binge-eating screen allows it (0003 part 4.1;
    // review of prepass BC-1). Every reader filters goals through
    // SafetyGates.allowedGoals, so nothing offers or claims it meanwhile.
    final withheld = profile.goals.contains(Goal.loseWeight) && !ref.read(gatesProvider).weightLossAllowed;
    ref
        .read(profileProvider.notifier)
        .save(profile.copyWith(goals: {..._goals, if (withheld) Goal.loseWeight}, whys: {..._whys}));
    continueFrom(context, ref, SetupStep.goals, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    final gates = ref.watch(gatesProvider);
    final goals = [
      for (final goal in Goal.values)
        if (goal != Goal.loseWeight || gates.weightLossAllowed) goal,
    ];
    return SetupPage(
      step: SetupStep.goals,
      editing: widget.editing,
      title: 'What do you want from Nouri?',
      lead: 'Pick any. You can change them whenever you like.',
      why:
          'your goals choose which advice Nouri gives, and your reason is what its suggestions link back to. '
          'People stick with changes they chose for their own reasons.',
      onContinue: _goals.isEmpty ? null : _save,
      onSkip: () => continueFrom(context, ref, SetupStep.goals, editing: widget.editing),
      children: [
        NouriCard(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
          child: Column(
            children: [
              for (final (i, goal) in goals.indexed) ...[
                if (i > 0) const CardDivider(),
                OptionRow(
                  label: goalLabels[goal]!,
                  detail: goalDetails[goal],
                  selected: _goals.contains(goal),
                  onTap: () => setState(() => _goals.contains(goal) ? _goals.remove(goal) : _goals.add(goal)),
                ),
              ],
            ],
          ),
        ),
        if (!gates.weightLossAllowed) ...[
          const SizedBox(height: NouriSpace.x12),
          Text(
            'Weight-loss goals are off ${weightLossBlockReason(gates.deficitBlocks, binge: ref.watch(bingeScreenProvider))}. Nouri helps with everything else.',
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
        ],
        const StepLabel('What do you want more of in your life?'),
        ChipChoices(
          options: [for (final w in Why.values) (w, whyLabels[w]!)],
          selected: _whys,
          onToggle: (w) => setState(() => _whys.contains(w) ? _whys.remove(w) : _whys.add(w)),
        ),
      ],
    );
  }
}

class NumbersStep extends ConsumerStatefulWidget {
  const NumbersStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<NumbersStep> createState() => _NumbersStepState();
}

class _NumbersStepState extends ConsumerState<NumbersStep> {
  bool? _numbers;

  @override
  Widget build(BuildContext context) {
    final gates = ref.watch(gatesProvider);
    void next() => continueFrom(context, ref, SetupStep.numbers, editing: widget.editing);
    return SetupPage(
      step: SetupStep.numbers,
      editing: widget.editing,
      title: 'Do you want to see calories and nutrient numbers?',
      why:
          'some people find numbers useful and some find them stressful. Without them, Nouri describes meals in '
          'words. You can change this in Me.',
      onContinue: gates.numbersAllowed
          ? (_numbers == null
                ? null
                : () {
                    final controller = ref.read(settingsProvider.notifier);
                    if (ref.read(settingsProvider).numbers != _numbers) controller.toggleNumbers();
                    next();
                  })
          : () {
              // Kept off: store "off" so nothing shows if the protection lifts.
              if (ref.read(settingsProvider).numbers) ref.read(settingsProvider.notifier).toggleNumbers();
              next();
            },
      children: [
        if (gates.numbersAllowed)
          OptionList(
            options: const [
              (value: true, label: 'Yes, show numbers', detail: 'Calories and protein as ranges, one tap down'),
              (value: false, label: 'No numbers', detail: 'Meals described in words'),
            ],
            selected: _numbers,
            onChanged: (v) => setState(() => _numbers = v),
          )
        else
          NouriCard(
            padding: const EdgeInsets.all(NouriSpace.x16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NouriSpace.x8,
              children: [
                Text('Numbers stay off', style: NouriText.title),
                Text(
                  numbersLockReason(gates.numbersLocks),
                  style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                ),
              ],
            ),
          ),
        const SizedBox(height: NouriSpace.x16),
        const NouriNote(
          text:
              "Today's meals are examples whose numbers have no checked source yet, so where numbers would go "
              'Nouri says so instead.',
        ),
      ],
    );
  }
}

class ActivityStep extends ConsumerStatefulWidget {
  const ActivityStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<ActivityStep> createState() => _ActivityStepState();
}

class _ActivityStepState extends ConsumerState<ActivityStep> {
  late Activity? _activity = ref.read(profileProvider).activity;
  late bool? _trains = ref.read(profileProvider).trains;

  void _save() {
    ref.read(profileProvider.notifier).save(ref.read(profileProvider).copyWith(activity: _activity, trains: _trains));
    continueFrom(context, ref, SetupStep.activity, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.activity,
      editing: widget.editing,
      title: 'How active are you?',
      lead: 'A rough guess is enough.',
      why: 'activity sets Nouri\'s starting point for how much food you need, and training switches on sport advice.',
      onContinue: _activity == null ? null : _save,
      onSkip: () => continueFrom(context, ref, SetupStep.activity, editing: widget.editing),
      children: [
        OptionList(
          options: [for (final a in Activity.values) (value: a, label: activityLabels[a]!, detail: null)],
          selected: _activity,
          onChanged: (a) => setState(() => _activity = a),
        ),
        const StepLabel('Do you train for a sport?'),
        Row(
          spacing: NouriSpace.x8,
          children: [
            NouriChoiceChip(label: 'Yes', selected: _trains == true, onTap: () => setState(() => _trains = true)),
            NouriChoiceChip(label: 'No', selected: _trains == false, onTap: () => setState(() => _trains = false)),
          ],
        ),
      ],
    );
  }
}

class RemindersStep extends ConsumerWidget {
  const RemindersStep({super.key, required this.editing});

  final bool editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gates = ref.watch(gatesProvider);
    final max = gates.maxReminders;
    final chosen = ref.watch(remindersProvider);
    final controller = ref.read(settingsProvider.notifier);
    return SetupPage(
      step: SetupStep.reminders,
      editing: editing,
      title: 'How many reminders a day?',
      why:
          'one reminder makes opening the app in the next hour more likely (Bell 2023, a behaviour-change app, '
          'not a food one); it did not keep people using it longer. More is your choice, never Nouri\'s. Safety '
          'messages are separate and always come.',
      onContinue: () => continueFrom(context, ref, SetupStep.reminders, editing: editing),
      children: [
        OptionList(
          options: [for (var n = 0; n <= max; n++) (value: n, label: reminderLabels[n], detail: null)],
          selected: chosen,
          onChanged: (n) => controller.setReminders(n),
        ),
        if (max < maxReminders) ...[
          const SizedBox(height: NouriSpace.x12),
          Text(
            reminderCapNote(gates.numbersLocks),
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
        ],
        if (chosen > startRemindersPerDay) ...[
          const SizedBox(height: NouriSpace.x12),
          Text(
            'In your first two weeks Nouri sends just one a day, so reminders stay light while you settle in. '
            'Your choice starts after that.',
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
        ],
        // With "No reminders" there is nothing to deliver, so no note.
        if (chosen > 0) ...[
          const SizedBox(height: NouriSpace.x16),
          // How reminders really arrive on this device, as on the Reminders
          // page (reminder_copy.dart deliveryNote; audit prepass BC-4). A
          // true description of delivery, so no behaviour evidence is needed
          // for it; the count above follows 0012 "Reminders".
          const ReminderDeliveryNote(),
        ],
      ],
    );
  }
}

/// The end of setup: what Nouri will do with the answers, in plain words
/// (fixed text, research/design/01 A1 #21), then Today.
class DoneStep extends ConsumerWidget {
  const DoneStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final gates = ref.watch(gatesProvider);
    final numbers = ref.watch(numbersShownProvider);
    final name = profile.name.trim();
    final fluid = profile.conditions.any(clinicianSetsFluid.contains);
    const fluidLine = 'Nouri sets no drinks target of its own and asks you to follow your clinician.';
    final lines = <String>[
      if (numbers)
        'Numbers are on, as ranges one tap down.'
      else if (gates.numbersAllowed)
        'Numbers are off. Meals are described in words.'
      else
        numbersLockReason(gates.numbersLocks),
      if (profile.goals.contains(Goal.loseWeight) && !gates.weightLossAllowed)
        'Weight-loss goals are off ${weightLossBlockReason(gates.deficitBlocks, binge: ref.watch(bingeScreenProvider))}.',
      // Reported binge eating sets the eating protections at once
      // (gates.dart; 0003 parts 4.1–4.3), so this line says so rather than
      // "nothing changes", matching the conditions step: every change visible
      // with its why (0015 decision 2 and criterion 3; design choice, grade C).
      // Heart, kidney or liver disease drop the drinks target (hydration.dart
      // rule 2), so that is named too.
      if (profile.conditions.contains(Condition.bingeEating))
        'What you told Nouri about your health is kept on this phone. Binge eating switches on the eating '
            'protections: numbers stay off, no weight-loss goal, reminders held to one a day, and a note that '
            'your GP can help.${fluid ? ' $fluidLine' : ''} Nothing else changes because of it yet.'
      else if (fluid)
        'What you told Nouri about your health is kept on this phone. $fluidLine Nothing else changes because of '
            'it yet.'
      else if (profile.conditions.isNotEmpty || profile.otherCondition.isNotEmpty)
        'What you told Nouri about your health is kept on this phone. Nothing changes because of it yet.',
      if (profile.medicines.isNotEmpty)
        'Your medicines are kept by name. Food checks for them come with the medicine list.',
      if (profile.limits.isNotEmpty) "Your clinician's limits are kept and will come before Nouri's defaults.",
      if (profile.asksPregnancy && profile.pregnancy != null && profile.pregnancy != Pregnancy.none)
        'Your midwife or doctor stays the guide for foods to avoid until the plan leaves them out.',
      if (spineDefine) observeLine(quiet: ref.watch(pathGatesProvider).noRestriction),
      'The meals you will see are examples until Nouri\'s own recipes are ready.',
      'You can change any answer in Me, under "Your answers".',
    ];
    return SetupPage(
      step: SetupStep.done,
      editing: false,
      title: name.isEmpty ? "You're set" : "You're set, $name",
      lead: 'Here is what Nouri will do with your answers.',
      continueLabel: 'Start using Nouri',
      onContinue: () {
        ref.read(profileProvider.notifier).complete();
        context.go(Routes.today);
      },
      children: [
        NouriCard(
          padding: const EdgeInsets.all(NouriSpace.x16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x12,
            children: [
              for (final line in lines)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x12,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: NouriIcon(NouriIcons.check, size: 18, strokeWidth: 2.2, color: NouriColors.olive),
                    ),
                    Expanded(child: Text(line, style: NouriText.body)),
                  ],
                ),
            ],
          ),
        ),
        // Audit FSD-9: a link to each ready approach's preview; nothing in
        // the family build (ready_approaches.dart).
        const ReadyApproaches(),
        if (gates.suggestGp) ...[
          const SizedBox(height: NouriSpace.x16),
          const NouriNote(text: gpNote, leading: gpNoteIcon),
        ],
      ],
    );
  }
}
