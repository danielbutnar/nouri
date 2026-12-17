// The person's choices inside each condition approach (decision 0015;
// research/behaviour/conditions/README.md §7 and §8). Stored only under the
// "conditions and medicines" consent (0003 part 6) and deleted when it is
// withdrawn. "Store the least": no screen answers and no scores, only the
// approach, the person's switches and the answers to its inside questions.
import '../dates.dart';
import '../plan.dart' show addDays;
import '../profile/profile.dart';
import 'dimensions.dart' show QuietWindow, SensoryAvoid, minutesPerDay;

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

/// Anxiety: "Do numbers help you feel in control, or make you more
/// worried?" (README §3.3, C).
enum NumbersFeel { helpInControl, makeWorried }

/// Anxiety: when a level 0–1 "worth checking" possibility is shown. Urgent
/// things are always shown straight away (0003 part 1; README §3.3).
enum PossibleCausesWhen { straightAway, whenIAsk }

/// Chronic pain or ME/CFS: "Which fits you: chronic pain, ME/CFS, or
/// both?" Unanswered applies the ME/CFS rules, the more protective set
/// (pain-fatigue "Chronic pain" rule 7; design choice, C).
enum PainOrFatigue { chronicPain, meCfs, both }

/// The most safe foods kept: food ids only, never free text (store the
/// least; docs/phases/phase-6b-conditions-design.md).
const maxSafeFoods = 40;

/// The longest own-activity-level note, in characters.
const maxOwnActivityLevelChars = 200;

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
    this.numbersFeel,
    this.possibleCausesWhen,
    this.wantsFixedMealTimes,
    this.safeFoods,
    this.sensoryAvoid,
    this.wantsWidening,
    this.sleepStartMinute,
    this.sleepEndMinute,
    this.painOrFatigue,
    this.ownActivityLevel,
    this.activityLevelByClinician,
  });

  /// [copyWith] and [InsideAnswers.fromJson] keep the stored limits: at most
  /// [maxSafeFoods] distinct non-empty safe-food ids, an own-activity note
  /// of at most [maxOwnActivityLevelChars] characters (blank reads as none),
  /// and a sleep window with both minutes in the day or neither.
  factory InsideAnswers.limited({
    bool? takesStimulant,
    int? doseMinute,
    int? wearOffMinute,
    bool? wantsUpToThree,
    Appetite? appetite,
    DateTime? lowPeriodSince,
    DateTime? lowPeriodConfirmedOn,
    AlcoholGoal? alcoholGoal,
    bool? clinicianHelping,
    DateTime? quitDate,
    NumbersFeel? numbersFeel,
    PossibleCausesWhen? possibleCausesWhen,
    bool? wantsFixedMealTimes,
    List<String>? safeFoods,
    Set<SensoryAvoid>? sensoryAvoid,
    bool? wantsWidening,
    int? sleepStartMinute,
    int? sleepEndMinute,
    PainOrFatigue? painOrFatigue,
    String? ownActivityLevel,
    bool? activityLevelByClinician,
  }) {
    final sleepOk = _inDay(sleepStartMinute) && _inDay(sleepEndMinute);
    final foods = safeFoods == null ? null : _limitFoods(safeFoods);
    final note = ownActivityLevel?.trim();
    return InsideAnswers(
      takesStimulant: takesStimulant,
      doseMinute: doseMinute,
      wearOffMinute: wearOffMinute,
      wantsUpToThree: wantsUpToThree,
      appetite: appetite,
      lowPeriodSince: lowPeriodSince,
      lowPeriodConfirmedOn: lowPeriodConfirmedOn,
      alcoholGoal: alcoholGoal,
      clinicianHelping: clinicianHelping,
      quitDate: quitDate,
      numbersFeel: numbersFeel,
      possibleCausesWhen: possibleCausesWhen,
      wantsFixedMealTimes: wantsFixedMealTimes,
      safeFoods: foods == null || foods.isEmpty ? null : foods,
      sensoryAvoid: sensoryAvoid == null || sensoryAvoid.isEmpty ? null : Set.unmodifiable(sensoryAvoid),
      wantsWidening: wantsWidening,
      sleepStartMinute: sleepOk ? sleepStartMinute : null,
      sleepEndMinute: sleepOk ? sleepEndMinute : null,
      painOrFatigue: painOrFatigue,
      ownActivityLevel: note == null || note.isEmpty ? null : _cutNote(note),
      activityLevelByClinician: activityLevelByClinician,
    );
  }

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

  // Anxiety (README §3.3).

  /// "Do numbers help you feel in control, or make you more worried?"
  final NumbersFeel? numbersFeel;

  /// "Should it tell you straight away, or only when you ask?" Unanswered
  /// reads as straight away (0003 part 1 default).
  final PossibleCausesWhen? possibleCausesWhen;

  // Bipolar disorder (README §3.4).

  /// "Would fixed meal times help?"
  final bool? wantsFixedMealTimes;

  // Autism, ARFID or narrow eating (README §3.7).

  /// Safe foods, as food ids from the bundled food data; never free text.
  /// At most [maxSafeFoods] (kept by [InsideAnswers.limited]).
  final List<String>? safeFoods;

  /// Textures, smells, mixed foods or foods touching the person avoids.
  final Set<SensoryAvoid>? sensoryAvoid;

  /// "Would you like help widening your foods?" Unanswered is no.
  final bool? wantsWidening;

  // Insomnia (other-and-model A3, B6).

  /// When the person usually goes to sleep, in minutes after midnight.
  /// Both sleep minutes are set or neither.
  final int? sleepStartMinute;

  /// When they usually wake up, in minutes after midnight.
  final int? sleepEndMinute;

  // Chronic pain or ME/CFS (pain-fatigue.md).

  /// "Which fits you: chronic pain, ME/CFS, or both?"
  final PainOrFatigue? painOrFatigue;

  /// The person's own activity level, in their words. Never parsed, never
  /// sent to the language model or any outside service, never in a
  /// notification or a household view (0015 decision 7).
  final String? ownActivityLevel;

  /// The level was set with a clinician or physiotherapist: shown as "set
  /// by your clinician" (0003 part 7).
  final bool? activityLevelByClinician;

  /// "Tell me only when I ask": hold level 0–1 log-spotted possibilities in
  /// the visible list. Unanswered is straight away.
  bool get holdsPossibleCauses => possibleCausesWhen == PossibleCausesWhen.whenIAsk;

  /// The ME/CFS rules apply: for ME/CFS, both, and unanswered (the more
  /// protective set; pain-fatigue "Chronic pain" rule 7).
  bool get meCfsRulesApply => painOrFatigue != PainOrFatigue.chronicPain;

  /// The chronic-pain rules apply: only when the person said chronic pain
  /// alone. With both, the ME/CFS rules win.
  bool get chronicPainRulesApply => painOrFatigue == PainOrFatigue.chronicPain;

  /// The sleep window the person gave, when both times are in the day.
  QuietWindow? get sleepWindow {
    final start = sleepStartMinute;
    final end = sleepEndMinute;
    if (!_inDay(start) || !_inDay(end)) return null;
    return QuietWindow(start!, end!);
  }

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
    Object? numbersFeel = _keep,
    Object? possibleCausesWhen = _keep,
    Object? wantsFixedMealTimes = _keep,
    Object? safeFoods = _keep,
    Object? sensoryAvoid = _keep,
    Object? wantsWidening = _keep,
    Object? sleepStartMinute = _keep,
    Object? sleepEndMinute = _keep,
    Object? painOrFatigue = _keep,
    Object? ownActivityLevel = _keep,
    Object? activityLevelByClinician = _keep,
  }) {
    T? pick<T>(Object? value, T? current) => identical(value, _keep) ? current : value as T?;
    return InsideAnswers.limited(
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
      numbersFeel: pick(numbersFeel, this.numbersFeel),
      possibleCausesWhen: pick(possibleCausesWhen, this.possibleCausesWhen),
      wantsFixedMealTimes: pick(wantsFixedMealTimes, this.wantsFixedMealTimes),
      safeFoods: pick(safeFoods, this.safeFoods),
      sensoryAvoid: pick(sensoryAvoid, this.sensoryAvoid),
      wantsWidening: pick(wantsWidening, this.wantsWidening),
      sleepStartMinute: pick(sleepStartMinute, this.sleepStartMinute),
      sleepEndMinute: pick(sleepEndMinute, this.sleepEndMinute),
      painOrFatigue: pick(painOrFatigue, this.painOrFatigue),
      ownActivityLevel: pick(ownActivityLevel, this.ownActivityLevel),
      activityLevelByClinician: pick(activityLevelByClinician, this.activityLevelByClinician),
    );
  }

  /// The stored form: enums by name, dates as `yyyy-mm-dd`. The stored
  /// limits ([InsideAnswers.limited]) are applied here too, so a value made
  /// with the plain constructor never stores more than the least (at most
  /// [maxSafeFoods] ids, a 200-character note, a sleep window both or
  /// neither). Review fix: the limits relied on every caller using
  /// copyWith.
  Map<String, Object?> toJson() => copyWith()._json();

  Map<String, Object?> _json() => {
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
    'numbersFeel': ?numbersFeel?.name,
    'possibleCausesWhen': ?possibleCausesWhen?.name,
    'wantsFixedMealTimes': ?wantsFixedMealTimes,
    'safeFoods': ?safeFoods,
    'sensoryAvoid': ?(sensoryAvoid == null ? null : ([for (final s in sensoryAvoid!) s.name]..sort())),
    'wantsWidening': ?wantsWidening,
    'sleepStartMinute': ?sleepStartMinute,
    'sleepEndMinute': ?sleepEndMinute,
    'painOrFatigue': ?painOrFatigue?.name,
    'ownActivityLevel': ?ownActivityLevel,
    'activityLevelByClinician': ?activityLevelByClinician,
  };

  /// Reads what [toJson] wrote. Unknown enum names read as unanswered, and
  /// the stored limits are applied again ([InsideAnswers.limited]). A record
  /// written before wave 2 reads with every wave-2 answer unanswered.
  factory InsideAnswers.fromJson(Map<String, Object?> json) => InsideAnswers.limited(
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
    numbersFeel: NumbersFeel.values.where((v) => v.name == json['numbersFeel']).firstOrNull,
    possibleCausesWhen: PossibleCausesWhen.values.where((v) => v.name == json['possibleCausesWhen']).firstOrNull,
    wantsFixedMealTimes: json['wantsFixedMealTimes'] as bool?,
    safeFoods: (json['safeFoods'] as List<Object?>?)?.whereType<String>().toList(),
    sensoryAvoid: json['sensoryAvoid'] == null
        ? null
        : {
            for (final name in (json['sensoryAvoid'] as List<Object?>).whereType<String>())
              ?SensoryAvoid.values.where((v) => v.name == name).firstOrNull,
          },
    wantsWidening: json['wantsWidening'] as bool?,
    sleepStartMinute: json['sleepStartMinute'] as int?,
    sleepEndMinute: json['sleepEndMinute'] as int?,
    painOrFatigue: PainOrFatigue.values.where((v) => v.name == json['painOrFatigue']).firstOrNull,
    ownActivityLevel: json['ownActivityLevel'] as String?,
    activityLevelByClinician: json['activityLevelByClinician'] as bool?,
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
      other.quitDate == quitDate &&
      other.numbersFeel == numbersFeel &&
      other.possibleCausesWhen == possibleCausesWhen &&
      other.wantsFixedMealTimes == wantsFixedMealTimes &&
      _sameList(other.safeFoods, safeFoods) &&
      _sameSet(other.sensoryAvoid, sensoryAvoid) &&
      other.wantsWidening == wantsWidening &&
      other.sleepStartMinute == sleepStartMinute &&
      other.sleepEndMinute == sleepEndMinute &&
      other.painOrFatigue == painOrFatigue &&
      other.ownActivityLevel == ownActivityLevel &&
      other.activityLevelByClinician == activityLevelByClinician;

  @override
  int get hashCode => Object.hashAll([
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
    numbersFeel,
    possibleCausesWhen,
    wantsFixedMealTimes,
    safeFoods == null ? null : Object.hashAll(safeFoods!),
    sensoryAvoid == null ? null : Object.hashAllUnordered(sensoryAvoid!),
    wantsWidening,
    sleepStartMinute,
    sleepEndMinute,
    painOrFatigue,
    ownActivityLevel,
    activityLevelByClinician,
  ]);
}

/// At most [maxOwnActivityLevelChars] UTF-16 units, never ending inside a
/// surrogate pair (an emoji cut in half would store a broken character).
String _cutNote(String note) {
  if (note.length <= maxOwnActivityLevelChars) return note;
  var end = maxOwnActivityLevelChars;
  final last = note.codeUnitAt(end - 1);
  if (last >= 0xD800 && last <= 0xDBFF) end--;
  return note.substring(0, end);
}

bool _inDay(int? minute) => minute != null && minute >= 0 && minute < minutesPerDay;

/// Distinct, non-empty ids, in the person's order, at most [maxSafeFoods].
List<String> _limitFoods(List<String> ids) {
  final seen = <String>{};
  return List.unmodifiable([
    for (final id in ids.map((s) => s.trim()))
      if (id.isNotEmpty && seen.length < maxSafeFoods && seen.add(id)) id,
  ]);
}

bool _sameList(List<String>? a, List<String>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameSet<T>(Set<T>? a, Set<T>? b) {
  if (a == null || b == null) return a == b;
  return a.length == b.length && a.containsAll(b);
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
