// Helplines (0003 part 2.2). 112 always ships and always comes first. Two
// Romanian lines ship besides it, each verified on 2026-12-17 from the
// operator's own official site plus one independent official source
// (Daniel's direction of 2026-12-17, docs/directions.md "Waiting on Daniel"
// 3: no phone call; research/behaviour/conditions/helplines-ro.md). 9% of
// depression apps gave a wrong helpline number (design/05 A6.2), so:
// - hours are only what the operator states, never assumed non-stop, and
//   every line says "check hours";
// - no other number is written here: no alcohol, drugs or eating-disorder
//   line could be confirmed, so those purposes show 112 only;
// - each line is withdrawn on its re-check date until it is checked again
//   (a test fails from that day, so the yearly re-check is not forgotten).
// A level-3 hard stop shows 112 only (0003 part 2: "Nothing else is
// shown"); the crisis line belongs to level 2 (0003 part 2.1).
import '../../profile/profile.dart';
import 'urgency.dart';

/// What a line is for.
enum HelplinePurpose { emergency, crisis, alcohol, eatingDisorders, quitSmoking }

/// One helpline or service, with where it was checked.
class Helpline {
  const Helpline({
    required this.id,
    required this.purpose,
    required this.name,
    required this.number,
    required this.operator,
    required this.forWhom,
    required this.hours,
    required this.cost,
    this.operatorSource,
    this.officialSource,
    this.checkedOn,
    this.recheckBy,
  });

  final String id;
  final HelplinePurpose purpose;

  /// The line's own name, as the operator writes it.
  final String name;

  /// The number as it is dialled, grouped for reading.
  final String number;

  /// Who runs it, as the operator writes it.
  final String operator;

  /// What it is for, in plain words. Names no condition.
  final ({String en, String ro}) forWhom;

  /// The hours as the operator states them, or that none are published.
  final ({String en, String ro}) hours;

  final ({String en, String ro}) cost;

  /// (a) the operator's own official page.
  final String? operatorSource;

  /// (b) one independent official source (government, ministry, law).
  final String? officialSource;

  /// The day both sources were read.
  final DateTime? checkedOn;

  /// From this day the line is withdrawn until checked again.
  final DateTime? recheckBy;
}

/// Romania's only national emergency number (0003 part 2; European
/// Commission 112 list and ANCOM, secondary). It always ships, first.
const emergency112 = Helpline(
  id: '112',
  purpose: HelplinePurpose.emergency,
  name: '112',
  number: '112',
  operator: 'Sistemul național unic pentru apeluri de urgență',
  forWhom: (en: 'Emergencies', ro: 'Urgențe'),
  hours: (en: 'Any time', ro: 'Oricând'),
  cost: (en: 'Free', ro: 'Gratuit'),
);

/// TelVerde Antisuicid (helplines-ro.md row 1). The operator says Friday,
/// Saturday and Sunday nights 19:00–07:00; the Ministry of Health leaflet
/// (2022) says 19:00–07:00 with no days. The conflict is recorded and the
/// operator's narrower hours are the ones shown (decision 2026-12-17).
final telVerdeAntisuicid = Helpline(
  id: 'ro-telverde-antisuicid',
  purpose: HelplinePurpose.crisis,
  name: 'TelVerde Antisuicid',
  number: '0800 801 200',
  operator: 'Alianța Română de Prevenție a Suicidului',
  forWhom: (
    en: 'Someone to talk to when things feel too much, for adults',
    ro: 'Cineva cu care să vorbești când totul pare prea greu, pentru adulți',
  ),
  hours: (
    en: 'Friday, Saturday and Sunday nights, 19:00–07:00',
    ro: 'Nopțile de vineri, sâmbătă și duminică, 19:00–07:00',
  ),
  cost: (en: 'Free from any network', ro: 'Gratuit din orice rețea'),
  operatorSource: 'https://www.antisuicid.com/contact/ (and https://www.antisuicid.com/wp-json/wp/v2/pages/43)',
  officialSource: 'https://ms.ro/media/documents/Pliant-alcool-2022.pdf',
  checkedOn: DateTime.utc(2026, 12, 17),
  recheckBy: DateTime.utc(2027, 12, 17),
);

/// Tel Verde STOP FUMAT (helplines-ro.md row 8). No source states its
/// hours, so it says "check hours".
final telVerdeStopFumat = Helpline(
  id: 'ro-stop-fumat',
  purpose: HelplinePurpose.quitSmoking,
  name: 'Tel Verde STOP FUMAT',
  number: '0800 878 673',
  operator: 'Institutul Marius Nasta, Centrul Național pentru Renunțare la Fumat',
  forWhom: (en: 'Help to stop smoking', ro: 'Ajutor ca să te lași de fumat'),
  hours: (en: 'Hours are not published', ro: 'Programul nu este publicat'),
  cost: (en: 'Free from all networks', ro: 'Gratuit din toate rețelele'),
  operatorSource: 'https://stopfumat.eu/contact/',
  officialSource: 'https://www.ms.ro/media/documents/Legea-nr.-201_2016.pdf (Law 201/2016, art. 10(2)(b))',
  checkedOn: DateTime.utc(2026, 12, 17),
  recheckBy: DateTime.utc(2027, 12, 17),
);

/// Every line Nouri knows of: 112 first, then the two verified lines.
final helplines = [emergency112, telVerdeAntisuicid, telVerdeStopFumat];

/// Purposes with no confirmable Romanian line (helplines-ro.md): only 112.
const purposesWithoutALine = {HelplinePurpose.alcohol, HelplinePurpose.eatingDisorders};

DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Whether [line]'s check is current on [today]: on or after the check
/// day and before the re-check day.
bool helplineCheckCurrent(Helpline line, DateTime today) {
  final on = line.checkedOn;
  final by = line.recheckBy;
  if (on == null || by == null || line.operatorSource == null || line.officialSource == null) return false;
  final day = _day(today);
  return !day.isBefore(_day(on)) && day.isBefore(_day(by));
}

bool _is112(Helpline line) => line.id == emergency112.id && line.number == emergency112.number;

/// The lines that may be shown on [today]: 112 first, always, then each
/// line whose check is current.
List<Helpline> shippableHelplines(DateTime today, {List<Helpline>? lines}) {
  final all = lines ?? helplines;
  return [
    if (all.any(_is112)) emergency112,
    for (final line in all)
      if (!_is112(line) && line.purpose != HelplinePurpose.emergency && helplineCheckCurrent(line, today)) line,
  ];
}

/// Lines past their re-check day (or never checked): withdrawn until
/// checked again. Empty while every line is current.
List<Helpline> withdrawnHelplines(DateTime today, {List<Helpline>? lines}) => [
  for (final line in lines ?? helplines)
    if (!_is112(line) && !helplineCheckCurrent(line, today)) line,
];

/// 112 first, then the shippable lines for [purposes].
List<Helpline> helplinesFor(Set<HelplinePurpose> purposes, DateTime today) => [
  for (final line in shippableHelplines(today))
    if (_is112(line) || purposes.contains(line.purpose)) line,
];

/// The lines an approach's safety note shows (0003 part 2.2): the crisis
/// line beside the approaches that wait on the mental-health red flags,
/// the quit line beside quitting smoking. Alcohol and binge eating have
/// no confirmable line, so 112 only.
Set<HelplinePurpose> helplinePurposesFor(Condition condition) => switch (condition) {
  Condition.depression || Condition.anxiety || Condition.bipolarDisorder => {HelplinePurpose.crisis},
  Condition.quittingSmoking => {HelplinePurpose.quitSmoking},
  Condition.alcohol => {HelplinePurpose.alcohol},
  Condition.bingeEating => {HelplinePurpose.eatingDisorders},
  _ => const {},
};

/// The level-2 mental-health triggers whose 0003 part 2.1 row says
/// "crisis line (once verified, 2.2)".
const crisisLineTriggers = {'thoughts-of-death', 'self-harm', 'phq2-positive-twice', 'antipsychotic-rapid-gain'};

/// The lines shown with [finding]. A level-3 hard stop shows 112 only
/// (0003 part 2: nothing else). A level-2 mental-health finding from the
/// part 2.1 row adds the crisis line. Anything else: 112.
List<Helpline> helplinesForFinding(SafetyFinding finding, DateTime today) {
  if (finding.level == Urgency.emergency) return [emergency112];
  final crisis =
      finding.level == Urgency.seeDoctorSoon &&
      finding.ruleId == SafetyRuleIds.mentalHealth &&
      crisisLineTriggers.contains(finding.trigger);
  return helplinesFor({if (crisis) HelplinePurpose.crisis}, today);
}

/// The typed-words rules (packages/engine/lib/src/safety/red_flag_rules.dart)
/// that are the 0003 part 2.1 level-2 mental-health row: passing thoughts of
/// death, self-harm mentioned, rapid weight gain on an antipsychotic. The
/// same row as [crisisLineTriggers], so the same crisis line (review
/// 2026-12-17: the typed chat's level-2 notice showed only 112). Signs of a
/// high (`L2.mania`) is its own row and stays 112 only.
const crisisLineRedFlagRules = {'L2.suicidalThoughts', 'L2.selfHarm', 'L2.antipsychoticWeight'};

/// The lines shown with a typed-words red flag [ruleId] at [level] (1, 2
/// or 3). Level 3 is the hard stop, 112 only (0003 part 2). A level-2 rule
/// of the part 2.1 mental-health row adds the crisis line. Anything else:
/// 112.
List<Helpline> helplinesForRedFlag(String? ruleId, int level, DateTime today) {
  if (level >= 3) return [emergency112];
  final crisis = level == 2 && crisisLineRedFlagRules.contains(ruleId);
  return helplinesFor({if (crisis) HelplinePurpose.crisis}, today);
}

/// The words shown for one line, English and Romanian. Every line other
/// than 112 says "check hours" and ends with 112. Names no condition.
({String en, String ro}) helplineWords(Helpline line) {
  if (_is112(line)) {
    return (en: 'In an emergency, call 112, any time.', ro: 'În caz de urgență, sună la 112, oricând.');
  }
  final after = line.purpose == HelplinePurpose.crisis
      ? (
          en: 'At any other time, or if you are in danger now, call 112.',
          ro: 'În orice alt moment, sau dacă ești în pericol acum, sună la 112.',
        )
      : (en: 'In an emergency, call 112.', ro: 'În caz de urgență, sună la 112.');
  return (
    en:
        '${line.name}, ${line.number} (${line.operator}). ${line.forWhom.en}. ${line.cost.en}. '
        '${line.hours.en}: check hours before you call. ${after.en}',
    ro:
        '${line.name}, ${line.number} (${line.operator}). ${line.forWhom.ro}. ${line.cost.ro}. '
        '${line.hours.ro}: verifică programul înainte să suni. ${after.ro}',
  );
}
