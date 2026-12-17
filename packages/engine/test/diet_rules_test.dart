// Phase 3 completeness review (2026-12-17): the real-data planner keeps the
// person's own hard rules (0013 Q14: fast days, medicine rules, eater rules;
// 0002 #9 Orthodox fasting): eating pattern, the fast each date requires,
// avoided allergens, coeliac disease, a medicine predicate; it never plans a
// side dish or a dish above the salt limit as the main meal.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final shop = ShopCatalog.fromJson(_json('shop.json'));
  final publicJson = _json('recipes.json');
  final library = RecipeLibrary(foods: foods, shop: shop, public: RecipePack.fromJson(publicJson));

  List<(DateTime, String)> dinners(LibraryPlan plan) => [
    for (final d in plan.days)
      if (d.meal(MealSlot.dinner) case final m?) (d.date, m.dishId),
  ];

  group('Orthodox calendar', () {
    test('Easter dates (Julian computus, Gregorian dates)', () {
      expect(orthodoxEaster(2023), DateTime.utc(2023, 4, 16));
      expect(orthodoxEaster(2024), DateTime.utc(2024, 5, 5));
      expect(orthodoxEaster(2025), DateTime.utc(2025, 4, 20));
      expect(orthodoxEaster(2026), DateTime.utc(2026, 4, 12));
      expect(orthodoxEaster(2027), DateTime.utc(2027, 5, 2));
      expect(() => orthodoxEaster(2100), throwsArgumentError);
    });

    test('day rules for a strict faster', () {
      RecipeFast? f(int y, int m, int d) => fastOn(DateTime.utc(y, m, d), Fasting.orthodoxStrict);
      expect(f(2026, 9, 30), RecipeFast.oil, reason: 'an ordinary Wednesday');
      expect(f(2026, 9, 29), isNull, reason: 'an ordinary Tuesday');
      expect(f(2026, 3, 3), RecipeFast.strict, reason: 'a Lent weekday');
      expect(f(2026, 3, 7), RecipeFast.oil, reason: 'a Lent Saturday');
      expect(f(2026, 3, 25), RecipeFast.fish, reason: 'the Annunciation');
      expect(f(2026, 4, 5), RecipeFast.fish, reason: 'Palm Sunday');
      expect(f(2026, 4, 10), RecipeFast.strict, reason: 'Holy Friday');
      expect(f(2026, 4, 17), isNull, reason: 'Friday of Bright Week');
      expect(f(2026, 2, 18), RecipeFast.fish, reason: 'Cheesefare week: no meat');
      expect(f(2026, 1, 5), RecipeFast.strict);
      expect(f(2026, 12, 24), RecipeFast.strict);
      expect(f(2026, 12, 30), isNull, reason: 'a Wednesday of the fast-free days after Christmas');
      expect(f(2026, 12, 17), RecipeFast.oil, reason: 'a Thursday of the Nativity fast');
      expect(f(2026, 12, 18), RecipeFast.strict, reason: 'a Friday of the Nativity fast');
      expect(f(2026, 8, 6), RecipeFast.fish, reason: 'the Transfiguration');
      expect(f(2026, 6, 10), RecipeFast.strict, reason: 'a Wednesday of the Apostles fast');
      expect(f(2026, 6, 2), isNull, reason: 'the week after Pentecost (31 May 2026)');
    });

    test('strictness levels; Ramadan, other and none add no food rule', () {
      final lentMonday = DateTime.utc(2026, 3, 2);
      final ordinaryMonday = DateTime.utc(2026, 9, 28);
      expect(fastOn(lentMonday, Fasting.orthodoxGeneral), RecipeFast.oil);
      expect(fastOn(lentMonday, Fasting.orthodoxMonastic), RecipeFast.strict);
      expect(fastOn(ordinaryMonday, Fasting.orthodoxStrict), isNull);
      expect(fastOn(ordinaryMonday, Fasting.orthodoxMonastic), RecipeFast.strict);
      for (final f in [Fasting.none, Fasting.ramadan, Fasting.other, null]) {
        expect(fastOn(lentMonday, f), isNull);
      }
      // A general faster is never stricter than a strict one, a strict one
      // never stricter than a monastic one, on any day of two years.
      for (var d = DateTime.utc(2026, 1, 1); d.year < 2028; d = addDays(d, 1)) {
        final levels = [
          Fasting.orthodoxGeneral,
          Fasting.orthodoxStrict,
          Fasting.orthodoxMonastic,
        ].map((f) => fastOn(d, f)?.index ?? RecipeFast.none.index).toList();
        expect(levels[0] >= levels[1] && levels[1] >= levels[2], isTrue, reason: isoDate(d));
      }
    });
  });

  group('planFromLibrary keeps the person\'s rules', () {
    final start = DateTime.utc(2026, 12, 16);

    for (final (pattern, banned) in [
      (EatingPattern.vegan, {FastContent.meat, FastContent.fish, FastContent.dairy, FastContent.egg}),
      (EatingPattern.vegetarian, {FastContent.meat, FastContent.fish}),
      (EatingPattern.pescatarian, {FastContent.meat}),
    ]) {
      test('${pattern.name}: no planned dinner holds ${banned.map((b) => b.name).join(', ')}', () {
        for (var offset = 0; offset < 14; offset += 3) {
          final plan = planFromLibrary(
            library,
            start: addDays(start, offset),
            length: 14,
            rules: DietRules(eatingPattern: pattern),
          );
          final planned = dinners(plan);
          expect(planned, isNotEmpty, reason: 'the launch set has ${pattern.name} dinners');
          for (final (_, id) in planned) {
            expect(library.contents(id).intersection({...banned, FastContent.unknown}), isEmpty, reason: id);
            if (pattern == EatingPattern.vegan) {
              expect(library.recipes[id]!.ingredients.map((i) => i.taxon), isNot(contains('honey')));
            }
          }
        }
      });
    }

    test('an Orthodox strict faster gets fast-day dishes on every fast day, and any dish on other days', () {
      final rules = const DietRules(fasting: Fasting.orthodoxStrict);
      for (final s in [DateTime.utc(2026, 2, 23), DateTime.utc(2026, 12, 14), DateTime.utc(2026, 9, 28)]) {
        final plan = planFromLibrary(library, start: s, length: 14, rules: rules);
        for (final (date, id) in dinners(plan)) {
          final need = fastOn(date, Fasting.orthodoxStrict);
          if (need != null) {
            expect(library.plannerRecipe(id).fast.fits(need), isTrue, reason: '$id on ${isoDate(date)}');
          }
        }
      }
    });

    test('a dish kept from the last plan or swapped in is dropped on a fast day', () {
      final friday = DateTime.utc(2026, 9, 25);
      final meat = library.recipes.keys.firstWhere(
        (id) => library.plannerRecipe(id).meals.contains(MealSlot.dinner) && library.recipes[id]!.fast == FastType.none,
      );
      final plan = planFromLibrary(
        library,
        start: friday,
        length: 7,
        planned: {
          0: {MealSlot.dinner: meat},
        },
        swaps: {
          0: {MealSlot.dinner: meat},
        },
        rules: const DietRules(fasting: Fasting.orthodoxGeneral),
      );
      expect(plan.days.first.meal(MealSlot.dinner)?.dishId, isNot(meat));
      final ordinary = planFromLibrary(
        library,
        start: friday,
        length: 7,
        swaps: {
          0: {MealSlot.dinner: meat},
        },
      );
      expect(ordinary.days.first.meal(MealSlot.dinner)?.dishId, meat, reason: 'without fasting the swap stands');
    });

    test('allergens, coeliac disease and the medicine predicate are hard rules', () {
      final start = DateTime.utc(2026, 12, 16);
      bool hasGluten(String id) =>
          recipeAllergens(library.recipes[id]!, foods, taxonomy: library.taxonomy).contains(Allergen.gluten);
      final coeliac = planFromLibrary(
        library,
        start: start,
        length: 14,
        rules: const DietRules(conditions: {Condition.coeliacDisease}),
      );
      expect(dinners(coeliac).where((d) => hasGluten(d.$2)), isEmpty);
      final eggs = planFromLibrary(
        library,
        start: start,
        length: 14,
        rules: const DietRules(allergens: {Allergen.eggs}),
      );
      for (final (_, id) in dinners(eggs)) {
        expect(recipeAllergens(library.recipes[id]!, foods), isNot(contains(Allergen.eggs)), reason: id);
      }
      final usual = dinners(planFromLibrary(library, start: start, length: 7)).map((d) => d.$2).toSet();
      final seen = <DateTime>[];
      final medicine = planFromLibrary(
        library,
        start: start,
        length: 7,
        rules: DietRules(
          medicine: (recipe, date) {
            seen.add(date);
            return !usual.contains(recipe.id);
          },
        ),
      );
      expect(dinners(medicine).map((d) => d.$2).toSet().intersection(usual), isEmpty);
      expect(seen, isNotEmpty, reason: 'the predicate is asked, with the date');
    });

    test('DietRules.of reads the profile', () {
      final rules = DietRules.of(
        const Profile(
          eatingPattern: EatingPattern.vegan,
          fasting: Fasting.orthodoxStrict,
          conditions: {Condition.coeliacDisease},
        ),
        allergens: {Allergen.peanuts},
      );
      expect(rules.eatingPattern, EatingPattern.vegan);
      expect(rules.fastFor(DateTime.utc(2026, 3, 3)), RecipeFast.strict);
      expect(rules.allAllergens, {Allergen.peanuts, Allergen.gluten});
    });
  });

  group('main meals', () {
    test('side dishes and dishes under the main-meal minimum never take a dinner or lunch slot', () {
      for (final id in library.recipes.keys) {
        final p = library.plannerRecipe(id);
        final energy = library.perServing(id)['energy_kcal']!.amount;
        if (p.meals.contains(MealSlot.dinner) || p.meals.contains(MealSlot.lunch)) {
          expect(energy, greaterThanOrEqualTo(mainMealMinKcal), reason: id);
          expect(library.recipes[id]!.meals, isNot(contains(MealType.side)), reason: id);
        }
      }
      expect(library.recipes.values.where((r) => r.meals.contains(MealType.side)).length, greaterThanOrEqualTo(20));
    });

    test('every public recipe meets the launch-set rules: no light dinner, no serving above 3 g of salt', () {
      for (final r in library.recipes.values) {
        expect(launchSetErrors(r, foods), isEmpty, reason: r.id);
        final salt = library.perServing(r.id)['salt_g']!.amount;
        if (salt != null) expect(salt, lessThanOrEqualTo(mainMealMaxSalt), reason: r.id);
      }
    });

    test('launchSetErrors catches a light dinner and a salty one; the planner skips them', () {
      final base = (publicJson['recipes'] as List).cast<Map<String, dynamic>>().firstWhere(
        (r) => r['id'] == 'garlic-broccoli',
      );
      final light = (jsonDecode(jsonEncode(base)) as Map<String, dynamic>)
        ..remove('computed')
        ..['id'] = 'private-light'
        ..['meals'] = ['dinner'];
      final salty = (jsonDecode(jsonEncode(base)) as Map<String, dynamic>)
        ..remove('computed')
        ..['id'] = 'private-salty'
        ..['meals'] = ['dinner'];
      // 5 g of salt a serving: above the 3 g limit, below the 10 g typing check.
      final ings = salty['ingredients'] as List;
      final saltGrams = 5 * (salty['servings'] as int);
      ings.add({
        'food': 'ciqual:11017',
        'taxon': null,
        'shop': 'salt',
        'g': saltGrams,
        'measure': {'value': saltGrams, 'unit': 'g'},
        'name': {'ro': 'sare', 'en': 'salt'},
        'optional': false,
      });
      // Bulk the salty one up so only its salt is wrong.
      final first = ings.first as Map;
      first['g'] = (first['g'] as num) * 6;
      (first['measure'] as Map)['value'] = ((first['measure'] as Map)['value'] as num) * 6;
      expect(launchSetErrors(CatalogRecipe.fromMap(light), foods).single, contains('side'));
      expect(launchSetErrors(CatalogRecipe.fromMap(salty), foods), contains(contains('salt')));
      final lib = RecipeLibrary(
        foods: foods,
        shop: shop,
        public: RecipePack.fromJson(publicJson),
        private: RecipePack.fromJson({
          'format': recipeFormat,
          'private': true,
          'recipes': [light, salty],
        }),
      );
      expect(lib.skipped, isEmpty);
      expect(lib.recipes.keys, containsAll(['private-light', 'private-salty']));
      expect(lib.plannerRecipe('private-light').meals, isEmpty);
      expect(lib.saltAllows('private-salty'), isFalse);
      for (var s = 0; s < 14; s++) {
        final plan = planFromLibrary(
          lib,
          start: DateTime.utc(2026, 12, 1 + s),
          length: 7,
          allows: (id) => id.startsWith('private-'),
          swaps: {
            0: {MealSlot.dinner: 'private-salty'},
            2: {MealSlot.dinner: 'private-light'},
          },
        );
        expect(dinners(plan), isEmpty, reason: 'only the two private dishes are allowed, and neither may be dinner');
      }
    });
  });
  test('a dish with wine is never a strict-fast dish (independent review of phase 3, finding 8)', () {
    final raw =
        (jsonDecode(jsonEncode((publicJson['recipes'] as List).firstWhere((r) => r['id'] == 'plain-oats')))
              as Map<String, dynamic>)
          ..remove('computed')
          ..['id'] = 'private-oats-wine';
    (raw['ingredients'] as List).add({
      'food': 'ciqual:5214',
      'taxon': 'cooking-wine',
      'shop': 'cooking-wine',
      'g': 99,
      'measure': {'value': 100, 'unit': 'ml'},
      'name': {'ro': 'vin', 'en': 'wine'},
      'optional': false,
    });
    RecipeLibrary lib(String fast) => RecipeLibrary(
      foods: foods,
      shop: shop,
      public: RecipePack.fromJson(publicJson),
      private: RecipePack.fromJson({
        'format': recipeFormat,
        'private': true,
        'recipes': [
          {...raw, 'fast': fast, 'pregnancy_safe': false},
        ],
      }),
    );
    // Tagged strict, the build check refuses it; tagged oil, it is kept.
    expect(lib('strict').skipped.keys, contains('private-oats-wine'));
    final oil = lib('oil');
    expect(oil.skipped, isEmpty);
    expect(oil.plannerRecipe('private-oats-wine').fast, RecipeFast.oil);
    const rules = DietRules(fasting: Fasting.orthodoxStrict);
    var strictDays = 0;
    for (var d = 0; d < 400; d++) {
      final date = DateTime.utc(2026, 1, 1).add(Duration(days: d));
      final fast = rules.fastFor(date);
      if (fast == RecipeFast.strict) {
        strictDays++;
        expect(oil.keeps('private-oats-wine', rules, date), isFalse, reason: '$date');
      } else if (fast == RecipeFast.oil) {
        expect(oil.keeps('private-oats-wine', rules, date), isTrue, reason: '$date');
      }
    }
    expect(strictDays, greaterThan(0));
  });
}
