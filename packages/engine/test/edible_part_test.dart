// Phase 3 completeness review (2026-12-17): CIQUAL values are per 100 g
// edible part (0006), so a food bought with bone has its nutrients summed
// over the edible grams (`edible`), while the shopping list keeps the grams
// as bought. A line whose name says it is bought with bone and gives no
// edible fraction fails the recipe check (and so the CI knowledge test).
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/recipes/src/import_common.dart';
import '../tool/src/recipe_build.dart';

const _repo = '../..';

void main() {
  final table = FoodTable.fromJson(
    jsonDecode(File('$_repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>,
  );
  final map = IngredientMap.parse(File('$_repo/knowledge/recipes/ingredient_map.yaml').readAsStringSync());
  final open = readRecipeDir('$_repo/knowledge/recipes/open');
  Map<String, Object?> recipe(String stem) =>
      jsonDecode(jsonEncode(open.firstWhere((f) => f.stem == stem).map)) as Map<String, Object?>;
  Map<String, Object?> line(Map<String, Object?> r, int code) =>
      (r['ingredients']! as List).cast<Map<String, Object?>>().firstWhere((i) => i['food'] == 'ciqual:$code');

  group('bone-in names', () {
    test('need an edible fraction; boned ones do not', () {
      for (final n in [
        'whole chicken legs',
        'bone-in, skin-on chicken thighs',
        'chicken drumsticks',
        'chicken wings',
        'pulpe întregi de pui',
        'pulpe superioare de pui, cu os și piele',
        'kotlet schabowy z koscia',
      ]) {
        expect(namesBoneIn(n), isTrue, reason: n);
      }
      for (final n in [
        'boned chicken leg meat',
        'carne de pulpă de pui, dezosată',
        'boneless chicken thighs',
        'chicken legs, boned at home',
        'chicken breast',
        'piept de pui',
        'pulpă de miel dezosată',
      ]) {
        expect(namesBoneIn(n), isFalse, reason: n);
      }
    });

    test('a bone-in line without edible fails the recipe check', () {
      final r = recipe('italian-roast-chicken');
      expect(recipeSchemaErrors(r), isEmpty);
      line(r, 36002).remove('edible');
      expect(recipeSchemaErrors(r), contains(contains('edible')));
    });

    test('edible must be a fraction from the minimum to below 1', () {
      for (final bad in [0, 0.2, 1, 1.2, 'x']) {
        final r = recipe('italian-roast-chicken');
        line(r, 36002)['edible'] = bad;
        expect(recipeSchemaErrors(r), contains(contains('edible')), reason: '$bad');
      }
    });

    test('every bone-in line in the public and the private recipes has its edible fraction', () {
      final dirs = [
        open,
        if (Directory('${Platform.environment['HOME']}/.nouri/private/recipes/by-sa').existsSync())
          readRecipeDir('${Platform.environment['HOME']}/.nouri/private/recipes/by-sa'),
      ];
      final missing = <String>[];
      for (final files in dirs) {
        for (final f in files) {
          for (final i in (f.map['ingredients'] as List).cast<Map>()) {
            final name = i['name'] as Map;
            if ((namesBoneIn(name['en'] as String) || namesBoneIn(name['ro'] as String)) && i['edible'] == null) {
              missing.add('${f.stem}: ${name['en']}');
            }
          }
        }
      }
      expect(missing, isEmpty);
    });

    test('the bone-in chicken recipes weigh legs as bought, with the SR28 fraction', () {
      // teriyaki-chicken-rice left the public set on 2026-12-17 (its source
      // names an outside recipe; research/recipes/provenance.yaml); the
      // ReteteFit chicken pilaf came in with bone-in legs.
      for (final stem in [
        'italian-roast-chicken',
        'chicken-paprikash',
        'lemon-and-oregano-chicken-traybake',
        'romanian-chicken-pilaf',
      ]) {
        expect(line(recipe(stem), 36002)['edible'], 0.73, reason: stem);
      }
      expect(map.entries['chicken-thighs']!.edible, 0.73);
    });
  });

  group('the engine sums edible grams; the shop keeps grams as bought', () {
    test('energy and protein per serving fall by the edible fraction of the bone-in line', () {
      final r = recipe('italian-roast-chicken');
      final withBone = CatalogRecipe.fromMap(r);
      final noFraction = jsonDecode(jsonEncode(r)) as Map<String, Object?>;
      line(noFraction, 36002)
        ..remove('edible')
        ..['name'] = {'ro': 'pulpe de pui dezosate', 'en': 'boned chicken legs'};
      final whole = CatalogRecipe.fromMap(noFraction);
      final a = nutrientsPerServing(withBone, table);
      final b = nutrientsPerServing(whole, table);
      final legKcal = table.nutrientsFor(36002, 1000 / withBone.servings)['energy_kcal']!.amount!;
      expect(b['energy_kcal']!.amount! - a['energy_kcal']!.amount!, closeTo(legKcal * 0.27, 0.01));
      final leg = withBone.ingredients.firstWhere((i) => i.food == 36002);
      expect(leg.grams, 1000, reason: 'the shopping list buys 4 legs as weighed');
      expect(leg.edibleGrams, closeTo(730, 1e-9));
    });

    test('the compiled recipe keeps edible, and fromMap reads it back', () {
      final r = CatalogRecipe.fromMap(recipe('chicken-paprikash'));
      final compiled = compiledRecipe(r, table);
      final leg = (compiled['ingredients']! as List).cast<Map>().firstWhere((i) => i['food'] == 'ciqual:36002');
      expect(leg['edible'], 0.73);
      expect(leg['g'], 1040);
    });

    test('the shopping list sums the grams as bought', () {
      final r = CatalogRecipe.fromMap(recipe('italian-roast-chicken'));
      final leg = r.ingredients.firstWhere((i) => i.food == 36002);
      expect(leg.toJson()['g'], 1000);
    });
  });

  group('importer drafts', () {
    MappedLine mapped(String raw) => MappedLine(
      parsed: parseIngredientLine(raw, map.units),
      entry: map.entries['chicken-thighs'],
      grams: 1000,
      measureValue: 4,
      measureUnit: 'piece',
      problem: null,
    );

    test('a bone-in line gets the map fraction; a boneless one does not', () {
      expect(lineEdible(mapped('4 chicken thighs')), 0.73);
      expect(lineEdible(mapped('4 boneless chicken thighs')), isNull);
      expect(lineEdible(mapped('500 g pulpe de pui dezosate')), isNull);
      expect(edibleText(mapped('4 chicken legs')), ', edible: 0.73');
    });
  });
}
