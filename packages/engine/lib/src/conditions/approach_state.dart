// The person's choices inside each condition approach (decision 0015;
// research/behaviour/conditions/README.md §7 and §8). Stored only under the
// "conditions and medicines" consent (0003 part 6) and deleted when it is
// withdrawn. "Store the least": no screen answers and no scores, only the
// approach, the person's switches and the answers to its inside questions.
import '../dates.dart';
import '../plan.dart' show addDays;
import '../profile/profile.dart';

/// "Still useful?" is asked every 3 months, with 0012's quarterly check.
/// Design choice, grade C (README §7.5).
const stillUsefulDays = 91;

/// A low period asks "still?" after this many days. Design choice, grade C
/// (README §3.2, §7.5).
const lowPeriodAskDays = 7;

/// A low period ends this many days after it was last confirmed, so 7 more
/// days after "still?" went unanswered. Design choice, grade C (README §7.5).
const lowPeriodEndDays = 14;

/// Quitting smoking: no new deficit for 3 months after the quit date,
/// because most of the 4.7 kg average gain comes in that time. addiction
/// [X26] (B); README §3.8.
const quitWindowDays = 91;

/// "Has your appetite changed: less, more, or the same?" (mood [M1]).
enum Appetite { less, more, same }

/// "What is your goal: drink less, or not at all?" The person chooses
/// (addiction [X10], B).
enum AlcoholGoal { drinkLess, notAtAll }

const _keep = Object();

/// The answers to an approach's inside questions. Every one may be
/// unanswered (null). Each approach reads only its own.
class InsideAnswers {
  const InsideAnswers({
    this.takesStimulant,
    this.doseMinute,
    this.wearOffMinute,
    this.wantsUpToThree,
    this.appetite,
    this.lowPeriodSince,
    this.lowPeriodConfirmedOn,
    this.alcoholGoal,
    this.clinicianHelping,
    this.quitDate,
  });

  static const none = InsideAnswers();

  // ADHD (README §3.1).

  /// "Do you take ADHD medicine?"
  final bool? takesStimulant;

  /// About when it starts, in minutes after midnight.
  final int? doseMinute;

  /// About when it wears off, in minutes after midnight.
  final int? wearOffMinute;

  /// "Would up to 3 reminders a day help?"
  final bool? wantsUpToThree;

  // Depression (README §3.2).
  final Appetite? appetite;

  /// The day the person tapped "this is a low period", a calendar date.
  final DateTime? lowPeriodSince;

  /// The last day they answered "still?" with yes.
  final DateTime? lowPeriodConfirmedOn;

  // Alcohol (README §3.5).
  final AlcoholGoal? alcoholGoal;

  // Binge eating (README §3.6).

  /// "Is a doctor or therapist helping you with this?" Yes: Nouri follows
  /// their plan and says "set by your clinician". Not asked, so never set,
  /// until the clinician-plan path (0003 part 7) reads it (approaches.dart).
  final bool? clinicianHelping;

  // Quitting smoking (README §3.8).

  /// The quit date, a calendar date.
  final DateTime? quitDate;

  /// The day the low-period count runs from: the start, or the last "still"
  /// if that is later. A "still" dated before the start never shortens it.
  DateTime? get _lowPeriodFrom {
    final since = lowPeriodSince;
    if (since == null) return null;
    final confirmed = lowPeriodConfirmedOn;
    return confirmed != null && confirmed.isAfter(since) ? confirmed : since;
  }

  /// A low period is on: started, and confirmed within [lowPeriodEndDays].
  bool lowPeriodActive(DateTime today) {
    final since = lowPeriodSince;
    if (since == null) return false;
    final day = calendarDate(today);
    return !day.isBefore(since) && day.isBefore(addDays(_lowPeriodFrom!, lowPeriodEndDays));
  }

  /// Time to ask "Is this still a low period?".
  bool lowPeriodStillDue(DateTime today) =>
      lowPeriodActive(today) && !calendarDate(today).isBefore(addDays(_lowPeriodFrom!, lowPeriodAskDays));

  /// The low period ended without an answer: show a quiet note once.
  bool lowPeriodLapsed(DateTime today) =>
      _lowPeriodFrom != null && !calendarDate(today).isBefore(addDays(_lowPeriodFrom!, lowPeriodEndDays));

  /// Inside the 3 months that start on the quit date (or before it, so a
  /// deficit never stacks on a planned quit). No date given: treated as
  /// inside, the protective reading, until the person gives one.
  bool inQuitWindow(DateTime today) {
    final quit = quitDate;
    if (quit == null) return true;
    return calendarDate(today).isBefore(addDays(quit, quitWindowDays));
  }

  /// The last day of the quit window, when a quit date is known.
  DateTime? get quitWindowLastDay => quitDate == null ? null : addDays(quitDate!, quitWindowDays - 1);

  /// These answers with some changed. Pass null to clear an answer.
  InsideAnswers copyWith({
    Object? takesStimulant = _keep,
    Object? doseMinute = _keep,
    Object? wearOffMinute = _keep,
    Object? wantsUpToThree = _keep,
    Object? appetite = _keep,
    Object? lowPeriodSince = _keep,
    Object? lowPeriodConfirmedOn = _keep,
    Object? alcoholGoal = _keep,
    Object? clinicianHelping = _keep,
    Object? quitDate = _keep,
  }) {
    T? pick<T>(Object? value, T? current) => identical(value, _keep) ? current : value as T?;
    return InsideAnswers(
      takesStimulant: pick(takesStimulant, this.takesStimulant),
      doseMinute: pick(doseMinute, this.doseMinute),
      wearOffMinute: pick(wearOffMinute, this.wearOffMinute),
      wantsUpToThree: pick(wantsUpToThree, this.wantsUpToThree),
      appetite: pick(appetite, this.appetite),
      lowPeriodSince: pick(lowPeriodSince, this.lowPeriodSince),
      lowPeriodConfirmedOn: pick(lowPeriodConfirmedOn, this.lowPeriodConfirmedOn),
      alcoholGoal: pick(alcoholGoal, this.alcoholGoal),
      clinicianHelping: pick(clinicianHelping, this.clinicianHelping),
      quitDate: pick(quitDate, this.quitDate),
    );
  }

  /// The stored form: enums by name, dates as `yyyy-mm-dd`.
  Map<String, Object?> toJson() => {
    'takesStimulant': ?takesStimulant,
    'doseMinute': ?doseMinute,
    'wearOffMinute': ?wearOffMinute,
    'wantsUpToThree': ?wantsUpToThree,
    'appetite': ?appetite?.name,
    'lowPeriodSince': ?_date(lowPeriodSince),
    'lowPeriodConfirmedOn': ?_date(lowPeriodConfirmedOn),
    'alcoholGoal': ?alcoholGoal?.name,
    'clinicianHelping': ?clinicianHelping,
    'quitDate': ?_date(quitDate),
  };

  /// Reads what [toJson] wrote. Unknown enum names read as unanswered.
  factory InsideAnswers.fromJson(Map<String, Object?> json) => InsideAnswers(
    takesStimulant: json['takesStimulant'] as bool?,
    doseMinute: json['doseMinute'] as int?,
    wearOffMinute: json['wearOffMinute'] as int?,
    wantsUpToThree: json['wantsUpToThree'] as bool?,
    appetite: Appetite.values.where((v) => v.name == json['appetite']).firstOrNull,
    lowPeriodSince: _parse(json['lowPeriodSince']),
    lowPeriodConfirmedOn: _parse(json['lowPeriodConfirmedOn']),
    alcoholGoal: AlcoholGoal.values.where((v) => v.name == json['alcoholGoal']).firstOrNull,
    clinicianHelping: json['clinicianHelping'] as bool?,
    quitDate: _parse(json['quitDate']),
  );

  @override
  bool operator ==(Object other) =>
      other is InsideAnswers &&
      other.takesStimulant == takesStimulant &&
      other.doseMinute == doseMinute &&
      other.wearOffMinute == wearOffMinute &&
      other.wantsUpToThree == wantsUpToThree &&
      other.appetite == appetite &&
      other.lowPeriodSince == lowPeriodSince &&
      other.lowPeriodConfirmedOn == lowPeriodConfirmedOn &&
      other.alcoholGoal == alcoholGoal &&
      other.clinicianHelping == clinicianHelping &&
      other.quitDate == quitDate;

  @override
  int get hashCode => Object.hash(
    takesStimulant,
    doseMinute,
    wearOffMinute,
    wantsUpToThree,
    appetite,
    lowPeriodSince,
    lowPeriodConfirmedOn,
    alcoholGoal,
    clinicianHelping,
    quitDate,
  );
}

String? _date(DateTime? date) => date == null ? null : isoDate(date);

DateTime? _parse(Object? text) => text == null ? null : parseIsoDate(text as String);

Set<String> _strings(Object? list) => {for (final s in (list as List<Object?>?) ?? const []) s as String};

/// One approach the person opted in to, with their own switches.
class ApproachChoice {
  const ApproachChoice({
    required this.startedOn,
    this.offChanges = const {},
    this.onChanges = const {},
    this.answers = InsideAnswers.none,
    this.stillUsefulAskedOn,
  });

  /// The day the person pressed Start, a calendar date.
  final DateTime startedOn;

  /// Changes the person switched off (by change id).
  final Set<String> offChanges;

  /// Changes that are off by default and the person switched on.
  final Set<String> onChanges;
  final InsideAnswers answers;

  /// The last day "Still useful?" was asked.
  final DateTime? stillUsefulAskedOn;

  /// Time to ask "Still useful?" (every [stillUsefulDays]).
  bool stillUsefulDue(DateTime today) =>
      !calendarDate(today).isBefore(addDays(stillUsefulAskedOn ?? startedOn, stillUsefulDays));

  ApproachChoice copyWith({
    DateTime? startedOn,
    Set<String>? offChanges,
    Set<String>? onChanges,
    InsideAnswers? answers,
    DateTime? stillUsefulAskedOn,
  }) => ApproachChoice(
    startedOn: startedOn ?? this.startedOn,
    offChanges: offChanges ?? this.offChanges,
    onChanges: onChanges ?? this.onChanges,
    answers: answers ?? this.answers,
    stillUsefulAskedOn: stillUsefulAskedOn ?? this.stillUsefulAskedOn,
  );

  Map<String, Object?> toJson() => {
    'startedOn': isoDate(startedOn),
    'offChanges': offChanges.toList()..sort(),
    'onChanges': onChanges.toList()..sort(),
    'answers': answers.toJson(),
    'stillUsefulAskedOn': ?_date(stillUsefulAskedOn),
  };

  factory ApproachChoice.fromJson(Map<String, Object?> json) => ApproachChoice(
    startedOn: parseIsoDate(json['startedOn'] as String),
    offChanges: _strings(json['offChanges']),
    onChanges: _strings(json['onChanges']),
    answers: InsideAnswers.fromJson(json['answers'] as Map<String, Object?>? ?? const {}),
    stillUsefulAskedOn: _parse(json['stillUsefulAskedOn']),
  );

  @override
  bool operator ==(Object other) =>
      other is ApproachChoice &&
      other.startedOn == startedOn &&
      other.offChanges.length == offChanges.length &&
      other.offChanges.containsAll(offChanges) &&
      other.onChanges.length == onChanges.length &&
      other.onChanges.containsAll(onChanges) &&
      other.answers == answers &&
      other.stillUsefulAskedOn == stillUsefulAskedOn;

  @override
  int get hashCode => Object.hash(
    startedOn,
    Object.hashAllUnordered(offChanges),
    Object.hashAllUnordered(onChanges),
    answers,
    stillUsefulAskedOn,
  );
}

/// Every approach the person opted in to. Opting in is not the same as
/// active: the condition must also be reported, under consent, and the
/// approach enabled in this build (adaptation.dart).
class ApproachState {
  const ApproachState([this.choices = const {}]);

  static const empty = ApproachState();

  final Map<Condition, ApproachChoice> choices;

  ApproachState withChoice(Condition condition, ApproachChoice choice) =>
      ApproachState({...choices, condition: choice});

  /// This state with one approach turned off (its choices are deleted).
  ApproachState without(Condition condition) => ApproachState({
    for (final e in choices.entries)
      if (e.key != condition) e.key: e.value,
  });

  /// Nothing kept: the "conditions and medicines" consent was withdrawn, or
  /// everything was deleted (0003 part 6; README §8).
  ApproachState withoutAll() => empty;

  Map<String, Object?> toJson() => {
    'choices': {for (final e in choices.entries) e.key.name: e.value.toJson()},
  };

  /// Reads what [toJson] wrote. An unknown condition is dropped, so an
  /// older app reading a newer record keeps the rest.
  factory ApproachState.fromJson(Map<String, Object?> json) {
    final raw = json['choices'] as Map<String, Object?>? ?? const {};
    final choices = <Condition, ApproachChoice>{};
    for (final e in raw.entries) {
      final condition = Condition.values.where((c) => c.name == e.key).firstOrNull;
      if (condition != null) choices[condition] = ApproachChoice.fromJson(e.value as Map<String, Object?>);
    }
    return ApproachState(choices);
  }

  @override
  bool operator ==(Object other) =>
      other is ApproachState &&
      other.choices.length == choices.length &&
      choices.entries.every((e) => other.choices[e.key] == e.value);

  @override
  int get hashCode => Object.hashAllUnordered(choices.entries.map((e) => Object.hash(e.key, e.value)));
}
