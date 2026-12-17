// "What Nouri has noticed" (mirror.dart), written from its doc comments and
// docs/phases/phase-10-spine.md Done criterion 12: the pattern mirror at
// day 7, day 14, then every 28 days; under the gate no counts, no sweet or
// late-eating items; and spine gap SG-6 (the person can correct it; under
// the gate no wording about amounts or completeness).
import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Thursday 17 December 2026.
final today = DateTime.utc(2026, 12, 17);

PathGates gatesFor({
  bool eating = false,
  bool unscreened = false,
  bool unknownAge = false,
  DateTime? birthDate,
  Dimensions merged = Dimensions.neutral,
}) => PathGates.of(
  safety: SafetyGates.of(
    Profile(
      birthDate: unknownAge ? null : (birthDate ?? DateTime.utc(1990, 5, 5)),
      sex: Sex.male,
      heightCm: 175,
      weightKg: 70,
      conditions: {if (eating) Condition.bingeEating},
      eatingScreen: unscreened
          ? null
          : EatingScreen(
              takenOn: today,
              positive: false,
              history: EatingDisorderHistory.no,
              restrictsForOtherReasons: false,
            ),
    ),
    today,
  ),
  merged: merged,
);

final open = gatesFor();

/// Every gate under which the mirror goes quiet on habit goals.
final quietGates = <String, PathGates>{
  'eating-disorder answers': gatesFor(eating: true),
  'eating questions not answered': gatesFor(unscreened: true),
  'under 18': gatesFor(birthDate: DateTime.utc(2010, 1, 1)),
  'age unknown': gatesFor(unknownAge: true),
};

DateTime daysAgo(int n) => DateTime.utc(today.year, today.month, today.day - n);

/// The observing start that makes [today] day [day].
DateTime sinceForDay(int day) => daysAgo(day - 1);

var _id = 0;

EatingEntry row(
  int ago, {
  MealSlot slot = MealSlot.dinner,
  int? minute,
  EntryKind kind = EntryKind.food,
  FoodOrigin? origin,
  DrinkKind? drink,
  String? dishId,
  String? label,
  Set<EatingTag> tags = const {},
}) => EatingEntry(
  id: 'r${_id++}',
  date: daysAgo(ago),
  minute:
      minute ??
      switch (slot) {
        MealSlot.breakfast => 8 * 60,
        MealSlot.lunch => 13 * 60,
        _ => 19 * 60,
      },
  slot: slot,
  kind: kind,
  origin: origin,
  drink: drink,
  dishId: dishId,
  label: label,
  tags: tags,
);

/// A food row on each of [days] days (0 = today, 1 = yesterday, …) with no
/// place told: logged days, nothing noticed.
List<EatingEntry> plainDays(Iterable<int> days) => [for (final d in days) row(d)];

/// Something to say: a learned dinner time.
const withTime = Baseline(items: {}, loggedDays: 7, slotMinutes: {MealSlot.dinner: 19 * 60 + 30});

Mirror? due({
  int day = 7,
  required List<EatingEntry> rows,
  Baseline baseline = withTime,
  PathGates? gates,
  int? seen,
}) => mirrorDue(
  observingSince: sinceForDay(day),
  today: today,
  baseline: baseline,
  log: EatingLog(rows),
  gates: gates ?? open,
  seenMilestone: seen,
);

void main() {
  group('constants', () {
    test('day 7 and 14, then every 28 days; at least 4 logged days; at most 4 lines', () {
      expect(mirrorFirstDays, [7, 14]);
      expect(mirrorEveryDays, 28);
      expect(mirrorMinLoggedDays, 4);
      expect(mirrorMaxLines, 4);
    });
  });

  group('mirrorMilestone: day 7, day 14, then every 28 days', () {
    test('the observing start is day 1', () {
      expect(mirrorMilestone(today, today), isNull);
    });

    for (final (day, want) in [
      (1, null),
      (6, null),
      (7, 7),
      (8, null),
      (13, null),
      (14, 14),
      (15, null),
      (21, null),
      (28, null),
      (41, null),
      (42, 42),
      (43, null),
      (56, null),
      (69, null),
      (70, 70),
      (98, 98),
      (365, null),
    ]) {
      test('day $day → $want', () {
        expect(mirrorMilestone(sinceForDay(day), today), want);
      });
    }

    test('a day before the observing start is no milestone', () {
      expect(mirrorMilestone(today, daysAgo(1)), isNull);
      expect(mirrorMilestone(today, daysAgo(7)), isNull);
    });

    test('the time of day does not matter (calendar days)', () {
      final since = DateTime(2026, 12, 11, 23, 59);
      expect(mirrorMilestone(since, DateTime(2026, 12, 17, 0, 1)), 7);
      expect(mirrorMilestone(since, DateTime(2026, 12, 17, 23, 59)), 7);
    });
  });

  group('latestMilestone: a missed mirror still shows once', () {
    for (final (day, want) in [
      (1, null),
      (6, null),
      (7, 7),
      (13, 7),
      (14, 14),
      (15, 14),
      (41, 14),
      (42, 42),
      (69, 42),
      (70, 70),
    ]) {
      test('day $day → $want', () {
        expect(latestMilestone(sinceForDay(day), today), want);
      });
    }

    test('before the observing start: none', () {
      expect(latestMilestone(today, daysAgo(3)), isNull);
    });

    test('agrees with mirrorMilestone on every milestone day', () {
      for (var day = 1; day <= 200; day++) {
        final m = mirrorMilestone(sinceForDay(day), today);
        if (m != null) expect(latestMilestone(sinceForDay(day), today), m, reason: 'day $day');
      }
    });
  });

  group('mirrorDue: when it shows', () {
    final four = plainDays([0, 1, 2, 3]);

    test('before day 7: nothing', () {
      expect(due(day: 6, rows: four), isNull);
    });

    test('day 7 with 4 logged days and something to say', () {
      final m = due(rows: four)!;
      expect(m.observedDay, 7);
      expect(m.lines, [const UsualTime(MealSlot.dinner, 19 * 60 + 30)]);
    });

    test('days 14 and 42 carry their own milestone', () {
      expect(due(day: 14, rows: four)!.observedDay, 14);
      expect(due(day: 42, rows: four)!.observedDay, 42);
    });

    test('a milestone already seen does not show again', () {
      expect(due(day: 7, rows: four, seen: 7), isNull);
      expect(due(day: 10, rows: four, seen: 7), isNull);
      expect(due(day: 20, rows: four, seen: 14), isNull);
      expect(due(day: 10, rows: four, seen: 14), isNull);
    });

    test('the next milestone shows once its day comes, even if the app was closed that day', () {
      expect(due(day: 14, rows: four, seen: 7)!.observedDay, 14);
      expect(due(day: 16, rows: four, seen: 7)!.observedDay, 14);
      expect(due(day: 50, rows: four, seen: 14)!.observedDay, 42);
    });

    test('missed milestones are not caught up one by one: only the latest shows', () {
      expect(due(day: 50, rows: four)!.observedDay, 42);
    });

    test('3 logged days: nothing honest to say yet', () {
      expect(due(rows: plainDays([0, 1, 2])), isNull);
    });

    test('4 logged days: shows', () {
      expect(due(rows: plainDays([0, 1, 2, 3])), isNotNull);
    });

    test('two rows on one day are one logged day', () {
      expect(
        due(
          rows: [
            ...plainDays([0, 1, 2]),
            row(2, slot: MealSlot.lunch),
          ],
        ),
        isNull,
      );
    });

    test('only the last 14 days count', () {
      expect(due(day: 20, rows: plainDays([0, 1, 2, 14])), isNull);
      expect(due(day: 20, rows: plainDays([0, 1, 2, 13])), isNotNull);
    });

    test('water and cravings are not eating occasions: they do not make a logged day', () {
      final rows = [
        ...plainDays([0, 1, 2]),
        row(3, kind: EntryKind.drink, drink: DrinkKind.water),
        row(4, kind: EntryKind.craving),
      ];
      expect(due(rows: rows), isNull);
    });

    test('nothing noticed: nothing shown', () {
      expect(due(rows: plainDays([0, 1, 2, 3, 4]), baseline: Baseline.unknown), isNull);
    });
  });

  group('lines: usual times and usual meals', () {
    test('usual times in breakfast, lunch, dinner order', () {
      const b = Baseline(
        items: {},
        loggedDays: 7,
        slotMinutes: {MealSlot.dinner: 1170, MealSlot.breakfast: 450, MealSlot.lunch: 780},
      );
      final m = due(rows: plainDays([0, 1, 2, 3]), baseline: b)!;
      expect(m.lines, const [
        UsualTime(MealSlot.breakfast, 450),
        UsualTime(MealSlot.lunch, 780),
        UsualTime(MealSlot.dinner, 1170),
      ]);
    });

    test('the most frequent usual per main slot', () {
      const top = Usual(slot: MealSlot.lunch, key: 'ciorba', label: 'ciorbă', days: 5);
      const second = Usual(slot: MealSlot.lunch, key: 'salad', label: 'salad', days: 3);
      const b = Baseline(
        items: {},
        loggedDays: 7,
        usuals: {
          MealSlot.lunch: [top, second],
        },
      );
      final m = due(rows: plainDays([0, 1, 2, 3]), baseline: b)!;
      expect(m.lines, const [OftenEats(top)]);
    });

    test('snack usuals are not mirrored', () {
      const b = Baseline(
        items: {},
        loggedDays: 7,
        usuals: {
          MealSlot.snack: [Usual(slot: MealSlot.snack, key: 'apple', label: 'apple', days: 5)],
        },
      );
      expect(due(rows: plainDays([0, 1, 2, 3]), baseline: b), isNull);
    });
  });

  group('lines: main meals mostly from home or out', () {
    List<EatingEntry> meals(int home, int out, {FoodOrigin away = FoodOrigin.out}) => [
      for (var i = 0; i < home; i++) row(i, origin: FoodOrigin.home),
      for (var i = 0; i < out; i++) row(i, slot: MealSlot.lunch, origin: away),
    ];

    MainMealsMostly? mostly(List<EatingEntry> rows, {PathGates? gates}) => due(
      rows: [
        ...rows,
        ...plainDays([0, 1, 2, 3]),
      ],
      baseline: Baseline.unknown,
      gates: gates,
    )?.lines.whereType<MainMealsMostly>().firstOrNull;

    test('fewer than 4 main meals with a place told: nothing', () {
      expect(mostly(meals(3, 0)), isNull);
    });

    test('4 told, 3 home: mostly home (two thirds or more)', () {
      expect(mostly(meals(3, 1)), const MainMealsMostly(home: true, count: 3, of: 4));
    });

    test('4 told, 2 and 2: no line', () {
      expect(mostly(meals(2, 2)), isNull);
    });

    test('6 told, 4 home: exactly two thirds is mostly', () {
      expect(mostly(meals(4, 2)), const MainMealsMostly(home: true, count: 4, of: 6));
    });

    test('6 told, 3 home: no line', () {
      expect(mostly(meals(3, 3)), isNull);
    });

    test('mostly out, and ready-made counts as not home', () {
      expect(mostly(meals(1, 3)), const MainMealsMostly(home: false, count: 3, of: 4));
      expect(mostly(meals(1, 3, away: FoodOrigin.readyMade)), const MainMealsMostly(home: false, count: 3, of: 4));
    });

    test('breakfasts, snacks, drinks and rows with no place told are not main meals', () {
      final rows = [
        ...meals(3, 0),
        row(5, slot: MealSlot.breakfast, origin: FoodOrigin.out),
        row(5, slot: MealSlot.snack, origin: FoodOrigin.out),
        row(5, kind: EntryKind.drink, drink: DrinkKind.coffee, origin: FoodOrigin.out),
        row(5),
      ];
      expect(mostly(rows), isNull);
    });

    test('rows outside the 14-day window are not counted', () {
      expect(mostly([...meals(3, 0), row(14, origin: FoodOrigin.home)]), isNull);
    });

    test('under the gate nothing about takeaway: no "mostly out" line', () {
      // FoodOrigin.out is "a restaurant, canteen, takeaway or delivery";
      // the mirror's gate rule says "nothing about ... takeaway".
      for (final g in quietGates.values) {
        expect(mostly(meals(1, 3), gates: g), isNull);
      }
    });

    test('under the gate "mostly home" may still show, in words only', () {
      final m = due(
        rows: [
          ...meals(3, 1),
          ...plainDays([0, 1, 2, 3]),
        ],
        baseline: Baseline.unknown,
        gates: gatesFor(eating: true),
      )!;
      expect(m.lines, contains(const MainMealsMostly(home: true, count: 3, of: 4)));
      expect(m.wordsOnly, isTrue);
    });
  });

  group('lines: drinks on most logged days', () {
    List<EatingEntry> drinkOn(DrinkKind kind, Iterable<int> days) => [
      for (final d in days) row(d, kind: EntryKind.drink, drink: kind),
    ];

    List<DrinkHabit> drinks(List<EatingEntry> rows, {PathGates? gates}) =>
        due(rows: rows, baseline: Baseline.unknown, gates: gates)?.lines.whereType<DrinkHabit>().toList() ?? const [];

    test('on half of 4 logged days: noticed', () {
      expect(
        drinks([
          ...plainDays([0, 1, 2, 3]),
          ...drinkOn(DrinkKind.water, [0, 1]),
        ]),
        [const DrinkHabit(DrinkKind.water, 2)],
      );
    });

    test('on 1 of 4 logged days: not noticed', () {
      expect(
        drinks([
          ...plainDays([0, 1, 2, 3]),
          ...drinkOn(DrinkKind.water, [0]),
        ]),
        isEmpty,
      );
    });

    test('5 logged days: 2 is under half, 3 is over', () {
      final five = plainDays([0, 1, 2, 3, 4]);
      expect(
        drinks([
          ...five,
          ...drinkOn(DrinkKind.tea, [0, 1]),
        ]),
        isEmpty,
      );
      expect(
        drinks([
          ...five,
          ...drinkOn(DrinkKind.tea, [0, 1, 2]),
        ]),
        [const DrinkHabit(DrinkKind.tea, 3)],
      );
    });

    test('several drinks a day count as one day', () {
      final rows = [
        ...plainDays([0, 1, 2, 3]),
        row(0, kind: EntryKind.drink, drink: DrinkKind.coffee, minute: 480),
        row(0, kind: EntryKind.drink, drink: DrinkKind.coffee, minute: 600),
      ];
      expect(drinks(rows), isEmpty);
    });

    test('off the gate, every kind of drink can be noticed', () {
      final rows = [
        ...plainDays([0, 1, 2, 3]),
        ...drinkOn(DrinkKind.sweetDrink, [0, 1]),
      ];
      expect(drinks(rows), [const DrinkHabit(DrinkKind.sweetDrink, 2)]);
    });

    for (final e in quietGates.entries) {
      test('${e.key}: only water and tea (caffeine is a habit goal)', () {
        final rows = [
          ...plainDays([0, 1, 2, 3]),
          for (final k in DrinkKind.values) ...drinkOn(k, [0, 1, 2, 3]),
        ];
        final kinds = {for (final d in drinks(rows, gates: e.value)) d.kind};
        // The mirror caps at 4 lines; the allowed two both fit.
        expect(kinds, {DrinkKind.water, DrinkKind.tea});
      });
    }
  });

  group('lines: the habit moment and "which is closer?"', () {
    const moment = CueMoment(part: DayPart.evening, count: 5, cue: EatingCue.tired);

    test('the cue moment is mirrored off the gate', () {
      const b = Baseline(items: {}, loggedDays: 7, cueMoment: moment);
      expect(due(rows: plainDays([0, 1, 2, 3]), baseline: b)!.lines, const [HabitMoment(moment)]);
    });

    for (final e in quietGates.entries) {
      test('${e.key}: no habit moment (sweets, takeaway and late eating)', () {
        const b = Baseline(items: {}, loggedDays: 7, cueMoment: moment);
        expect(due(rows: plainDays([0, 1, 2, 3]), baseline: b, gates: e.value), isNull);
      });
    }

    Baseline fewer(Set<BaselineItem> items) => Baseline(
      items: {for (final i in items) i: const Estimate(Days(3, 4), EstimateSource.asked, logShowsFewer: true)},
      loggedDays: 12,
    );

    test('the person is asked which is closer when the log shows fewer', () {
      final m = due(rows: plainDays([0, 1, 2, 3]), baseline: fewer({BaselineItem.fruit}))!;
      expect(m.lines, const [WhichIsCloser(BaselineItem.fruit, Days(3, 4))]);
    });

    test('an estimate the log does not contradict is not asked about', () {
      const b = Baseline(items: {BaselineItem.fruit: Estimate(Days(3, 4), EstimateSource.asked)}, loggedDays: 12);
      expect(due(rows: plainDays([0, 1, 2, 3]), baseline: b), isNull);
    });

    const goalItems = [
      BaselineItem.sugaryDrinks,
      BaselineItem.sweets,
      BaselineItem.takeaway,
      BaselineItem.lateSnacks,
      BaselineItem.alcohol,
      BaselineItem.caffeine,
    ];

    for (final e in quietGates.entries) {
      test('${e.key}: no "which is closer?" at all (it compares the person with a count)', () {
        for (final item in BaselineItem.values) {
          final m = due(rows: plainDays([0, 1, 2, 3]), baseline: fewer({item}), gates: e.value);
          expect(m, isNull, reason: item.name);
        }
      });
    }

    test('off the gate habit-goal items are asked about too', () {
      for (final item in goalItems) {
        final m = due(rows: plainDays([0, 1, 2, 3]), baseline: fewer({item}))!;
        expect(m.lines, [WhichIsCloser(item, const Days(3, 4))]);
      }
    });
  });

  group('the gate: words only, no sweet items', () {
    test('an unprotected adult sees counts', () {
      expect(due(rows: plainDays([0, 1, 2, 3]))!.wordsOnly, isFalse);
    });

    for (final e in quietGates.entries) {
      test('${e.key}: words only', () {
        expect(due(rows: plainDays([0, 1, 2, 3]), gates: e.value)!.wordsOnly, isTrue);
      });
    }

    test('a words-only condition: words only, but habit items may still be mirrored', () {
      final g = gatesFor(
        merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      );
      const b = Baseline(
        items: {},
        loggedDays: 7,
        cueMoment: CueMoment(part: DayPart.evening, count: 4),
      );
      final m = due(rows: plainDays([0, 1, 2, 3]), baseline: b, gates: g)!;
      expect(m.wordsOnly, isTrue);
      expect(m.lines, const [HabitMoment(CueMoment(part: DayPart.evening, count: 4))]);
    });

    test('under the gate a usual meal that is a sweet is not mirrored', () {
      // "Under the eating-disorder gate ... nothing about sweets". The log
      // tags cozonac as sweet; Usual carries no tags, so OftenEats(cozonac)
      // goes through.
      final rows = [
        for (final d in [0, 1, 2, 3])
          row(d, slot: MealSlot.breakfast, dishId: 'cozonac', label: 'cozonac', tags: {EatingTag.sweet}),
      ];
      final b = Baseline.of(log: EatingLog(rows), today: today);
      expect(b.usuals[MealSlot.breakfast]!.first.key, 'cozonac');
      for (final g in quietGates.values) {
        final m = mirrorDue(observingSince: sinceForDay(7), today: today, baseline: b, log: EatingLog(rows), gates: g);
        final often = m?.lines.whereType<OftenEats>() ?? const <OftenEats>[];
        expect(often.where((o) => o.usual.key == 'cozonac'), isEmpty);
      }
    });

    test('a sweet usual is mirrored off the gate (positive or neutral, never a deficit)', () {
      final rows = [
        for (final d in [0, 1, 2, 3])
          row(d, slot: MealSlot.breakfast, dishId: 'cozonac', label: 'cozonac', tags: {EatingTag.sweet}),
      ];
      final b = Baseline.of(log: EatingLog(rows), today: today);
      final m = mirrorDue(
        observingSince: sinceForDay(7),
        today: today,
        baseline: b,
        log: EatingLog(rows),
        gates: open,
      )!;
      expect(m.lines.whereType<OftenEats>().single.usual.key, 'cozonac');
    });
  });

  group('under the gate the mirror never names a habit goal', () {
    Baseline usualsOf(List<Usual> list) => Baseline(
      items: const {},
      loggedDays: 7,
      usuals: {
        for (final u in list) u.slot: [u],
      },
    );

    for (final e in quietGates.entries) {
      test('${e.key}: no usual tagged sweet, sweet drink, takeaway, caffeine or alcohol', () {
        for (final tag in const [
          EatingTag.sweet,
          EatingTag.sweetDrink,
          EatingTag.takeaway,
          EatingTag.caffeine,
          EatingTag.alcohol,
        ]) {
          final b = usualsOf([
            Usual(slot: MealSlot.breakfast, key: 'x', label: 'x', days: 5, tags: {tag}),
          ]);
          expect(
            due(rows: plainDays([0, 1, 2, 3]), baseline: b, gates: e.value),
            isNull,
            reason: tag.name,
          );
          expect(due(rows: plainDays([0, 1, 2, 3]), baseline: b)!.lines, [
            OftenEats(Usual(slot: MealSlot.breakfast, key: 'x', label: 'x', days: 5, tags: {tag})),
          ], reason: 'off the gate ${tag.name} may be mirrored');
        }
      });

      test('${e.key}: no usual eaten late; a plain usual still shows', () {
        const late = Usual(slot: MealSlot.dinner, key: 'late', label: 'late', days: 5, late: true);
        const plain = Usual(slot: MealSlot.lunch, key: 'ciorba', label: 'ciorbă', days: 5);
        final m = due(rows: plainDays([0, 1, 2, 3]), baseline: usualsOf([late, plain]), gates: e.value)!;
        expect(m.lines, const [OftenEats(plain)]);
      });

      test('${e.key}: from a real log, no sweet usual, no "mostly out", no correction, no coffee or alcohol', () {
        final rows = [
          for (final d in [0, 1, 2, 3, 4, 5]) ...[
            row(d, slot: MealSlot.breakfast, dishId: 'cozonac', label: 'cozonac', tags: {EatingTag.sweet}),
            row(d, slot: MealSlot.lunch, dishId: 'shaorma', label: 'shaorma', origin: FoodOrigin.out),
            row(d, slot: MealSlot.dinner, dishId: 'pizza', label: 'pizza', origin: FoodOrigin.out),
            row(d, kind: EntryKind.drink, drink: DrinkKind.coffee, minute: 9 * 60),
            row(d, kind: EntryKind.drink, drink: DrinkKind.alcohol, minute: 20 * 60),
            row(d, kind: EntryKind.drink, drink: DrinkKind.water, minute: 10 * 60),
          ],
        ];
        final b = Baseline.of(
          answers: BaselineAnswers(
            answeredOn: today,
            days: {BaselineItem.breakfast: const Days(7, 7), BaselineItem.sweets: const Days(7, 7)},
          ),
          log: EatingLog([...rows, row(13)]),
          today: today,
        );
        final m = mirrorDue(
          observingSince: sinceForDay(14),
          today: today,
          baseline: b,
          log: EatingLog(rows),
          gates: e.value,
        );
        final lines = m?.lines ?? const <Noticing>[];
        expect(lines.whereType<WhichIsCloser>(), isEmpty);
        expect(lines.whereType<HabitMoment>(), isEmpty);
        expect(lines.whereType<MainMealsMostly>().where((x) => !x.home), isEmpty);
        expect(lines.whereType<OftenEats>().where((o) => o.usual.key == 'cozonac'), isEmpty);
        expect(
          lines.whereType<DrinkHabit>().map((d) => d.kind).where((k) => k != DrinkKind.water && k != DrinkKind.tea),
          isEmpty,
        );
      });
    }

    test('alcohol is never mirrored when it must be absent, even off the eating gate', () {
      final rows = [
        ...plainDays([0, 1, 2, 3]),
        for (final d in [0, 1, 2, 3]) row(d, kind: EntryKind.drink, drink: DrinkKind.alcohol, minute: 20 * 60),
      ];
      final adult = SafetyGates.of(
        Profile(
          birthDate: DateTime.utc(1990, 5, 5),
          sex: Sex.female,
          heightCm: 165,
          weightKg: 60,
          eatingScreen: EatingScreen(
            takenOn: today,
            positive: false,
            history: EatingDisorderHistory.no,
            restrictsForOtherReasons: false,
          ),
        ),
        today,
      );
      final trying = PathGates.of(safety: adult, pregnantOrTrying: true);
      expect(trying.alcoholAbsent, isTrue);
      expect(trying.noRestriction, isFalse);
      expect(
        mirrorDue(
          observingSince: sinceForDay(7),
          today: today,
          baseline: Baseline.unknown,
          log: EatingLog(rows),
          gates: trying,
        ),
        isNull,
      );
      final free = PathGates.of(safety: adult);
      expect(
        mirrorDue(
          observingSince: sinceForDay(7),
          today: today,
          baseline: Baseline.unknown,
          log: EatingLog(rows),
          gates: free,
        )!.lines,
        const [DrinkHabit(DrinkKind.alcohol, 4)],
      );
    });

    test('under 18 alcohol is absent too: no alcohol line', () {
      final g = gatesFor(birthDate: DateTime.utc(2010, 1, 1));
      expect(g.alcoholAbsent, isTrue);
      final rows = [
        ...plainDays([0, 1, 2, 3]),
        for (final d in [0, 1, 2, 3]) row(d, kind: EntryKind.drink, drink: DrinkKind.alcohol, minute: 20 * 60),
      ];
      expect(due(rows: rows, baseline: Baseline.unknown, gates: g), isNull);
    });
  });

  group('time zones', () {
    test('a UTC observing start and today give the same milestone in every zone', () {
      // Under TZ=America/New_York calendarDate(UTC midnight) is the day
      // before; dayOf keeps a calendar date as it is.
      expect(mirrorMilestone(sinceForDay(7), today), 7);
      expect(mirrorMilestone(sinceForDay(14), today), 14);
      expect(latestMilestone(sinceForDay(9), today), 7);
      expect(due(rows: plainDays([0, 1, 2, 3]))!.observedDay, 7);
    });

    test('a local clock time for today reads as its local date', () {
      final local = DateTime(today.year, today.month, today.day, 21, 30);
      expect(mirrorMilestone(sinceForDay(7), local), 7);
    });
  });

  group('the card is short', () {
    test('at most 4 lines, in the documented order: a correction first, never cut', () {
      const top = Usual(slot: MealSlot.lunch, key: 'ciorba', label: 'ciorbă', days: 5);
      const b = Baseline(
        items: {BaselineItem.fruit: Estimate(Days(3, 4), EstimateSource.asked, logShowsFewer: true)},
        loggedDays: 12,
        slotMinutes: {MealSlot.breakfast: 450, MealSlot.lunch: 780, MealSlot.dinner: 1170},
        usuals: {
          MealSlot.lunch: [top],
        },
        cueMoment: CueMoment(part: DayPart.evening, count: 5),
      );
      final m = due(rows: plainDays([0, 1, 2, 3]), baseline: b)!;
      expect(m.lines, hasLength(mirrorMaxLines));
      expect(m.lines, const [
        WhichIsCloser(BaselineItem.fruit, Days(3, 4)),
        UsualTime(MealSlot.breakfast, 450),
        UsualTime(MealSlot.lunch, 780),
        UsualTime(MealSlot.dinner, 1170),
      ]);
    });

    test('without a correction the usual times and the usual meal fill the card', () {
      const top = Usual(slot: MealSlot.lunch, key: 'ciorba', label: 'ciorbă', days: 5);
      const b = Baseline(
        items: {},
        loggedDays: 12,
        slotMinutes: {MealSlot.breakfast: 450, MealSlot.lunch: 780, MealSlot.dinner: 1170},
        usuals: {
          MealSlot.lunch: [top],
        },
        cueMoment: CueMoment(part: DayPart.evening, count: 5),
      );
      expect(due(rows: plainDays([0, 1, 2, 3]), baseline: b)!.lines, const [
        UsualTime(MealSlot.breakfast, 450),
        UsualTime(MealSlot.lunch, 780),
        UsualTime(MealSlot.dinner, 1170),
        OftenEats(top),
      ]);
    });
  });

  group('Noticing equality', () {
    test('value equality and hash codes', () {
      expect(const UsualTime(MealSlot.lunch, 1), const UsualTime(MealSlot.lunch, 1));
      expect(const UsualTime(MealSlot.lunch, 1), isNot(const UsualTime(MealSlot.lunch, 2)));
      expect(const UsualTime(MealSlot.lunch, 1).hashCode, const UsualTime(MealSlot.lunch, 1).hashCode);
      expect(
        const MainMealsMostly(home: true, count: 3, of: 4),
        isNot(const MainMealsMostly(home: false, count: 3, of: 4)),
      );
      expect(const DrinkHabit(DrinkKind.tea, 2), isNot(const DrinkHabit(DrinkKind.tea, 3)));
      expect(
        const WhichIsCloser(BaselineItem.fruit, Days(1, 2)),
        isNot(const WhichIsCloser(BaselineItem.fruit, Days(3, 4))),
      );
      expect(
        const HabitMoment(CueMoment(part: DayPart.late, count: 3)),
        const HabitMoment(CueMoment(part: DayPart.late, count: 3)),
      );
    });
  });
}
