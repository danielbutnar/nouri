// One route per setup step (router.dart: /setup/<step>), so the browser's
// back button on the iPhone web app moves between steps too. `?edit=1`
// opens a single step from Me › Your answers.
import 'package:material_ui/material_ui.dart';

import 'setup_flow.dart';
import 'steps/about_steps.dart';
import 'steps/account_steps.dart';
import 'steps/food_steps.dart';
import 'steps/goal_steps.dart';
import 'steps/health_steps.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key, required this.step, this.editing = false});

  final SetupStep step;
  final bool editing;

  @override
  Widget build(BuildContext context) => switch (step) {
    SetupStep.language => LanguageStep(editing: editing),
    SetupStep.start => StartStep(editing: editing),
    SetupStep.welcome => WelcomeStep(editing: editing),
    SetupStep.birthDate => BirthDateStep(editing: editing),
    SetupStep.consent => ConsentStep(editing: editing),
    SetupStep.sex => SexStep(editing: editing),
    SetupStep.body => BodyStep(editing: editing),
    SetupStep.place => PlaceStep(editing: editing),
    SetupStep.pregnancy => PregnancyStep(editing: editing),
    SetupStep.eating => EatingStep(editing: editing),
    SetupStep.avoid => AvoidStep(editing: editing),
    SetupStep.conditions => ConditionsStep(editing: editing),
    SetupStep.medicines => MedicinesStep(editing: editing),
    SetupStep.limits => LimitsStep(editing: editing),
    SetupStep.eatingQuestions => EatingQuestionsStep(editing: editing),
    SetupStep.goals => GoalsStep(editing: editing),
    SetupStep.numbers => NumbersStep(editing: editing),
    SetupStep.activity => ActivityStep(editing: editing),
    SetupStep.reminders => RemindersStep(editing: editing),
    SetupStep.account => AccountStep(editing: editing),
    SetupStep.done => const DoneStep(),
  };
}
