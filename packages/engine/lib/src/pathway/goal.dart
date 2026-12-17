// The person's goal on the path (spine gap SG-11): their why, an optional
// outcome, and this week's process goal tied to the active step.
//
// Evidence (grades as the research files give them):
// - Three layers: why (a value), an optional outcome hidden in hide-numbers
//   mode, and a weekly process goal (research/behaviour/03 S9; A for goal
//   setting, d = 0.34; B for behaviour plus outcome goals).
// - The person sets the number; Nouri suggests one step above baseline,
//   never above 6 of 7 ([suggestedDays]; C for the rule).
// - An "open goal" ("see how many days you can do") for people who report
//   pressure (03 S9; C for open versus SMART).
// - Outcome goals about weight carry eating-disorder risk: hidden under
//   the gate and whenever numbers are off (03 S9 ethical risks; 0003).
import '../profile/profile.dart';
import 'gates.dart';

/// This week's process goal for the active step: at least some days (an
/// add, swap or plan step), at most some (a reduction), or open.
class ProcessGoal {
  /// Do it on at least [days] days this week (1–7).
  const ProcessGoal.days(int this.days) : open = false, atMost = false, assert(days >= 1 && days <= 7);

  /// Have it on at most [days] days, or times, this week (0–7; a phase 8
  /// reduction counts per week).
  const ProcessGoal.atMost(int this.days) : open = false, atMost = true, assert(days >= 0);

  /// "See how many days you can do": no number at all.
  const ProcessGoal.open() : days = null, open = true, atMost = false;

  /// The number; null when [open].
  final int? days;
  final bool open;

  /// [days] is a ceiling, not a floor.
  final bool atMost;

  /// Whether [done] meets it (an open goal is met by anything done).
  bool metBy(double done) => open ? done > 0 : (atMost ? done <= days! : done >= days!);

  Map<String, Object?> toJson() => open ? {'open': true} : {atMost ? 'atMost' : 'days': days};

  /// Reads a goal written by [toJson]; a number out of range throws a
  /// [FormatException] (the asserts above run only in debug builds).
  static ProcessGoal fromJson(Map<String, Object?> json) {
    if (json['open'] == true) return const ProcessGoal.open();
    if (json['atMost'] case final int n) {
      if (n < 0) throw FormatException('atMost below 0', n);
      return ProcessGoal.atMost(n);
    }
    final days = json['days'];
    if (days is! int || days < 1 || days > 7) throw FormatException('days outside 1–7', days);
    return ProcessGoal.days(days);
  }

  @override
  bool operator ==(Object other) =>
      other is ProcessGoal && other.days == days && other.open == open && other.atMost == atMost;

  @override
  int get hashCode => Object.hash(days, open, atMost);

  @override
  String toString() => open ? 'ProcessGoal.open' : 'ProcessGoal(${atMost ? '≤' : '≥'}$days)';
}

/// The person's goal.
class PathGoal {
  const PathGoal({this.why, this.outcomes = const {}});

  static const none = PathGoal();

  /// Their own reason (05 S1), when given.
  final Why? why;

  /// The outcome goals chosen in setup (the profile's goals).
  final Set<Goal> outcomes;

  /// The outcomes that may be shown and steer the ladder: weight loss only
  /// when the gates allow it.
  Set<Goal> allowedOutcomes(PathGates gates) => {
    for (final g in outcomes)
      if (g != Goal.loseWeight || gates.weightLossAllowed) g,
  };

  /// Whether the outcome line is shown at all: not under the eating-disorder
  /// gate, unanswered eating questions or under 18, and only when the
  /// person has numbers on ([numbersChoice]) and the gates allow numbers.
  bool outcomeShown(PathGates gates, {required bool numbersChoice}) =>
      !gates.noRestriction &&
      !gates.wordsOnly &&
      gates.numbersAllowed &&
      numbersChoice &&
      allowedOutcomes(gates).isNotEmpty;

  Map<String, Object?> toJson() => {
    'why': ?why?.name,
    'outcomes': [
      for (final g in Goal.values)
        if (outcomes.contains(g)) g.name,
    ],
  };

  static PathGoal fromJson(Map<String, Object?> json) => PathGoal(
    why: Why.values.where((w) => w.name == json['why']).firstOrNull,
    outcomes: {
      for (final n in (json['outcomes'] as List?) ?? const [])
        for (final g in Goal.values)
          if (g.name == n) g,
    },
  );

  @override
  bool operator ==(Object other) =>
      other is PathGoal &&
      other.why == why &&
      other.outcomes.length == outcomes.length &&
      other.outcomes.containsAll(outcomes);

  @override
  int get hashCode => Object.hash(why, Object.hashAllUnordered(outcomes));
}
