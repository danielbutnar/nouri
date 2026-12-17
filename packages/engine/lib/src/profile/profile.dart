// The person's own answers from first-run setup (0002 #5, Tier 0), kept on
// the device (0009) and editable from Me. Pure data: the safety gates that
// follow from it are in gates.dart, so every rule is in one place and
// tested without Flutter.
//
// What is deliberately not stored (0003 part 4.1, 0015 criterion 5 "store the
// least"): the answers to the five SCOFF questions. Only whether the screen
// was positive, and when it was taken, are kept, because those are what the
// protections need. Nothing here is ever shown back as a score or a label.
import '../dates.dart';
import 'binge_questions.dart';
import 'binge_screen.dart';

/// Sex at birth, asked inclusively (research/README.md §3.2): reference
/// values (EFSA) are set by sex, so "other" also picks which values to use.
enum Sex { female, male, other }

/// What the person wants from Nouri (TASK.md research scope; research/README.md §2).
enum Goal {
  everydayHealth,
  longevity,
  endurance,
  strength,

  /// Body composition with weight loss: the only goal that can mean a
  /// calorie deficit, so 0003 parts 4 and 5 can switch it off.
  loseWeight,
}

/// "What do you want more of in your life?" (research/behaviour/05 S1):
/// the person's own reason, which later suggestions link back to.
enum Why { energy, healthLater, performance, feelingInControl, other }

/// Pregnancy and breastfeeding change energy, nutrients and food safety
/// (0003 part 5); asked of everyone who is not male at birth.
enum Pregnancy { none, tryingToConceive, pregnant, breastfeeding }

enum EatingPattern { omnivore, pescatarian, vegetarian, vegan, other }

/// Religious or planned fasting. Orthodox at its three strictness levels
/// (0002 #9).
enum Fasting { none, orthodoxGeneral, orthodoxStrict, orthodoxMonastic, ramadan, other }

/// Rough activity, for the energy starting point and sport rules (§3.2).
enum Activity { mostlySitting, onFeetSome, active, veryActive }

/// A short list of conditions a doctor has diagnosed (0002 #5, research
/// §3.2) and the conditions 0015 has approaches for. Self-report only, never
/// inferred (0015 decision 2). No approach is active yet: they are stored
/// so Nouri can offer them when each one ships.
enum Condition {
  // research/README.md §3.2 checklist (the eating-disorder item is asked on
  // its own, with the eating questions).
  diabetes,
  highBloodPressure,
  kidneyDisease,
  heartFailure,
  liverDisease,
  coeliacDisease,
  // 0015's optional line: "Anything that affects how you'd like Nouri to work?"
  adhd,
  depression,
  anxiety,
  bipolarDisorder,
  alcohol,
  bingeEating,
  autism,
  quittingSmoking,
  insomnia,
  chronicPainOrMeCfs,
  memoryProblems,
}

/// Kinds of limit a clinician may have set (research/README.md §3.2: "fluid,
/// protein, potassium or other diet limit"). A clinician-set value outranks
/// Nouri's defaults (0003 part 7).
enum LimitKind { fluid, protein, potassium, salt, sugarOrCarbohydrate, energy, other }

/// A limit as the person reports it, in their clinician's words.
class ClinicianLimit {
  const ClinicianLimit(this.kind, [this.note = '']);

  final LimitKind kind;

  /// "1.5 litres a day", as the clinician wrote it. Free text: Nouri does
  /// not read a number out of it.
  final String note;

  @override
  bool operator ==(Object other) => other is ClinicianLimit && other.kind == kind && other.note == note;

  @override
  int get hashCode => Object.hash(kind, note);
}

/// "Have you ever had an eating disorder?" "Rather not say" is respected and
/// gets the same protections as "yes" (said plainly on the screen). Ordered
/// from least to most protective.
enum EatingDisorderHistory { no, ratherNotSay, yes }

/// What the person chose, on screen, when a reported binge-eating disorder
/// is unticked or the "conditions and medicines" consent is withdrawn and
/// the eating answers alone would not keep its protections on (0003 part 6,
/// added 2026-12-17; 0015 decision 7). The condition itself is deleted
/// either way: withdrawing consent deletes what it covered (GDPR Art. 7(3),
/// 17(1)(b)).
enum BingeEatingRemoval {
  /// Kept as an eating answer the person confirms: "yes" to "Have you ever
  /// had an eating disorder?". The eating answers are safety answers, always
  /// kept and disclosed as such before consent (0003 part 4.1), so the
  /// protections stay on lawfully and honestly.
  keepAsEatingAnswer,

  /// Not kept. 0003 part 4.1's route for a declined screen applies: an
  /// earlier answer that would lift the protections is cleared (the person
  /// has since reported an eating disorder, so it can no longer be relied
  /// on), so numbers, calorie targets and weight-loss goals stay off until
  /// the eating questions are answered again. No reason is asked.
  letGo,
}

/// The outcome of the eating questions (0003 part 4.1). A gate, never a
/// result: the app never shows [positive] to the person.
class EatingScreen {
  const EatingScreen({
    required this.takenOn,
    required this.positive,
    required this.history,
    required this.restrictsForOtherReasons,
    this.binge = BingeScreen.notAvailable,
  });

  /// When the SCOFF was last answered (re-screen every 3 months while
  /// numbers are on).
  final DateTime takenOn;

  /// SCOFF: 2 or more "yes" ([scoffPositive]).
  final bool positive;
  final EatingDisorderHistory history;

  /// The ARFID question (0003 part 4.1): "yes" with falling intake or
  /// weight leads to the 4.4 check-in.
  final bool restrictsForOtherReasons;

  /// The binge-eating questions' gate value ([bingeScreenResult];
  /// research/behaviour/conditions/binge-screen.md). Only the value is kept,
  /// never the three answers. [BingeScreen.notAvailable] when they were not
  /// answered ("Not now", or a profile saved before they existed): not
  /// cleared. Read only by the safety gates, never shown.
  final BingeScreen binge;

  /// These answers alone switch on every protection a reported binge-eating
  /// disorder does (gates.dart): numbers off, no deficit, one reminder a day
  /// and the GP note. "Rather not say" keeps all but the GP note.
  ///
  /// The binge-eating value is not counted, in either direction, until
  /// `SafetyGates.of` turns it into those protections (binge-screen.md
  /// engine contract; gates.dart reads it for deficits only, so far, and
  /// that wiring belongs to phase 8s). Counting it here first would drop the
  /// numbers lock, the GP note and the reminder cap without asking (phase 6b
  /// verify round 2, R2-1).
  bool get keepsAllEatingProtections => positive || history == EatingDisorderHistory.yes;

  /// The screen taken again on [on]. Protections never relax through a
  /// retake: a positive screen stays positive and an eating-disorder answer
  /// keeps its most protective value. Decided from the evidence (0003 parts
  /// 4.1 and 6, 2026-12-17): a negative screen is never reassurance, and
  /// "ever had" does not expire. What may lift numbers off and the deficit
  /// block is a value set by the person's clinician (0003 part 7, level 1b),
  /// not a retake.
  EatingScreen retake({
    required DateTime on,
    required bool positive,
    required EatingDisorderHistory history,
    required bool restrictsForOtherReasons,
    BingeScreen binge = BingeScreen.notAvailable,
  }) => EatingScreen(
    takenOn: on,
    positive: this.positive || positive,
    history: history.index > this.history.index ? history : this.history,
    restrictsForOtherReasons: this.restrictsForOtherReasons || restrictsForOtherReasons,
    // The more protective binge value; "Not now" keeps the old one.
    binge: bingeRetake(this.binge, binge),
  );

  @override
  bool operator ==(Object other) =>
      other is EatingScreen &&
      other.takenOn == takenOn &&
      other.positive == positive &&
      other.history == history &&
      other.restrictsForOtherReasons == restrictsForOtherReasons &&
      other.binge == binge;

  @override
  int get hashCode => Object.hash(takenOn, positive, history, restrictsForOtherReasons, binge);
}

/// Health-data consent, per kind (0003 part 6). Without a switch on, that
/// kind is neither asked nor stored.
class Consent {
  const Consent({this.body = false, this.conditionsAndMedicines = false});

  /// Height and weight.
  final bool body;

  /// Conditions, medicines and clinician-set limits.
  final bool conditionsAndMedicines;

  Consent copyWith({bool? body, bool? conditionsAndMedicines}) =>
      Consent(body: body ?? this.body, conditionsAndMedicines: conditionsAndMedicines ?? this.conditionsAndMedicines);

  @override
  bool operator ==(Object other) =>
      other is Consent && other.body == body && other.conditionsAndMedicines == conditionsAndMedicines;

  @override
  int get hashCode => Object.hash(body, conditionsAndMedicines);
}

/// Everything first-run setup asks, except the app settings (language,
/// form of address, numbers, reminders), which live with the other settings.
class Profile {
  const Profile({
    this.name = '',
    this.birthDate,
    this.consent = const Consent(),
    this.sex,
    this.referenceSex,
    this.heightCm,
    this.weightKg,
    this.country,
    this.city = '',
    this.pregnancy,
    this.eatingPattern,
    this.fasting,
    this.conditions = const {},
    this.otherCondition = '',
    this.medicines = const [],
    this.noMedicines = false,
    this.limits = const [],
    this.noLimits = false,
    this.eatingScreen,
    this.goals = const {},
    this.whys = const {},
    this.activity,
    this.trains,
    this.completedOn,
  });

  static const empty = Profile();

  /// What Nouri calls the person (Me, Today). Empty: "You".
  final String name;

  /// A calendar date (UTC midnight, dates.dart).
  final DateTime? birthDate;
  final Consent consent;
  final Sex? sex;

  /// For [Sex.other]: whose reference values to use (female or male).
  final Sex? referenceSex;
  final double? heightCm;
  final double? weightKg;

  /// ISO 3166 alpha-2 code ("RO") or, for a country Nouri does not list, its name.
  final String? country;
  final String city;
  final Pregnancy? pregnancy;
  final EatingPattern? eatingPattern;
  final Fasting? fasting;
  final Set<Condition> conditions;

  /// Something else the person wants Nouri to know, in their words.
  final String otherCondition;

  /// Medicine names as typed. Matching to the active ingredient (INN/ATC)
  /// waits for the bundled medicine list (0007).
  final List<String> medicines;

  /// "No medicines" was tapped (different from not answering).
  final bool noMedicines;
  final List<ClinicianLimit> limits;
  final bool noLimits;
  final EatingScreen? eatingScreen;
  final Set<Goal> goals;
  final Set<Why> whys;
  final Activity? activity;
  final bool? trains;

  /// The day setup was finished; null while it is still running.
  final DateTime? completedOn;

  bool get isComplete => completedOn != null;

  /// The sex whose reference values apply.
  Sex? get referenceValuesSex => sex == Sex.other ? referenceSex : sex;

  /// Pregnancy is asked of everyone not male at birth (also when sex was
  /// skipped: it changes food safety).
  bool get asksPregnancy => sex != Sex.male;

  Profile copyWith({
    String? name,
    DateTime? birthDate,
    Consent? consent,
    Sex? sex,
    Sex? referenceSex,
    double? heightCm,
    double? weightKg,
    String? country,
    String? city,
    Pregnancy? pregnancy,
    EatingPattern? eatingPattern,
    Fasting? fasting,
    Set<Condition>? conditions,
    String? otherCondition,
    List<String>? medicines,
    bool? noMedicines,
    List<ClinicianLimit>? limits,
    bool? noLimits,
    EatingScreen? eatingScreen,
    Set<Goal>? goals,
    Set<Why>? whys,
    Activity? activity,
    bool? trains,
    DateTime? completedOn,
  }) => Profile(
    name: name ?? this.name,
    birthDate: birthDate ?? this.birthDate,
    consent: consent ?? this.consent,
    sex: sex ?? this.sex,
    referenceSex: referenceSex ?? this.referenceSex,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    country: country ?? this.country,
    city: city ?? this.city,
    pregnancy: pregnancy ?? this.pregnancy,
    eatingPattern: eatingPattern ?? this.eatingPattern,
    fasting: fasting ?? this.fasting,
    conditions: conditions ?? this.conditions,
    otherCondition: otherCondition ?? this.otherCondition,
    medicines: medicines ?? this.medicines,
    noMedicines: noMedicines ?? this.noMedicines,
    limits: limits ?? this.limits,
    noLimits: noLimits ?? this.noLimits,
    eatingScreen: eatingScreen ?? this.eatingScreen,
    goals: goals ?? this.goals,
    whys: whys ?? this.whys,
    activity: activity ?? this.activity,
    trains: trains ?? this.trains,
    completedOn: completedOn ?? this.completedOn,
  );

  /// Saving this profile over [previous] removes a reported binge-eating
  /// disorder (unticked after setup, or its consent withdrawn at any time)
  /// whose protections the eating answers alone would not keep: the app
  /// asks the person first ([BingeEatingRemoval]; 0003 part 6, 2026-12-17).
  /// During setup an untick is a mis-tap corrected, as for a retake.
  bool asksAboutEatingProtections(Profile previous) =>
      previous.conditions.contains(Condition.bingeEating) &&
      (!consent.conditionsAndMedicines || (previous.isComplete && !conditions.contains(Condition.bingeEating))) &&
      !(eatingScreen?.keepsAllEatingProtections ?? false);

  /// This profile with the person's [choice] applied (see
  /// [asksAboutEatingProtections]); [today] dates an eating answer that
  /// did not exist yet. The reported condition is removed by the caller
  /// (the untick itself, or [withoutConditionsAndMedicines]).
  Profile resolvingBingeEatingRemoval(BingeEatingRemoval choice, DateTime today) {
    final screen = eatingScreen;
    return switch (choice) {
      // "Yes" to the history question; the other answers stay as they are.
      // With no screen yet, the SCOFF and ARFID answers read as not
      // positive: the history answer already locks numbers and deficits,
      // and a later retake can only add to it.
      BingeEatingRemoval.keepAsEatingAnswer => copyWith(
        eatingScreen: EatingScreen(
          takenOn: screen?.takenOn ?? calendarDate(today),
          positive: screen?.positive ?? false,
          history: EatingDisorderHistory.yes,
          restrictsForOtherReasons: screen?.restrictsForOtherReasons ?? false,
          binge: screen?.binge ?? BingeScreen.notAvailable,
        ),
      ),
      // "Rather not say" or a positive screen still protects: kept. A
      // positive or declined binge-eating screen is not enough on its own
      // yet: gates.dart does not turn it into a numbers lock, so keeping it
      // would lift the "not screened" lock. Cleared like the other answers
      // until the gates read it (phase 6b verify round 2, R2-1/R2-2;
      // binge-screen.md §1.6 waits on that wiring).
      BingeEatingRemoval.letGo when screen != null && (screen.positive || screen.history != EatingDisorderHistory.no) =>
        this,
      BingeEatingRemoval.letGo => _rebuild(eatingScreen: null),
    };
  }

  /// This profile without the body answers (consent withdrawn).
  Profile withoutBody() => _rebuild(heightCm: null, weightKg: null);

  /// This profile without conditions, medicines and limits (consent
  /// withdrawn). Nothing derived from them is kept: a reported binge-eating
  /// disorder's protections stay only as an eating answer the person
  /// confirmed ([resolvingBingeEatingRemoval]; 0003 part 6).
  Profile withoutConditionsAndMedicines() => _rebuild(
    conditions: const {},
    otherCondition: '',
    medicines: const [],
    noMedicines: false,
    limits: const [],
    noLimits: false,
  );

  /// This profile without a pregnancy answer (sex changed to male).
  Profile withoutPregnancy() => _rebuild(pregnancy: null);

  // copyWith cannot clear a field; this can.
  Profile _rebuild({
    Object? heightCm = _keep,
    Object? weightKg = _keep,
    Object? pregnancy = _keep,
    Set<Condition>? conditions,
    String? otherCondition,
    List<String>? medicines,
    bool? noMedicines,
    List<ClinicianLimit>? limits,
    bool? noLimits,
    Object? eatingScreen = _keep,
  }) => Profile(
    name: name,
    birthDate: birthDate,
    consent: consent,
    sex: sex,
    referenceSex: referenceSex,
    heightCm: identical(heightCm, _keep) ? this.heightCm : heightCm as double?,
    weightKg: identical(weightKg, _keep) ? this.weightKg : weightKg as double?,
    country: country,
    city: city,
    pregnancy: identical(pregnancy, _keep) ? this.pregnancy : pregnancy as Pregnancy?,
    eatingPattern: eatingPattern,
    fasting: fasting,
    conditions: conditions ?? this.conditions,
    otherCondition: otherCondition ?? this.otherCondition,
    medicines: medicines ?? this.medicines,
    noMedicines: noMedicines ?? this.noMedicines,
    limits: limits ?? this.limits,
    noLimits: noLimits ?? this.noLimits,
    eatingScreen: identical(eatingScreen, _keep) ? this.eatingScreen : eatingScreen as EatingScreen?,
    goals: goals,
    whys: whys,
    activity: activity,
    trains: trains,
    completedOn: completedOn,
  );

  static const _keep = Object();

  /// The stored form: enums by name, dates as `yyyy-mm-dd`.
  Map<String, Object?> toJson() => {
    'name': name,
    'birthDate': ?_date(birthDate),
    'consent': {'body': consent.body, 'conditionsAndMedicines': consent.conditionsAndMedicines},
    'sex': ?sex?.name,
    'referenceSex': ?referenceSex?.name,
    'heightCm': ?heightCm,
    'weightKg': ?weightKg,
    'country': ?country,
    'city': city,
    'pregnancy': ?pregnancy?.name,
    'eatingPattern': ?eatingPattern?.name,
    'fasting': ?fasting?.name,
    'conditions': [for (final c in conditions) c.name],
    'otherCondition': otherCondition,
    'medicines': medicines,
    'noMedicines': noMedicines,
    'limits': [
      for (final l in limits) {'kind': l.kind.name, 'note': l.note},
    ],
    'noLimits': noLimits,
    if (eatingScreen case final s?)
      'eatingScreen': {
        'takenOn': isoDate(s.takenOn),
        'positive': s.positive,
        'history': s.history.name,
        'restrictsForOtherReasons': s.restrictsForOtherReasons,
        'binge': s.binge.name,
      },
    'goals': [for (final g in goals) g.name],
    'whys': [for (final w in whys) w.name],
    'activity': ?activity?.name,
    'trains': ?trains,
    'completedOn': ?_date(completedOn),
  };

  /// Reads what [toJson] wrote. Unknown enum names are dropped, so an older
  /// app reading a newer list keeps the rest.
  factory Profile.fromJson(Map<String, Object?> json) {
    T? one<T extends Enum>(List<T> values, Object? name) => values.where((v) => v.name == name).firstOrNull;
    Set<T> many<T extends Enum>(List<T> values, Object? names) => {
      for (final name in (names as List<Object?>?) ?? const []) ?one(values, name),
    };
    final consent = json['consent'] as Map<String, Object?>? ?? const {};
    final screen = json['eatingScreen'] as Map<String, Object?>?;
    return Profile(
      name: json['name'] as String? ?? '',
      birthDate: _parse(json['birthDate']),
      consent: Consent(
        body: consent['body'] as bool? ?? false,
        conditionsAndMedicines: consent['conditionsAndMedicines'] as bool? ?? false,
      ),
      sex: one(Sex.values, json['sex']),
      referenceSex: one(Sex.values, json['referenceSex']),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      country: json['country'] as String?,
      city: json['city'] as String? ?? '',
      pregnancy: one(Pregnancy.values, json['pregnancy']),
      eatingPattern: one(EatingPattern.values, json['eatingPattern']),
      fasting: one(Fasting.values, json['fasting']),
      conditions: many(Condition.values, json['conditions']),
      otherCondition: json['otherCondition'] as String? ?? '',
      medicines: [for (final m in (json['medicines'] as List<Object?>?) ?? const []) m as String],
      noMedicines: json['noMedicines'] as bool? ?? false,
      limits: [
        for (final l in (json['limits'] as List<Object?>?) ?? const [])
          if (one(LimitKind.values, (l as Map<String, Object?>)['kind']) case final kind?)
            ClinicianLimit(kind, l['note'] as String? ?? ''),
      ],
      noLimits: json['noLimits'] as bool? ?? false,
      eatingScreen: screen == null
          ? null
          : EatingScreen(
              takenOn: parseIsoDate(screen['takenOn'] as String),
              positive: screen['positive'] as bool,
              // Unknown history: the protective reading.
              history: one(EatingDisorderHistory.values, screen['history']) ?? EatingDisorderHistory.ratherNotSay,
              restrictsForOtherReasons: screen['restrictsForOtherReasons'] as bool? ?? false,
              // Missing (saved before the questions existed) or unknown:
              // not answered, so not cleared.
              binge: one(BingeScreen.values, screen['binge']) ?? BingeScreen.notAvailable,
            ),
      goals: many(Goal.values, json['goals']),
      whys: many(Why.values, json['whys']),
      activity: one(Activity.values, json['activity']),
      trains: json['trains'] as bool?,
      completedOn: _parse(json['completedOn']),
    );
  }

  static String? _date(DateTime? date) => date == null ? null : isoDate(date);

  static DateTime? _parse(Object? text) => text == null ? null : parseIsoDate(text as String);
}
