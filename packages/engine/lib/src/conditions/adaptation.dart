// The resolver: which approaches are active, and what they add up to
// (decision 0015; research/behaviour/conditions/README.md §4 and §7).
//
// Active = enabled in this build ∩ reported by the person ∩ opted in ∩ the
// "conditions and medicines" consent. Nothing is inferred and nothing
// switches on by itself. The resolver reads SafetyGates and never changes
// them: it may only make protective outputs more protective (0003 part 7).
import '../profile/gates.dart';
import '../profile/profile.dart';
import 'approach_state.dart';
import 'approaches.dart';
import 'dimensions.dart';

/// The eating-disorder gate applies (0003 part 4): an eating answer locks
/// numbers or blocks a deficit. One test, shared with the cutting-down
/// goals (cut_down/eligibility.dart), so both read the gate the same way.
bool eatingDisorderGateOn(SafetyGates gates) =>
    gates.numbersLocks.contains(NumbersLock.eatingAnswers) || gates.deficitBlocks.contains(DeficitBlock.eatingAnswers);

/// One active approach and the changes that apply today.
class ActiveApproach {
  const ActiveApproach({required this.approach, required this.choice, required this.changes});

  final ConditionApproach approach;
  final ApproachChoice choice;

  /// Changes the person keeps on and whose conditions hold today.
  final List<ApproachChange> changes;

  Condition get condition => approach.condition;
}

/// "Because you told Nouri about ADHD: …", for the "How Nouri adapts to
/// you" screen (model [O24], C). Never in notifications, never shown to
/// household members (0014).
class AdaptationLine {
  const AdaptationLine({required this.condition, required this.changeId, required this.text, required this.textRo});

  final Condition condition;
  final String changeId;
  final String text;
  final String textRo;
}

/// Why alcohol must be zero for this person, whatever goal they pick.
/// Pregnancy and breastfeeding: a 0003 part 5 food-safety hard rule (level
/// 1 in 0003 part 7, so it outranks any approach). Under 18 and liver
/// disease: a research safety rule, area 01 rule 12 ("IF pregnant OR under
/// legal age OR liver disease ... advise zero"; via
/// research/behaviour/conditions/addiction.md "Already covered"), not a
/// 0003 rule; Nouri applies it as a tightening, which the 0003 ground rule
/// allows. Area 05 asks for full abstinence only in advanced fibrosis or
/// cirrhosis (C7, rule 17) and only discourages alcohol in MASLD, so
/// "zero for any liver disease" is the more protective reading.
/// Trying to conceive: research/areas/04-who-you-are.md L3 ("No alcohol in
/// pregnancy or when trying to conceive", grade A: WHO Europe, no known
/// safe amount, type or timing [56]; Danish cohort [55]) and its rule 6
/// ("IF pregnant OR trying to conceive THEN alcohol target = 0"); area 01
/// lists the same group with "alcohol zero" as essential [69]. Added to
/// 0003 part 5 as a tightening (2026-12-17). Unknown age: no birth date
/// fails closed as under 18 (design choice, grade C; a tightening, as the
/// deficit block already does for unknown age).
enum ZeroAlcohol { pregnancy, breastfeeding, tryingToConceive, age, unknownAge, liverDisease }

/// The first [ZeroAlcohol] reason that holds, or null.
ZeroAlcohol? zeroAlcoholFor(Profile profile, SafetyGates gates) {
  if (profile.asksPregnancy && profile.pregnancy == Pregnancy.pregnant) return ZeroAlcohol.pregnancy;
  if (profile.asksPregnancy && profile.pregnancy == Pregnancy.breastfeeding) return ZeroAlcohol.breastfeeding;
  if (profile.asksPregnancy && profile.pregnancy == Pregnancy.tryingToConceive) return ZeroAlcohol.tryingToConceive;
  if (gates.ageGroup == AgeGroup.minor || gates.ageGroup == AgeGroup.under16) return ZeroAlcohol.age;
  if (gates.ageGroup == null) return ZeroAlcohol.unknownAge;
  if (profile.conditions.contains(Condition.liverDisease)) return ZeroAlcohol.liverDisease;
  return null;
}

/// How a 0003 rule settles one change, whatever the person's switch or
/// answers.
enum SafetySettles {
  /// The rule needs this change: it applies and has no switch.
  keptOn,

  /// The rule makes this change impossible or untrue: it never applies.
  keptOff,
}

/// The changes a safety rule settles for [profile], by change id, so the
/// resolver and every screen say what is really in force (0015 decision 2
/// and criterion 3; 0003 part 7: an approach never outranks a level-1
/// rule, and a tightening is always allowed). Design choice, grade C.
///
/// - Zero alcohol ([zeroAlcoholFor]; 0003 part 5 for pregnancy,
///   breastfeeding and trying to conceive, area 01 rule 12 for under 18
///   and liver disease, unknown age failing closed as under 18, C):
///   alcohol stays out of everything, and the drink-less goal and the
///   drinking-evening plan never apply.
/// - No deficit allowed (any 0003 deficit block): "you can keep a deficit"
///   is untrue, so the quit-window pause is not offered; the block already
///   holds more.
/// - Numbers kept off (any numbers lock; 0003 part 5 "never weight" under
///   18): weight is not shown at all, so "weight shows only as a trend" is
///   untrue, and the anxiety "numbers worry" words-only mode is already
///   held by the lock.
/// - No deficit allowed: the memory approach's "no new deficit" default is
///   already held by the 0003 block (it never lifts or replaces one).
/// - Food widening (autism, ARFID or narrow eating) is kept off under the
///   eating-disorder gate, a low adult BMI (under 18.5) or age under 18
///   (exposure is clinician-led: wave2-evidence [Q12], [O33], C; under 18
///   is a review fix and a tightening, design choice C). Unknown age or
///   body size, and eating questions not yet answered, count as not
///   cleared, the more protective reading (design choice, C; a
///   tightening).
Map<String, SafetySettles> settledBySafety(Profile profile, SafetyGates gates) => {
  if (zeroAlcoholFor(profile, gates) != null) ...{
    'alcohol.not-at-all': SafetySettles.keptOn,
    'alcohol.drink-less-goal': SafetySettles.keptOff,
    'alcohol.food-before-drinks': SafetySettles.keptOff,
  },
  if (!gates.weightLossAllowed) ...{
    'smoking.protect-the-quit': SafetySettles.keptOff,
    'memory.no-new-deficit': SafetySettles.keptOff,
  },
  if (!gates.numbersAllowed) ...{
    'smoking.weight-trend': SafetySettles.keptOff,
    'anxiety.weight-trend': SafetySettles.keptOff,
    'anxiety.numbers-worry': SafetySettles.keptOff,
  },
  if (wideningKeptOff(gates)) 'autism.widening': SafetySettles.keptOff,
};

/// Food widening may not apply: the eating-disorder gate, an adult BMI
/// under 18.5, age under 18, age or body size unknown, or the eating
/// questions not yet answered (review fix: an unscreened person may have
/// an eating disorder the gate cannot see yet; screening comes before any
/// food-range feature, design choice C, a tightening). Falling weight or
/// intake and an open 0003 part 4.4 check-in are not resolver inputs; the
/// `arfid-widening-guard` safety rule handles them.
bool wideningKeptOff(SafetyGates gates) =>
    Adaptation._edGate(gates) ||
    gates.numbersLocks.contains(NumbersLock.notScreened) ||
    gates.deficitBlocks.contains(DeficitBlock.notScreened) ||
    gates.ageGroup == null ||
    gates.ageGroup == AgeGroup.minor ||
    gates.ageGroup == AgeGroup.under16 ||
    gates.deficitBlocks.contains(DeficitBlock.lowBodyWeight) ||
    gates.deficitBlocks.contains(DeficitBlock.noBodySize);

/// A change a safety rule takes away by what it does, whatever its id:
/// trigger-food distance and widening under the eating-disorder gate, and
/// widening whenever [wideningKeptOff]. Review fix: the under-18, low-BMI
/// and unscreened removals no longer rest only on the `autism.widening` id
/// in [settledBySafety], so a change with another id that sets widening is
/// removed too. Dropping such a change from the active list keeps the "How
/// Nouri adapts to you" lines and any screen that reads the change list
/// honest; Dimensions.combine also removes both values under the gate
/// (README §3.6, §3.7 and §4 D10; gaps S2; [Q12], C).
bool removedBySafety(Dimensions effect, SafetyGates gates) =>
    (Adaptation._edGate(gates) && effect.foodRange.triggerFoodDistance) ||
    (effect.foodRange.widening && wideningKeptOff(gates));

/// A deficit paused by an approach default. The person can switch the
/// change off. This is not a 0003 block: those are in SafetyGates and
/// cannot be switched off here.
class DeficitPause {
  const DeficitPause({required this.changeIds, required this.until});

  /// The changes that pause it.
  final List<String> changeIds;

  /// The last day of the pause; null while its condition holds (for
  /// example, while appetite is low).
  final DateTime? until;
}

/// What the active approaches add up to, today.
class Adaptation {
  const Adaptation._({
    required this.gates,
    required this.dimensions,
    required this.active,
    required this.lines,
    required this.deficitPaused,
    required this.eatingDisorderGate,
  });

  /// No approach: the 0012 defaults.
  factory Adaptation.none(SafetyGates gates) => Adaptation._(
    gates: gates,
    dimensions: Dimensions.neutral,
    active: const [],
    lines: const [],
    deficitPaused: null,
    eatingDisorderGate: eatingDisorderGateOn(gates),
  );

  /// Resolves [state] for [profile] on [today]. [enabled] is the set of
  /// conditions whose approach this build switches on (the family build
  /// enables none). Throws [UnresolvedClash] if the rules cannot settle a
  /// combination, so no ambiguity ships (0003 part 7).
  factory Adaptation.resolve({
    required Profile profile,
    required SafetyGates gates,
    required ApproachState state,
    required Set<Condition> enabled,
    required DateTime today,
  }) {
    final ed = eatingDisorderGateOn(gates);
    if (!profile.consent.conditionsAndMedicines) return Adaptation.none(gates);
    final settled = settledBySafety(profile, gates);
    final active = <ActiveApproach>[];
    for (final approach in allApproaches) {
      final condition = approach.condition;
      final choice = state.choices[condition];
      if (choice == null || !enabled.contains(condition) || !profile.conditions.contains(condition)) continue;
      active.add(
        ActiveApproach(
          approach: approach,
          choice: choice,
          changes: [
            for (final change in approach.changes)
              if (settled[change.id] == SafetySettles.keptOn ||
                  (settled[change.id] == null &&
                      change.isOnFor(choice) &&
                      change.appliesTo(choice.answers, today) &&
                      !removedBySafety(change.effectFor(choice.answers), gates)))
                change,
          ],
        ),
      );
    }
    if (active.isEmpty) return Adaptation.none(gates);

    final dimensions = Dimensions.combine([
      for (final a in active)
        for (final change in a.changes) change.effectFor(a.choice.answers),
    ], eatingDisorderGate: ed);
    if (!dimensions.isAtLeastAsProtectiveAs(Dimensions.neutral)) {
      throw UnresolvedClash('An approach made a protective output less protective');
    }

    final pausing = <String>[];
    var openEnded = false;
    DateTime? latest;
    for (final a in active) {
      for (final change in a.changes) {
        final effect = change.effectFor(a.choice.answers);
        if (!effect.goal.deficitPausedByDefault) continue;
        pausing.add(change.id);
        final end = effect.bodySignals.quitWindowEnds;
        if (end == null) {
          openEnded = true;
        } else if (latest == null || end.isAfter(latest)) {
          latest = end;
        }
      }
    }

    return Adaptation._(
      gates: gates,
      dimensions: dimensions,
      active: active,
      lines: [
        for (final a in active)
          for (final change in a.changes)
            AdaptationLine(
              condition: a.condition,
              changeId: change.id,
              text: 'Because you told Nouri about ${a.approach.name}: ${change.summary}',
              textRo: 'Pentru că i-ai spus lui Nouri despre ${a.approach.nameRo}: ${change.summaryRo}',
            ),
      ],
      deficitPaused: pausing.isEmpty ? null : DeficitPause(changeIds: pausing, until: openEnded ? null : latest),
      eatingDisorderGate: ed,
    );
  }

  static bool _edGate(SafetyGates gates) =>
      gates.numbersLocks.contains(NumbersLock.eatingAnswers) ||
      gates.deficitBlocks.contains(DeficitBlock.eatingAnswers);

  /// The gates this was resolved with, unchanged.
  final SafetyGates gates;
  final Dimensions dimensions;
  final List<ActiveApproach> active;
  final List<AdaptationLine> lines;

  /// A deficit paused by default by an approach, or null.
  final DeficitPause? deficitPaused;

  /// The eating-disorder gate applies (0003 part 4): it overrides every
  /// approach.
  final bool eatingDisorderGate;

  Set<Condition> get activeConditions => {for (final a in active) a.condition};

  /// Numbers shown, given the person's own [choice]: the gates decide
  /// first, and words-only feedback keeps them hidden.
  bool numbersShown(bool choice) =>
      gates.numbersShown(choice) && !eatingDisorderGate && dimensions.feedback.form != FeedbackForm.words;

  /// The most reminders a day Nouri may offer: the approaches' offer, at
  /// most 1 in a low period, never above the gates. The default stays 1
  /// and the person's own choice rules (0012).
  int get reminderOfferUpTo => dimensions.reminderCount.cappedBy(gates.maxReminders);

  /// A new deficit may be suggested by default: the gates allow one and no
  /// approach pauses it.
  bool get deficitByDefault => gates.weightLossAllowed && deficitPaused == null;

  /// The short tags the language model may see. Never the condition
  /// (0015 decision 7).
  List<String> get modelTags => dimensions.modelTags;
}
