// The last setup steps: goals and "why" (after the eating questions, so a
// weight-loss goal is only offered when it is safe; 0003 part 4.1), numbers
// on or off (0002 #3), activity, reminders (0012), and a summary of what
// Nouri will do with the answers.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart' show HealthKind;

import '../../../design/design.dart';
import '../../chat_me/me_state.dart';
import '../../household/household_sync.dart';
import '../profile_state.dart';
import '../setup_copy.dart';
import '../setup_flow.dart';
import '../setup_restore.dart';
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
    ref.read(profileProvider.notifier).save(ref.read(profileProvider).copyWith(goals: {..._goals}, whys: {..._whys}));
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
            'Weight-loss goals are off ${weightLossBlockReason(gates.deficitBlocks)}. Nouri helps with everything else.',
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
          'one reminder helps most people log a meal soon after; more is your choice, never Nouri\'s. Safety '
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
        const SizedBox(height: NouriSpace.x16),
        const NouriNote(
          text:
              'Nouri cannot send reminders yet: that needs a small server that is not built. Your choice is kept '
              'for when it is.',
        ),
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
        'Weight-loss goals are off ${weightLossBlockReason(gates.deficitBlocks)}.',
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
      'The meals you will see are examples until Nouri\'s own recipes are ready.',
      'You can change any answer in Me, under "Your answers".',
    ];
    final fromAccount = restoredLines(ref);
    return SetupPage(
      step: SetupStep.done,
      editing: false,
      title: name.isEmpty ? "You're set" : "You're set, $name",
      lead: 'Here is what Nouri will do with your answers.',
      continueLabel: 'Start using Nouri',
      // Ends setup only when every required answer is here (audit pre-pass FSD-1); then a household join link
      // opened before setup opens, with its consent screen (F3).
      onContinue: () => finishSetup(context, ref),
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
        if (fromAccount.isNotEmpty) ...[
          const SizedBox(height: NouriSpace.x16),
          Text('From your account', style: NouriText.bodyStrong),
          const SizedBox(height: NouriSpace.x8),
          _CheckLines(fromAccount),
        ],
        if (gates.suggestGp) ...[
          const SizedBox(height: NouriSpace.x16),
          const NouriNote(text: gpNote, leading: gpNoteIcon),
        ],
      ],
    );
  }
}

class _CheckLines extends StatelessWidget {
  const _CheckLines(this.lines);

  final List<String> lines;

  @override
  Widget build(BuildContext context) => NouriCard(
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
  );
}

/// You're set after a restore at Start (S5.2 "From your account"): where the answers came from, the age checked,
/// the eating answers restored or kept on another device with every protection here (D7: never silent), the
/// household, and a language that now changes on the other devices too. Empty without a restore.
List<String> restoredLines(WidgetRef ref) {
  final restore = ref.watch(setupRestoreProvider);
  if (restore == null || !restore.restored) return const [];
  final profile = ref.watch(profileProvider);
  final household = ref.watch(lastHouseholdProvider);
  final language = ref.watch(settingsProvider.select((s) => s.language));
  return [
    'Your answers came from your account. Change any of them in Me, under "Your answers".',
    'Nouri is for people 16 and over: checked with the birth date in your account.',
    if (profile.eatingScreen != null && !restore.notSynced.contains(HealthKind.conditions))
      'Your eating answers came from your account. Nouri shows no score or result.'
    // Unless the first card already says it (its numbers line is the same protection).
    else if (profile.answersElsewhere &&
        numbersLockReason(ref.watch(gatesProvider).numbersLocks) != answersElsewhereNote)
      'You answered the eating questions on another device, and those answers stay there. This phone keeps every '
          'protection: numbers off, no weight-loss goal, one reminder a day. If you want them here too, Me › Account '
          'can sync "Conditions, medicines and eating answers".',
    if (household != null) 'You are in the household $household.',
    if (restore.languageChanged)
      'Nouri is in ${language == Language.romanian ? 'Română' : 'English'} on this phone. Your other devices switch '
          'to it too; change it in Me › Settings.',
  ];
}
