// The emergency hard stop and what follows it (0003): whether the emergency
// screen holds the person, whether they let the household's other adult
// know (only a short note is shared, nothing more), and the kept record of
// each emergency (time and what was said), so they can show their doctor.
//
// All of it is stored on the device, so a reload cannot skip the emergency
// screen: while the hold is on, the router opens the emergency screen
// whatever the address says, until "I'm safe now".
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/storage/records.dart';

/// One emergency: when the screen opened and the message that raised it.
@immutable
class SafetyEvent {
  const SafetyEvent({required this.at, required this.message});

  /// Local time the emergency screen opened.
  final DateTime at;
  final String message;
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
      for (final e in s.events) {'at': e.at.toIso8601String(), 'message': e.message},
    ],
  },
  decode: (data) => SafetyState(
    hold: data['hold'] as bool,
    toldHousehold: data['toldHousehold'] as bool,
    events: [
      for (final e in data['events'] as List<Object?>)
        SafetyEvent(at: DateTime.parse((e as Json)['at'] as String), message: e['message'] as String),
    ],
  ),
);

final safetyProvider = NotifierProvider<SafetyController, SafetyState>(SafetyController.new);

class SafetyController extends Notifier<SafetyState> with PersistedNotifier<SafetyState> {
  @override
  RecordType<SafetyState> get record => safetyRecord;

  @override
  SafetyState build() => loadStored() ?? const SafetyState();

  /// The emergency screen opened for [message]. Opening it again after a
  /// reload keeps the same emergency (no second record).
  void hold(String message) {
    if (state.hold) return;
    final now = ref.read(clockProvider)();
    state = state.copyWith(
      hold: true,
      toldHousehold: false,
      events: [
        ...state.events,
        SafetyEvent(at: now, message: message),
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

/// Whether the person told Ana after the latest emergency (Safe screen).
final toldHouseholdProvider = Provider<bool>((ref) => ref.watch(safetyProvider.select((s) => s.toldHousehold)));

/// Opens a phone link such as `tel:112`. Tests replace it to see the call.
final dialerProvider = Provider<Future<bool> Function(Uri number)>((ref) => launchUrl);
