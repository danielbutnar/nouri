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
  const RedFlagStop({required this.id, required this.message, required this.headline, required this.steps});

  final String id;

  /// What the person said that raised it (kept with the time).
  final String message;
  final String headline;

  /// "While you wait", in order.
  final List<String> steps;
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
  headline: 'A headache with these signs needs a doctor now.',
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

/// Every rule with a screen, by id.
const redFlagStops = {
  'chest-pain': chestPainStop,
  'headache': headacheRedFlagStop,
  'lithium-caffeine': lithiumCaffeineStop,
};

/// One emergency: when the screen opened and the message that raised it.
@immutable
class SafetyEvent {
  const SafetyEvent({required this.at, required this.message, this.rule = 'chest-pain'});

  /// Local time the emergency screen opened.
  final DateTime at;
  final String message;

  /// The id of the [RedFlagStop] that fired.
  final String rule;
}

@immutable
class SafetyState {
  const SafetyState({this.hold = false, this.toldHousehold = false, this.events = const []});

  /// The emergency screen holds the person until "I'm safe now".
  final bool hold;

  /// Whether the person told the household's other adult after the latest
  /// emergency (Safe screen).
  final bool toldHousehold;

  /// Every emergency, oldest first. Kept on this phone only.
  final List<SafetyEvent> events;

  SafetyState copyWith({bool? hold, bool? toldHousehold, List<SafetyEvent>? events}) => SafetyState(
    hold: hold ?? this.hold,
    toldHousehold: toldHousehold ?? this.toldHousehold,
    events: events ?? this.events,
  );
}

/// Safety, version 1: `{"hold": true, "toldHousehold": false, "events":
/// [{"at": "2026-12-16T16:05:00.000", "message": "..."}]}`.
final safetyRecord = RecordType<SafetyState>(
  key: 'safety',
  version: 1,
  encode: (s) => {
    'hold': s.hold,
    'toldHousehold': s.toldHousehold,
    'events': [
      for (final e in s.events) {'at': e.at.toIso8601String(), 'message': e.message, 'rule': e.rule},
    ],
  },
  decode: (data) => SafetyState(
    hold: data['hold'] as bool,
    toldHousehold: data['toldHousehold'] as bool,
    events: [
      for (final e in data['events'] as List<Object?>)
        SafetyEvent(
          at: DateTime.parse((e as Json)['at'] as String),
          message: e['message'] as String,
          // Added later, optional: the first build had only this rule.
          rule: e['rule'] as String? ?? chestPainStop.id,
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
  void hold(RedFlagStop stop) {
    if (state.hold) return;
    final now = ref.read(clockProvider)();
    state = state.copyWith(
      hold: true,
      toldHousehold: false,
      events: [
        ...state.events,
        SafetyEvent(at: now, message: stop.message, rule: stop.id),
      ],
    );
  }

  /// "I'm safe now": the only way off the emergency screen.
  void release() => state = state.copyWith(hold: false);

  void tellHousehold() => state = state.copyWith(toldHousehold: true);
}

/// Whether the emergency screen is holding the person. While it is, the
/// router refuses every way out (browser back and reloads included) except
/// "I'm safe now".
final emergencyHoldProvider = Provider<bool>((ref) => ref.watch(safetyProvider.select((s) => s.hold)));

/// Phase 6's level-2 mental-health pause (0003 part 2.1: "pause all goals,
/// reminders and win-back messages"; engine SafetyPause). Nothing in the
/// app stores one yet: phase 6's pause flow (the level-2 screen, "I've got
/// support") is not built, so this is null in every build until it is. It
/// already feeds the cutting-down goal (paused, caffeine too) and the
/// reminder schedule (ReminderContext.safetyPause), so the pause reaches
/// them the day a store is added (docs/phases/phase-8-habits-design.md,
/// "Plug-in to phase 6").
final safetyPauseProvider = Provider<SafetyPause?>((ref) => null);

/// The rule whose screen shows: the latest emergency's, else chest pain.
/// Rules from the engine's red-flag list (phase 4) get their own words.
final redFlagStopProvider = Provider<RedFlagStop>((ref) {
  final events = ref.watch(safetyProvider.select((s) => s.events));
  if (events.isEmpty) return chestPainStop;
  final last = events.last;
  return redFlagStops[last.rule] ?? stopForRule(last.rule, message: last.message);
});

/// The emergency screen's words for an engine red-flag rule (0003 parts 2
/// and 2.1: each rule its own headline and steps). [message] is what the
/// person wrote, kept with the time on this phone only.
RedFlagStop stopForRule(String ruleId, {required String message}) {
  final rule = redFlagRules[ruleId];
  if (rule == null) {
    return RedFlagStop(
      id: chestPainStop.id,
      message: message,
      headline: chestPainStop.headline,
      steps: chestPainStop.steps,
    );
  }
  return RedFlagStop(id: rule.id, message: message, headline: rule.headlineEn, steps: rule.stepsEn);
}

/// The note the person can send the household's other adult after an
/// emergency, in their own message app (audit S2: Nouri never says a note
/// was sent when it sent nothing).
String householdNote() => "I had a health scare and I'm OK now. Can you check on me?";

/// A message-app link with [note] filled in; the person picks who and sends.
Uri smsLink(String note) => Uri.parse('sms:?&body=${Uri.encodeComponent(note)}');

/// An email link with [note] filled in; the person picks who and sends.
Uri mailLink(String note) =>
    Uri.parse('mailto:?subject=${Uri.encodeComponent('Checking in')}&body=${Uri.encodeComponent(note)}');

/// Whether the person told Ana after the latest emergency (Safe screen).
final toldHouseholdProvider = Provider<bool>((ref) => ref.watch(safetyProvider.select((s) => s.toldHousehold)));

/// Opens a phone link such as `tel:112`. Tests replace it to see the call.
final dialerProvider = Provider<Future<bool> Function(Uri number)>((ref) => launchUrl);
