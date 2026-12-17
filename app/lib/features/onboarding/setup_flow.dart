// The order of first-run setup and how to move through it. The order
// follows research/design/01 A1: language and what Nouri is first, then the
// age gate, consent before any health question (0003 part 6), the Tier 0
// questions (0002 #5), the eating questions before anything about numbers
// or weight (0003 part 4.1), and goals after them so a weight-loss goal is
// only offered once it is known to be safe.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../router.dart';
import '../spine/spine_copy.dart' show spineDefine;
import 'profile_state.dart';

enum SetupStep {
  language,
  welcome,
  birthDate,
  consent,
  sex,
  body,
  place,
  pregnancy,
  eating,
  avoid,
  conditions,
  medicines,
  limits,
  eatingQuestions,

  /// "Where you are now" (phase 10, spine gap SG-2): optional, after the
  /// eating questions, behind NOURI_SPINE until finished.
  whereNow,
  goals,
  numbers,
  activity,
  reminders,
  done;

  /// Safety needs an answer: no "Skip" (0003 parts 4 and 5; 0002 #4).
  bool get required => switch (this) {
    birthDate || pregnancy || eatingQuestions || numbers => true,
    _ => false,
  };

  /// Steps that only show what was chosen elsewhere get no "Skip" either.
  bool get skippable => !required && !const {language, welcome, consent, avoid, reminders, done}.contains(this);
}

/// The steps that apply to [profile], in order: body questions only with
/// the body consent, conditions, medicines and limits only with theirs,
/// pregnancy for everyone not male at birth, "Where you are now" only in a
/// build with the spine screens ([spine]).
List<SetupStep> stepsFor(Profile profile, {bool spine = spineDefine}) => [
  for (final step in SetupStep.values)
    if (switch (step) {
      SetupStep.body => profile.consent.body,
      SetupStep.conditions || SetupStep.medicines || SetupStep.limits => profile.consent.conditionsAndMedicines,
      SetupStep.pregnancy => profile.asksPregnancy,
      SetupStep.whereNow => spine,
      _ => true,
    })
      step,
];

/// Where setup starts (or resumes after a reload): the first step.
String get setupStart => Routes.setup(SetupStep.language);

/// The answers screen in Me lists these, each editable on its own.
const editableSteps = [
  SetupStep.welcome,
  SetupStep.birthDate,
  SetupStep.consent,
  SetupStep.sex,
  SetupStep.body,
  SetupStep.place,
  SetupStep.pregnancy,
  SetupStep.eating,
  SetupStep.conditions,
  SetupStep.medicines,
  SetupStep.limits,
  SetupStep.eatingQuestions,
  SetupStep.goals,
  SetupStep.activity,
];

/// Moves on from [step] once its answers are saved: to the next step, or,
/// when editing from Me, back to the answers.
void continueFrom(BuildContext context, WidgetRef ref, SetupStep step, {required bool editing}) {
  if (editing) {
    leaveEditing(context);
    return;
  }
  final steps = stepsFor(ref.read(profileProvider));
  final index = steps.indexOf(step);
  if (index < 0 || index + 1 >= steps.length) return;
  context.go(Routes.setup(steps[index + 1]));
}

/// The step before [step], or null on the first one.
SetupStep? previousStep(Profile profile, SetupStep step) {
  final steps = stepsFor(profile);
  final index = steps.indexOf(step);
  return index > 0 ? steps[index - 1] : null;
}

/// Goes back from [step]: to the previous step, or, when editing, to the answers.
void goBack(BuildContext context, WidgetRef ref, SetupStep step, {required bool editing}) {
  if (editing) {
    leaveEditing(context);
    return;
  }
  if (previousStep(ref.read(profileProvider), step) case final previous?) context.go(Routes.setup(previous));
}

/// Back to "Your answers" in Me.
void leaveEditing(BuildContext context) => context.canPop() ? context.pop() : context.go(Routes.answers);
