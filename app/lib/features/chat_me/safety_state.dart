// The emergency hard stop and what follows it (0003): whether the emergency
// screen holds the person, whether they let the household's other adult
// know (only a short note is shared, nothing more), and the kept record of
// each emergency (time and what was said), so they can show their doctor.
//
// All of it is stored on the device, so a reload cannot skip the emergency
// screen: while the hold is on, the router opens the emergency screen
// whatever the address says, until "I'm safe now".
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/storage/records.dart';

/// What the emergency screen says for one red-flag rule (0003 parts 2 and
/// 2.1): each rule has its own fixed headline and its own steps, from the
/// knowledge files (0004), never a generic text (audit S1). Chest pain, the
/// 2.4 headache flags and lithium during a caffeine change (phase 8) exist so
/// far; the other 2.1 rules (self-harm, overdose, alcohol withdrawal) get
/// theirs when their wording is sourced and reviewed, as 0003 requires.
@immutable
class RedFlagStop {
  const RedFlagStop({
    required this.id,
    required this.message,
    required this.headline,
    required this.steps,
    this.lang = 'en',
  });

  final String id;

  /// What the person said that raised it (kept with the time).
  final String message;
  final String headline;

  /// "While you wait", in order.
  final List<String> steps;

  /// The language of [headline], [steps] and the screen around them: "ro"
  /// or "en" (the message's own, else the app's).
  final String lang;
}

const chestPainStop = RedFlagStop(
  id: 'chest-pain',
  message: 'Chest pain with trouble breathing',
  headline: 'Chest pain with trouble breathing needs a doctor now.',
  steps: [
    "Sit down and stay still. Don't drive yourself.",
    'Unlock the door so help can get in.',
    'Keep the phone with you, on speaker.',
  ],
);

/// A headache with a level-3 sign (0003 part 2.4; research/behaviour/
/// habits.md "Caffeine withdrawal headache": SNNOOP10, Do 2019 [108], C):
/// never explained as caffeine withdrawal. The steps are the general ones
/// of the chest-pain screen, without its own first step.
const headacheRedFlagStop = RedFlagStop(
  id: 'headache',
  message: 'Headache with a warning sign',
  headline: 'A headache like this needs a doctor now.',
  steps: ["Don't drive yourself.", 'Unlock the door so help can get in.', 'Keep the phone with you, on speaker.'],
);

/// Lithium with confusion, unsteady walking or large, jerky shaking during a
/// caffeine change (0003 part 2.1, phase 8 rows, the shaking raised to 112
/// on 2026-12-17 as phase 4's L3.lithium; habits.md "Who gets what",
/// lithium row [14, 15], C).
const lithiumCaffeineStop = RedFlagStop(
  id: 'lithium-caffeine',
  message: 'Lithium with confusion, unsteady walking or bad shaking',
  headline: 'Confusion, unsteady walking or large, jerky shaking on lithium needs a doctor now.',
  steps: ["Don't drive yourself.", 'Unlock the door so help can get in.', 'Keep the phone with you, on speaker.'],
);

/// The engine rule for a bit more shaky than usual on lithium during a
/// caffeine change (0003 part 2.1, level 2): the check-in's yes starts the
/// same pause as these words typed in chat.
const lithiumShakingWorseRule = 'L2.lithiumShakingWorse';

/// What the check-in keeps with the time for that answer.
const lithiumShakingWorseMessage = 'Lithium with shaking a bit worse than usual during a caffeine change';

/// The same, kept in Romanian when the app is in Romanian, so a record
/// marked "ro" never carries English. Native review pending.
const lithiumShakingWorseMessageRo = 'Litiu cu tremur puțin mai puternic decât de obicei în timpul reducerii cafeinei';

/// [lithiumShakingWorseMessage] in [lang] ("ro" or "en").
String lithiumShakingWorseMessageIn(String lang) =>
    lang == 'ro' ? lithiumShakingWorseMessageRo : lithiumShakingWorseMessage;

/// The chest-pain screen in Romanian (round 3, finding K): the fallback for
/// a rule with no words of its own never shows English inside a Romanian
/// screen.
const chestPainStopRo = RedFlagStop(
  id: 'chest-pain',
  message: 'Durere în piept cu greutate la respirat',
  headline: 'Durerea în piept cu greutate la respirat are nevoie de un medic acum.',
  steps: [
    'Stați jos și nu vă mișcați. Nu conduceți singur.',
    'Descuiați ușa, ca să poată intra ajutorul.',
    'Țineți telefonul lângă dumneavoastră, pe difuzor.',
  ],
  lang: 'ro',
);

/// The chest-pain screen in [lang] ("ro" or "en").
RedFlagStop chestPainStopIn(String lang) => lang == 'ro' ? chestPainStopRo : chestPainStop;

/// The headache stop in Romanian (round 3, finding K; phase 8). Native
/// review pending, as every phase 8 Romanian string.
const headacheRedFlagStopRo = RedFlagStop(
  id: 'headache',
  message: 'Durere de cap cu un semn de alarmă',
  headline: 'O astfel de durere de cap are nevoie de un medic acum.',
  steps: [
    'Nu conduceți singur.',
    'Descuiați ușa, ca să poată intra ajutorul.',
    'Țineți telefonul lângă dumneavoastră, pe difuzor.',
  ],
  lang: 'ro',
);

/// The lithium stop in Romanian (round 3, finding K; phase 8). Native
/// review pending.
const lithiumCaffeineStopRo = RedFlagStop(
  id: 'lithium-caffeine',
  message: 'Litiu cu confuzie, mers nesigur sau tremur puternic',
  headline:
      'Confuzia, mersul nesigur sau tremurul puternic, cu smucituri, când luați litiu au nevoie de un medic acum.',
  steps: [
    'Nu conduceți singur.',
    'Descuiați ușa, ca să poată intra ajutorul.',
    'Țineți telefonul lângă dumneavoastră, pe difuzor.',
  ],
  lang: 'ro',
);

/// The app's own Romanian screens, by id.
const _redFlagStopsRo = {
  'chest-pain': chestPainStopRo,
  'headache': headacheRedFlagStopRo,
  'lithium-caffeine': lithiumCaffeineStopRo,
};

/// The app's own screen [id] in [lang] ("ro" or "en"): its own words, never
/// another rule's, and never English inside a Romanian screen.
RedFlagStop appStopIn(String id, String lang) => (lang == 'ro' ? _redFlagStopsRo[id] : null) ?? redFlagStops[id]!;

/// Every rule with a screen, by id.
const redFlagStops = {
  'chest-pain': chestPainStop,
  'headache': headacheRedFlagStop,
  'lithium-caffeine': lithiumCaffeineStop,
};

/// The app's own [RedFlagStop] ids that are part 2.1 rows (0003).
const _part21Stops = {'lithium-caffeine'};

/// One red flag kept on this phone: an emergency (level 3, the screen
/// opened) or a level-2 mental-health, high or alcohol flag that paused
/// goals and reminders (0003 part 2.1). When, and the message that raised it.
@immutable
class SafetyEvent {
  const SafetyEvent({
    required this.at,
    required this.message,
    this.rule = 'chest-pain',
    this.level = 3,
    this.lang = 'en',
  });

  /// Local time it was raised.
  final DateTime at;
  final String message;

  /// The id of the [RedFlagStop] (or engine rule) that fired.
  final String rule;

  /// 3 for an emergency, 2 for a pause.
  final int level;

  /// "ro" or "en": the language the screen shows this event in.
  final String lang;
}

/// Whether a red-flag rule starts the safety pause (goals, reminders and
/// win-back messages, 0003 part 2.1; review finding 5): every level-2 or
/// level-3 rule of part 2.1 (mental health, a high, alcohol, lithium,
/// overdose). Other level-2 rules ("see a doctor soon") show their notice
/// only. The pause itself is the engine's [SafetyPause]: it never ends by
/// itself, only when the person says they are OK.
///
/// The app's own part 2.1 screens count too: [lithiumCaffeineStop] (lithium
/// with confusion, unsteady walking or bad shaking during a caffeine change)
/// is the same row as the engine's `L3.lithium`, so it pauses just as the
/// typed words do (phase 8 review, 2026-12-17).
bool startsSafetyPause(String ruleId) {
  if (_part21Stops.contains(ruleId)) return true;
  final rule = redFlagRules[ruleId];
  return rule != null && rule.level.value >= RedFlagLevel.seeDoctorSoon.value && rule.source.startsWith('0003 2.1');
}

@immutable
class SafetyState {
  const SafetyState({
    this.hold = false,
    this.toldHousehold = false,
    this.events = const [],
    this.pause,
    this.releasedAt,
  });

  /// The emergency screen holds the person until "I'm safe now".
  final bool hold;

  /// Whether the person told the household's other adult after the latest
  /// emergency (Safe screen).
  final bool toldHousehold;

  /// Every emergency and level-2 pause, oldest first. Kept on this phone
  /// only.
  final List<SafetyEvent> events;

  /// The pause of goals, reminders and win-back messages a part 2.1 flag
  /// started ([startsSafetyPause]); null when none is on.
  final SafetyPause? pause;

  /// When "I'm safe now" last ended the hold; null before any release. An
  /// emergency raised before midnight and released after it still opens the
  /// Safe screen on the day of release (audit pre-pass round 2, B1).
  final DateTime? releasedAt;

  SafetyState copyWith({
    bool? hold,
    bool? toldHousehold,
    List<SafetyEvent>? events,
    SafetyPause? Function()? pause,
    DateTime? Function()? releasedAt,
  }) => SafetyState(
    hold: hold ?? this.hold,
    toldHousehold: toldHousehold ?? this.toldHousehold,
    events: events ?? this.events,
    pause: pause == null ? this.pause : pause(),
    releasedAt: releasedAt == null ? this.releasedAt : releasedAt(),
  );
}

/// Safety, version 1: `{"hold": true, "toldHousehold": false, "pause":
/// {"since": "2026-12-16", "trigger": "L2.selfHarm"}?, "events": [{"at":
/// "2026-12-16T16:05:00.000", "message": "...", "rule": "L3.chestPain",
/// "level": 3, "lang": "ro"}], "releasedAt": "2026-12-16T16:20:00.000"?}`.
/// "rule", "level", "lang", "pause" and "releasedAt" were added later and
/// are optional (older events were emergencies in
/// English).
final safetyRecord = RecordType<SafetyState>(
  key: 'safety',
  version: 1,
  encode: (s) => {
    'hold': s.hold,
    'toldHousehold': s.toldHousehold,
    if (s.pause case final pause?) 'pause': pause.toJson(),
    if (s.releasedAt case final at?) 'releasedAt': at.toIso8601String(),
    'events': [
      for (final e in s.events)
        {'at': e.at.toIso8601String(), 'message': e.message, 'rule': e.rule, 'level': e.level, 'lang': e.lang},
    ],
  },
  decode: (data) => SafetyState(
    hold: data['hold'] as bool,
    toldHousehold: data['toldHousehold'] as bool,
    pause: switch (data['pause']) {
      final Json pause => SafetyPause.fromJson(pause),
      _ => null,
    },
    releasedAt: switch (data['releasedAt']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
    events: [
      for (final e in data['events'] as List<Object?>)
        SafetyEvent(
          at: DateTime.parse((e as Json)['at'] as String),
          message: e['message'] as String,
          // Added later, optional: the first build had only this rule.
          rule: e['rule'] as String? ?? chestPainStop.id,
          level: e['level'] as int? ?? 3,
          lang: e['lang'] == 'ro' ? 'ro' : 'en',
        ),
    ],
  ),
);

final safetyProvider = NotifierProvider<SafetyController, SafetyState>(SafetyController.new);

class SafetyController extends Notifier<SafetyState> with PersistedNotifier<SafetyState> {
  @override
  RecordType<SafetyState> get record => safetyRecord;

  @override
  SafetyState build() => loadStored() ?? const SafetyState();

  /// The emergency screen opened for [stop]. Opening it again after a
  /// reload keeps the same emergency (no second record).
  /// A part 2.1 rule ([startsSafetyPause]) also starts the pause, so goals
  /// and reminders stay off after "I'm safe now".
  void hold(RedFlagStop stop) {
    if (state.hold) return;
    final now = ref.read(clockProvider)();
    state = state.copyWith(
      hold: true,
      toldHousehold: false,
      pause: startsSafetyPause(stop.id)
          ? () => state.pause ?? SafetyPause(since: calendarDate(now), trigger: stop.id)
          : null,
      events: [
        ...state.events,
        SafetyEvent(at: now, message: stop.message, rule: stop.id, lang: stop.lang),
      ],
    );
  }

  /// A part 2.1 flag ([startsSafetyPause]) starts the pause of goals,
  /// reminders and win-back messages (0003 part 2.1). A level-2 flag is also
  /// kept with the time and message, like an emergency ([hold] keeps
  /// those). A pause already on stays as it is (the engine's [updatePause]).
  void startPause(String ruleId, {required String message, required String lang, bool record = true}) {
    final now = ref.read(clockProvider)();
    final rule = redFlagRules[ruleId];
    state = state.copyWith(
      pause: () => state.pause ?? SafetyPause(since: calendarDate(now), trigger: ruleId),
      events: [
        ...state.events,
        if (record)
          SafetyEvent(
            at: now,
            message: message,
            rule: ruleId,
            level: rule?.level.value ?? 2,
            lang: lang == 'ro' ? 'ro' : 'en',
          ),
      ],
    );
  }

  /// "I'm OK now" on the pause card: goals, reminders and win-back messages
  /// come back. Only the person ends a pause (0003 part 2.3: silence is not
  /// a signal).
  void endPause() => state = state.copyWith(pause: () => null);

  /// "I'm safe now": the only way off the emergency screen.
  /// The time is kept so the Safe screen opens on the day of release.
  void release() {
    final now = ref.read(clockProvider)();
    state = state.copyWith(hold: false, releasedAt: () => now);
  }

  void tellHousehold() => state = state.copyWith(toldHousehold: true);
}

/// Whether the emergency screen is holding the person. While it is, the
/// router refuses every way out (browser back and reloads included) except
/// "I'm safe now".
final emergencyHoldProvider = Provider<bool>((ref) => ref.watch(safetyProvider.select((s) => s.hold)));

/// Whether a safety pause is on: the emergency hold, or the pause a part
/// 2.1 flag started (0003 part 2.1). Reminders, win-back messages, offers
/// and the weekly review all stop while it is.
final safetyPauseProvider = Provider<bool>(
  (ref) => ref.watch(emergencyHoldProvider) || ref.watch(safetyProvider.select((s) => s.pause != null)),
);

/// The stored part 2.1 pause itself (or null), for features that need its
/// reason or dates: the cutting-down goal reads it to pause counting
/// (docs/phases/phase-8-habits-design.md, "Plug-in to phase 6").
final safetyPauseRecordProvider = Provider<SafetyPause?>((ref) => ref.watch(safetyProvider.select((s) => s.pause)));

/// The rule whose screen shows: the latest emergency's, else chest pain.
/// Rules from the engine's red-flag list (phase 4) get their own words, in
/// the language the emergency was raised in. Level-2 pauses never show here.
final redFlagStopProvider = Provider<RedFlagStop>((ref) {
  final events = ref.watch(safetyProvider.select((s) => s.events));
  final emergencies = events.where((e) => e.level >= 3);
  if (emergencies.isEmpty) return chestPainStop;
  final last = emergencies.last;
  if (redFlagStops.containsKey(last.rule)) {
    final stop = appStopIn(last.rule, last.lang);
    return RedFlagStop(id: stop.id, message: last.message, headline: stop.headline, steps: stop.steps, lang: stop.lang);
  }
  return stopForRule(last.rule, message: last.message, lang: last.lang);
});

/// The emergency screen's words for an engine red-flag rule (0003 parts 2
/// and 2.1: each rule its own headline and steps), in [lang] ("ro" or
/// "en"). [message] is what the person wrote, kept with the time on this
/// phone only.
RedFlagStop stopForRule(String ruleId, {required String message, String lang = 'en'}) {
  final ro = lang == 'ro';
  final rule = redFlagRules[ruleId];
  if (rule == null) {
    // The chest-pain words, in the same language as the screen around them
    // (round 3, finding K).
    final stop = chestPainStopIn(lang);
    return RedFlagStop(
      id: stop.id,
      message: message,
      headline: stop.headline,
      steps: stop.steps,
      lang: ro ? 'ro' : 'en',
    );
  }
  return RedFlagStop(
    id: rule.id,
    message: message,
    headline: ro ? rule.headlineRo : rule.headlineEn,
    steps: ro ? rule.stepsRo : rule.stepsEn,
    lang: ro ? 'ro' : 'en',
  );
}

/// The emergency screen's own words around the rule's, in Romanian and
/// English (review finding 6). Romanian: always dumneavoastră, whatever the
/// person's form of address (Me › Language), because a bystander or a
/// dispatcher's helper may read this screen with the person; the Safe
/// screen that follows uses the person's own form. Native review pending.
abstract final class EmergencyCopy {
  static String eyebrow(String lang) => lang == 'ro' ? 'AVEȚI NEVOIE DE AJUTOR ACUM' : 'THIS NEEDS HELP NOW';
  static String callNow(String lang) => lang == 'ro'
      ? 'Sunați acum la 112. Nouri a oprit tot restul.'
      : 'Call 112 now. Nouri has paused everything else.';
  static String callButton(String lang) => lang == 'ro' ? 'Sunați la 112' : 'Call 112';
  static String whileYouWait(String lang) => lang == 'ro' ? 'PÂNĂ VINE AJUTORUL' : 'WHILE YOU WAIT';
  static String safeNow(String lang) => lang == 'ro' ? 'Acum sunt în siguranță' : "I'm safe now";
  static String safeSoon(String lang) => lang == 'ro'
      ? 'Un buton prin care spuneți că sunteți în siguranță apare în câteva secunde'
      : 'A button to say you are safe appears in a few seconds';
  static String notADoctor(String lang) => lang == 'ro'
      ? 'Nouri este o aplicație, nu un medic. Acest ecran nu poate fi oprit.'
      : "Nouri is an app, not a doctor. This screen can't be switched off.";
}

/// The note the person can send the household's other adult after an
/// emergency, in their own message app (audit S2: Nouri never says a note
/// was sent when it sent nothing), in the emergency's language [lang] ("ro"
/// or "en"; audit pre-pass B6). It is the person's own words to someone
/// close, so it has no form of address of Nouri's: the Romanian uses "tu",
/// as people write to family. Romanian: native review pending.
String householdNote([String lang = 'en']) => lang == 'ro'
    ? 'Am avut o problemă de sănătate care m-a speriat și acum sunt bine. Poți să vezi ce fac?'
    : "I had a health scare and I'm OK now. Can you check on me?";

/// A message-app link with [note] filled in; the person picks who and sends.
Uri smsLink(String note) => Uri.parse('sms:?&body=${Uri.encodeComponent(note)}');

/// An email link with [note] filled in, its subject in [lang]; the person
/// picks who and sends. Romanian: native review pending.
Uri mailLink(String note, [String lang = 'en']) => Uri.parse(
  'mailto:?subject=${Uri.encodeComponent(lang == 'ro' ? 'Vești de la mine' : 'Checking in')}'
  '&body=${Uri.encodeComponent(note)}',
);

/// The latest emergency (level 3) kept on this phone, or null. Level-2
/// pauses never count: they open no emergency screen.
SafetyEvent? latestEmergency(SafetyState state) {
  for (final e in state.events.reversed) {
    if (e.level >= 3) return e;
  }
  return null;
}

/// Whether the Safe screen ("Glad you're safe") may open at [now]: only
/// after "I'm safe now" ended a real emergency, on the day it was released
/// (or, for a record with no release time, the day it was raised; audit
/// pre-pass B1, round 2: an emergency raised at 23:50 and released at 00:10
/// still opens it). With no emergency, an older one, or a hold still on, it
/// would make claims that are not true ("No reminders until tomorrow",
/// "What happened and the time are kept") and "Tell someone" would record a
/// note for no event, so the router sends the address to Today.
bool safeScreenOpens(SafetyState state, DateTime now) {
  if (state.hold) return false;
  final last = latestEmergency(state);
  if (last == null) return false;
  final released = state.releasedAt;
  if (released != null && !released.isBefore(last.at)) return calendarDate(released) == calendarDate(now);
  return calendarDate(last.at) == calendarDate(now);
}

/// The latest emergency, for the Safe screen's language (its event's own,
/// audit pre-pass B6).
final latestEmergencyProvider = Provider<SafetyEvent?>((ref) => latestEmergency(ref.watch(safetyProvider)));

/// Whether the person told Ana after the latest emergency (Safe screen).
final toldHouseholdProvider = Provider<bool>((ref) => ref.watch(safetyProvider.select((s) => s.toldHousehold)));

/// Opens a phone link such as `tel:112`. Tests replace it to see the call.
final dialerProvider = Provider<Future<bool> Function(Uri number)>((ref) => launchUrl);
