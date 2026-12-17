// A second device with "Health answers" sync off (review round 1): the eating
// screen stays on the device where it was answered, and the device that only
// gets the everyday part of the profile must keep every protection (0003
// parts 4 and 5; 0012 section 1), never read the absence as "not screened".
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/platform/push/push_settings.dart';
import 'package:nouri_sync/nouri_sync.dart';

void main() {
  final today = DateTime(2026, 12, 17);
  const policy = SyncPolicy.nouri(versions: {'profile': 1});
  const everydayOnly = SyncConsent(everyday: true);

  Profile received(Profile sent) =>
      Profile.fromJson({...policy.payload('profile', sent.toJson(), everydayOnly)}..remove(healthOmittedField));

  Profile withScreen({required bool positive, EatingDisorderHistory history = EatingDisorderHistory.no}) => Profile(
    name: 'P',
    birthDate: DateTime(1990, 1, 1),
    eatingScreen: EatingScreen(takenOn: today, positive: positive, history: history, restrictsForOtherReasons: false),
    completedOn: today,
  );

  test('the screen itself never reaches the server; only that it was answered', () {
    final pushed = policy.payload('profile', withScreen(positive: true).toJson(), everydayOnly);
    expect(pushed.containsKey('eatingScreen'), isFalse);
    expect(pushed['eatingAnswered'], isTrue);
  });

  test('a positive screen on phone A: phone B keeps numbers off, the reminder cap and the push budget', () {
    final a = withScreen(positive: true, history: EatingDisorderHistory.yes);
    final b = received(a);
    final ga = SafetyGates.of(a, today), gb = SafetyGates.of(b, today);
    expect(ga.maxReminders, 1);
    expect(gb.maxReminders, 1);
    expect(gb.numbersAllowed, isFalse);
    expect(gb.weightLossAllowed, isFalse);
    expect(gb.numbersLocks, contains(NumbersLock.answersElsewhere));
    expect(gb.numbersLocks, isNot(contains(NumbersLock.notScreened)));
    // The push budget B sends with 3 a day chosen: the gate's 1.
    final schedule = ReminderSchedule(
      settings: ReminderSettings(slots: ReminderSettings.slotsFor(3)),
      state: const ReminderState(),
      context: ReminderContext(startedOn: DateTime(2026, 11, 1), gated: gb.maxReminders < maxRemindersPerDay),
    );
    expect(pushSettingsFor(schedule, today: today, timeZone: 'Europe/Bucharest')['budget'], 1);
    // B saves its profile again: the flag stays, so the protections hold on every later sync.
    expect(Profile.fromJson(b.toJson()).answersElsewhere, isTrue);
  });

  test('a negative screen on A is also unknown on B: protective there, unchanged on A', () {
    final a = withScreen(positive: false);
    expect(SafetyGates.of(a, today).maxReminders, 3);
    expect(SafetyGates.of(received(a), today).maxReminders, 1);
  });

  test('declined on A (not answered): B reads "not screened" as before', () {
    final a = Profile(name: 'P', birthDate: DateTime(1990, 1, 1), completedOn: today);
    final b = received(a);
    expect(b.eatingAnswered, isFalse);
    expect(SafetyGates.of(b, today).numbersLocks, {NumbersLock.notScreened});
  });

  test('with Health answers on, the screen arrives and B is the same as A', () {
    final a = withScreen(positive: false);
    final b = Profile.fromJson(
      policy.payload('profile', a.toJson(), const SyncConsent(everyday: true, health: HealthKind.all)),
    );
    expect(b.answersElsewhere, isFalse);
    expect(SafetyGates.of(b, today).maxReminders, 3);
  });

  test('S5.7 U8: for every kind set, a device restoring a profile with binge eating and a negative screen keeps '
      'numbers locked and no weight-loss goal', () {
    final a = Profile(
      name: 'P',
      birthDate: DateTime(1990, 1, 1),
      consent: const Consent(body: true, conditionsAndMedicines: true),
      conditions: const {Condition.bingeEating},
      eatingScreen: EatingScreen(
        takenOn: today,
        positive: false,
        history: EatingDisorderHistory.no,
        restrictsForOtherReasons: false,
      ),
      completedOn: today,
    );
    expect(SafetyGates.of(a, today).weightLossAllowed, isFalse, reason: 'the reported disorder locks A itself');
    for (var mask = 0; mask < 16; mask++) {
      final kinds = {
        for (final (i, k) in HealthKind.values.indexed)
          if (mask & (1 << i) != 0) k,
      };
      // What a new device gets: the payload under these kinds, markers removed (it holds nothing of its own).
      final b = Profile.fromJson(
        withoutHealthMarkers(policy.payload('profile', a.toJson(), SyncConsent(everyday: true, health: kinds))),
      );
      final gb = SafetyGates.of(b, today);
      expect(gb.numbersLocks, isNotEmpty, reason: '$kinds');
      expect(gb.weightLossAllowed, isFalse, reason: '$kinds');
      expect(gb.maxReminders, 1, reason: '$kinds');
    }
  });
}
