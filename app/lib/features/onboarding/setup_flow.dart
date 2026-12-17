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
import 'package:nouri_sync/nouri_sync.dart' show HealthKind;

import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../household/pending_invite.dart';
import 'profile_state.dart';
import 'setup_restore.dart';

enum SetupStep {
  language,

  /// "Have you used Nouri before?": only in a build with accounts (S5.1, S5.0 D3).
  start,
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
  goals,
  numbers,
  activity,
  reminders,

  /// "Keep your data in an account?": only in a build with accounts, skippable with "Later" (S5.1, S5.0 D4).
  account,
  done;

  /// Safety needs an answer: no "Skip" (0003 parts 4 and 5; 0002 #4).
  bool get required => switch (this) {
    birthDate || pregnancy || eatingQuestions || numbers => true,
    _ => false,
  };

  /// Steps that only show what was chosen elsewhere get no "Skip" either.
  /// Start is itself the choice and Account has its own "Later" (S5.1).
  bool get skippable =>
      !required && !const {language, start, welcome, consent, avoid, reminders, account, done}.contains(this);
}

/// The steps that apply to [profile], in order: body questions only with
/// the body consent, conditions, medicines and limits only with theirs,
/// pregnancy for everyone not male at birth. Start and Account only in a
/// build with [accounts] (S5.0 D2); after a restore at Start, only the
/// steps whose answers are missing here ([stepsAfterRestore]).
List<SetupStep> stepsFor(Profile profile, {bool accounts = false, SetupRestore? restore}) {
  if (accounts && restore != null && restore.restored && restore.setupFromAccount) {
    return stepsAfterRestore(profile, restore.notSynced);
  }
  return [
    for (final step in SetupStep.values)
      if (switch (step) {
        SetupStep.start => accounts,
        // Already signed in at Start and restored: no account offer (S5.4).
        SetupStep.account => accounts && !(restore?.restored ?? false),
        SetupStep.body => profile.consent.body,
        SetupStep.conditions || SetupStep.medicines || SetupStep.limits => profile.consent.conditionsAndMedicines,
        SetupStep.pregnancy => profile.asksPregnancy,
        _ => true,
      })
        step,
  ];
}

/// After a restore at Start (S5.4): Language and Start (already answered, kept for Back), Consent always, then only
/// what is not on this phone, then You're set. A step is asked when its kind does not sync ([notSynced]), whatever
/// the account holds; the birth date whenever the restored profile has none; Pregnancy whenever it applies and has
/// no answer (food safety, 0003 part 5); the eating questions when they were answered nowhere (answered on another
/// device and not here keeps every protection instead: `answersElsewhere`). Everyday answers (name, place, goals,
/// numbers, activity, reminders) came with the account.
List<SetupStep> stepsAfterRestore(Profile profile, Set<HealthKind> notSynced) => [
  for (final step in SetupStep.values)
    if (switch (step) {
      SetupStep.language || SetupStep.start || SetupStep.consent || SetupStep.done => true,
      SetupStep.birthDate => profile.birthDate == null,
      SetupStep.sex => notSynced.contains(HealthKind.body),
      SetupStep.body => notSynced.contains(HealthKind.body) && profile.consent.body,
      SetupStep.pregnancy => profile.asksPregnancy && profile.pregnancy == null,
      SetupStep.eating || SetupStep.avoid => notSynced.contains(HealthKind.food),
      SetupStep.conditions ||
      SetupStep.medicines ||
      SetupStep.limits => notSynced.contains(HealthKind.conditions) && profile.consent.conditionsAndMedicines,
      SetupStep.eatingQuestions => !profile.answeredAnywhere,
      _ => false,
    })
      step,
];

/// The health kind whose answers a step asks for, when that kind can sync (S5.4: the "asked again" line).
HealthKind? stepKind(SetupStep step) => switch (step) {
  SetupStep.sex || SetupStep.body || SetupStep.pregnancy => HealthKind.body,
  SetupStep.eating || SetupStep.avoid => HealthKind.food,
  SetupStep.conditions || SetupStep.medicines || SetupStep.limits => HealthKind.conditions,
  _ => null,
};

/// The steps of this setup, on this phone, as of now.
final setupStepsProvider = Provider<List<SetupStep>>(
  (ref) => stepsFor(
    ref.watch(profileProvider),
    accounts: ref.watch(setupAccountsProvider),
    restore: ref.watch(setupRestoreProvider),
  ),
);

/// The required steps the person has moved on from in this run of setup (eating questions answered or declined,
/// numbers chosen, and Consent). Kept in memory only: after a reload those two are asked again before setup can end, which only
/// ever asks more (audit pre-pass FSD-1).
final setupPassedProvider = NotifierProvider<SetupPassed, Set<SetupStep>>(SetupPassed.new);

class SetupPassed extends Notifier<Set<SetupStep>> {
  @override
  Set<SetupStep> build() => const {};

  void add(SetupStep step) {
    if (!state.contains(step)) state = {...state, step};
  }

  void clear() => state = const {};
}

/// The first required step of [steps] without its answer (audit pre-pass FSD-1): the birth date when it is missing
/// or under 16, then Pregnancy when it applies and has no answer, the eating questions when they were neither
/// answered (here or elsewhere) nor declined in this run, and the numbers choice when it was not made in this run.
/// Null when setup may end. A typed `#/setup/done`, the browser's history or a restored profile can reach You're set;
/// none of them can end setup without these. While a setup with an account is under way ([accountSetup]), Consent
/// too must have been passed in this run (S5.0 D7, R1: Consent is always shown on this phone; S5 review fixes: a typed
/// `#/setup/done` after a restore ended setup without it).
SetupStep? firstUnanswered(
  List<SetupStep> steps,
  Profile profile,
  Set<SetupStep> passed,
  DateTime today, {
  bool accountSetup = false,
}) {
  final born = profile.birthDate;
  if (born == null || ageOn(born, calendarDate(today)) < minimumAge) return SetupStep.birthDate;
  for (final step in steps) {
    final missing = switch (step) {
      SetupStep.consent => accountSetup && !passed.contains(step),
      SetupStep.pregnancy => profile.asksPregnancy && profile.pregnancy == null,
      SetupStep.eatingQuestions => !profile.answeredAnywhere && !passed.contains(step),
      SetupStep.numbers => !passed.contains(step),
      _ => false,
    };
    if (missing) return step;
  }
  return null;
}

/// "Start using Nouri": ends setup on this phone, or, when a required answer is missing, opens its step instead.
/// A household join link opened before setup opens now, with its consent screen (F3).
void finishSetup(BuildContext context, WidgetRef ref) {
  final missing = firstUnanswered(
    ref.read(setupStepsProvider),
    ref.read(profileProvider),
    ref.read(setupPassedProvider),
    ref.read(clockProvider)(),
    accountSetup: ref.read(setupRestoreProvider) != null,
  );
  if (missing != null || !ref.read(profileProvider.notifier).complete()) {
    ref.read(toastProvider.notifier).show('One answer is still needed before you start.');
    context.go(Routes.setup(missing ?? SetupStep.birthDate));
    return;
  }
  ref.read(setupRestoreProvider.notifier).finish();
  ref.read(setupPassedProvider.notifier).clear();
  final invite = ref.read(pendingInviteProvider);
  context.go(invite == null ? Routes.today : Routes.join(invite));
}

/// Where setup starts, or resumes after a reload or a link: the Start screen while a setup with an account is under
/// way (it shows that stage), the first step after a restore's Start (Consent), otherwise the first step.
String setupStartFor(ProviderContainer container) {
  final restore = container.read(setupRestoreProvider);
  if (restore == null || !container.read(setupAccountsProvider)) return setupStart;
  return Routes.setup(restore.restored ? SetupStep.consent : SetupStep.start);
}

/// The first step.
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
  // Consent counts as passed too: after a restore it must be shown in this run before setup can end (firstUnanswered).
  if (step.required || step == SetupStep.consent) ref.read(setupPassedProvider.notifier).add(step);
  // By setup order, not by position: an answer can take its own step out of the list (after a restore, a birth date
  // or pregnancy answer given here makes that step "covered").
  for (final next in ref.read(setupStepsProvider)) {
    if (next.index > step.index) {
      context.go(Routes.setup(next));
      return;
    }
  }
}

/// The step before [step] in [steps], or null on the first one.
SetupStep? previousStep(List<SetupStep> steps, SetupStep step) {
  SetupStep? previous;
  for (final s in steps) {
    if (s.index >= step.index) break;
    previous = s;
  }
  return previous;
}

/// Goes back from [step]: to the previous step, or, when editing, to the answers.
void goBack(BuildContext context, WidgetRef ref, SetupStep step, {required bool editing}) {
  if (editing) {
    leaveEditing(context);
    return;
  }
  if (previousStep(ref.read(setupStepsProvider), step) case final previous?) context.go(Routes.setup(previous));
}

/// Back to "Your answers" in Me.
void leaveEditing(BuildContext context) => context.canPop() ? context.pop() : context.go(Routes.answers);
