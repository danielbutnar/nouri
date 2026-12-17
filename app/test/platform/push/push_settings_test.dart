// The settings and skip signals the app sends the push Worker
// (platform/push/push_settings.dart; docs/design/push-worker.md sections 8
// and 11.3–11.4). The cases are also written to a fixture the Worker's own
// tests validate with its real parser (workers/push/test/app_contract.test.js),
// so both sides agree on the shape.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/platform/push/push_settings.dart';

final today = DateTime(2026, 12, 17);
const zone = 'Europe/Bucharest';

ReminderSchedule schedule({
  ReminderSettings settings = const ReminderSettings(),
  ReminderState state = const ReminderState(),
  DateTime? startedOn,
  bool gated = false,
  bool safetyPause = false,
  bool eatingFlagsRose = false,
  bool started = true,
}) => ReminderSchedule(
  settings: settings,
  state: state,
  context: ReminderContext(
    startedOn: started ? (startedOn ?? DateTime(2026, 11, 1)) : null,
    gated: gated,
    safetyPause: safetyPause,
    eatingFlagsRose: eatingFlagsRose,
  ),
);

/// The named cases, as the app sends them.
Map<String, Map<String, Object?>> cases() => {
  'default': pushSettingsFor(
    schedule(state: ReminderState(occasions: {DateTime(2026, 12, 16): 2})),
    today: today,
    timeZone: zone,
  ),
  'three-a-day-moved-and-paused': pushSettingsFor(
    schedule(
      settings: ReminderSettings(
        slots: ReminderSettings.slotsFor(3),
        mealMinutes: const {
          CaptureSlot.breakfast: 7 * 60 + 15,
          CaptureSlot.lunch: 12 * 60,
          CaptureSlot.dinner: 20 * 60,
        },
        quietStart: 23 * 60,
        quietEnd: 6 * 60 + 30,
        winBack: false,
        fewerDays: false,
      ),
      state: ReminderState(
        occasions: {DateTime(2026, 12, 17): 1},
        slots: {CaptureSlot.lunch: SlotRecord(ignoredInRow: 5, pauses: 1, pausedUntil: DateTime(2026, 12, 21))},
        pausedUntil: DateTime(2026, 12, 19),
      ),
    ),
    today: today,
    timeZone: zone,
  ),
  'gated': pushSettingsFor(
    schedule(settings: ReminderSettings(slots: ReminderSettings.slotsFor(3)), gated: true),
    today: today,
    timeZone: zone,
  ),
  'start-weeks': pushSettingsFor(
    schedule(
      settings: ReminderSettings(slots: ReminderSettings.slotsFor(2)),
      startedOn: DateTime(2026, 12, 10),
    ),
    today: today,
    timeZone: zone,
  ),
  'safety-pause': pushSettingsFor(schedule(safetyPause: true), today: today, timeZone: zone),
  'zero-a-day': pushSettingsFor(
    schedule(settings: ReminderSettings(slots: ReminderSettings.slotsFor(0))),
    today: today,
    timeZone: zone,
  ),
  'before-setup': pushSettingsFor(schedule(started: false), today: today, timeZone: zone),
};

void main() {
  test('default: 1 a day at the dinner prompt, quiet hours, the last log', () {
    expect(cases()['default'], {
      'timeZone': zone,
      'budget': 1,
      'slots': {
        'dinner': {'minute': 19 * 60 + 30, 'pausedUntil': null},
      },
      'scheduled': <Object>[],
      'quiet': {'start': 22 * 60, 'end': 7 * 60},
      'pausedUntil': null,
      'winBack': true,
      'fewerDays': false,
      'lastLog': '2026-12-16',
    });
  });

  test('chosen slots, moved times, a paused slot and a chosen pause go as dates; win-back off', () {
    final s = cases()['three-a-day-moved-and-paused']!;
    expect(s['budget'], 3);
    expect(s['slots'], {
      'breakfast': {'minute': 7 * 60 + 45, 'pausedUntil': null},
      'lunch': {'minute': 12 * 60 + 30, 'pausedUntil': '2026-12-21'},
      'dinner': {'minute': 20 * 60 + 30, 'pausedUntil': null},
    });
    expect(s['quiet'], {'start': 23 * 60, 'end': 6 * 60 + 30});
    expect(s['pausedUntil'], '2026-12-19');
    expect(s['winBack'], false);
    expect(s['lastLog'], '2026-12-17');
  });

  test('the safety gate caps the Worker at the evening slot, with no reason sent', () {
    final s = cases()['gated']!;
    expect(s['budget'], 1);
    expect((s['slots']! as Map).keys, ['dinner']);
    expect(jsonEncode(s), isNot(contains('gate')));
  });

  test('start weeks: 1 a day (the evening slot) though 2 were chosen', () {
    final s = cases()['start-weeks']!;
    expect(s['budget'], 1);
    expect((s['slots']! as Map).keys, ['dinner']);
    // Nothing logged yet: silence counts from the start day, as in the engine.
    expect(s['lastLog'], '2026-12-10');
    // After the start weeks the chosen number applies (sent on the next open).
    final later = pushSettingsFor(
      schedule(
        settings: ReminderSettings(slots: ReminderSettings.slotsFor(2)),
        startedOn: DateTime(2026, 12, 10),
      ),
      today: DateTime(2026, 12, 24),
      timeZone: zone,
    );
    expect(later['budget'], 2);
  });

  test('the emergency hold and a rise in eating flags send exactly what a person who chose 0 a day sends (0003; '
      'review round 1: no pause date that tells a hold apart)', () {
    final state = ReminderState(occasions: {DateTime(2026, 12, 16): 2}, pausedUntil: DateTime(2027, 3, 1));
    for (final day in [today, DateTime(2026, 12, 18), DateTime(2026, 12, 25)]) {
      final chosenZero = pushSettingsFor(
        schedule(
          settings: ReminderSettings(slots: ReminderSettings.slotsFor(0)),
          state: state,
        ),
        today: day,
        timeZone: zone,
      );
      for (final held in [
        schedule(safetyPause: true, state: state),
        schedule(eatingFlagsRose: true, state: state),
        schedule(
          safetyPause: true,
          settings: ReminderSettings(slots: ReminderSettings.slotsFor(3)),
          state: state,
        ),
      ]) {
        expect(pushHeld(held), isTrue);
        expect(
          pushSettingsFor(held, today: day, timeZone: zone),
          chosenZero,
          reason: '$day',
        );
      }
    }
    expect(cases()['safety-pause'], cases()['zero-a-day']);
    expect(cases()['safety-pause']!['pausedUntil'], isNull);
    expect(pushHeld(schedule()), isFalse);
  });

  test('0 a day or setup not finished: budget 0, no slots', () {
    for (final name in ['zero-a-day', 'before-setup']) {
      expect(cases()[name]!['budget'], 0, reason: name);
      expect(cases()[name]!['slots'], isEmpty, reason: name);
    }
  });

  test('a pause date in the past is not sent', () {
    final s = pushSettingsFor(
      schedule(
        state: ReminderState(
          pausedUntil: DateTime(2026, 12, 17),
          slots: {CaptureSlot.dinner: SlotRecord(pausedUntil: DateTime(2026, 12, 10))},
        ),
      ),
      today: today,
      timeZone: zone,
    );
    expect(s['pausedUntil'], isNull);
    expect((s['slots']! as Map)['dinner'], {'minute': 19 * 60 + 30, 'pausedUntil': null});
  });

  test('nothing about food, health or the person: only the allowed keys', () {
    for (final s in cases().values) {
      expect(s.keys.toSet(), {
        'timeZone',
        'budget',
        'slots',
        'scheduled',
        'quiet',
        'pausedUntil',
        'winBack',
        'fewerDays',
        'lastLog',
      });
    }
  });

  test('skips: counted day, logged meals, Not today; Later sends nothing', () {
    expect(pushSkipsFor(counted: false, mealsLogged: const {}, notToday: false), isEmpty);
    expect(pushSkipsFor(counted: false, mealsLogged: {CaptureSlot.lunch}, notToday: false), {'lunch'});
    expect(pushSkipsFor(counted: true, mealsLogged: {CaptureSlot.breakfast, CaptureSlot.dinner}, notToday: false), {
      'capture',
      'breakfast',
      'dinner',
    });
    expect(pushSkipsFor(counted: false, mealsLogged: const {}, notToday: true), {'all'});
  });

  test('the fixture the Worker validates is current', () {
    // Regenerate with: NOURI_WRITE_PUSH_FIXTURE=1 flutter test test/platform/push/push_settings_test.dart
    final file = File('../workers/push/test/fixtures/app-settings.json');
    final text = '${const JsonEncoder.withIndent('  ').convert(cases())}\n';
    if (Platform.environment['NOURI_WRITE_PUSH_FIXTURE'] == '1') file.writeAsStringSync(text);
    expect(file.readAsStringSync(), text);
  });
}
