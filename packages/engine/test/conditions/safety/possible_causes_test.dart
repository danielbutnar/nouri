import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('deliveryFor', () {
    test('held only at level 0-1, spotted from logs, and on the person\'s answer', () {
      for (final level in Urgency.values) {
        for (final source in PossibleCauseSource.values) {
          for (final hold in [false, true]) {
            final d = deliveryFor(level: level, source: source, holdOnRequest: hold);
            final expected =
                hold && level.index <= Urgency.askDoctor.index && source == PossibleCauseSource.spottedFromLogs
                ? PossibleCauseDelivery.holdInList
                : PossibleCauseDelivery.showNow;
            expect(d, expected, reason: '$level $source $hold');
          }
        }
      }
    });

    test('never holds level 2-3 or a symptom the person raised', () {
      for (final level in [Urgency.seeDoctorSoon, Urgency.emergency]) {
        for (final source in PossibleCauseSource.values) {
          expect(deliveryFor(level: level, source: source, holdOnRequest: true), PossibleCauseDelivery.showNow);
        }
      }
      for (final level in Urgency.values) {
        expect(
          deliveryFor(level: level, source: PossibleCauseSource.raisedByPerson, holdOnRequest: true),
          PossibleCauseDelivery.showNow,
        );
      }
    });
  });

  group('the worth-checking list', () {
    const low = PossibleCause(id: 'iron', level: Urgency.askDoctor, source: PossibleCauseSource.spottedFromLogs);
    const food = PossibleCause(id: 'fibre', level: Urgency.nutrition, source: PossibleCauseSource.spottedFromLogs);
    const urgent = PossibleCause(id: 'x', level: Urgency.seeDoctorSoon, source: PossibleCauseSource.spottedFromLogs);
    const raised = PossibleCause(id: 'y', level: Urgency.askDoctor, source: PossibleCauseSource.raisedByPerson);

    test('holds what the guard allows and counts it, shows the rest at once', () {
      var list = WorthCheckingList.empty;
      var r = list.receive(low, holdOnRequest: true);
      expect(r.showNow, isNull);
      list = r.list;
      r = list.receive(food, holdOnRequest: true);
      list = r.list;
      expect(list.heldCount, 2);
      r = list.receive(urgent, holdOnRequest: true);
      expect(r.showNow, urgent);
      expect(r.list.heldCount, 2);
      r = list.receive(raised, holdOnRequest: true);
      expect(r.showNow, raised);
      expect(list.receive(low, holdOnRequest: false).showNow, low);
      // The same cause twice is held once.
      expect(list.receive(low, holdOnRequest: true).list.heldCount, 2);
    });

    test('removing the preference releases every held item at once, never drops one', () {
      const list = WorthCheckingList([low, food]);
      final settled = list.settle(holdOnRequest: false);
      expect(settled.showNow, [low, food]);
      expect(settled.list.heldCount, 0);
      final kept = list.settle(holdOnRequest: true);
      expect(kept.showNow, isEmpty);
      expect(kept.list.held, [low, food]);
    });

    test('an item that could never be held is released on settle', () {
      const list = WorthCheckingList([low, urgent]);
      final settled = list.settle(holdOnRequest: true);
      expect(settled.showNow, [urgent]);
      expect(settled.list.held, [low]);
    });
  });

  group('mayRepeatList', () {
    final now = DateTime.utc(2026, 12, 17, 12);
    test('no repeat within a day unless something new was reported', () {
      expect(mayRepeatList(lastShown: null, now: now, newReport: false), isTrue);
      expect(mayRepeatList(lastShown: now.subtract(const Duration(hours: 5)), now: now, newReport: false), isFalse);
      expect(mayRepeatList(lastShown: now.subtract(const Duration(hours: 5)), now: now, newReport: true), isTrue);
      expect(mayRepeatList(lastShown: now.subtract(const Duration(days: 1)), now: now, newReport: false), isTrue);
    });
  });
}
