// Me › Your answers: everything setup asked, each row opening that one
// step to change it (0002 #5: answers stay editable). The eating questions
// can be taken again but never show a result (0003 part 4.1).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/widgets/settings_rows.dart';
import 'profile_state.dart';
import 'setup_copy.dart';
import 'setup_flow.dart';

class AnswersScreen extends ConsumerWidget {
  const AnswersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final gates = ref.watch(gatesProvider);
    final steps = stepsFor(profile);
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: NouriInsets.top(context)),
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: NouriIconButton(
                    icon: NouriIcons.back,
                    semanticLabel: 'Back',
                    onPressed: () => context.canPop() ? context.pop() : context.go(Routes.me),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x4,
                  children: [
                    const Eyebrow('What you told Nouri'),
                    Text('Your answers', style: NouriText.display),
                  ],
                ),
              ),
            ),
            const SizedBox(height: NouriSpace.x16),
            SettingsCard(
              rows: [
                for (final step in editableSteps)
                  if (steps.contains(step))
                    SettingsTapRow(
                      title: _titles[step]!,
                      subtitle: _summary(step, profile, gates),
                      trailing: const RowChevron(),
                      onTap: () => context.push(Routes.setup(step, editing: true)),
                    ),
              ],
            ),
            // The kind GP note of 0003 part 4.1 stays reachable after setup,
            // also when the questions were taken again from here.
            if (gates.suggestGp)
              const Padding(
                padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                child: NouriNote(text: gpNote, leading: gpNoteIcon),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, NouriSpace.x32),
              child: Text(
                'Kept on this phone only. Language, numbers and reminders are in Me; allergies and dislikes are '
                'under Food preferences.',
                style: NouriText.caption.copyWith(color: NouriColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _titles = {
  SetupStep.welcome: 'Name',
  SetupStep.birthDate: 'Date of birth',
  SetupStep.consent: 'What Nouri may keep',
  SetupStep.sex: 'Sex at birth',
  SetupStep.body: 'Height and weight',
  SetupStep.place: 'Where you live',
  SetupStep.pregnancy: 'Pregnancy',
  SetupStep.eating: 'How you eat',
  SetupStep.conditions: 'Conditions',
  SetupStep.medicines: 'Medicines',
  SetupStep.limits: "Your clinician's limits",
  SetupStep.eatingQuestions: 'Questions about eating',
  SetupStep.goals: 'Goals',
  SetupStep.activity: 'Activity',
};

const _notGiven = 'Not given';

String _summary(SetupStep step, Profile p, SafetyGates gates) => switch (step) {
  SetupStep.welcome => p.name.trim().isEmpty ? _notGiven : p.name.trim(),
  SetupStep.birthDate => p.birthDate == null ? _notGiven : formatFullDate(p.birthDate!),
  SetupStep.consent => [
    'Safety answers',
    if (p.consent.body) 'height and weight',
    if (p.consent.conditionsAndMedicines) 'conditions and medicines',
  ].join(' · '),
  SetupStep.sex => p.sex == null ? _notGiven : sexLabels[p.sex]!,
  SetupStep.body =>
    p.heightCm == null || p.weightKg == null
        ? _notGiven
        : '${formatDecimal(p.heightCm!)} cm · ${formatDecimal(p.weightKg!)} kg',
  SetupStep.place =>
    p.country == null ? _notGiven : [countryName(p.country), if (p.city.isNotEmpty) p.city].join(' · '),
  SetupStep.pregnancy => p.pregnancy == null ? _notGiven : pregnancyLabels[p.pregnancy]!,
  SetupStep.eating =>
    p.eatingPattern == null && p.fasting == null
        ? _notGiven
        : [
            if (p.eatingPattern case final e?) eatingPatternLabels[e]!,
            if (p.fasting case final f?) fastingLabels[f]!,
          ].join(' · '),
  SetupStep.conditions =>
    p.conditions.isEmpty && p.otherCondition.isEmpty
        ? 'None given'
        : joinAnd([
            for (final c in p.conditions) conditionLabels[c]!,
            if (p.otherCondition.isNotEmpty) p.otherCondition,
          ]),
  SetupStep.medicines => p.noMedicines ? 'None' : (p.medicines.isEmpty ? _notGiven : p.medicines.join(', ')),
  SetupStep.limits =>
    p.noLimits ? 'None' : (p.limits.isEmpty ? _notGiven : joinAnd([for (final l in p.limits) limitLabels[l.kind]!])),
  // A screen without the binge-eating questions (saved before they existed,
  // or "Not now") is not cleared until they are answered: a quiet prompt
  // here, where they can be (binge-screen.md, "Setup (app)" item 4).
  SetupStep.eatingQuestions => switch (p.eatingScreen) {
    null => 'Not answered yet',
    final s when s.binge == BingeScreen.notAvailable =>
      'Answered ${formatFullDate(s.takenOn)} · the last three are not answered yet',
    final s => 'Answered ${formatFullDate(s.takenOn)} · take them again',
  },
  // A stored weight-loss goal that is withheld is not named, but its why is
  // (0015 decision 2 and criterion 3, every change visible with its why;
  // design choice, grade C, no behaviour evidence for the wording; review of
  // prepass BC-1).
  SetupStep.goals => [
    if (gates.allowedGoals(p.goals).isEmpty)
      _notGiven
    else
      joinAnd([for (final g in gates.allowedGoals(p.goals)) goalLabels[g]!]),
    if (p.goals.contains(Goal.loseWeight) && !gates.weightLossAllowed)
      'weight-loss goal off ${weightLossBlockReason(gates.deficitBlocks, binge: p.eatingScreen?.binge ?? BingeScreen.notAvailable)}',
  ].join(' · '),
  SetupStep.activity => p.activity == null ? _notGiven : activityLabels[p.activity]!,
  _ => '',
};
