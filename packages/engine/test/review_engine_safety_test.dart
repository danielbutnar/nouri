// Independent review of phase 3, engine safety findings 1-4 (2026-12-17).
// Each test fails without its fix.
// 1. Label-check foods refuse a dish only for avoiders of an allergen they
//    may carry (taxonomy_data.dart FoodTaxonomy.standard.mayCarryEntries), not for every avoider.
// 2. Adults who are pregnant, breastfeeding, underweight or at eating risk
//    keep the 0003 adult calorie floor; children get "floor not modelled",
//    never "below".
// 3. Infants: left out of household planning; no honey under 1 year.
// 4. Fish: at most 3 planned servings in any 7 days for pregnant and
//    breastfeeding eaters, leftovers included.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final library = RecipeLibrary(
    foods: foods,
    shop: ShopCatalog.fromJson(_json('shop.json')),
    public: RecipePack.fromJson(_json('recipes.json')),
  );
  final monday = DateTime.utc(2026, 12, 14);
  final mains = [
    for (final id in library.recipes.keys)
      if (library.plannerRecipe(id).meals.contains(MealSlot.dinner) && library.saltAllows(id)) id,
  ];
  int kept(LibraryEater e) => mains.where((id) => library.eaterAllows(e, id, monday)).length;

  group('finding 1: label-check foods refuse per allergen', () {
    // Launch mains kept by an avoider of each allergen (67 mains on
    // 2026-12-17). Before the fix: 24 or fewer for every allergen. The floors
    // are the counts the may-carry map gives today, so any loss is caught.
    const floors = {
      Allergen.gluten: 15,
      Allergen.crustaceans: 67,
      Allergen.eggs: 34,
      Allergen.fish: 65,
      Allergen.peanuts: 57,
      Allergen.soy: 27,
      Allergen.milk: 33,
      Allergen.treeNuts: 56,
      Allergen.celery: 37,
      Allergen.mustard: 36,
      Allergen.sesame: 62,
      Allergen.sulphites: 21,
      Allergen.lupin: 62,
      Allergen.molluscs: 67,
      Allergen.lactose: 33,
    };

    test('each single-allergen avoider keeps at least its floor of launch mains', () {
      expect(mains.length, greaterThanOrEqualTo(67));
      for (final a in Allergen.values) {
        final n = kept(
          LibraryEater(
            id: 'a',
            rules: DietRules(allergens: {a}),
          ),
        );
        expect(n, greaterThanOrEqualTo(floors[a]!), reason: a.name);
      }
      expect(
        kept(
          const LibraryEater(
            id: 'p',
            rules: DietRules(allergens: {Allergen.peanuts}),
          ),
        ),
        greaterThan(50),
      );
    });

    test('a dish is refused exactly for avoiders of what it carries or may carry', () {
      for (final id in mains) {
        final r = library.recipes[id]!;
        final may = recipeAllergensMayCarry(r, taxonomy: library.taxonomy);
        expect(may.isNotEmpty, recipeAllergensUnknown(r, taxonomy: library.taxonomy), reason: id);
        final always = recipeAllergens(r, foods, taxonomy: library.taxonomy);
        final none = library.eaterAllows(const LibraryEater(id: 'n'), id, monday);
        for (final a in Allergen.values) {
          final allowed = library.eaterAllows(
            LibraryEater(
              id: 'a',
              rules: DietRules(allergens: {a}),
            ),
            id,
            monday,
          );
          expect(allowed, none && !always.contains(a) && !may.contains(a), reason: '$id ${a.name}');
        }
      }
    });

    test('coeliac handling is as strict as before: every label-check dish is refused', () {
      const coeliac = LibraryEater(
        id: 'c',
        rules: DietRules(conditions: {Condition.coeliacDisease}),
      );
      for (final id in library.recipes.keys) {
        if (library.labelCheck(id).isEmpty) continue;
        expect(library.eaterAllows(coeliac, id, monday), isFalse, reason: id);
      }
      for (final id in FoodTaxonomy.standard.mayCarryEntries.keys) {
        expect(FoodTaxonomy.standard.mayCarryEntries[id], contains(Allergen.gluten), reason: id);
      }
    });

    test('a label-check food without an entry, or an unknown id, may carry any allergen', () {
      final tax = FoodTaxonomy.standard;
      for (final id in ['pesto', 'hummus', 'sarmale', 'muesli', 'oat-drink', 'pate']) {
        expect(tax.allergensVary(id), isTrue, reason: id);
      }
      for (final id in ['pesto', 'hummus', 'sarmale', 'muesli', 'oat-drink']) {
        expect(tax.mayCarry(id), containsAll(Allergen.values), reason: id);
      }
      // pate sits under cured meats: the group's entry.
      expect(tax.mayCarry('pate'), FoodTaxonomy.standard.mayCarryEntries['cured-meat']!.union({Allergen.lactose}));
      expect(tax.mayCarry('chicken-stock'), containsAll(FoodTaxonomy.standard.mayCarryEntries['stock-cube']!));
      expect(tax.mayCarry('carrot'), isEmpty);
      expect(tax.mayCarry('soy-sauce'), {Allergen.soy, Allergen.gluten, Allergen.sulphites});
      final r = library.recipes.values.first;
      final unknown = CatalogRecipe.fromMap({
        ...r.toJson(),
        'ingredients': [
          {...r.ingredients.first.toJson(), 'taxon': 'not-a-food'},
        ],
      });
      expect(recipeAllergensMayCarry(unknown), containsAll(Allergen.values));
    });

    test('the label note names the allergens the dish is not planned for', () {
      final id = mains.firstWhere(
        (id) => library.labelCheck(id).contains('soy-sauce') && library.labelCheck(id).length == 1,
      );
      final en = library.labelCheckNote(id)!;
      expect(en, contains("doesn't plan this dish for anyone who avoids an allergen they may carry: "));
      expect(en, endsWith('gluten, soy, sulphites.'));
      expect(library.labelCheckNote(id, romanian: true), contains('pe care îl pot conține: '));
    });

    test('a 14-day plan for a peanut avoider varies like an unrestricted one', () {
      List<String> cooked(DietRules rules) => [
        for (final d in planFromLibrary(library, start: monday, length: 14, rules: rules).days)
          for (final m in d.meals) m.dishId,
      ];
      final peanut = cooked(const DietRules(allergens: {Allergen.peanuts}));
      final open = cooked(DietRules.none);
      expect(peanut.length, 6);
      // Before the fix: spinach-and-egg-stir-fry on all 6 cooking days.
      expect(peanut.toSet().length, greaterThanOrEqualTo(open.toSet().length));
      expect(peanut.toSet().length, greaterThanOrEqualTo(3));
      // No dish twice in a week: the planner's 7-day repeat window.
      expect(peanut.take(3).toSet().length, 3);
      expect(peanut.skip(3).toSet().length, 3);
    });
  });

  group('finding 2: the 0003 floor is never taken away', () {
    final today = DateTime.utc(2026, 12, 17);
    EatingScreen screen({bool positive = false, EatingDisorderHistory history = EatingDisorderHistory.no}) =>
        EatingScreen(takenOn: today, positive: positive, history: history, restrictsForOtherReasons: false);
    Profile woman({double weightKg = 65, EatingScreen? eating, Pregnancy pregnancy = Pregnancy.none}) => Profile(
      birthDate: DateTime.utc(1990, 1, 1),
      sex: Sex.female,
      heightCm: 170,
      weightKg: weightKg,
      pregnancy: pregnancy,
      eatingScreen: eating ?? screen(),
    );

    test('pregnant and breastfeeding adults keep the adult floor; children have none', () {
      for (final p in Pregnancy.values) {
        expect(
          dailyEnergyFloorFor(sex: Sex.female, age: 30, pregnancy: p),
          1200,
          reason: p.name,
        );
        expect(dailyEnergyFloorFor(age: 30, pregnancy: p), 1500, reason: p.name);
      }
      expect(dailyEnergyFloorFor(sex: Sex.female, age: 17, pregnancy: Pregnancy.pregnant), isNull);
      expect(dailyEnergyFloorFor(sex: Sex.male, age: 6), isNull);
    });

    test('low body weight, eating answers, pregnancy and breastfeeding keep the adult floor', () {
      expect(dailyEnergyFloorOf(woman(), today), 1200);
      final slim = woman(weightKg: 50);
      expect(SafetyGates.of(slim, today).deficitBlocks, contains(DeficitBlock.lowBodyWeight));
      expect(dailyEnergyFloorOf(slim, today), 1200);
      for (final eating in [screen(positive: true), screen(history: EatingDisorderHistory.yes)]) {
        final p = woman(eating: eating);
        expect(SafetyGates.of(p, today).deficitBlocks, contains(DeficitBlock.eatingAnswers));
        expect(dailyEnergyFloorOf(p, today), 1200);
      }
      for (final pregnancy in [Pregnancy.pregnant, Pregnancy.breastfeeding]) {
        expect(dailyEnergyFloorOf(woman(pregnancy: pregnancy), today), 1200, reason: pregnancy.name);
      }
      final teen = Profile(birthDate: DateTime.utc(2010, 1, 1), sex: Sex.female, heightCm: 160, weightKg: 50);
      expect(dailyEnergyFloorOf(teen, today), isNull);
    });

    LibraryPlan whole(List<LibraryEater> eaters) => planFromLibrary(
      library,
      start: monday,
      length: 7,
      meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
      cookingSessionsPerWeek: 7,
      eaters: eaters,
    );

    test('a pregnant eater gets the portion raise an ordinary woman gets, and no "below" day she reaches', () {
      final woman = whole([const LibraryEater(id: 'w', dailyEnergyFloor: 1200)]);
      final pregnant = whole([
        LibraryEater(
          id: 'w',
          pregnancy: Pregnancy.pregnant,
          dailyEnergyFloor: dailyEnergyFloorFor(sex: Sex.female, age: 30, pregnancy: Pregnancy.pregnant),
        ),
      ]);
      expect(woman.floorNotModelled, isEmpty);
      // Every fully planned day reaches 1,200 kcal or is marked "below"; none
      // is "below" merely for being pregnant (before the fix: every planned
      // day). Reviewer, 2026-12-17: a pregnant day at the adult floor is still
      // not complete (her need is above it, 0003 part 4.2), so every day is
      // floorNotModelled; this test first expected none to be.
      final planned = {
        for (final (d, day) in pregnant.days.indexed)
          if (day.meals.length == 3) d,
      };
      expect(planned, isNotEmpty);
      expect(pregnant.floorNotModelled, containsAll(planned));
      expect(pregnant.belowDailyFloor.length, lessThan(planned.length));
      final raised = pregnant.days.expand((d) => d.meals).any((m) => m.step('w') > standardQuarters);
      final womanRaised = woman.days.expand((d) => d.meals).any((m) => m.step('w') > standardQuarters);
      expect(raised, womanRaised);
    });

    test('a child at the table: floor not modelled, never below, no number in the note', () {
      final plan = whole(const [LibraryEater(id: 'a', dailyEnergyFloor: 1200), LibraryEater(id: 'child', age: 6)]);
      final planned = {
        for (final (d, day) in plan.days.indexed)
          if (day.meals.isNotEmpty) d,
      };
      expect(plan.floorNotModelled, containsAll(planned));
      expect(whole(const [LibraryEater(id: 'child', age: 6)]).belowDailyFloor, isEmpty);
      for (final ro in [false, true]) {
        final note = LibraryPlan.floorNotModelledNote(romanian: ro);
        expect(note, isNot(matches(RegExp(r'\d'))));
        expect(note.toLowerCase(), isNot(contains('below')));
        expect(note.toLowerCase(), isNot(contains('sub ')));
      }
      final dinner = planFromLibrary(
        library,
        start: monday,
        length: 7,
        eaters: const [LibraryEater(id: 'child')],
      );
      expect(dinner.floorNotModelled, isEmpty, reason: 'dinner alone is not a day');
    });
  });

  group('finding 3: infants', () {
    test('no honey under 1 year; from 1 year on as before', () {
      const id = 'sultana-and-walnut-loaf';
      expect(honeySources(library.recipes[id]!, foods), isNotEmpty);
      expect(library.eaterAllows(const LibraryEater(id: 'baby', age: 0), id, monday), isFalse);
      expect(library.eaterAllows(const LibraryEater(id: 'one', age: 1), id, monday), isTrue);
      final honeyFree = library.recipes.keys.firstWhere(
        (r) =>
            honeySources(library.recipes[r]!, foods).isEmpty &&
            library.eaterAllows(const LibraryEater(id: 'n'), r, monday),
      );
      expect(honeySources(library.recipes[honeyFree]!, foods), isEmpty);
    });

    test('infants are left out of household planning, with a plain note', () {
      const members = [
        Member(id: 'a', name: 'A', initials: 'A', role: MemberRole.adult, portions: 1, age: 40),
        Member(id: 'b', name: 'B', initials: 'B', role: MemberRole.eaterCard, portions: 0.25, age: 0),
        Member(id: 'k', name: 'K', initials: 'K', role: MemberRole.eaterCard, portions: 0.5, age: 1),
      ];
      final eaters = householdEaters(members, owner: const LibraryEater(id: 'eater'));
      expect(eaters.map((e) => e.id), ['eater', 'a', 'k']);
      expect(householdEaterMembers(members).map((m) => m?.id), [null, 'a', 'k']);
      expect(infantMembers(members).map((m) => m.id), ['b']);
      for (final ro in [false, true]) {
        final note = infantPlanningNote(romanian: ro);
        expect(note, contains(ro ? 'pediatru' : 'paediatrician'));
      }
    });
  });

  group('finding 4: fish at most 3 servings in any 7 days in pregnancy', () {
    // The planner itself, with leftovers on and every recipe fish but one.
    test('7 cooking evenings, lunches and leftovers: never more than 3 fish servings in 7 days', () {
      const tuning = PlannerTuning(
        tiers: [TierSpec('nutrients'), TierSpec('variety')],
        relaxOrder: ['varietyRun', 'repeatNextDay'],
        maxRunDays: 2,
        repeatWindowDays: 7,
        weeknightMaxMinutes: 45,
        energyNutrient: 'energy_kcal',
        lowCoverage: 5,
        leftoversEnabled: true,
        fridgeDays: 2,
        riceDays: 1,
        iterationBudget: 400,
        exactLimit: 4096,
        dayEnumLimit: 512,
      );
      final recipes = [
        for (var i = 0; i < 12; i++)
          PlannerRecipe(
            id: 'r$i',
            meals: const {MealSlot.dinner, MealSlot.lunch},
            pregnancySafe: true,
            nutrients: {'energy_kcal': 600, 'protein_g': 30, fishServingsNutrient: i < 9 ? 1 : 0},
          ),
      ];
      for (final cooking in [7, 4]) {
        for (final pregnant in [true, false]) {
          final eater = LibraryEater(id: 'e', pregnancy: pregnant ? Pregnancy.pregnant : Pregnancy.none);
          final run = PlannerRun(
            PlannerInput(
              days: 14,
              recipes: recipes,
              meals: const [MealSlot.dinner, MealSlot.lunch],
              cookingSessionsPerWeek: cooking,
              eaters: [EaterRules(id: 'e', pregnant: pregnant, weeklyMax: eater.weeklyLimits)],
              goals: const [NutrientGoal(id: 'protein_g', min: 40, max: 60)],
              tuning: tuning,
            ),
          );
          while (!run.step()) {}
          final result = run.result;
          final fishDays = [
            for (final s in result.slots)
              if (s.recipeId case final id? when (s.kind == SlotKind.cook || s.kind == SlotKind.leftover))
                if (int.parse(id.substring(1)) < 9) s.day,
          ];
          var most = 0;
          for (var start = 0; start + 7 <= 14; start++) {
            final n = fishDays.where((d) => d >= start && d < start + 7).length;
            if (n > most) most = n;
          }
          if (pregnant) {
            expect(most, lessThanOrEqualTo(3), reason: 'cooking $cooking');
            expect(most, greaterThan(0));
          } else {
            expect(most, greaterThan(3), reason: 'the cap is for pregnancy and breastfeeding only');
          }
          expect(result.slots.where((s) => s.reasons.contains(PlanReason.failedRecheck)), isEmpty);
        }
      }
    });

    test('the library counts fish dishes and caps pregnant and breastfeeding eaters only', () {
      final fish = mains.where((id) => library.contents(id).contains(FastContent.fish));
      expect(fish, isNotEmpty);
      for (final id in fish) {
        expect(library.plannerRecipe(id).nutrients[fishServingsNutrient], 1, reason: id);
      }
      expect(library.plannerRecipe('spinach-and-egg-stir-fry').nutrients[fishServingsNutrient], 0);
      expect(const LibraryEater(id: 'b', pregnancy: Pregnancy.breastfeeding).weeklyLimits, {fishServingsNutrient: 3});
      expect(const LibraryEater(id: 'n').weeklyLimits, isEmpty);
      final plan = planFromLibrary(
        library,
        start: monday,
        length: 14,
        meals: const [MealSlot.dinner, MealSlot.lunch],
        cookingSessionsPerWeek: 7,
        eaters: const [LibraryEater(id: 'p', pregnancy: Pregnancy.pregnant)],
      );
      final fishDays = [
        for (final (d, day) in plan.days.indexed)
          for (final m in day.meals)
            if (library.contents(m.dishId).contains(FastContent.fish)) d,
      ];
      for (var start = 0; start + 7 <= 14; start++) {
        expect(fishDays.where((d) => d >= start && d < start + 7).length, lessThanOrEqualTo(3));
      }
    });
  });
}
