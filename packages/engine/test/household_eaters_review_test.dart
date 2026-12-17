// Independent review of "household eaters and daily caps" (phase 3,
// criterion 5; 0013 Q14; 0014 point 6; 0003 part 5). Edge cases the
// builder's tests did not cover: member ids that clash, a member with no
// answers, a table where every dish is excluded, a kept dish that a newly
// added member may not have, desserts whose name hides their caffeine, and
// that no share or eater ever loosens a 0003 limit.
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
  final start = DateTime.utc(2026, 9, 7);
  const vegan = DietRules(eatingPattern: EatingPattern.vegan);
  const owner = Member(id: ownerId, name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1);

  List<(DateTime, String)> dinners(LibraryPlan plan) => [
    for (final d in plan.days)
      if (d.meal(MealSlot.dinner) case final m?) (d.date, m.dishId),
  ];

  group('member ids', () {
    test('a member whose id is the owner eater\'s id is kept, under a distinct id, and the plan runs', () {
      const clash = Member(
        id: 'eater',
        name: 'Ana',
        initials: 'A',
        role: MemberRole.adult,
        portions: 1,
        eatingPattern: EatingPattern.vegan,
      );
      final eaters = householdEaters([owner, clash], owner: const LibraryEater(id: 'eater'));
      expect(eaters, hasLength(2));
      expect({for (final e in eaters) e.id}, hasLength(2));
      expect(eaters[1].rules.eatingPattern, EatingPattern.vegan);
      final plan = planFromLibrary(library, start: start, length: 7, eaters: eaters);
      expect(dinners(plan), isNotEmpty);
      for (final (date, id) in dinners(plan)) {
        expect(library.keeps(id, vegan, date), isTrue, reason: '$id: the clashing member was dropped');
      }
    });

    test('two members with the same id both count', () {
      const a = Member(id: 'x', name: 'A', initials: 'A', role: MemberRole.adult, portions: 1);
      const b = Member(
        id: 'x',
        name: 'B',
        initials: 'B',
        role: MemberRole.eaterCard,
        portions: 1,
        conditions: {Condition.coeliacDisease},
      );
      final eaters = householdEaters([owner, a, b], owner: const LibraryEater(id: 'eater'));
      expect([for (final e in eaters) e.id], ['eater', 'x', 'x~2']);
      expect(eaters[2].rules.conditions, {Condition.coeliacDisease});
      expect(() => planFromLibrary(library, start: start, length: 7, eaters: eaters), returnsNormally);
    });
  });

  test('a member with no answers adds only the salt limit at their share', () {
    const blank = Member(id: 'guest', name: 'G', initials: 'G', role: MemberRole.adult, portions: 1);
    final eaters = householdEaters([owner, blank], owner: const LibraryEater(id: 'eater'));
    expect(eaters[1].rules.eatingPattern, isNull);
    expect(eaters[1].rules.allAllergens, isEmpty);
    expect(eaters[1].pregnancy, Pregnancy.none);
    expect(eaters[1].plannerDailyMax, {saltNutrient: dailySaltMaxMg});
    final plan = planFromLibrary(library, start: start, length: 14, eaters: eaters);
    expect(dinners(plan), isNotEmpty);
  });

  test('every eater excluding everything: every slot is empty, no dish is forced in', () {
    final eaters = [const LibraryEater(id: 'eater'), LibraryEater(id: 'picky', allows: (_) => false)];
    final plan = planFromLibrary(
      library,
      start: start,
      length: 7,
      eaters: eaters,
      swaps: {
        0: {MealSlot.dinner: library.recipes.keys.first},
      },
      planned: {
        1: {MealSlot.dinner: library.recipes.keys.last},
      },
    );
    expect(dinners(plan), isEmpty);
    expect(plan.days, hasLength(7));
  });

  test('a kept dish a newly added member may not have is re-checked and dropped', () {
    final alone = planFromLibrary(library, start: start, length: 14);
    final meat = dinners(alone).firstWhere((d) => !library.keeps(d.$2, vegan, d.$1));
    const ana = Member(
      id: 'ana',
      name: 'Ana',
      initials: 'A',
      role: MemberRole.adult,
      portions: 1,
      eatingPattern: EatingPattern.vegan,
    );
    final withAna = planFromLibrary(
      library,
      start: start,
      length: 14,
      planned: alone.planned,
      eaters: householdEaters([owner, ana], owner: const LibraryEater(id: 'eater')),
    );
    for (final (date, id) in dinners(withAna)) {
      expect(library.keeps(id, vegan, date), isTrue, reason: '$id kept on $date');
    }
    expect(dinners(withAna).map((d) => d.$2), isNot(contains(meat.$2)));
    // Ana leaves: the shared plan is kept as it is (plans are stable, 0013 Q1).
    final after = planFromLibrary(library, start: start, length: 14, planned: withAna.planned);
    expect(dinners(after), dinners(withAna));
  });

  group('caffeine words', () {
    RecipePack withFood(int code) {
      // A dish with meat (fast "none"), so adding a dessert line keeps its fast tag.
      final base = (publicJson['recipes'] as List).firstWhere((r) => (r as Map)['fast'] == 'none');
      final r = jsonDecode(jsonEncode(base)) as Map<String, dynamic>;
      r['id'] = 'probe';
      (r['ingredients'] as List).add({
        'food': 'ciqual:$code',
        // Biscuits: a food-list item that is not a caffeine source, so only
        // the CIQUAL name can make this line one.
        'taxon': 'biscuits',
        'shop': 'biscuits',
        'g': 50,
        'measure': {'value': 50, 'unit': 'g'},
        'name': {'ro': 'desert', 'en': 'dessert'},
        'optional': false,
      });
      r.remove('computed');
      return RecipePack.fromJson({
        'format': recipeFormat,
        'private': true,
        'recipes': [r],
      });
    }

    // Tiramisu (coffee), opera cake (coffee and chocolate), éclair (coffee or
    // chocolate): none named coffee or chocolate in CIQUAL, so they counted
    // as 0 mg before the review.
    for (final code in [19699, 23008, 23477]) {
      test('CIQUAL $code is a caffeine source, its amount unknown', () {
        expect(foods.food(code), isNotNull);
        final lib = RecipeLibrary(
          foods: foods,
          shop: shop,
          public: RecipePack.fromJson(publicJson),
          private: withFood(code),
        );
        expect(lib.skipped, isEmpty);
        expect(caffeineSources(lib.recipes['probe']!, foods), isNotEmpty);
        expect(lib.plannerRecipe('probe').nutrients.containsKey(caffeineNutrient), isFalse);
      });
    }

    test('ordinary foods are not caffeine sources (tomato, tomato juice, marshmallow)', () {
      for (final code in [20385, 2053, 31050]) {
        final lib = RecipeLibrary(
          foods: foods,
          shop: shop,
          public: RecipePack.fromJson(publicJson),
          private: withFood(code),
        );
        expect(lib.skipped, isEmpty, reason: '$code');
        expect(caffeineSources(lib.recipes['probe']!, foods), isEmpty, reason: '$code');
        expect(lib.plannerRecipe('probe').nutrients[caffeineNutrient], 0, reason: '$code');
      }
    });
  });

  group('0003 is never loosened', () {
    test('at any share, what the eater eats stays within each daily limit', () {
      for (final pregnancy in Pregnancy.values) {
        for (var share = 1; share <= 40; share++) {
          final e = LibraryEater(id: 'e', pregnancy: pregnancy, shareQuarters: share);
          expect(e.dailyLimits[saltNutrient], dailySaltMaxMg);
          if (pregnancy == Pregnancy.pregnant || pregnancy == Pregnancy.breastfeeding) {
            expect(e.dailyLimits[caffeineNutrient], pregnancyCaffeineMaxMg);
          }
          for (final MapEntry(:key, :value) in e.plannerDailyMax.entries) {
            // The planner counts one standard serving at the per-serving
            // ceiling; the eater eats share / 4 of it.
            expect(value * share, lessThanOrEqualTo(e.dailyLimits[key]! * 4), reason: '$key at $share quarters');
          }
        }
      }
    });

    test('the single-person arguments get the same limits as an eater', () {
      // The old path (pregnant: true) still gets the caffeine limit: a
      // cocoa dish is refused just as with eaters.
      const preg = LibraryEater(id: 'eater', pregnancy: Pregnancy.pregnant);
      final viaEaters = dinners(planFromLibrary(library, start: start, length: 14, eaters: [preg]));
      final viaArgs = dinners(planFromLibrary(library, start: start, length: 14, pregnant: true));
      expect(viaArgs, viaEaters);
    });

    test('a member with a share of 0 portions keeps every hard rule', () {
      const none = Member(
        id: 'away',
        name: 'Away',
        initials: 'W',
        role: MemberRole.adult,
        portions: 0,
        eatingPattern: EatingPattern.vegan,
      );
      final eaters = householdEaters([owner, none], owner: const LibraryEater(id: 'eater'));
      expect(eaters[1].shareQuarters, 1);
      for (final (date, id) in dinners(planFromLibrary(library, start: start, length: 7, eaters: eaters))) {
        expect(library.keeps(id, vegan, date), isTrue, reason: id);
      }
    });
  });
}
