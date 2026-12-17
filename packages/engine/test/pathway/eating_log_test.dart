import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Wednesday 16 December 2026.
final day0 = DateTime.utc(2026, 12, 16);

DateTime ago(int days) => addDays(day0, -days);

EatingEntry row(
  String id, {
  DateTime? date,
  int minute = 13 * 60,
  MealSlot slot = MealSlot.lunch,
  EntryKind kind = EntryKind.food,
  String? foodId,
  String? dishId,
  String? label,
  EntrySource source = EntrySource.quick,
  FoodOrigin? origin,
  DrinkKind? drink,
  Set<EatingCue> cues = const {},
  Set<EatingTag> tags = const {},
}) => EatingEntry(
  id: id,
  date: date ?? day0,
  minute: minute,
  slot: slot,
  kind: kind,
  foodId: foodId,
  dishId: dishId,
  label: label,
  source: source,
  origin: origin,
  drink: drink,
  cues: cues,
  tags: tags,
);

/// A JSON round trip through text, as the store does it.
Object? viaText(Object? json) => jsonDecode(jsonEncode(json));

void main() {
  group('spineWindowDays', () {
    test('is the one 28-day window (4 weeks, 01:174)', () {
      expect(spineWindowDays, 28);
    });
  });

  group('EatingEntry', () {
    test('keeps every field the log needs (Done 2)', () {
      final e = row(
        'a',
        minute: 12 * 60 + 40,
        foodId: 'soup',
        dishId: 'ciorba',
        label: 'ciorbă de perișoare',
        source: EntrySource.photo,
        origin: FoodOrigin.out,
        cues: {EatingCue.atWork, EatingCue.withOthers},
        tags: {EatingTag.takeaway},
      );
      expect(e.date, day0);
      expect(e.minute, 760);
      expect(e.slot, MealSlot.lunch);
      expect(e.kind, EntryKind.food);
      expect(e.foodId, 'soup');
      expect(e.dishId, 'ciorba');
      expect(e.label, 'ciorbă de perișoare');
      expect(e.source, EntrySource.photo);
      expect(e.origin, FoodOrigin.out);
      expect(e.cues, {EatingCue.atWork, EatingCue.withOthers});
      expect(e.tags, {EatingTag.takeaway});
    });

    test('defaults: a food row, a quick tap, origin not told, no cues or tags', () {
      final e = EatingEntry(id: 'x', date: day0, minute: 0, slot: MealSlot.breakfast);
      expect(e.kind, EntryKind.food);
      expect(e.source, EntrySource.quick);
      expect(e.origin, isNull, reason: 'null means not told, never home');
      expect(e.drink, isNull);
      expect(e.cues, isEmpty);
      expect(e.tags, isEmpty);
    });

    test('minute must be inside the day: 0 and 1439 pass, -1 and 1440 throw', () {
      expect(row('a', minute: 0).minute, 0);
      expect(row('a', minute: 1439).minute, 1439);
      expect(() => row('a', minute: -1), throwsArgumentError);
      expect(() => row('a', minute: 1440), throwsArgumentError);
    });

    test('date must be a calendar date (UTC midnight)', () {
      expect(() => row('a', date: DateTime.utc(2026, 12, 16, 12)), throwsArgumentError);
      expect(() => row('a', date: DateTime.utc(2026, 12, 16, 0, 0, 1)), throwsArgumentError);
      expect(() => row('a', date: DateTime(2026, 12, 16)), throwsArgumentError, reason: 'local, not UTC');
      expect(row('a', date: DateTime.utc(2026, 12, 16)).date, day0);
    });

    test('any UTC-midnight date is accepted, whatever the device time zone', () {
      // The engine's dates are UTC midnight (dates.dart). A row for any day
      // must construct, east or west of UTC. Run with TZ=America/New_York to
      // see the check below fail on this machine's clock.
      for (final d in [DateTime.utc(2026, 1, 1), DateTime.utc(2026, 3, 29), DateTime.utc(2026, 10, 25), day0]) {
        expect(row('a', date: d).date, d);
      }
    });

    test('a drink row names its drink kind', () {
      expect(() => row('d', kind: EntryKind.drink), throwsArgumentError);
      expect(row('d', kind: EntryKind.drink, drink: DrinkKind.tea).drink, DrinkKind.tea);
    });

    test('a drink kind implies its 0006 tags', () {
      expect(row('d', kind: EntryKind.drink, drink: DrinkKind.coffee).tags, {EatingTag.caffeine});
      expect(row('d', kind: EntryKind.drink, drink: DrinkKind.energyDrink).tags, {EatingTag.caffeine});
      expect(row('d', kind: EntryKind.drink, drink: DrinkKind.sweetDrink).tags, {EatingTag.sweetDrink});
      expect(row('d', kind: EntryKind.drink, drink: DrinkKind.alcohol).tags, {EatingTag.alcohol});
      for (final k in [DrinkKind.water, DrinkKind.tea, DrinkKind.juice, DrinkKind.other]) {
        expect(
          row('d', kind: EntryKind.drink, drink: k).tags,
          isEmpty,
          reason: k.name,
        );
      }
    });

    test('implied tags join the row\'s own tags', () {
      final e = row('d', kind: EntryKind.drink, drink: DrinkKind.coffee, tags: {EatingTag.sweet});
      expect(e.tags, {EatingTag.caffeine, EatingTag.sweet});
    });

    group('isOccasion', () {
      test('food is an occasion', () {
        expect(row('a').isOccasion, isTrue);
      });

      test('a drink other than water is an occasion; water is not', () {
        for (final k in DrinkKind.values) {
          expect(
            row('d', kind: EntryKind.drink, drink: k).isOccasion,
            k != DrinkKind.water,
            reason: k.name,
          );
        }
      });

      test('a craving is never an occasion (data, not intake)', () {
        expect(row('c', kind: EntryKind.craving).isOccasion, isFalse);
        expect(row('c', kind: EntryKind.craving, tags: {EatingTag.sweet}).isOccasion, isFalse);
      });
    });

    group('JSON', () {
      final full = row(
        'full',
        minute: 21 * 60 + 45,
        slot: MealSlot.snack,
        foodId: 'chocolate',
        dishId: 'cake',
        label: 'Prăjitură',
        source: EntrySource.recall,
        origin: FoodOrigin.readyMade,
        cues: {EatingCue.treat, EatingCue.alone, EatingCue.tired},
        tags: {EatingTag.sweet},
      );

      test('round trips every field, through text', () {
        final back = EatingEntry.fromJson((viaText(full.toJson())! as Map).cast<String, Object?>());
        expect(back, full);
        expect(back.hashCode, full.hashCode);
        expect(back.cues, full.cues);
        expect(back.tags, full.tags);
      });

      test('round trips every source, origin, kind, drink, cue and tag', () {
        final rows = [
          for (final s in EntrySource.values) row('s${s.name}', source: s),
          for (final o in FoodOrigin.values) row('o${o.name}', origin: o),
          for (final d in DrinkKind.values) row('d${d.name}', kind: EntryKind.drink, drink: d),
          row('crave', kind: EntryKind.craving, cues: EatingCue.values.toSet()),
          row('tags', tags: EatingTag.values.toSet()),
          for (final slot in MealSlot.values) row('slot${slot.name}', slot: slot),
        ];
        for (final r in rows) {
          expect(EatingEntry.fromJson((viaText(r.toJson())! as Map).cast<String, Object?>()), r, reason: r.id);
        }
      });

      test('a drink\'s implied tags are not written, and come back on reading', () {
        final coffee = row('c', kind: EntryKind.drink, drink: DrinkKind.coffee);
        expect(coffee.toJson().containsKey('tags'), isFalse);
        expect(EatingEntry.fromJson(coffee.toJson()).tags, {EatingTag.caffeine});
        final tagged = row('c', kind: EntryKind.drink, drink: DrinkKind.coffee, tags: {EatingTag.caffeine});
        expect(EatingEntry.fromJson(tagged.toJson()), tagged);
      });

      test('stores the least: no amounts, no photos, only the fields the row has', () {
        final minimal = row('m');
        expect(minimal.toJson().keys.toSet(), {'id', 'date', 'minute', 'slot', 'source'});
        expect(full.toJson()['date'], '2026-12-16');
        expect(full.toJson().keys, isNot(contains('kind')), reason: 'food is the default kind');
      });

      test('cues and tags are written in a stable order', () {
        final a = row('a', cues: {EatingCue.treat, EatingCue.atHome}, tags: {EatingTag.alcohol, EatingTag.sweet});
        final b = row('a', cues: {EatingCue.atHome, EatingCue.treat}, tags: {EatingTag.sweet, EatingTag.alcohol});
        expect(jsonEncode(a.toJson()), jsonEncode(b.toJson()));
      });

      test('unknown cue and tag names (a newer version\'s) are dropped', () {
        final json = row('a').toJson()
          ..['cues'] = ['atHome', 'onTheBus']
          ..['tags'] = ['sweet', 'umami'];
        final back = EatingEntry.fromJson(json);
        expect(back.cues, {EatingCue.atHome});
        expect(back.tags, {EatingTag.sweet});
      });

      group('malformed rows throw a FormatException', () {
        Map<String, Object?> good() => row('a').toJson();
        final cases = <String, Map<String, Object?> Function()>{
          'missing id': () => good()..remove('id'),
          'id not a string': () => good()..['id'] = 7,
          'missing date': () => good()..remove('date'),
          'bad date': () => good()..['date'] = '2026-02-30',
          'date with time': () => good()..['date'] = '2026-12-16T00:00',
          'missing minute': () => good()..remove('minute'),
          'minute a string': () => good()..['minute'] = '780',
          'minute 1440': () => good()..['minute'] = 1440,
          'minute -1': () => good()..['minute'] = -1,
          'unknown slot': () => good()..['slot'] = 'brunch',
          'missing slot': () => good()..remove('slot'),
          'unknown kind': () => good()..['kind'] = 'meal',
          'unknown source': () => good()..['source'] = 'telepathy',
          'missing source': () => good()..remove('source'),
          'unknown origin': () => good()..['origin'] = 'neighbour',
          'unknown drink': () => good()..['drink'] = 'kombucha',
          'drink row without drink': () => good()..['kind'] = 'drink',
          'cues not a list': () => good()..['cues'] = 'atHome',
          'label not a string': () => good()..['label'] = 3,
        };
        for (final c in cases.entries) {
          test(c.key, () {
            expect(() => EatingEntry.fromJson(c.value()), throwsFormatException);
          });
        }
      });
    });

    test('equality covers every field; cue and tag order do not matter', () {
      final a = row('a', cues: {EatingCue.alone, EatingCue.bored});
      expect(row('a', cues: {EatingCue.bored, EatingCue.alone}), a);
      expect(row('b', cues: {EatingCue.alone, EatingCue.bored}), isNot(a));
      expect(row('a', minute: 1, cues: {EatingCue.alone, EatingCue.bored}), isNot(a));
      expect(row('a', cues: {EatingCue.alone}), isNot(a));
      expect(row('a', origin: FoodOrigin.home, cues: {EatingCue.alone, EatingCue.bored}), isNot(a));
      expect(row('a', label: 'x', cues: {EatingCue.alone, EatingCue.bored}), isNot(a));
    });
  });

  group('slotForMinute', () {
    test('default cut-offs: breakfast before 10:30, lunch before 16:00, dinner after', () {
      expect(slotForMinute(0), MealSlot.breakfast);
      expect(slotForMinute(10 * 60 + 29), MealSlot.breakfast);
      expect(slotForMinute(10 * 60 + 30), MealSlot.lunch);
      expect(slotForMinute(10 * 60 + 31), MealSlot.lunch);
      expect(slotForMinute(15 * 60 + 59), MealSlot.lunch);
      expect(slotForMinute(16 * 60), MealSlot.dinner);
      expect(slotForMinute(16 * 60 + 1), MealSlot.dinner);
      expect(slotForMinute(1439), MealSlot.dinner);
    });

    test('learned times move the cut-offs to the midpoints', () {
      final times = {MealSlot.breakfast: '07:00', MealSlot.lunch: '12:00', MealSlot.dinner: '20:00'};
      expect(slotForMinute(9 * 60 + 29, times: times), MealSlot.breakfast);
      expect(slotForMinute(9 * 60 + 30, times: times), MealSlot.lunch);
      expect(slotForMinute(15 * 60 + 59, times: times), MealSlot.lunch);
      expect(slotForMinute(16 * 60, times: times), MealSlot.dinner);
    });

    test('an odd midpoint splits between two minutes', () {
      final times = {MealSlot.breakfast: '08:00', MealSlot.lunch: '13:15', MealSlot.dinner: '19:00'};
      // Midpoint 637.5: 10:37 is nearer breakfast, 10:38 nearer lunch.
      expect(slotForMinute(637, times: times), MealSlot.breakfast);
      expect(slotForMinute(638, times: times), MealSlot.lunch);
    });

    test('a slot missing from the times falls back to its default', () {
      final times = {MealSlot.lunch: '14:00'};
      // Breakfast 08:00 and lunch 14:00: midpoint 11:00. Lunch and dinner 19:00: 16:30.
      expect(slotForMinute(10 * 60 + 59, times: times), MealSlot.breakfast);
      expect(slotForMinute(11 * 60, times: times), MealSlot.lunch);
      expect(slotForMinute(16 * 60 + 29, times: times), MealSlot.lunch);
      expect(slotForMinute(16 * 60 + 30, times: times), MealSlot.dinner);
    });

    test('never names the snack slot', () {
      for (var m = 0; m < 24 * 60; m += 7) {
        expect(slotForMinute(m), isNot(MealSlot.snack));
      }
    });
  });

  group('minuteOf and hhmmOf', () {
    test('read HH:mm', () {
      expect(minuteOf('00:00'), 0);
      expect(minuteOf('08:05'), 485);
      expect(minuteOf('23:59'), 1439);
    });

    test('refuse anything else', () {
      for (final text in ['24:00', '23:60', '7:30', '07:5', '0730', '', '07:30:00', 'ab:cd', ' 07:30']) {
        expect(() => minuteOf(text), throwsFormatException, reason: text);
      }
    });

    test('hhmmOf pads and round trips every minute', () {
      expect(hhmmOf(0), '00:00');
      expect(hhmmOf(485), '08:05');
      expect(hhmmOf(1439), '23:59');
      for (var m = 0; m < 24 * 60; m++) {
        expect(minuteOf(hhmmOf(m)), m);
      }
    });
  });

  group('calendar dates in every time zone (isCalendarDate, dayOf)', () {
    // Run under TZ=America/New_York and TZ=Pacific/Auckland too: there
    // calendarDate(UTC midnight) is a day off; dayOf never is.
    test('isCalendarDate: only UTC midnight', () {
      expect(isCalendarDate(day0), isTrue);
      expect(isCalendarDate(DateTime.utc(2026, 1, 1)), isTrue);
      expect(isCalendarDate(DateTime.utc(2026, 12, 16, 0, 0, 0, 1)), isFalse);
      expect(isCalendarDate(DateTime.utc(2026, 12, 16, 12)), isFalse);
      expect(isCalendarDate(DateTime(2026, 12, 16)), isFalse, reason: 'local midnight is a clock time');
    });

    test('dayOf keeps a calendar date as it is', () {
      for (final d in [DateTime.utc(2026, 1, 1), DateTime.utc(2026, 3, 29), DateTime.utc(2026, 10, 25), day0]) {
        expect(dayOf(d), d);
        expect(dayOf(dayOf(d)), d, reason: 'idempotent');
      }
    });

    test('dayOf reads a local clock time as its local date', () {
      expect(dayOf(DateTime(2026, 12, 16, 0, 5)), day0);
      expect(dayOf(DateTime(2026, 12, 16, 23, 55)), day0);
      expect(isCalendarDate(dayOf(DateTime(2026, 12, 16, 12))), isTrue);
    });

    test('dayOf reads a UTC clock time (not midnight) as the local date of that instant', () {
      final instant = DateTime.utc(2026, 12, 16, 12);
      expect(dayOf(instant), calendarDate(instant));
    });

    test('regression: a UTC date passes everywhere the log takes a day', () {
      final log = EatingLog([
        row('a', date: day0),
        row('b', date: ago(1)),
        row('c', date: ago(27)),
        row('d', date: ago(28)),
      ]);
      expect(log.onDay(day0).map((e) => e.id), ['a']);
      expect(log.lastDays(day0, 1).map((e) => e.id), ['a']);
      expect(log.lastDays(day0, 2).map((e) => e.id), ['b', 'a']);
      expect(log.daysObserved(day0), 29);
      expect(log.pruned(day0).entries.map((e) => e.id), ['c', 'b', 'a']);
      final replaced = log.replaceDay(day0, [row('z', date: day0)]);
      expect(replaced.onDay(day0).map((e) => e.id), ['z']);
      expect(replaced.onDay(ago(1)).map((e) => e.id), ['b']);
    });
  });

  group('EatingLog', () {
    test('keeps rows oldest first: by date, then minute, then id', () {
      final log = EatingLog([
        row('b', date: day0, minute: 600),
        row('a', date: day0, minute: 600),
        row('c', date: ago(1), minute: 900),
        row('d', date: day0, minute: 300),
      ]);
      expect([for (final e in log.entries) e.id], ['c', 'd', 'a', 'b']);
    });

    test('ids are unique: a later row with the same id replaces the earlier', () {
      final log = EatingLog([row('a', minute: 100), row('a', minute: 200)]);
      expect(log.entries, hasLength(1));
      expect(log.entries.single.minute, 200);
    });

    test('is immutable', () {
      final log = EatingLog([row('a')]);
      expect(() => log.entries.add(row('b')), throwsUnsupportedError);
      final added = log.add(row('b'));
      expect(log.entries, hasLength(1));
      expect(added.entries, hasLength(2));
    });

    test('empty', () {
      expect(EatingLog.empty.isEmpty, isTrue);
      expect(EatingLog().isEmpty, isTrue);
      expect(EatingLog.empty.firstDate, isNull);
      expect(EatingLog.empty.daysObserved(day0), 0);
      expect(EatingLog.empty.toJson(), isEmpty);
      expect(EatingLog([row('a')]).isEmpty, isFalse);
    });

    test('add replaces a row with the same id', () {
      final log = EatingLog([row('lunch', minute: 780)]).add(row('lunch', minute: 800, label: 'soup'));
      expect(log.entries.single.minute, 800);
      expect(log.entries.single.label, 'soup');
    });

    test('remove drops the row; an unknown id changes nothing', () {
      final log = EatingLog([row('a'), row('b', minute: 900)]);
      expect([for (final e in log.remove('a').entries) e.id], ['b']);
      expect(log.remove('zzz'), log);
    });

    test('delete-all: an empty log is the whole history gone (Done 2)', () {
      final log = EatingLog([for (var i = 0; i < 10; i++) row('r$i', date: ago(i))]);
      var cleared = log;
      for (final e in log.entries) {
        cleared = cleared.remove(e.id);
      }
      expect(cleared, EatingLog.empty);
      expect(cleared.toJson(), isEmpty);
      expect(EatingLog.fromJson(viaText(EatingLog.empty.toJson())), EatingLog.empty);
    });

    group('replaceDay', () {
      final log = EatingLog([
        row('y-lunch', date: ago(1)),
        row('lunch', minute: 780, source: EntrySource.photo),
        row('tap', minute: 900, source: EntrySource.quick),
        row('t-dinner', minute: 1140, slot: MealSlot.dinner, source: EntrySource.usual),
        row('tomorrow', date: addDays(day0, 1)),
      ]);

      test('replaces only that day\'s rows', () {
        final out = log.replaceDay(day0, [row('new', minute: 800)]);
        expect([for (final e in out.entries) e.id], ['y-lunch', 'new', 'tomorrow']);
      });

      test('keeps rows of keepSources on that day', () {
        final out = log.replaceDay(day0, [row('new', minute: 800)], keepSources: {EntrySource.quick});
        expect([for (final e in out.entries) e.id], ['y-lunch', 'new', 'tap', 'tomorrow']);
      });

      test('an empty day clears it', () {
        expect([for (final e in log.replaceDay(day0, const []).entries) e.id], ['y-lunch', 'tomorrow']);
      });

      test('accepts a local clock time for the day', () {
        final out = log.replaceDay(DateTime(2026, 12, 16, 18, 30), [row('new', minute: 800)]);
        expect(out.onDay(day0).map((e) => e.id), ['new']);
      });

      test('refuses a row on another day', () {
        expect(() => log.replaceDay(day0, [row('x', date: ago(1))]), throwsArgumentError);
      });
    });

    group('pruned (the 28-day window)', () {
      test('keeps today and the 27 days before; drops day 28 and older', () {
        final log = EatingLog([
          row('d0', date: day0),
          row('d27', date: ago(27)),
          row('d28', date: ago(28)),
          row('d60', date: ago(60)),
        ]);
        expect([for (final e in log.pruned(day0).entries) e.id], ['d27', 'd0']);
      });

      test('the boundary moves with today', () {
        final log = EatingLog([row('d27', date: ago(27))]);
        expect(log.pruned(day0).entries, hasLength(1));
        expect(log.pruned(addDays(day0, 1)).entries, isEmpty);
        expect(log.pruned(ago(1)).entries, hasLength(1));
      });

      test('keeps rows dated after today (a clock change)', () {
        final log = EatingLog([row('future', date: addDays(day0, 3))]);
        expect(log.pruned(day0).entries, hasLength(1));
      });

      test('takes a local clock time for today', () {
        final log = EatingLog([row('d27', date: ago(27)), row('d28', date: ago(28))]);
        expect([for (final e in log.pruned(DateTime(2026, 12, 16, 23, 59)).entries) e.id], ['d27']);
      });

      test('a full window holds exactly 28 distinct days', () {
        final log = EatingLog([for (var i = 0; i < 40; i++) row('r$i', date: ago(i))]).pruned(day0);
        expect(log.entries.map((e) => e.date).toSet(), hasLength(spineWindowDays));
      });

      test('nothing to prune gives the same log', () {
        final log = EatingLog([row('a')]);
        expect(identical(log.pruned(day0), log), isTrue);
      });
    });

    group('reading', () {
      final log = EatingLog([
        row('a', date: ago(3)),
        row('b', date: ago(2)),
        row('c', date: ago(2), minute: 900),
        row('d', date: day0),
      ]);

      test('onDay', () {
        expect(log.onDay(ago(2)).map((e) => e.id), ['b', 'c']);
        expect(log.onDay(ago(1)), isEmpty);
        expect(log.onDay(DateTime(2026, 12, 14, 9)).map((e) => e.id), ['b', 'c']);
      });

      test('between includes both ends', () {
        expect(log.between(ago(3), ago(2)).map((e) => e.id), ['a', 'b', 'c']);
        expect(log.between(ago(2), ago(2)).map((e) => e.id), ['b', 'c']);
        expect(log.between(ago(1), ago(1)), isEmpty);
      });

      test('lastDays counts today as the first day', () {
        expect(log.lastDays(day0, 1).map((e) => e.id), ['d']);
        expect(log.lastDays(day0, 3).map((e) => e.id), ['b', 'c', 'd']);
        expect(log.lastDays(day0, 4).map((e) => e.id), ['a', 'b', 'c', 'd']);
      });

      test('firstDate and daysObserved (today included)', () {
        expect(log.firstDate, ago(3));
        expect(log.daysObserved(day0), 4);
        expect(EatingLog([row('a')]).daysObserved(day0), 1);
      });
    });

    test('loggedDates counts occasions only: not water, not cravings', () {
      final rows = [
        row('food', date: ago(1)),
        row('water', date: ago(2), kind: EntryKind.drink, drink: DrinkKind.water),
        row('crave', date: ago(3), kind: EntryKind.craving),
        row('tea', date: ago(4), kind: EntryKind.drink, drink: DrinkKind.tea),
        row('food2', date: ago(1), minute: 900),
      ];
      expect(EatingLog.loggedDates(rows), {ago(1), ago(4)});
    });

    test('occasionsByDate counts distinct minutes of occasions', () {
      final log = EatingLog([
        row('soup', minute: 780),
        row('bread', minute: 780),
        row('coffee', minute: 600, kind: EntryKind.drink, drink: DrinkKind.coffee),
        row('water', minute: 700, kind: EntryKind.drink, drink: DrinkKind.water),
        row('crave', minute: 1300, kind: EntryKind.craving),
        row('y', date: ago(1)),
        row('only-water', date: ago(2), kind: EntryKind.drink, drink: DrinkKind.water),
      ]);
      expect(log.occasionsByDate(), {day0: 2, ago(1): 1});
    });

    group('JSON', () {
      test('round trips, through text', () {
        final log = EatingLog([
          row('a', date: ago(5), cues: {EatingCue.stressed}),
          row('b', kind: EntryKind.drink, drink: DrinkKind.alcohol, minute: 1300, slot: MealSlot.dinner),
          row('c', kind: EntryKind.craving, minute: 1350, slot: MealSlot.snack),
        ]);
        final back = EatingLog.fromJson(viaText(log.toJson()));
        expect(back, log);
        expect(back.hashCode, log.hashCode);
      });

      test('a malformed row is skipped, the rest kept, and counted', () {
        final good = row('good').toJson();
        int? count;
        final log = EatingLog.fromJson([
          good,
          {'id': 'bad', 'date': 'yesterday', 'minute': 1, 'slot': 'lunch', 'source': 'quick'},
          'not a map',
          null,
          {...good, 'id': 'g2', 'minute': 99999},
          {...good, 'id': 'g3', 'slot': 'brunch'},
          {...good, 'id': 'g4', 'minute': 600},
        ], skipped: (n) => count = n);
        expect(log.entries.map((e) => e.id), ['g4', 'good']);
        expect(count, 5);
      });

      test('reports zero skipped for a clean log', () {
        int? count;
        EatingLog.fromJson([row('a').toJson()], skipped: (n) => count = n);
        expect(count, 0);
      });

      test('anything other than a list reads as empty', () {
        for (final json in [null, 'x', 3, <String, Object?>{}]) {
          expect(EatingLog.fromJson(json), EatingLog.empty, reason: '$json');
        }
      });
    });

    test('equality is by rows', () {
      expect(EatingLog([row('a'), row('b', minute: 1)]), EatingLog([row('b', minute: 1), row('a')]));
      expect(EatingLog([row('a')]), isNot(EatingLog([row('a', minute: 1)])));
      expect(EatingLog([row('a')]), isNot(EatingLog.empty));
    });
  });
}
