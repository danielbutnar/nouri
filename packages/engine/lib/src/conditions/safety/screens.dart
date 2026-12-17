// Short screens used as gates (0003 part 2.1; 0015 decision 7): PHQ-2,
// GAD-2 and AUDIT-C. The answers go in, only "positive" comes out. No type
// here exposes a total, so no score can reach any text (0003 part 2.1:
// "screen answers are gates, never scores shown to the person").
//
// Romanian: none of the three has a validated Romanian version
// (mood-anxiety.md F6; addiction.md §1.1). As decided for the SCOFF (0003
// part 4.1), they are used as unvalidated gates, marked as such, with the
// original wording available. The Romanian text needs the same forward
// and blind back-translation as the SCOFF, so none is written here yet.
import '../../profile/profile.dart';

/// No Romanian version of these screens has been validated (0003 part 2.1).
const romanianScreensValidated = false;

/// The four answers of PHQ-2 and GAD-2 items, scored 0–3 as published.
const frequencyAnswers = ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'];

/// The PHQ-2 stem and items (Kroenke 2003), as published.
const phq2Stem = 'Over the last 2 weeks, how often have you been bothered by any of the following problems?';
const phq2Items = ['Little interest or pleasure in doing things', 'Feeling down, depressed, or hopeless'];

/// The GAD-2 stem and items (Kroenke 2007), as published.
const gad2Stem = phq2Stem;
const gad2Items = ['Feeling nervous, anxious or on edge', 'Not being able to stop or control worrying'];

/// Positive at 3 or more on PHQ-2 and on GAD-2. mood-anxiety.md F6: PHQ-2
/// ≥ 3 sensitivity 0.72, specificity 0.85 [M10] (grade A); GAD-2 ≥ 3
/// sensitivity 0.76, specificity 0.81 [M11] (grade B). The higher cut-off
/// gives fewer false alarms in a small family app.
const _twoItemCutOff = 3;

int _item(int value, String name, int max) {
  if (value < 0 || value > max) throw RangeError.range(value, 0, max, name);
  return value;
}

/// What is kept of a screen: when it was taken and whether it was positive.
class ScreenResult {
  const ScreenResult({required this.takenOn, required this.positive});

  final DateTime takenOn;
  final bool positive;

  @override
  bool operator ==(Object other) => other is ScreenResult && other.takenOn == takenOn && other.positive == positive;

  @override
  int get hashCode => Object.hash(takenOn, positive);
}

/// PHQ-2: two items, 0–3 each (mood-anxiety.md F6 [M10], grade A).
class Phq2 {
  Phq2(int interest, int low) : positive = _item(interest, 'interest', 3) + _item(low, 'low', 3) >= _twoItemCutOff;

  /// 3 or more in total. The total itself is not kept.
  final bool positive;

  ScreenResult result(DateTime on) => ScreenResult(takenOn: on, positive: positive);
}

/// GAD-2: two items, 0–3 each (mood-anxiety.md F6 [M11], grade B).
class Gad2 {
  Gad2(int nervous, int worrying)
    : positive = _item(nervous, 'nervous', 3) + _item(worrying, 'worrying', 3) >= _twoItemCutOff;

  /// 3 or more in total. The total itself is not kept.
  final bool positive;

  ScreenResult result(DateTime on) => ScreenResult(takenOn: on, positive: positive);
}

/// The AUDIT-C questions and answers (Bush 1998), as published.
const auditCItems = [
  (
    question: 'How often do you have a drink containing alcohol?',
    answers: ['Never', 'Monthly or less', '2 to 4 times a month', '2 to 3 times a week', '4 or more times a week'],
  ),
  (
    question: 'How many standard drinks containing alcohol do you have on a typical day?',
    answers: ['1 or 2', '3 or 4', '5 or 6', '7 to 9', '10 or more'],
  ),
  (
    question: 'How often do you have six or more drinks on one occasion?',
    answers: ['Never', 'Less than monthly', 'Monthly', 'Weekly', 'Daily or almost daily'],
  ),
];

/// AUDIT-C cut-offs by sex (addiction.md §1.1 [X3], grade C: ≥ 5 for men,
/// ≥ 4 for women, best in one Belgian population).
const auditCCutOffMen = 5;
const auditCCutOffWomen = 4;

/// AUDIT-C: three items, 0–4 each (addiction.md §1.1 [X1] A, [X2] B, [X3] C).
class AuditC {
  AuditC(int often, int typical, int sixOrMore)
    : _atLeastWomen = _total(often, typical, sixOrMore) >= auditCCutOffWomen,
      _atLeastMen = _total(often, typical, sixOrMore) >= auditCCutOffMen;

  static int _total(int a, int b, int c) => _item(a, 'often', 4) + _item(b, 'typical', 4) + _item(c, 'sixOrMore', 4);

  final bool _atLeastWomen;
  final bool _atLeastMen;

  /// Positive for a person of [sex]. For [Sex.other], the [referenceSex]
  /// (the sex whose reference values the person chose) sets the cut-off.
  /// When that is not known, the lower cut-off is used, the more protective
  /// one (design choice, grade C).
  bool positiveFor(Sex? sex, {Sex? referenceSex}) {
    final effective = sex == Sex.other ? referenceSex : sex;
    return effective == Sex.male ? _atLeastMen : _atLeastWomen;
  }

  ScreenResult result(DateTime on, Sex? sex, {Sex? referenceSex}) => ScreenResult(
    takenOn: on,
    positive: positiveFor(sex, referenceSex: referenceSex),
  );
}
