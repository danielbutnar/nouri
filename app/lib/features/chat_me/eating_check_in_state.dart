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
// Every signal gets an opaque random id (S5 review fixes): the hold carries
// the id of the latest signal its device knew of, and an end carries the id
// of the signal the questions were answered after. A device ends its own
// check-in only for an end that answers its latest signal; an end older than
// a signal typed on this device holds numbers again on every device, and a
// signal from another device asks the questions again here. So an answer
// given on one device never brings numbers back after a later signal on
// another (0003 4.4, tighten only). The id says nothing about what the signal
// was or when.
//
// Not built yet (named in the phase report): the engine-owned check-in
// questions (eating enough, skipping meals, dizzy, exercise to make up for
// food) and the pause of deficit advice (no deficit advice exists in the
// app yet). Until they exist, the re-screen is the only way back, which is
// stricter, never looser.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';

@immutable
class EatingCheckIn {
  const EatingCheckIn({this.openedAt, this.trigger, this.rescreened = false, this.signal});

  /// When the check-in opened (local time); null when none is open.
  final DateTime? openedAt;

  /// What opened it: a [CheckIn] name or a red-flag rule id.
  final String? trigger;

  /// The eating questions were answered again after it opened (the setup
  /// step tells it, [EatingCheckInController.answered]).
  final bool rescreened;

  /// The opaque id of the latest eating signal this check-in knows of, here or on another device ([NumbersHold]);
  /// [rescreened] is about this one. Null for a check-in from before the ids.
  final String? signal;

  bool get open => openedAt != null;

  bool sameAs(EatingCheckIn other) =>
      other.openedAt == openedAt &&
      other.trigger == trigger &&
      other.rescreened == rescreened &&
      other.signal == signal;
}

/// Eating check-in, version 1: `{"openedAt": "2026-12-17T09:30:00.000",
/// "trigger": "purging", "rescreened": false, "signal": "3f9a…"}`, or `{}`
/// when none is open (`signal` added by the S5 review fixes; optional).
final eatingCheckInRecord = RecordType<EatingCheckIn>(
  key: 'eatingCheckIn',
  version: 1,
  encode: (c) => {
    if (c.openedAt case final at?) 'openedAt': at.toIso8601String(),
    'trigger': ?c.trigger,
    if (c.open) 'rescreened': c.rescreened,
    if (c.open) 'signal': ?c.signal,
  },
  decode: (data) => EatingCheckIn(
    openedAt: switch (data['openedAt']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
    trigger: data['trigger'] as String?,
    rescreened: data['rescreened'] as bool? ?? false,
    signal: data['signal'] as String?,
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

/// Numbers on hold: [held] while an eating check-in is open on this or
/// another of the person's devices, not once it ended.
@immutable
class NumbersHold {
  const NumbersHold({required this.held, this.signal});

  final bool held;

  /// Held: the opaque random id of the latest eating signal the writing
  /// device knew of. Not held: the id of the signal the questions were
  /// answered after. Null from a device from before the ids.
  final String? signal;
}

/// Numbers on hold, version 1: `{"held": true, "signal": "3f9a…"}` while an
/// eating check-in is open on this or another of the person's devices,
/// `{"held": false, "signal": "3f9a…"}` once it ended. Never what opened it,
/// when, or any answer: the signal id is random. This is the one part of the
/// check-in that syncs (phase 5 X2; packages/sync policy.dart `numbersHold`,
/// kind "conditions"). [EatingCheckInController] writes it whenever its
/// check-in opens, takes a new signal or ends, and follows it when another
/// device changed it. `signal` is optional (S5 review fixes): a device from
/// before it reads `held` alone, as before.
final numbersHoldRecord = RecordType<NumbersHold>(
  key: 'numbersHold',
  version: 1,
  encode: (hold) => {'held': hold.held, 'signal': ?hold.signal},
  decode: (data) => NumbersHold(held: data['held'] == true, signal: data['signal'] as String?),
);

final _random = () {
  try {
    return Random.secure();
  } on UnsupportedError {
    return Random();
  }
}();

/// A new opaque signal id: random, so it says nothing about the signal.
String _newSignal() => [for (var i = 0; i < 4; i++) _random.nextInt(1 << 16).toRadixString(16).padLeft(4, '0')].join();

final eatingCheckInProvider = NotifierProvider<EatingCheckInController, EatingCheckIn>(EatingCheckInController.new);

class EatingCheckInController extends Notifier<EatingCheckIn> with PersistedNotifier<EatingCheckIn> {
  @override
  RecordType<EatingCheckIn> get record => eatingCheckInRecord;

  @override
  EatingCheckIn build() {
    final stored = loadStored() ?? const EatingCheckIn();
    final hold = ref.watch(userRecordsProvider).load(numbersHoldRecord);
    var now = stored;
    NumbersHold? tell;
    if (hold == null) {
      // No hold written yet (a check-in opened before X2): this phone tells
      // the others now.
      if (stored.open) tell = NumbersHold(held: true, signal: stored.signal);
    } else if (hold.held && !stored.open) {
      // Opened on another device: numbers hide here too, and the questions
      // are asked again here before they may come back.
      now = EatingCheckIn(openedAt: ref.read(clockProvider)(), signal: hold.signal);
    } else if (hold.held && hold.signal != stored.signal) {
      // A new signal on another device while one is open here: the questions
      // are asked again here too (an answer given before it never counts).
      now = EatingCheckIn(openedAt: stored.openedAt, trigger: stored.trigger, signal: hold.signal);
    } else if (!hold.held && stored.open) {
      if (_endedSince(stored.openedAt!) && hold.signal == stored.signal) {
        // Ended on another device, by the person's own tap there, after the
        // questions were answered following this phone's latest signal. Only
        // an end saved after this check-in opened counts: an older "not
        // held" (a save of the hold that failed here) never ends it.
        now = const EatingCheckIn();
      } else {
        // An end that does not answer this phone's latest signal (one typed
        // here that the other device had not heard of yet): numbers stay
        // hidden here, and every device is told to hold them again.
        tell = NumbersHold(held: true, signal: stored.signal);
      }
    }
    if (!now.sameAs(stored)) _saveCheckIn(now);
    if (tell != null) _saveHold(tell);
    return now;
  }

  @override
  set state(EatingCheckIn value) {
    final before = stateOrNull;
    super.state = value;
    if (before == null) return;
    if (before.open != value.open || (value.open && before.signal != value.signal)) {
      // An end carries the signal the questions were answered after.
      _saveHold(NumbersHold(held: value.open, signal: value.open ? value.signal : before.signal));
    }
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

  void _saveHold(NumbersHold hold) => unawaited(
    ref
        .read(userRecordsProvider)
        .save(numbersHoldRecord, hold)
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
  /// brings numbers back after a later signal. Every signal gets a new id
  /// that the hold carries, so the other devices learn of it too and an
  /// answer given there before it no longer counts (S5 review fixes).
  void open(String trigger) {
    final signal = _newSignal();
    if (state.open) {
      state = EatingCheckIn(
        openedAt: state.openedAt,
        trigger: state.rescreened ? trigger : state.trigger,
        signal: signal,
      );
      return;
    }
    state = EatingCheckIn(openedAt: ref.read(clockProvider)(), trigger: trigger, signal: signal);
  }

  /// The eating questions were just answered again (setup's eating step).
  /// Counts only for a check-in already open.
  void answered() {
    if (!state.open || state.rescreened) return;
    state = EatingCheckIn(openedAt: state.openedAt, trigger: state.trigger, rescreened: true, signal: state.signal);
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
