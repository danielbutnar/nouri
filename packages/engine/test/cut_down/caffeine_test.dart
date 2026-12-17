import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// H's worked example: 4 filter coffees at 08:00, 10:30, 13:00 and 16:00.
const _fourFilters = [
  DrinkAt(CaffeineDrink.filterCoffee, minute: 8 * 60),
  DrinkAt(CaffeineDrink.filterCoffee, minute: 10 * 60 + 30),
  DrinkAt(CaffeineDrink.filterCoffee, minute: 13 * 60),
  DrinkAt(CaffeineDrink.filterCoffee, minute: 16 * 60),
];

String _describe(TaperChange c) => '${c.from.minute ~/ 60}:${c.from.brew.name}->${c.to?.brew.name ?? 'none'}';

void main() {
  group('mg per drink (H "Caffeine per drink", EFSA [9])', () {
    test('the EFSA servings', () {
      expect(const DrinkAt(CaffeineDrink.espresso, minute: 0).mg, 80);
      expect(const DrinkAt(CaffeineDrink.filterCoffee, minute: 0).mg, 90);
      expect(const DrinkAt(CaffeineDrink.blackTea, minute: 0).mg, 50);
      expect(const DrinkAt(CaffeineDrink.cola, minute: 0).mg, 40);
      expect(const DrinkAt(CaffeineDrink.plainChocolate, minute: 0).mg, 25);
      expect(const DrinkAt(CaffeineDrink.milkChocolate, minute: 0).mg, 10);
      expect(const DrinkAt(CaffeineDrink.largeCafeCoffee, minute: 0).mg, 188);
    });

    test('energy drinks from 320 mg/L: 250 mL 80, 355 mL about 115, 500 mL 160', () {
      expect(const DrinkAt(CaffeineDrink.energyDrink, minute: 0).mg, 80);
      final can355 = const DrinkAt(CaffeineDrink.energyDrink, minute: 0, volumeMl: 355).mg!;
      expect(can355, closeTo(113.6, 1e-9));
      expect(aboutMg(can355), 115);
      expect(const DrinkAt(CaffeineDrink.energyDrink, minute: 0, volumeMl: 500).mg, 160);
    });

    test("the label's mg per 100 mL wins", () {
      expect(const DrinkAt(CaffeineDrink.energyDrink, minute: 0, volumeMl: 500, labelMgPer100Ml: 30).mg, 150);
    });

    test('half-caf is the regular cup / 2 + 5: espresso 45, filter 50; decaf 10', () {
      expect(const DrinkAt(CaffeineDrink.espresso, minute: 0, brew: Brew.halfCaf).mg, 45);
      expect(const DrinkAt(CaffeineDrink.filterCoffee, minute: 0, brew: Brew.halfCaf).mg, 50);
      expect(const DrinkAt(CaffeineDrink.filterCoffee, minute: 0, brew: Brew.decaf).mg, decafMg);
      expect(const DrinkAt(CaffeineDrink.espresso, minute: 0, brew: Brew.decaf).mg, 10);
    });

    test('cup sizes scale the serving: small 0.75, large 1.5', () {
      expect(const DrinkAt(CaffeineDrink.filterCoffee, minute: 0, size: CupSize.small).mg, 67.5);
      expect(const DrinkAt(CaffeineDrink.filterCoffee, minute: 0, size: CupSize.large).mg, 135);
      expect(const DrinkAt(CaffeineDrink.espresso, minute: 0, size: CupSize.large, brew: Brew.halfCaf).mg, 67.5);
    });

    test('instant coffee, green tea and an unlabelled tablet have no mg: the day reads "at least"', () {
      expect(const DrinkAt(CaffeineDrink.instantCoffee, minute: 0).mg, isNull);
      expect(const DrinkAt(CaffeineDrink.greenTea, minute: 0).mg, isNull);
      expect(const DrinkAt(CaffeineDrink.caffeineTablet, minute: 0).mg, isNull);
      expect(const DrinkAt(CaffeineDrink.caffeineTablet, minute: 0, labelMg: 100).mg, 100);
      final day = dayCaffeine(const [
        DrinkAt(CaffeineDrink.espresso, minute: 480),
        DrinkAt(CaffeineDrink.greenTea, minute: 900),
      ]);
      expect(day.mg, 80);
      expect(day.atLeast, isTrue);
      expect(dayCaffeine(_fourFilters), (mg: 360.0, atLeast: false));
    });

    test('estimates take their times from the slot chips', () {
      expect(DrinkAt.atSlot(CaffeineDrink.espresso, DaySlot.morning).minute, 8 * 60);
      expect(DrinkAt.atSlot(CaffeineDrink.espresso, DaySlot.midday).minute, 12 * 60 + 30);
      expect(DrinkAt.atSlot(CaffeineDrink.espresso, DaySlot.afternoon).minute, 15 * 60 + 30);
      expect(DrinkAt.atSlot(CaffeineDrink.espresso, DaySlot.evening).minute, 19 * 60);
    });
  });

  group('limits (H "Limits")', () {
    test('adults 400 a day, 200 at once; pregnancy 200; under 18 3 mg/kg', () {
      expect(adultDailyLimitMg, 400);
      expect(singleDoseLimitMg, 200);
      expect(pregnancyDailyLimitMg, 200);
      expect(minorDailyLimitMg(60), 180);
      expect(minorDailyLimitMg(null), 150);
      expect(minorDailyLimitMg(140), 400, reason: 'never above the adult limit');
    });

    test('the cut-off is bedtime minus 9 h: 23:00 gives 14:00', () {
      expect(cutOffMinute(), 14 * 60);
      expect(cutOffMinute(22 * 60 + 30), 13 * 60 + 30);
      expect(cutOffMinute(60), 16 * 60);
    });

    test('a limit as cups never goes over: 200 mg is about 2 filter coffees', () {
      expect(cupsWithin(200, 90), 2);
      expect(cupsWithin(150, 80), 1);
      expect(cupsWithin(400, 80), 5);
    });

    test('the cup a limit is worded in: name and mg from one drink; never a can or a tablet under 18', () {
      final morning = DrinkAt.atSlot(CaffeineDrink.energyDrink, DaySlot.morning);
      final midday = DrinkAt.atSlot(CaffeineDrink.blackTea, DaySlot.midday);
      final evening = DrinkAt.atSlot(CaffeineDrink.blackTea, DaySlot.evening);
      // The first drink is an energy drink; the usual cup is the tea.
      expect(limitUnitCup([morning, midday, evening], minor: false)?.drink, CaffeineDrink.blackTea);
      expect(limitUnitCup([morning, midday, evening], minor: false)?.mg, 50);
      // Under 18 an energy drink or cola is never the unit, even as the only one.
      expect(limitUnitCup([morning], minor: true), isNull);
      expect(limitUnitCup([DrinkAt.atSlot(CaffeineDrink.cola, DaySlot.midday)], minor: true), isNull);
      expect(
        limitUnitCup([morning, DrinkAt.atSlot(CaffeineDrink.cola, DaySlot.midday), midday], minor: true)?.drink,
        CaffeineDrink.blackTea,
      );
      expect(limitUnitCup([morning], minor: false)?.drink, CaffeineDrink.energyDrink);
      // No mg (instant coffee, a tablet without a label), half-caf and decaf never name the unit.
      expect(limitUnitCup([DrinkAt.atSlot(CaffeineDrink.instantCoffee, DaySlot.morning)], minor: false), isNull);
      expect(
        limitUnitCup([const DrinkAt(CaffeineDrink.caffeineTablet, minute: 480, labelMg: 100)], minor: false),
        isNull,
      );
      expect(
        limitUnitCup([const DrinkAt(CaffeineDrink.filterCoffee, minute: 480, brew: Brew.decaf)], minor: false),
        isNull,
      );
      // Ties go to the stronger drink.
      expect(
        limitUnitCup([DrinkAt.atSlot(CaffeineDrink.espresso, DaySlot.morning), midday], minor: false)?.drink,
        CaffeineDrink.espresso,
      );
      expect(limitUnitCup(const [], minor: true), isNull);
    });

    test('the "less caffeine overall" target stays at or under the limit', () {
      expect(endTargetWithin(500, 400), 400);
      expect(endTargetWithin(150, 400), 150);
      expect(CaffeineEndGoal.lessCaffeine(450).mgPerDay, 400);
    });
  });

  group('taper (H "Goal structure" step 4)', () {
    test("golden: H's worked example 360 → 280 → 200 → 120 → 80 → 40", () {
      expect(dayCaffeine(_fourFilters).mg, 360);
      final weeks = taperSchedule(_fourFilters, endMg: 40);
      expect([for (final w in weeks) w.mg], [280, 200, 120, 80, 40]);
      expect([for (final w in weeks) w.halfSteps], [false, false, false, true, true]);
      expect(
        [for (final w in weeks) w.changes.map(_describe).join()],
        ['16:regular->decaf', '13:regular->decaf', '10:regular->decaf', '8:regular->halfCaf', '8:halfCaf->decaf'],
      );
      expect(weeks.last.plan.every((d) => d.brew == Brew.decaf), isTrue);
      expect(weeks.last.plan, hasLength(4), reason: 'every moment is kept');
    });

    test('the step is min(cup, a quarter of the start)', () {
      expect(taperStepMg(360, 90), 90);
      expect(taperStepMg(240, 90), 60);
      expect(taperStepMg(600, 80), 80);
    });

    test('under 200 mg the step is min(cup / 2, a quarter)', () {
      expect(taperStepMg(180, 90), 45);
      expect(taperStepMg(160, 80), 40);
      expect(taperStepMg(120, 90), 30);
    });

    test('quarter steps only above 400', () {
      expect(taperStepMg(600, 80, quarterSteps: true), 150);
      expect(taperStepMg(360, 90, quarterSteps: true), 90);
    });

    test('a baseline under 200: smaller steps, half steps once near 100', () {
      const two = [
        DrinkAt(CaffeineDrink.filterCoffee, minute: 8 * 60),
        DrinkAt(CaffeineDrink.filterCoffee, minute: 15 * 60),
      ];
      final weeks = taperSchedule(two, endMg: 20);
      expect(weeks.first.changes.single.from.minute, 15 * 60, reason: 'afternoon first');
      expect(weeks.first.mg, 140);
      expect(weeks.first.halfSteps, isFalse);
      expect(weeks[1].halfSteps, isTrue);
      expect(weeks.last.mg, lessThanOrEqualTo(20));
      for (var i = 1; i < weeks.length; i++) {
        expect(weeks[i].mg, lessThan(weeks[i - 1].mg));
        expect(weeks[i].halfSteps, isTrue, reason: 'half steps are sticky');
      }
    });

    test('above 400 with quarter steps: changes add up to the step', () {
      final six = [for (var h = 7; h <= 17; h += 2) DrinkAt(CaffeineDrink.filterCoffee, minute: h * 60)];
      expect(dayCaffeine(six).mg, 540);
      final normal = taperSchedule(six, endMg: 300);
      expect(normal.first.mg, 460);
      final quarter = taperSchedule(six, endMg: 300, quarterSteps: true);
      expect(quarter.first.changes, hasLength(2));
      expect(540 - quarter.first.mg, lessThanOrEqualTo(135));
      expect(quarter.first.mg, 420);
    });

    test('the taper stops at the end target and holds there', () {
      final weeks = taperSchedule(_fourFilters, endMg: 200);
      expect([for (final w in weeks) w.mg], [280, 200]);
      expect(taperSchedule(_fourFilters, endMg: 400), isEmpty);
    });

    test('an end target between steps: the last week lands as close to it as a drink change allows', () {
      // 280 → 200 would go 50 under 250; a half-caf lands 10 under.
      final to250 = taperSchedule(_fourFilters, endMg: 250);
      expect([for (final w in to250) w.mg], [280, 240]);
      expect(to250.last.changes.map(_describe), ['13:regular->halfCaf']);
      final to150 = taperSchedule(_fourFilters, endMg: 150);
      expect([for (final w in to150) w.mg], [280, 200, 160, 150]);
      for (final (weeks, end) in [(to250, 250), (to150, 150)]) {
        for (final w in weeks.take(weeks.length - 1)) {
          expect(w.mg, greaterThan(end), reason: 'only the last week reaches it');
        }
      }
    });

    test('a single espresso: no change fits the half step, so each change is the person\'s choice', () {
      final weeks = taperSchedule(const [DrinkAt(CaffeineDrink.espresso, minute: 8 * 60)], endMg: 0);
      expect([for (final w in weeks) w.mg], [45, 10, 0]);
      expect([for (final w in weeks) w.overStep], [true, true, false]);
      // Every week without the flag stays within its step.
      final step = taperStepMg(80, 80);
      for (final w in weeks.where((w) => !w.overStep)) {
        expect(w.changes.single.dropMg, lessThanOrEqualTo(step / 2 + 1e-9));
      }
    });

    test('a default week never cuts more than a quarter of the start', () {
      for (final baseline in [
        _fourFilters,
        const [DrinkAt(CaffeineDrink.espresso, minute: 480)],
        const [DrinkAt(CaffeineDrink.blackTea, minute: 480), DrinkAt(CaffeineDrink.cola, minute: 900)],
        const [DrinkAt(CaffeineDrink.energyDrink, minute: 480), DrinkAt(CaffeineDrink.energyDrink, minute: 900)],
      ]) {
        final start = dayCaffeine(baseline).mg;
        var before = start;
        for (final w in taperSchedule(baseline, endMg: 0, energyDrinksFirst: true)) {
          if (!w.overStep) expect(before - w.mg, lessThanOrEqualTo(0.25 * start + 1e-9), reason: '$baseline');
          before = w.mg;
        }
      }
    });

    test('coffee-free goes on from decaf to none, one cup a week', () {
      final weeks = taperSchedule(_fourFilters, endMg: 0);
      expect([for (final w in weeks) w.mg], [280, 200, 120, 80, 40, 30, 20, 10, 0]);
      expect(weeks.last.plan, isEmpty);
    });

    test('under 18: energy drinks change first, by the same step rule (half the can, then none)', () {
      const teen = [
        DrinkAt(CaffeineDrink.cola, minute: 13 * 60),
        DrinkAt(CaffeineDrink.energyDrink, minute: 8 * 60),
        DrinkAt(CaffeineDrink.blackTea, minute: 17 * 60),
      ];
      final weeks = taperSchedule(teen, endMg: 0, energyDrinksFirst: true);
      expect(weeks.first.changes.single.from.drink, CaffeineDrink.energyDrink);
      expect(weeks.first.changes.single.to?.volumeMl, 125, reason: 'half the can fits the 40 mg step');
      expect(weeks.first.overStep, isFalse);
      expect(weeks[1].changes.single.from.drink, CaffeineDrink.energyDrink);
      expect(weeks[1].plan.any((d) => d.drink == CaffeineDrink.energyDrink), isFalse);
      final adult = taperSchedule(teen, endMg: 0);
      expect(adult.first.changes.single.from.drink, isNot(CaffeineDrink.energyDrink));
    });

    test('under 18: a 500 mL can is never removed in one week', () {
      const can = [
        DrinkAt(CaffeineDrink.energyDrink, minute: 8 * 60, volumeMl: 500),
        DrinkAt(CaffeineDrink.cola, minute: 15 * 60),
      ];
      final weeks = taperSchedule(can, endMg: 0, energyDrinksFirst: true);
      expect(weeks.first.mg, 120, reason: '500 mL to 250 mL, not 200 to 40');
      expect(weeks.first.changes.single.to?.volumeMl, 250);
      expect(weeks.first.overStep, isTrue, reason: 'even half the can is over the 50 mg step: hold is the default');
      expect([for (final w in weeks) w.mg], [120, 80, 40, 0]);
    });

    test('the cups view counts cups, half-caf and decaf apart', () {
      final weeks = taperSchedule(_fourFilters, endMg: 40);
      expect([for (final w in weeks) w.cups], [3, 2, 1, 1, 0]);
      expect([for (final w in weeks) w.halfCafCups], [0, 0, 0, 1, 0]);
      expect([for (final w in weeks) w.decafCups], [1, 2, 3, 3, 4]);
    });

    test('drinks without a sourced value are not tapered toward an mg target', () {
      expect(taperSchedule(const [DrinkAt(CaffeineDrink.instantCoffee, minute: 480)], endMg: 0), isEmpty);
    });

    test('taperFor: each goal chip stops where its week is judged met, and goes no further', () {
      final mixed = [..._fourFilters, const DrinkAt(CaffeineDrink.blackTea, minute: 9 * 60)];
      final free = taperFor(mixed, const CaffeineEndGoal.coffeeFree());
      expect(coffeeCups(free.last.plan), 0);
      expect(free.last.plan, hasLength(5), reason: 'decaf and tea are kept');
      expect(free.where((w) => coffeeCups(w.plan) == 0), hasLength(1), reason: 'stops on the first coffee-free week');

      final two = taperFor(mixed, const CaffeineEndGoal.lessCoffee(2));
      expect(coffeeCups(two.last.plan), 2);
      expect(coffeeCups(two[two.length - 2].plan), greaterThan(2));
      expect(two.expand((w) => w.changes).every((c) => c.from.drink.isCoffee), isTrue);

      final late = taperFor(mixed, const CaffeineEndGoal.noneAfterLunch());
      expect(late.expand((w) => w.changes).every((c) => c.from.minute >= 14 * 60), isTrue);
      expect(late.last.plan.where((d) => d.caffeinated && afterCutOff(d.minute)), isEmpty);
      expect(late.last.plan.where((d) => d.minute < 14 * 60), unorderedEquals(mixed.where((d) => d.minute < 14 * 60)));

      final mg = taperFor(_fourFilters, CaffeineEndGoal.lessCaffeine(200));
      expect([for (final w in mg) w.mg], [280, 200]);
      expect(taperFor(_fourFilters, CaffeineEndGoal.lessCaffeine(300), limitMg: 150).last.mg, lessThanOrEqualTo(150));
    });

    test('taperFor: coffee-free steps instant coffee as cups, one stage a week', () {
      const instant = [
        DrinkAt(CaffeineDrink.instantCoffee, minute: 8 * 60),
        DrinkAt(CaffeineDrink.instantCoffee, minute: 15 * 60),
      ];
      final weeks = taperFor(instant, const CaffeineEndGoal.coffeeFree());
      expect(weeks.map((w) => w.changes.map(_describe).join()), [
        '15:regular->halfCaf',
        '15:halfCaf->decaf',
        '8:regular->halfCaf',
        '8:halfCaf->decaf',
      ]);
      expect(coffeeCups(weeks.last.plan), 0);
    });

    test('hold and back one step', () {
      final weeks = taperSchedule(_fourFilters, endMg: 40);
      expect(holdStep(3), 3);
      expect(backOneStep(3), 2);
      expect(backOneStep(0), 0);
      expect(planForWeek(_fourFilters, weeks, 0), _fourFilters);
      expect(dayCaffeine(planForWeek(_fourFilters, weeks, backOneStep(3))).mg, 200);
      expect(dayCaffeine(planForWeek(_fourFilters, weeks, 99)).mg, 40);
    });

    test("stop all at once carries H step 7's exact words", () {
      expect(stopAllText, contains('starting about a day after the last cup'));
      expect(stopAllText, contains('sometimes it takes up to about 9 days'));
      expect(bannedIn(stopAllText), isEmpty);
    });
  });

  group('swaps (H S3, "More fixed rules")', () {
    const filter = DrinkAt(CaffeineDrink.filterCoffee, minute: 15 * 60);

    test('never energy drinks or cola; coffee gets half-caf, decaf, tea, herbal, water, a break', () {
      final swaps = caffeineSwapsFor(filter, dayMg: 360);
      expect(swaps, [
        CaffeineSwap.halfCaf,
        CaffeineSwap.decaf,
        CaffeineSwap.blackTea,
        CaffeineSwap.herbalTea,
        CaffeineSwap.water,
        CaffeineSwap.breakRitual,
      ]);
      expect(CaffeineSwap.values.map((s) => s.name), isNot(contains(anyOf('cola', 'energyDrink'))));
    });

    test('a half-caf only moves on to decaf and caffeine-free swaps', () {
      final swaps = caffeineSwapsFor(filter.withBrew(Brew.halfCaf), dayMg: 200);
      expect(swaps, isNot(contains(CaffeineSwap.halfCaf)));
      expect(swaps, isNot(contains(CaffeineSwap.blackTea)));
      expect(swaps, contains(CaffeineSwap.decaf));
    });

    test('under a 200 mg limit a swap that takes the day over it is not offered', () {
      expect(swapAllowed(dayMg: 190, fromMg: 0, toMg: 50, limitMg: 200), isFalse);
      expect(swapAllowed(dayMg: 150, fromMg: 0, toMg: 50, limitMg: 200), isTrue);
      expect(swapAllowed(dayMg: 250, fromMg: 90, toMg: 50, limitMg: 200), isTrue, reason: 'lowering is fine');
      expect(swapAllowed(dayMg: 190, fromMg: 0, toMg: 50), isTrue);
    });

    test('under a limit, instant coffee (unknown mg) gets only swaps of a known low caffeine', () {
      const instant = DrinkAt(CaffeineDrink.instantCoffee, minute: 15 * 60);
      expect(caffeineSwapsFor(instant, dayMg: 100, limitMg: 200), [
        CaffeineSwap.decaf,
        CaffeineSwap.herbalTea,
        CaffeineSwap.water,
        CaffeineSwap.breakRitual,
      ]);
      expect(caffeineSwapsFor(instant, dayMg: 100), contains(CaffeineSwap.blackTea), reason: 'no limit');
      expect(caffeineSwapsFor(filter, dayMg: 180, limitMg: 200), contains(CaffeineSwap.blackTea), reason: 'tea lowers');
    });

    test('the swap effect is named at 80 mg or 25%', () {
      expect(swapEffectNamed(dayMgBefore: 360, dayMgAfter: 280), isTrue);
      expect(swapEffectNamed(dayMgBefore: 360, dayMgAfter: 300), isFalse);
      expect(swapEffectNamed(dayMgBefore: 120, dayMgAfter: 80), isTrue);
      expect(swapEffectNamed(dayMgBefore: 0, dayMgAfter: 40), isFalse);
      expect(swapEffectNamed(dayMgBefore: 40, dayMgAfter: 80), isTrue, reason: 'a diet-cola swap can raise it');
    });
  });

  group('energy drinks (H "Energy drinks")', () {
    test('2 within 2 hours: the single-dose line with the mg', () {
      expect(
        energyDrinksAtOnceMg(const [
          DrinkAt(CaffeineDrink.energyDrink, minute: 600),
          DrinkAt(CaffeineDrink.energyDrink, minute: 700, volumeMl: 500),
        ]),
        240,
      );
      expect(
        energyDrinksAtOnceMg(const [
          DrinkAt(CaffeineDrink.energyDrink, minute: 600),
          DrinkAt(CaffeineDrink.energyDrink, minute: 721),
        ]),
        isNull,
      );
      expect(energyDrinksAtOnceMg(const [DrinkAt(CaffeineDrink.energyDrink, minute: 600)]), isNull);
    });

    test('with alcohol: within 2 hours, at most once a month', () {
      final today = DateTime.utc(2026, 12, 16);
      final energy = [DateTime(2026, 12, 16, 22)];
      final alcohol = [DateTime(2026, 12, 16, 23, 30)];
      expect(energyAlcoholLineDue(energyDrinks: energy, alcoholicDrinks: alcohol, today: today), isTrue);
      expect(
        energyAlcoholLineDue(
          energyDrinks: energy,
          alcoholicDrinks: alcohol,
          today: today,
          lastShown: DateTime.utc(2026, 12, 1),
        ),
        isFalse,
      );
      expect(
        energyAlcoholLineDue(
          energyDrinks: energy,
          alcoholicDrinks: alcohol,
          today: today,
          lastShown: DateTime.utc(2026, 11, 16),
        ),
        isTrue,
      );
      expect(
        energyAlcoholLineDue(energyDrinks: energy, alcoholicDrinks: [DateTime(2026, 12, 16, 12)], today: today),
        isFalse,
      );
      expect(
        energyAlcoholLineDue(energyDrinks: const [], alcoholicDrinks: const [], saysMixes: true, today: today),
        isTrue,
      );
    });

    test('under 18: the fixed line', () {
      expect(minorEnergyDrinkLine, "Energy drinks aren't recommended for under-18s. Want help swapping them?");
    });
  });

  group('rise warning (design; C)', () {
    final today = DateTime.utc(2026, 12, 16);

    test('100 mg or more over the 7-day average', () {
      final days = {for (var k = 1; k <= 7; k++) addDays(today, -k): 200.0, today: 300.0};
      expect(suddenRise(days, today), isTrue);
      expect(suddenRise({...days, today: 290.0}, today), isFalse);
      expect(suddenRise({today: 300.0}, today), isFalse);
    });
  });

  group('targets, thresholds and the week on a step (H "Goal structure", "Limits")', () {
    test('the suggested mg target: half the start to 10 mg, within the limit', () {
      expect(suggestedCaffeineEndMg(360, limitMg: adultDailyLimitMg), 180);
      expect(suggestedCaffeineEndMg(1000, limitMg: adultDailyLimitMg), 400);
      expect(suggestedCaffeineEndMg(10, limitMg: adultDailyLimitMg), caffeineTargetStepMg);
      expect(suggestedCaffeineEndMg(360, limitMg: adultDailyLimitMg, tryingToConceive: true), pregnancyDailyLimitMg);
      expect(caffeineTargetWithin(500, 200), 200);
      expect(caffeineTargetWithin(0, 200), caffeineTargetStepMg);
    });

    test('the cups target: one fewer, at least 1', () {
      expect(suggestedCupsTarget(4), 3);
      expect(suggestedCupsTarget(1), 1);
      expect(suggestedCupsTarget(0), 1);
    });

    test('quarter steps only over 400 mg', () {
      expect(quarterStepsOffered(400), isFalse);
      expect(quarterStepsOffered(401), isTrue);
    });

    test('over the limit, and at once over the single dose', () {
      expect(overDailyLimit(200, 200), isFalse);
      expect(overDailyLimit(201, 200), isTrue);
      expect(overSingleDose(null), isFalse);
      expect(overSingleDose(160), isFalse);
      expect(overSingleDose(200), isTrue);
    });

    test('a week on each step before the next', () {
      final start = DateTime.utc(2026, 12, 1);
      expect(caffeineStepReady(since: start, today: addDays(start, 6)), isFalse);
      expect(caffeineStepReady(since: start, today: addDays(start, 7)), isTrue);
      expect(suddenRiseDays(start), hasLength(8));
      expect(suddenRiseDays(start).last, addDays(start, -7));
    });
  });
}
