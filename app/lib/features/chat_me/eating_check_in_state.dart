// The kind check-in of 0003 part 4.4, opened by what the person types
// (round 3, finding F; docs/safety/red-flags.md, "checkIns"): purging,
// compensatory exercise, skipping food to save calories for drinks, a
// stimulant taken for appetite, or the L2.eatingDisorder rule. Each opens
// the same check-in: numbers hide at once, and the eating questions (the
// SCOFF re-screen, area 09: on any red-flag trigger) are offered again.
//
// Numbers come back only with one tap by the person, and only once the
// questions were answered again after the check-in opened and no protection
// keeps numbers off (a positive screen stays positive through a retake,
// EatingScreen.retake). Nothing ends it by itself: silence is not a signal
// (0003 part 2.3). Kept on this phone only, like the safety record. The way
// back (EatingCheckInActions) shows on the check-in's chat card, at the end
// of the chat when today's chat has no such card (a new day, or a check-in
// opened with an emergency), and on Me under Numbers.
//
// Other devices (phase 5, X2): the check-in itself, with what opened it,
// stays on this phone. Only the bare fact that numbers are on hold
// ([numbersHoldRecord]) syncs, as a health record of the "conditions" kind,
// so a second device hides numbers too and offers the same way back. Ending
// it on any device, by the same one tap after the questions were answered
// again there, ends it on every device. A device without the conditions
// kind keeps the check-in to itself, as before.
//
// Not built yet (named in the phase report): the engine-owned check-in
// questions (eating enough, skipping meals, dizzy, exercise to make up for
// food) and the pause of deficit advice (no deficit advice exists in the
// app yet). Until they exist, the re-screen is the only way back, which is
// stricter, never looser.
import 'dart:async';
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';

@immutable
class EatingCheckIn {
  const EatingCheckIn({this.openedAt, this.trigger, this.rescreened = false});

  /// When the check-in opened (local time); null when none is open.
  final DateTime? openedAt;

  /// What opened it: a [CheckIn] name or a red-flag rule id.
  final String? trigger;

  /// The eating questions were answered again after it opened (the setup
  /// step tells it, [EatingCheckInController.answered]).
  final bool rescreened;

  bool get open => openedAt != null;
}

/// Eating check-in, version 1: `{"openedAt": "2026-12-17T09:30:00.000",
/// "trigger": "purging", "rescreened": false}`, or `{}` when none is open.
final eatingCheckInRecord = RecordType<EatingCheckIn>(
  key: 'eatingCheckIn',
  version: 1,
  encode: (c) => {
    if (c.openedAt case final at?) 'openedAt': at.toIso8601String(),
    'trigger': ?c.trigger,
    if (c.open) 'rescreened': c.rescreened,
  },
  decode: (data) => EatingCheckIn(
    openedAt: switch (data['openedAt']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
    trigger: data['trigger'] as String?,
    rescreened: data['rescreened'] as bool? ?? false,
  ),
);

/// Whether a red-flag result carries a typed eating-disorder signal: any
/// 4.4 check-in trigger, or the L2.eatingDisorder rule (red-flags.md: "Each
/// opens the kind check-in and a SCOFF re-screen; numbers hide").
String? eatingSignal(RedFlagResult flags) {
  if (flags.checkIns.isNotEmpty) return flags.checkIns.first.name;
  if (flags.rule == eatingDisorderRule) return eatingDisorderRule;
  return null;
}

const eatingDisorderRule = 'L2.eatingDisorder';

/// Numbers on hold, version 1: `{"held": true}` while an eating check-in is
/// open on this or another of the person's devices, `{"held": false}` once
/// it ended. Never what opened it, when, or any answer: this is the one part
/// of the check-in that syncs (phase 5 X2; packages/sync policy.dart
/// `numbersHold`, kind "conditions"). [EatingCheckInController] writes it
/// whenever its check-in opens or ends, and follows it when another device
/// changed it.
final numbersHoldRecord = RecordType<bool>(
  key: 'numbersHold',
  version: 1,
  encode: (held) => {'held': held},
  decode: (data) => data['held'] == true,
);

final eatingCheckInProvider = NotifierProvider<EatingCheckInController, EatingCheckIn>(EatingCheckInController.new);

class EatingCheckInController extends Notifier<EatingCheckIn> with PersistedNotifier<EatingCheckIn> {
  @override
  RecordType<EatingCheckIn> get record => eatingCheckInRecord;

  @override
  EatingCheckIn build() {
    final stored = loadStored() ?? const EatingCheckIn();
    final held = ref.watch(userRecordsProvider).load(numbersHoldRecord);
    final EatingCheckIn now;
    if (held == null) {
      // No hold written yet (a check-in opened before X2): this phone tells
      // the others now.
      if (stored.open) _saveHold(true);
      now = stored;
    } else if (held && !stored.open) {
      // Opened on another device: numbers hide here too, and the questions
      // are asked again here before they may come back.
      now = EatingCheckIn(openedAt: ref.read(clockProvider)());
    } else if (!held && stored.open && _endedSince(stored.openedAt!)) {
      // Ended on another device, by the person's own tap there. Only an end
      // saved after this check-in opened counts: an older "not held" (a save
      // of the hold that failed here) never ends it.
      now = const EatingCheckIn();
    } else {
      now = stored;
    }
    if (now.open != stored.open) _saveCheckIn(now);
    return now;
  }

  @override
  set state(EatingCheckIn value) {
    final wasOpen = stateOrNull?.open;
    super.state = value;
    if (wasOpen != value.open) _saveHold(value.open);
  }

  bool _endedSince(DateTime openedAt) {
    try {
      final text = ref.read(userRecordsProvider).repository.read(numbersHoldRecord.key);
      final savedAt = text == null ? null : DateTime.tryParse('${(jsonDecode(text) as Map)['savedAt']}');
      return savedAt != null && !savedAt.isBefore(openedAt);
    } on Object {
      return false;
    }
  }

  void _saveHold(bool held) => unawaited(
    ref
        .read(userRecordsProvider)
        .save(numbersHoldRecord, held)
        .catchError((Object error) => debugPrint('Nouri: could not save "numbersHold" ($error).')),
  );

  void _saveCheckIn(EatingCheckIn value) => unawaited(
    ref
        .read(userRecordsProvider)
        .save(eatingCheckInRecord, value)
        .catchError((Object error) => debugPrint('Nouri: could not save "eatingCheckIn" ($error).')),
  );

  /// Opens the check-in for [trigger]. A new signal while one is open keeps
  /// its date but asks for the re-screen again (0003 4.4: every signal opens
  /// the kind check-in and a SCOFF re-screen), so an earlier answer never
  /// brings numbers back after a later signal.
  void open(String trigger) {
    if (state.open) {
      if (state.rescreened) state = EatingCheckIn(openedAt: state.openedAt, trigger: trigger);
      return;
    }
    state = EatingCheckIn(openedAt: ref.read(clockProvider)(), trigger: trigger);
  }

  /// The eating questions were just answered again (setup's eating step).
  /// Counts only for a check-in already open.
  void answered() {
    if (!state.open || state.rescreened) return;
    state = EatingCheckIn(openedAt: state.openedAt, trigger: state.trigger, rescreened: true);
  }

  /// The person's one tap back to numbers. Refused unless [mayClose].
  bool close({required SafetyGates gates}) {
    if (!mayClose(state, gates: gates)) return false;
    state = const EatingCheckIn();
    return true;
  }
}

/// Whether the person may end [checkIn]: the eating questions were answered
/// again after it opened, and no protection keeps numbers off (a positive
/// screen, an eating-disorder history, age).
bool mayClose(EatingCheckIn checkIn, {required SafetyGates gates}) =>
    checkIn.open && checkIn.rescreened && gates.numbersAllowed;

/// The check-in's own words, in Romanian and English.
abstract final class EatingCheckInCopy {
  static String rescreen(String lang) => lang == 'ro'
      ? 'Numerele sunt ascunse pentru moment. Vrei să răspunzi din nou la câteva întrebări scurte despre mâncat?'
      : 'Numbers are hidden for now. Would you answer a few short questions about eating again?';
  static String answer(String lang) => lang == 'ro' ? 'Răspund la întrebări' : 'Answer the questions';
  static String showNumbers(String lang) => lang == 'ro' ? 'Arată din nou numerele' : 'Show numbers again';
  static String answered(String lang) =>
      lang == 'ro' ? 'Mulțumesc. Numerele rămân ascunse.' : 'Thank you. Numbers stay hidden.';
}
