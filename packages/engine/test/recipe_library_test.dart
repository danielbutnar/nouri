// The recipe catalogue as the app uses it (phase 3, done criterion 6):
// RecipeLibrary over the committed public files, a private pack joining the
// pool, the dish and recipe models, and plans made by the planner from it.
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
  final public = RecipePack.fromJson(publicJson);
  final library = RecipeLibrary(foods: foods, shop: shop, public: public);
  final start = DateTime.utc(2026, 12, 16);

  /// A private pack made of copies of public recipes under new ids (the
  /// shape a share-alike pack has), with [edit] applied to each copy.
  RecipePack privatePack(List<String> ids, {void Function(Map<String, dynamic> recipe)? edit}) {
    final raw = [
      for (final r in publicJson['recipes'] as List)
        if (ids.contains((r as Map)['id'])) jsonDecode(jsonEncode(r)) as Map<String, dynamic>,
    ];
    for (final r in raw) {
      edit?.call(r);
    }
    return RecipePack.fromJson({'format': recipeFormat, 'private': true, 'recipes': raw});
  }

  group('library', () {
    test('every public recipe passes the checks and is used', () {
      expect(library.skipped, isEmpty);
      expect(library.recipes.length, public.recipes.length);
      expect(library.recipes.keys.toList(), [...library.recipes.keys]..sort());
      expect(library.privateIds, isEmpty);
    });

    test('dishes: Romanian name, subtitle in both languages, own picture id, ranges with their source', () {
      var withRanges = 0;
      for (final id in library.recipes.keys) {
        final r = library.recipes[id]!;
        final dish = library.dish(id);
        expect(dish.name, r.name.ro);
        expect(dish.subtitle, r.subtitle.en);
        // Both languages reach the dish cards (completeness critic, 2026-12-17).
        expect(dish.subtitleRo, r.subtitle.ro);
        expect(dish.subtitleFor(romanian: true), r.subtitle.ro);
        expect(dish.subtitleFor(romanian: false), r.subtitle.en);
        expect(dish.picture, id, reason: 'a dish shows its own drawing, never another dish\'s picture');
        expect(dish.checked, isTrue);
        expect(dish.isExample, isFalse);
        if (dish.nutrientSource != null) {
          withRanges++;
          expect(dish.nutrientSource, contains('CIQUAL 2025'));
          expect(dish.perPortion.kcal.min, greaterThan(0));
          expect(dish.perPortion.kcal.min, lessThanOrEqualTo(dish.perPortion.kcal.max));
          expect(servingRanges(library.perServing(id)), isNotNull);
        } else {
          expect(servingRanges(library.perServing(id)), isNull, reason: id);
        }
      }
      expect(withRanges, greaterThan(library.recipes.length ~/ 2));
    });

    test('a range sits ±10 % around the engine\'s value, rounded to card steps', () {
      final id = library.recipes.keys.firstWhere((id) => library.dish(id).nutrientSource != null);
      final kcal = library.perServing(id)['energy_kcal']!.amount!;
      final range = library.dish(id).perPortion.kcal;
      expect(range.min, lessThanOrEqualTo(kcal));
      expect(range.max, greaterThanOrEqualTo(kcal));
      expect(range.min % kcalStep, 0);
    });

    test('an incomplete sum is no range (a floor is never shown as a range)', () {
      const n = ServingNutrient(
        nutrient: 'energy_kcal',
        unit: 'kcal',
        amount: 400,
        missingFrom: [2],
        traceFrom: [],
        belowLimitFrom: [],
        sources: {'ciqual'},
      );
      const p = ServingNutrient(
        nutrient: 'protein_g',
        unit: 'g',
        amount: 20,
        missingFrom: [],
        traceFrom: [],
        belowLimitFrom: [],
        sources: {'ciqual'},
      );
      expect(servingRanges({'energy_kcal': n, 'protein_g': p}), isNull);
      expect(servingRanges({'protein_g': p}), isNull);
    });

    test('recipes: every household measure becomes an app amount, steps in either language', () {
      for (final id in library.recipes.keys) {
        final en = library.recipe(id);
        final ro = library.recipe(id, romanian: true);
        expect(en.ingredients.length, library.recipes[id]!.ingredients.length);
        expect(en.steps.map((s) => s.text), library.recipes[id]!.steps.map((s) => s.en));
        expect(ro.steps.map((s) => s.text), library.recipes[id]!.steps.map((s) => s.ro));
        for (final i in en.ingredients) {
          expect(i.amount.value, greaterThan(0), reason: '$id ${i.name}');
        }
      }
    });

    test('planner recipes: integers, an unknown nutrient left out, never 0', () {
      for (final id in library.recipes.keys) {
        final p = library.plannerRecipe(id);
        // A side dish takes no slot of its own; every other recipe takes one.
        final sideOnly = library.recipes[id]!.meals.every((m) => m == MealType.side);
        expect(p.meals.isEmpty, sideOnly, reason: id);
        if (library.dish(id).nutrientSource == null) {
          expect(p.nutrients.containsKey('energy_kcal') && p.nutrients.containsKey('protein_g'), isFalse);
        }
        // Energy and protein: an unknown is left out, never 0.
        for (final id in const ['energy_kcal', 'protein_g']) {
          if (p.nutrients[id] case final v?) expect(v, greaterThan(0));
        }
        // Caffeine: 0 is a known value here (no caffeine source), and a
        // recipe with a source has no value. Salt: the bound, rounded up.
        final r = library.recipes[id]!;
        expect(p.nutrients[caffeineNutrient], caffeineSources(r, foods).isEmpty ? 0 : isNull, reason: id);
        final salt = saltUpperBound(r, foods);
        expect(p.nutrients[saltNutrient], salt == null ? isNull : (salt * 1000).ceil(), reason: id);
      }
    });
  });

  group('private pack', () {
    test('joins the pool on this device, marked private', () {
      final pack = privatePack(['aglio-e-olio'], edit: (r) => r['id'] = 'private-aglio');
      final lib = RecipeLibrary(foods: foods, shop: shop, public: public, private: pack);
      expect(lib.recipes, contains('private-aglio'));
      expect(lib.isPrivate('private-aglio'), isTrue);
      expect(lib.isPrivate('aglio-e-olio'), isFalse);
      expect(lib.skipped, isEmpty);
    });

    test('an id already public is left out: the public recipe stands', () {
      final pack = privatePack(['aglio-e-olio']);
      final lib = RecipeLibrary(foods: foods, shop: shop, public: public, private: pack);
      expect(lib.skipped.keys, ['aglio-e-olio']);
      expect(lib.isPrivate('aglio-e-olio'), isFalse);
    });

    test('a recipe written for another food table is left out, never half-used', () {
      final pack = privatePack(
        ['aglio-e-olio'],
        edit: (r) {
          r['id'] = 'broken';
          ((r['ingredients'] as List).first as Map)['food'] = 'ciqual:99999999';
        },
      );
      final lib = RecipeLibrary(foods: foods, shop: shop, public: public, private: pack);
      expect(lib.recipes, isNot(contains('broken')));
      expect(lib.skipped, contains('broken'));
    });
  });

  group('planFromLibrary', () {
    test('a week: three cooking evenings, the others free, the same plan each time', () {
      final a = planFromLibrary(library, start: start, length: 7);
      final b = planFromLibrary(library, start: start, length: 7);
      expect(a.days.length, 7);
      expect(a.days.where((d) => d.meal(MealSlot.dinner) != null).length, 3);
      expect(a.days.where((d) => d.free.contains(MealSlot.dinner)).length, 4);
      expect(
        [for (final d in a.days) d.meal(MealSlot.dinner)?.dishId],
        [for (final d in b.days) d.meal(MealSlot.dinner)?.dishId],
      );
      expect(a.days.take(fixedDays).every((d) => d.fixed), isTrue);
      expect(a.days.skip(fixedDays).any((d) => d.fixed), isFalse);
      for (final d in a.days) {
        if (d.meal(MealSlot.dinner) case final meal?) {
          expect(library.recipes[meal.dishId]!.meals, contains(MealType.dinner));
        }
      }
    });

    test('the stored plan is kept; a swap wins; ids that left the catalogue are dropped', () {
      final first = planFromLibrary(library, start: start, length: 7);
      final again = planFromLibrary(library, start: start, length: 7, planned: first.planned);
      expect(again.planned, first.planned);

      final cookDay = first.days.indexWhere((d) => d.meal(MealSlot.dinner) != null);
      final other = library.recipes.keys.firstWhere(
        (id) =>
            library.recipes[id]!.meals.contains(MealType.dinner) &&
            first.days.every((d) => d.meal(MealSlot.dinner)?.dishId != id),
      );
      final swapped = planFromLibrary(
        library,
        start: start,
        length: 7,
        planned: first.planned,
        swaps: {
          cookDay: {MealSlot.dinner: other},
        },
      );
      expect(swapped.days[cookDay].meal(MealSlot.dinner)!.dishId, other);

      final gone = {
        for (final e in first.planned.entries) e.key: {for (final s in e.value.keys) s: 'no-such-recipe'},
      };
      final rebuilt = planFromLibrary(
        library,
        start: start,
        length: 7,
        planned: gone,
        swaps: {
          1: {MealSlot.dinner: 'also-gone'},
        },
      );
      for (final d in rebuilt.days) {
        expect(d.meals.map((m) => m.dishId), everyElement(isIn(library.recipes.keys)));
      }
      expect(rebuilt.days.where((d) => d.meal(MealSlot.dinner) != null), isNotEmpty);
    });

    test('food preferences and pregnancy are hard rules', () {
      final banned = planFromLibrary(
        library,
        start: start,
        length: 14,
      ).days.expand((d) => d.meals).map((m) => m.dishId).toSet();
      final plan = planFromLibrary(library, start: start, length: 14, allows: (id) => !banned.contains(id));
      for (final d in plan.days) {
        for (final m in d.meals) {
          expect(banned, isNot(contains(m.dishId)));
        }
      }
      final pregnant = planFromLibrary(library, start: start, length: 14, pregnant: true);
      for (final d in pregnant.days) {
        for (final m in d.meals) {
          expect(library.pregnancySafe(m.dishId), isTrue, reason: m.dishId);
        }
      }
    });

    test('nothing allowed: slots stay empty, never a refused dish', () {
      final plan = planFromLibrary(library, start: start, length: 7, allows: (_) => false);
      expect(plan.days.expand((d) => d.meals), isEmpty);
    });
  });

  group('shopping', () {
    test('fixed days only, the whole pot; missing ids add nothing', () {
      final plan = planFromLibrary(library, start: start, length: 7);
      const members = [
        Member(id: 'you', name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1.5),
        Member(id: 'kid', name: 'Kid', initials: 'K', role: MemberRole.adult, portions: 0.5),
      ];
      expect(potQuarters(members), [6, 2]);
      final cookings = fixedDayCookings(plan.days, library, potQuarters(members));
      expect(cookings.length, plan.days.take(fixedDays).expand((d) => d.meals).length);
      final withGone = [
        PlanDay(
          date: start,
          fixed: true,
          meals: const [Meal(slot: MealSlot.dinner, dishId: 'no-such-recipe', time: '19:00')],
        ),
      ];
      expect(fixedDayCookings(withGone, library, const [4]), isEmpty);
      final lines = shoppingLinesFor(gramsByShopClass(cookings, shop), catalog: shop).lines;
      if (cookings.isNotEmpty) expect(lines, isNotEmpty);
      for (final line in lines) {
        expect(line.packs.expand((p) => p.prices.values), isEmpty, reason: 'no price without a loaded pack');
      }
    });
  });

  test('defaultCookingDays spreads the sessions over each week', () {
    expect(defaultCookingDays(7, 3).length, 3);
    expect(defaultCookingDays(14, 3).length, 6);
    expect(defaultCookingDays(3, 3).length, 1);
    expect(defaultCookingDays(7, 7), {0, 1, 2, 3, 4, 5, 6});
  });
}
