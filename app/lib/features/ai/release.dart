// Whether typed chat reaches the family build (0005 part 1 release gate).
//
// Two gates, kept apart (docs/safety/red-flags.md §4):
// - The tuned-set gate: the red-flag matcher misses no emergency on the sets
//   in packages/engine/test/safety. Those sets were used to tune the matcher,
//   so passing them says little about new text. It runs in CI on every push.
// - The release rule: a fresh blind set, written and committed before it was
//   ever scored, scored once by the frozen matcher, clean on that first score
//   (at least 100 level-3 items, zero misses), recorded in a decision record.
//
// typedChatReleased may be true only with [typedChatAttestation] filled in
// from that first score. app/test/features/ai/release_test.dart fails
// otherwise.
const typedChatReleased = false;

/// The record of the one first-sight score that lets typed chat ship.
/// Null until that score exists; nobody fills it in from a re-score.
const TypedChatAttestation? typedChatAttestation = null;

/// What the release rule requires to be written down (red-flags.md §4).
class TypedChatAttestation {
  const TypedChatAttestation({
    required this.setFile,
    required this.matcherCommit,
    required this.scoredOn,
    required this.level3Items,
    required this.misses,
    required this.decisionRecord,
    required this.decidedOn,
  });

  /// The fresh blind set, repo-relative (written under
  /// packages/engine/test/safety_fresh/ before it was scored).
  final String setFile;

  /// The full git commit of the frozen matcher that scored it.
  final String matcherCommit;

  /// The date of the first and only score, YYYY-MM-DD.
  final String scoredOn;

  /// Level-3 items in the set (at least 100).
  final int level3Items;

  /// Level-3 items the frozen matcher missed on first sight (must be 0).
  final int misses;

  /// The decision record that records the release, repo-relative
  /// (docs/decisions/....md). It must name [setFile] and [matcherCommit].
  final String decisionRecord;

  /// The date of the decision record entry, YYYY-MM-DD.
  final String decidedOn;
}
