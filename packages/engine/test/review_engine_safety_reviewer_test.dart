// Independent review of the engine safety fixes 1-4 (2026-12-17). Each test
// fails without its fix:
// 2. A whole day at the adult floor is never shown as complete for a "no
//    deficit at all" adult (pregnant, breastfeeding, BMI under 18.5, eating
//    answers): their need is above the floor (0003 part 4.2). The first fix
//    gave them the floor and then counted their 1,200 kcal days as complete.
// 3. Honey under 1 year: gingerbread, nougat and baklava hold honey though
//    their CIQUAL names do not say it.
// 4. The weekly fish cap also holds against kept dishes and swaps (locked
//    slots), at every plan length, for the legacy `pregnant` flag too.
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
  final today = DateTime.utc(2026, 12, 17);

  group('finding 2: no deficit adults are never shown a complete day at the floor', () {
    LibraryPlan whole(List<LibraryEater> eaters) => planFromLibrary(
      library,
      start: monday,
      length: 7,
      meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
      cookingSessionsPerWeek: 7,
      eaters: eaters,
    );
    Set<int> complete(LibraryPlan plan) => {
      for (final (d, day) in plan.days.indexed)
        if (day.meals.length == 3 && !plan.belowDailyFloor.contains(d) && !plan.floorNotModelled.contains(d)) d,
    };

    test('an ordinary adult has complete days; pregnant, breastfeeding and no-deficit adults none', () {
      expect(complete(whole(const [LibraryEater(id: 'w', age: 30, dailyEnergyFloor: 1200)])), isNotEmpty);
      for (final eater in const [
        LibraryEater(id: 'w', age: 30, dailyEnergyFloor: 1200, pregnancy: Pregnancy.pregnant),
        LibraryEater(id: 'w', age: 30, dailyEnergyFloor: 1200, pregnancy: Pregnancy.breastfeeding),
        LibraryEater(id: 'w', age: 30, dailyEnergyFloor: 1200, noDeficit: true),
      ]) {
        final plan = whole([eater]);
        expect(plan.days.where((d) => d.meals.length == 3), isNotEmpty);
        expect(complete(plan), isEmpty, reason: '${eater.pregnancy} ${eater.noDeficit}');
      }
      // Also when the no-deficit adult is not the first eater.
      final shared = whole(const [
        LibraryEater(id: 'a', age: 40, dailyEnergyFloor: 1500),
        LibraryEater(id: 'b', age: 30, dailyEnergyFloor: 1200, pregnancy: Pregnancy.breastfeeding),
      ]);
      expect(complete(shared), isEmpty);
    });

    test('the person\'s profile sets noDeficit, and the household keeps it for the owner', () {
      Profile woman({double weightKg = 65, bool positive = false, Pregnancy pregnancy = Pregnancy.none}) => Profile(
        birthDate: DateTime.utc(1990, 1, 1),
        sex: Sex.female,
        heightCm: 170,
        weightKg: weightKg,
        pregnancy: pregnancy,
        eatingScreen: EatingScreen(
          takenOn: today,
          positive: positive,
          history: EatingDisorderHistory.no,
          restrictsForOtherReasons: false,
        ),
      );
      expect(noDeficitOf(woman(), today), isFalse);
      expect(noDeficitOf(woman(weightKg: 50), today), isTrue);
      expect(noDeficitOf(woman(positive: true), today), isTrue);
      expect(noDeficitOf(woman(pregnancy: Pregnancy.pregnant), today), isTrue);
      expect(noDeficitOf(woman(pregnancy: Pregnancy.breastfeeding), today), isTrue);
      final eaters = householdEaters(const [], owner: const LibraryEater(id: 'eater', noDeficit: true));
      expect(eaters.single.noDeficit, isTrue);
    });

    test('the note names nobody and has no number and no "below"', () {
      for (final ro in [false, true]) {
        final note = LibraryPlan.floorNotModelledNote(romanian: ro).toLowerCase();
        expect(note, isNot(matches(RegExp(r'\d'))));
        for (final word in ['below', 'sub ', 'child', 'copil', 'pregnan', 'gravid']) {
          expect(note, isNot(contains(word)), reason: word);
        }
      }
    });
  });

  group('finding 3: honey under 1 year', () {
    test('foods made with honey whose names do not say it', () {
      final hidden = [
        for (final f in foods.foods)
          if (RegExp(r"pain d'épices|nougat|baklava", caseSensitive: false).hasMatch(f.nameFr)) f,
      ];
      expect(hidden.length, greaterThanOrEqualTo(3));
      for (final f in hidden) {
        final base = library.recipes['sultana-and-walnut-loaf']!;
        final recipe = CatalogRecipe(
          id: 'probe',
          name: base.name,
          subtitle: base.subtitle,
          source: base.source,
          quality: base.quality,
          servings: 1,
          minutes: base.minutes,
          level: base.level,
          meals: base.meals,
          fast: base.fast,
          pregnancySafe: base.pregnancySafe,
          equipment: base.equipment,
          ingredients: [
            CatalogIngredient(
              food: f.code,
              taxon: null,
              shop: null,
              grams: 50,
              measure: base.ingredients.first.measure,
              name: base.ingredients.first.name,
              optional: false,
            ),
          ],
          steps: base.steps,
          availableInRomania: base.availableInRomania,
          romaniaNote: base.romaniaNote,
        );
        expect(honeySources(recipe, foods), isNotEmpty, reason: f.nameFr);
      }
    });
  });

  group('finding 4: the weekly fish cap holds against kept dishes and swaps', () {
    final fish = [
      for (final id in library.recipes.keys)
        if (library.plannerRecipe(id).meals.contains(MealSlot.dinner) &&
            library.saltAllows(id) &&
            library.contents(id).contains(FastContent.fish) &&
            library.eaterAllows(const LibraryEater(id: 'p', pregnancy: Pregnancy.pregnant), id, monday))
          id,
    ];
    int most(LibraryPlan plan) {
      final days = [
        for (final (d, day) in plan.days.indexed)
          for (final m in day.meals)
            if (library.plannerRecipe(m.dishId).nutrients[fishServingsNutrient] != 0) d,
      ];
      var out = 0;
      for (var s = 0; s < plan.days.length; s++) {
        final n = days.where((d) => d >= s && d < s + 7).length;
        if (n > out) out = n;
      }
      return out;
    }

    test('fish every day as kept dishes or swaps: at most 3 in any 7 days', () {
      expect(fish, isNotEmpty);
      final every = {
        for (var d = 0; d < 14; d++) d: {MealSlot.dinner: fish[d % fish.length]},
      };
      for (final length in [3, 5, 7, 10, 14]) {
        for (final eaters in const [
          [LibraryEater(id: 'p', pregnancy: Pregnancy.pregnant)],
          [LibraryEater(id: 'x'), LibraryEater(id: 'b', pregnancy: Pregnancy.breastfeeding)],
        ]) {
          final kept = planFromLibrary(
            library,
            start: monday,
            length: length,
            cookingSessionsPerWeek: 7,
            planned: every,
            eaters: eaters,
          );
          expect(most(kept), lessThanOrEqualTo(3), reason: 'kept, $length days');
          final swapped = planFromLibrary(
            library,
            start: monday,
            length: length,
            cookingSessionsPerWeek: 7,
            swaps: every,
            eaters: eaters,
          );
          expect(most(swapped), lessThanOrEqualTo(3), reason: 'swaps, $length days');
        }
      }
      // Without pregnancy the same kept dishes are all kept (the cap is theirs).
      final free = planFromLibrary(
        library,
        start: monday,
        length: 7,
        cookingSessionsPerWeek: 7,
        planned: every,
        eaters: const [LibraryEater(id: 'n')],
      );
      expect(most(free), greaterThan(3));
      final legacy = planFromLibrary(
        library,
        start: monday,
        length: 7,
        cookingSessionsPerWeek: 7,
        planned: every,
        pregnant: true,
      );
      expect(most(legacy), lessThanOrEqualTo(3));
    });
  });
}
