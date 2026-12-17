// The approaches the person chose, and what they add up to today (decision
// 0015; research/behaviour/conditions/README.md §7 and §8).
//
// Stored as the `approaches` record, only under the "conditions and
// medicines" consent (0003 part 6; README §8 "Store the least": the
// approach, the person's switches and their inside answers, no scores).
// Withdrawing that consent deletes the record, and so does "Delete all my
// data". A choice for a condition the person no longer reports is dropped.
//
// Nothing here switches an approach on by itself: the person presses Start
// on the preview (0015 decision 2; README §7.1–7.2). The engine resolver
// (Adaptation.resolve) reads SafetyGates and never changes them, so an
// approach can only make Nouri more careful (0003 part 2.3 and part 7).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../onboarding/profile_state.dart';
import 'conditions_flags.dart';

/// The approaches record, version 1: [ApproachState.toJson].
final approachesRecord = RecordType<ApproachState>(
  key: 'approaches',
  version: 1,
  encode: (state) => state.toJson(),
  decode: ApproachState.fromJson,
);

final approachesProvider = NotifierProvider<ApproachesController, ApproachState>(ApproachesController.new);

class ApproachesController extends Notifier<ApproachState> with PersistedNotifier<ApproachState> {
  @override
  RecordType<ApproachState> get record => approachesRecord;

  /// How long Undo is offered after the whole approach is switched off
  /// (audit BPS-13): a few seconds, long enough to read the toast and tap.
  /// Design choice, grade C (no behaviour evidence on the length; the
  /// one-tap off stays, README §7.5).
  static const undoWindow = Duration(seconds: 5);

  /// The choice just switched off, kept in memory only (never stored) for
  /// [undoWindow] so Undo can bring it back exactly; then let go (store the
  /// least, README §8). A rebuild (consent withdrawn, the condition
  /// unreported, "Delete all my data") lets it go too.
  ({Object token, Condition condition, ApproachChoice choice})? _stopped;
  Timer? _stoppedTimer;

  @override
  ApproachState build() {
    _letGoStopped();
    ref.onDispose(_letGoStopped);
    final consented = ref.watch(profileProvider.select((p) => p.consent.conditionsAndMedicines));
    final reported = ref.watch(profileProvider.select((p) => p.conditions));
    final records = ref.watch(userRecordsProvider);
    if (!consented) {
      // Consent withdrawn (or never given): nothing about conditions is
      // kept (0003 part 6; README §8).
      if (records.repository.read(record.key) != null) _remove(records);
      return ApproachState.empty;
    }
    final stored = loadStored() ?? ApproachState.empty;
    final kept = ApproachState({
      for (final e in stored.choices.entries)
        if (reported.contains(e.key)) e.key: e.value,
    });
    if (kept.choices.length != stored.choices.length) {
      // The person no longer reports a condition: its choices go too.
      unawaited(records.save(record, kept).catchError(_logged));
    }
    return kept;
  }

  void _remove(UserRecords records) => unawaited(records.remove(record).catchError(_logged));

  static void _logged(Object error) => debugPrint('Nouri: could not update "approaches" ($error).');

  DateTime get _today => ref.read(currentDateProvider);

  /// Start (or save) the approach for [condition] with the person's own
  /// switches and answers. Only for a condition the person may see; false
  /// when nothing was stored (the consent or the report has gone since the
  /// preview opened).
  bool start(Condition condition, ApproachChoice choice) {
    if (!ref.read(availableConditionsProvider).contains(condition)) return false;
    state = state.withChoice(condition, choice);
    return true;
  }

  /// Switches one change on or off. A fixed change has no switch.
  void setChange(Condition condition, String changeId, {required bool on}) {
    final choice = state.choices[condition];
    final change = approachFor(condition)?.change(changeId);
    if (choice == null || change == null || !change.switchable) return;
    final off = {...choice.offChanges}..remove(changeId);
    final onSet = {...choice.onChanges}..remove(changeId);
    if (change.defaultOn && !on) off.add(changeId);
    if (!change.defaultOn && on) onSet.add(changeId);
    state = state.withChoice(condition, choice.copyWith(offChanges: off, onChanges: onSet));
  }

  /// The whole approach off, in one tap. Its choices are deleted from the
  /// store at once (README §7.5). Returns a token for [undoStop], or null
  /// when nothing was on: for [undoWindow] the choice is held in memory
  /// only, then let go (audit BPS-13).
  Object? stop(Condition condition) {
    final choice = state.choices[condition];
    if (choice == null) return null;
    _letGoStopped();
    final token = Object();
    _stopped = (token: token, condition: condition, choice: choice);
    _stoppedTimer = Timer(undoWindow, () => forgetStopped(token));
    state = state.without(condition);
    return token;
  }

  /// Undo for the [stop] that gave [token]: brings back the exact choice
  /// (answers, switches and dates). False, bringing back nothing, once the
  /// window has ended or the choice was let go, when the consent or the
  /// condition has gone since (a withdrawal or "Delete all my data" never
  /// restores anything), or when the person has started the approach again.
  bool undoStop(Object token) {
    final stopped = _stopped;
    if (stopped == null || !identical(stopped.token, token)) return false;
    _letGoStopped();
    if (!ref.mounted) return false;
    if (!ref.read(availableConditionsProvider).contains(stopped.condition)) return false;
    if (state.choices.containsKey(stopped.condition)) return false;
    state = state.withChoice(stopped.condition, stopped.choice);
    return true;
  }

  /// The Undo for [token] is over (its toast ended): the choice is let go.
  void forgetStopped(Object token) {
    if (identical(_stopped?.token, token)) _letGoStopped();
  }

  /// Whether a switched-off choice is still held for Undo (tests).
  @visibleForTesting
  bool get holdsStopped => _stopped != null;

  void _letGoStopped() {
    _stoppedTimer?.cancel();
    _stoppedTimer = null;
    _stopped = null;
  }

  /// "Still useful?" answered with keep: asked again in 3 months (README
  /// §7.5; design choice, grade C).
  void keepStillUseful(Condition condition) => _update(condition, (c) => c.copyWith(stillUsefulAskedOn: _today));

  /// "Is this still a low period?" Yes: it goes on from today. No: it ends
  /// (README §3.2 and §7.5; design choice, grade C).
  void answerLowPeriod(Condition condition, {required bool still}) => _update(
    condition,
    (c) => c.copyWith(
      answers: still
          ? c.answers.copyWith(lowPeriodConfirmedOn: _today)
          : c.answers.copyWith(lowPeriodSince: null, lowPeriodConfirmedOn: null),
    ),
  );

  /// "Low energy today" (chronic pain or ME/CFS) starts the low-period
  /// state from today, with the same 7 + 7 day rule (spec "Chronic pain or
  /// ME/CFS", `pacing.low-energy-day`; design choice, grade C). Only the
  /// person starts it; nothing infers it.
  void markLowPeriod(Condition condition) => _update(
    condition,
    (c) => c.copyWith(answers: c.answers.copyWith(lowPeriodSince: _today, lowPeriodConfirmedOn: null)),
  );

  void _update(Condition condition, ApproachChoice Function(ApproachChoice) change) {
    final choice = state.choices[condition];
    if (choice == null) return;
    state = state.withChoice(condition, change(choice));
  }
}

/// What the person's active approaches add up to today, for this build.
/// The gates come first: this only ever adds protection (0003 part 7).
///
/// What reaches the person today is listed once, in [appliedEffectConsumers];
/// the rest waits for the screens that use it, and the "How Nouri adapts to
/// you" screen says so (audit B4 / BPS-1).
final adaptationProvider = Provider<Adaptation>(
  (ref) => resolveAdaptation(
    profile: ref.watch(profileProvider),
    gates: ref.watch(gatesProvider),
    state: ref.watch(approachesProvider),
    enabled: ref.watch(enabledConditionsProvider),
    today: ref.watch(currentDateProvider),
  ),
);

/// [Adaptation.resolve], falling back to no approach should a clash ever
/// reach a phone.
Adaptation resolveAdaptation({
  required Profile profile,
  required SafetyGates gates,
  required ApproachState state,
  required Set<Condition> enabled,
  required DateTime today,
}) {
  if (enabled.isEmpty) return Adaptation.none(gates);
  try {
    return Adaptation.resolve(profile: profile, gates: gates, state: state, enabled: enabled, today: today);
  } on UnresolvedClash catch (error) {
    // The engine tests prove no wave-1 combination clashes (0003 part 7).
    // Should one ever reach a phone, Nouri falls back to no approach: the
    // gates still hold, so nothing safety-related is lost.
    debugPrint('Nouri: approaches could not be combined ($error); using none.');
    return Adaptation.none(gates);
  }
}

/// The merged result as it would stand if [condition]'s choice were
/// [draft]: the preview shows each change as it would really stand after
/// Start, with a low period or the eating-disorder gate holding the
/// reminder offer down, or a stricter goal pace or feedback form from
/// another approach (0015 decision 2 and criterion 3; README §7.4; design
/// choice, grade C).
Adaptation draftAdaptation(WidgetRef ref, Condition condition, ApproachChoice draft) => resolveAdaptation(
  profile: ref.watch(profileProvider),
  gates: ref.watch(gatesProvider),
  state: ref.watch(approachesProvider).withChoice(condition, draft),
  enabled: ref.watch(enabledConditionsProvider),
  today: ref.watch(currentDateProvider),
);

/// The changes a safety rule settles for this person ([settledBySafety]):
/// the screens show them as the rule holds them, with no switch.
final safetySettledProvider = Provider<Map<String, SafetySettles>>(
  (ref) => settledBySafety(ref.watch(profileProvider), ref.watch(gatesProvider)),
);

/// Why alcohol must be zero for this person ([zeroAlcoholFor]: 0003 part 5
/// for pregnancy and breastfeeding, area 01 rule 12 for under 18 and liver
/// disease), or null.
final zeroAlcoholProvider = Provider<ZeroAlcohol?>(
  (ref) => zeroAlcoholFor(ref.watch(profileProvider), ref.watch(gatesProvider)),
);

/// The approach effects this app applies today, each with the provider
/// that carries it to a screen or to the reminders (profile_state.dart).
/// The one list: a change shows "In use now" only when everything it sets
/// is here, and a test fails when an effect is listed but nothing outside
/// the conditions screens reads its provider (audit B4 / BPS-1; 0015
/// decision 2 and criterion 3: say what is really in force; design choice,
/// grade C).
///
/// Checked against the code, not the docs: the "up to 3" reminder offer
/// (reminderOfferCapProvider) has no reader yet, so it is not here.
const appliedEffectConsumers = <AppliedEffect, String>{
  // Today, Plan recipes, setup goals, Me and the AI helper hide kcal and
  // protein ranges.
  AppliedEffect.wordsOnlyFeedback: 'numbersShownProvider',
  // The reminder step-up stays within the low-period offer
  // (ReminderContext.offerCap).
  AppliedEffect.lowPeriodReminderCap: 'reminderStepUpCapProvider',
  // No reminder inside the person's sleep window (ReminderContext.extraQuiet).
  AppliedEffect.sleepQuietWindows: 'reminderExtraQuietProvider',
};

/// The effects in [appliedEffectConsumers].
Set<AppliedEffect> get appliedEffects => appliedEffectConsumers.keys.toSet();

/// Changes whose words promise more than their dimension values: the
/// values are applied, but the part quoted here has no consumer yet, so
/// the change says "Part of this is in use now", never "In use now"
/// (review of audit B4 / BPS-1; 0015 decision 2 and criterion 3; design
/// choice, grade C). Each entry is the English words of the unbuilt part,
/// and a test checks they are still in the change's summary. Remove an
/// entry only together with the code that does what it quotes.
const unbuiltPromises = <String, String>{
  // Words only is applied (numbersShownProvider); no feedback names one
  // thing that went OK yet.
  'depression.words-in-low-period': 'names one thing that went OK',
  // Words only is applied; nothing counts regular-eating days yet.
  'binge.words-only': 'counting regular-eating days instead of intake',
};

/// Where one change stands for the person, for the preview and the "How
/// Nouri adapts to you" screen (README §7.2 and §7.4).
enum ChangeStatus {
  /// On, and its answers fit today, and the app applies all it sets: Nouri
  /// uses it now.
  inUse,

  /// On, and its answers fit today, but the app applies only part of what
  /// it sets ([appliedEffects]); the rest waits for its screen.
  partlyInUse,

  /// On, but nothing in the app applies it yet: Nouri will use it when the
  /// screen that needs it is built (audit B4 / BPS-1). Never "In use now".
  notBuilt,

  /// On, but used only when the answers fit (a low period, medicine times).
  onWhenFits,

  /// On, but the answers do not fit, and nothing in the app applies it yet
  /// either. Never says Nouri will use it: with these answers it would not
  /// (verify round 1, R1-1; 0015 criterion 3).
  notBuiltNotFits,

  /// On and its answers fit, but a stricter rule in the merged result
  /// keeps it from taking full effect now (a low period or a gate holding
  /// the reminder offer below what this change offers, or another
  /// approach's stricter goal pace or feedback form).
  heldBack,

  /// Switched off by the person.
  off,

  /// Off unless the person switches it on.
  offByDefault,

  /// Taken away by the eating-disorder gate, whatever the switch says
  /// (0003 part 4; README §3.6 and §4 D10).
  edGate,

  /// Held on by a safety rule, whatever the switch or answers say (zero
  /// alcohol: 0003 part 5 or area 01 rule 12; [SafetySettles.keptOn]).
  safetyOn,

  /// Held on by a safety rule like [safetyOn], but nothing in the app
  /// applies it yet (audit B4 / BPS-1).
  safetyOnNotBuilt,

  /// Kept off by a 0003 rule, whatever the switch or answers say: the rule
  /// makes it impossible or untrue ([SafetySettles.keptOff]).
  safetyOff,
}

/// [change]'s status under [choice] on [today]. Matches what
/// [Adaptation.resolve] applies: in use exactly when it is in the active
/// change list and the merged result does not hold it back. With
/// [reminderOfferUpTo] (the merged [Adaptation.reminderOfferUpTo]), a
/// change offering more reminders than that is held back, not "in use"
/// (0015 decision 2 and criterion 3: say what is really in force; design
/// choice, grade C). With [merged] (the merged [Adaptation.dimensions]), a
/// change whose goal pace or feedback form the merged result makes
/// stricter is held back too: "no new goals" in a low period outranks an
/// if-then goal, and words only outrank ranges. So is a change whose lapse
/// script is not the one the merged result uses (only one is in force).
/// [settled] ([safetySettledProvider]) comes after the eating-disorder gate
/// and before the person's switch, as in the resolver.
///
/// "In use now" also needs the app to apply what the change sets: with
/// [applied] (default [appliedEffects]), a change that applies today but
/// that nothing in the app applies is [ChangeStatus.notBuilt], and one
/// applied in part is [ChangeStatus.partlyInUse] (audit B4 / BPS-1). A
/// change that does not fit the answers or is held back says so first:
/// neither claims "in use". Labels only: what the
/// resolver and the safety rules do is unchanged (0003 part 7).
ChangeStatus changeStatus(
  ApproachChange change,
  ApproachChoice choice, {
  required DateTime today,
  required bool eatingDisorderGate,
  int? reminderOfferUpTo,
  Dimensions? merged,
  Map<String, SafetySettles> settled = const {},
  Set<AppliedEffect>? applied,
}) {
  final effect = change.effectFor(choice.answers);
  final appliedNow = applied ?? appliedEffects;
  var wiring = wiringOf(effect, appliedNow);
  // Words that promise an unbuilt part make an applied change partly used.
  if (wiring == EffectWiring.all && unbuiltPromises.containsKey(change.id)) wiring = EffectWiring.partly;
  // Whether Nouri could use the change once it applies. A change whose
  // answers set nothing yet (no sleep window given) counts by its
  // dimensions: only if the app applies a value of one of them.
  final usable = switch (wiring) {
    EffectWiring.all || EffectWiring.partly => true,
    EffectWiring.none => false,
    EffectWiring.setsNothing =>
      change.displayOnly || change.dimensions.any({for (final e in appliedNow) e.dimension}.contains),
  };
  // Trigger-food distance and food widening both go under the gate (0003
  // part 4; spec "New dimension values" D10).
  if (eatingDisorderGate && (effect.foodRange.triggerFoodDistance || effect.foodRange.widening)) {
    return ChangeStatus.edGate;
  }
  switch (settled[change.id]) {
    case SafetySettles.keptOn:
      return wiring == EffectWiring.all || (wiring == EffectWiring.setsNothing && change.displayOnly)
          ? ChangeStatus.safetyOn
          : ChangeStatus.safetyOnNotBuilt;
    case SafetySettles.keptOff:
      return ChangeStatus.safetyOff;
    case null:
  }
  if (!change.isOnFor(choice)) return change.defaultOn ? ChangeStatus.off : ChangeStatus.offByDefault;
  // "Used when your answers fit" is a promise too: a change nothing in the
  // app applies is not built, whatever the answers (review of audit B4).
  // Nor is it "on, will be used" when the answers rule it out (R1-1).
  if (!change.appliesTo(choice.answers, today)) {
    return usable ? ChangeStatus.onWhenFits : ChangeStatus.notBuiltNotFits;
  }
  if (reminderOfferUpTo != null && effect.reminderCount.offerUpTo > reminderOfferUpTo) return ChangeStatus.heldBack;
  if (merged != null) {
    final pace = effect.goal.pace;
    if (pace != GoalPace.normal && merged.goal.pace.index > pace.index) return ChangeStatus.heldBack;
    final form = effect.feedback.form;
    if (form != FeedbackForm.numbers && merged.feedback.form.index > form.index) return ChangeStatus.heldBack;
    // Only one lapse script is in force (D7 takes the max), so a change
    // whose script lost is held back (verify round 5).
    final script = effect.lapse.script;
    if (script != LapseScript.standard && merged.lapse.script != script) return ChangeStatus.heldBack;
  }
  // It applies now. Whether Nouri uses it depends on what the app applies
  // ([appliedEffects], [unbuiltPromises]).
  return switch (wiring) {
    EffectWiring.all => ChangeStatus.inUse,
    EffectWiring.partly => ChangeStatus.partlyInUse,
    EffectWiring.none => ChangeStatus.notBuilt,
    EffectWiring.setsNothing when change.displayOnly => ChangeStatus.inUse,
    EffectWiring.setsNothing => usable ? ChangeStatus.onWhenFits : ChangeStatus.notBuilt,
  };
}

/// The change is on (its switch shows on): in use, in part or later.
bool changeIsOn(ChangeStatus status) => switch (status) {
  ChangeStatus.inUse ||
  ChangeStatus.partlyInUse ||
  ChangeStatus.notBuilt ||
  ChangeStatus.onWhenFits ||
  ChangeStatus.notBuiltNotFits ||
  ChangeStatus.heldBack => true,
  ChangeStatus.off ||
  ChangeStatus.offByDefault ||
  ChangeStatus.edGate ||
  ChangeStatus.safetyOn ||
  ChangeStatus.safetyOnNotBuilt ||
  ChangeStatus.safetyOff => false,
};
