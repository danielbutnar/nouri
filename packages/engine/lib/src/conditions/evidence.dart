// Where a behaviour choice comes from. Every approach change carries its
// evidence as data, so the app can show it and the tests can check it
// (docs/phases/phase-6-conditions-design.md; decision 0015).

/// Evidence grades, as in research/behaviour/README.md.
enum Grade {
  /// Meta-analyses of randomised trials (or of diagnostic accuracy).
  a,

  /// Randomised trials, or strong and consistent studies.
  b,

  /// Observational, lab, expert opinion, frameworks, or a Nouri design choice.
  c,
}

/// One source for a behaviour choice.
class Evidence {
  const Evidence({required this.file, required this.ref, required this.grade, this.note = ''});

  /// A choice the evidence does not settle: "design choice, grade C".
  const Evidence.designChoice({required this.file, required this.ref, this.note = 'design choice'}) : grade = Grade.c;

  /// The research file, relative to research/ (for example
  /// `behaviour/conditions/adhd.md`).
  final String file;

  /// The reference or section in that file, like `[H5]` or `§3.1`.
  final String ref;
  final Grade grade;

  /// A short note in plain English, when the reference alone is not enough.
  final String note;

  @override
  bool operator ==(Object other) =>
      other is Evidence && other.file == file && other.ref == ref && other.grade == grade && other.note == note;

  @override
  int get hashCode => Object.hash(file, ref, grade, note);

  @override
  String toString() => '$file $ref (${grade.name.toUpperCase()})${note.isEmpty ? '' : ': $note'}';
}

/// The research files the approaches cite (relative to research/).
abstract final class EvidenceFiles {
  static const conditions = 'behaviour/conditions/README.md';
  static const adhd = 'behaviour/conditions/adhd.md';
  static const mood = 'behaviour/conditions/mood-anxiety.md';
  static const addiction = 'behaviour/conditions/addiction.md';
  static const gaps = 'behaviour/gaps.md';
  static const otherModel = 'behaviour/conditions/other-and-model.md';
  static const painFatigue = 'behaviour/conditions/pain-fatigue.md';
  static const medicinesWeight = 'behaviour/conditions/medicines-weight.md';
  static const wave2 = 'behaviour/conditions/wave2-evidence.md';
}
