// The person's current habit: one "When I [cue], I will [action]" plan
// (research/behaviour/03 S1 if-then plans, B for diet behaviour; 03 S2
// habit formation, about two months with a wide range, B; 03 S9 process
// goals the person sets, A). One at a time: one change at a time keeps the
// load low (03 S3). Ticks per day are in the day notes
// (today_log/day_notes_state.dart).
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';

@immutable
class Habit {
  const Habit({required this.cue, required this.action, required this.startedOn});

  /// "get home from work".
  final String cue;

  /// "drink a glass of water".
  final String action;
  final DateTime startedOn;

  String get sentence => 'When I $cue, I will $action.';
}

/// The habit, version 1: `{"cue": "...", "action": "...", "startedOn":
/// "2026-12-16"}`.
final habitRecord = RecordType<Habit?>(
  key: 'habit',
  version: 1,
  encode: (h) => h == null ? const {} : {'cue': h.cue, 'action': h.action, 'startedOn': isoDate(h.startedOn)},
  decode: (data) => data.isEmpty
      ? null
      : Habit(
          cue: data['cue'] as String,
          action: data['action'] as String,
          startedOn: parseIsoDate(data['startedOn'] as String),
        ),
);

final habitProvider = NotifierProvider<HabitController, Habit?>(HabitController.new);

class HabitController extends Notifier<Habit?> with PersistedNotifier<Habit?> {
  @override
  RecordType<Habit?> get record => habitRecord;

  @override
  Habit? build() => loadStored();

  /// Sets the plan. Changing only the wording keeps its start day.
  void save({required String cue, required String action}) {
    final today = ref.read(currentDateProvider);
    state = Habit(cue: _clean(cue), action: _clean(action), startedOn: state?.startedOn ?? today);
  }

  void remove() => state = null;

  /// No leading "when I" / "I will" twice, no full stop at the end.
  static String _clean(String text) {
    var t = text.trim();
    for (final lead in ['when i ', 'i will ', "i'll "]) {
      if (t.toLowerCase().startsWith(lead)) t = t.substring(lead.length);
    }
    while (t.endsWith('.')) {
      t = t.substring(0, t.length - 1);
    }
    return t.trim();
  }
}

/// Cue ideas: moments that already happen every day (03 S2: same cue,
/// same context).
const cueIdeas = ['get home from work', 'sit down for lunch', 'make my morning coffee', 'start cooking dinner'];

/// Action ideas: small, positive, one step (03 S3, S9).
const actionIdeas = [
  'drink a glass of water',
  'add a vegetable to my plate',
  'have a piece of fruit',
  "check tomorrow's dinner",
];
