// Helplines (0003 part 2.2). Only 112 ships until a person has phoned each
// Romanian line and confirmed its number and hours. 9% of depression apps
// gave a wrong helpline number (design/05 A6.2); the numbers found so far
// come from search summaries only (area 11 section M), and the hours of
// one line conflict. So no number other than 112 is written here: a line
// gets its number, hours and the date of the call only after that call,
// recorded with it in knowledge/. A line whose check is more than a year
// old is withdrawn until it is checked again.

/// What a line is for.
enum HelplinePurpose { emergency, crisis, alcohol, eatingDisorders, quitSmoking }

/// One helpline or service.
class Helpline {
  const Helpline({required this.id, required this.purpose, this.number, this.hours, this.verifiedOn});

  final String id;
  final HelplinePurpose purpose;

  /// Only set once a person has phoned the line.
  final String? number;
  final String? hours;

  /// The day a person phoned it and confirmed number and hours.
  final DateTime? verifiedOn;
}

/// A line stays shippable for a year after its check (0003 part 2.2).
const helplineRecheckDays = 365;

/// Romania's only national emergency number (0003 part 2; European
/// Commission 112 list and ANCOM, secondary). It always ships.
const emergency112 = Helpline(id: '112', purpose: HelplinePurpose.emergency, number: '112', hours: '24/7');

/// Every line Nouri knows of. The four Romanian services have no number
/// until phoned (task in TASK.md; 0015 question 2).
const helplines = [
  emergency112,
  Helpline(id: 'ro-crisis', purpose: HelplinePurpose.crisis),
  Helpline(id: 'ro-alcohol', purpose: HelplinePurpose.alcohol),
  Helpline(id: 'ro-eating-disorders', purpose: HelplinePurpose.eatingDisorders),
  Helpline(id: 'ro-quit-smoking', purpose: HelplinePurpose.quitSmoking),
];

/// The lines that may be shown on [today]: 112, plus lines with a number
/// verified within the last year (and not in the future).
List<Helpline> shippableHelplines(DateTime today, {List<Helpline> lines = helplines}) => [
  for (final line in lines)
    if (_is112(line) || _verified(line, today)) line,
];

bool _is112(Helpline line) => line.id == emergency112.id && line.number == emergency112.number;

bool _verified(Helpline line, DateTime today) {
  final on = line.verifiedOn;
  if (line.number == null || on == null) return false;
  final days = today.difference(on).inDays;
  return days >= 0 && days <= helplineRecheckDays;
}

/// Every line that is not shippable yet: the helpline rule is met only
/// when this is empty (readiness.dart).
List<Helpline> unverifiedHelplines(DateTime today, {List<Helpline> lines = helplines}) => [
  for (final line in lines)
    if (!shippableHelplines(today, lines: [line]).contains(line)) line,
];
