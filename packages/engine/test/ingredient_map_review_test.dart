// Phase 3 completeness review (2026-12-17) of the reviewed ingredient map:
// a stand-in is allowed only where CIQUAL has no exact food (the egg-yolk and
// beef-stock entries pointed at whole egg and poultry stock while the exact
// foods exist), and a stand-in that leaves out salt marks every recipe line
// that uses it, so salt is shown as a floor.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/recipes/src/import_common.dart';
import '../tool/src/recipe_build.dart';

const _repo = '../..';

void main() {
  final foodsJson = jsonDecode(File('$_repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>;
  final table = FoodTable.fromJson(foodsJson);
  final names = {
    for (final f in foodsJson['foods'] as List) (f as Map)['c'] as int: ((f['en'] as String?) ?? '').toLowerCase(),
  };
  final map = IngredientMap.parse(File('$_repo/knowledge/recipes/ingredient_map.yaml').readAsStringSync());
  final open = readRecipeDir('$_repo/knowledge/recipes/open');

  test('egg yolk is CIQUAL egg yolk and beef stock is CIQUAL beef stock (no stand-ins)', () {
    expect(map.entries['egg-yolk']!.ciqual, 22002);
    expect(names[22002], startsWith('egg yolk'));
    expect(map.entries['beef-stock']!.ciqual, 25930);
    expect(names[25930], contains('beef'));
    expect(map.entries['egg-yolk']!.isStandIn, isFalse);
    expect(map.entries['beef-stock']!.isStandIn, isFalse);
  });

  test('carbonara counts its yolks as yolk: more energy than the same grams of whole egg', () {
    final carbonara = open.firstWhere((f) => f.stem == 'carbonara');
    final yolk = (carbonara.map['ingredients'] as List).cast<Map>().firstWhere(
      (i) => ((i['name'] as Map)['en'] as String) == 'egg yolk',
    );
    expect(yolk['food'], 'ciqual:22002');
    final perYolk = table.nutrientsFor(22002, 100)['energy_kcal']!.amount!;
    final perEgg = table.nutrientsFor(22000, 100)['energy_kcal']!.amount!;
    expect(perYolk, greaterThan(perEgg * 2));
  });

  test('every declared stand-in searched CIQUAL for the exact food and found none', () {
    final standIns = map.entries.values.where((e) => e.isStandIn).toList();
    expect(standIns.length, greaterThanOrEqualTo(10));
    for (final e in standIns) {
      for (final term in e.standInSearched) {
        expect(term, term.toLowerCase(), reason: '${e.id}: search terms are lower case');
        final hits = [
          for (final n in names.entries)
            if (n.value.contains(term)) '${n.key} ${n.value}',
        ];
        expect(hits, isEmpty, reason: '${e.id}: "$term" finds an exact food, so it is not a stand-in');
      }
    }
  });

  test('an entry that is not a stand-in names its CIQUAL food when CIQUAL has a food of that name', () {
    // "Egg yolk" -> "Egg, raw" fails here: CIQUAL has "Egg yolk, raw". Words
    // are compared without a plural s; a declared stand-in is exempt.
    Set<String> words(String s) => {
      for (final w in s.toLowerCase().split(RegExp('[^a-z]+')))
        if (w.length > 2) w.endsWith('s') ? w.substring(0, w.length - 1) : w,
    };
    final failures = <String>[];
    for (final e in map.entries.values) {
      if (e.ciqual == null || e.isStandIn) continue;
      final en = e.en.toLowerCase().replaceAll(RegExp(r'\s*\(.*\)'), '');
      final exact = names.values.any((n) => n.startsWith('$en,') || n == en);
      if (!exact) continue;
      if (!words(names[e.ciqual!]!).containsAll(words(en))) failures.add('${e.id}: ${e.en} -> ${names[e.ciqual!]}');
    }
    expect(failures, isEmpty);
  });

  test('salt_floor is only on stand-ins, and every recipe line using one carries it', () {
    final floors = map.entries.values.where((e) => e.saltFloor).toList();
    expect(floors.map((e) => e.id), containsAll(['sauerkraut', 'smoked-ribs']));
    for (final e in floors) {
      expect(e.isStandIn, isTrue, reason: e.id);
    }
    final dirs = [
      open,
      if (Directory('${Platform.environment['HOME']}/.nouri/private/recipes/by-sa').existsSync())
        readRecipeDir('${Platform.environment['HOME']}/.nouri/private/recipes/by-sa'),
    ];
    for (final files in dirs) {
      for (final f in files) {
        for (final i in (f.map['ingredients'] as List).cast<Map>()) {
          final en = (i['name'] as Map)['en'] as String;
          for (final e in floors) {
            if (i['food'] == 'ciqual:${e.ciqual}' && i['taxon'] == e.taxon && en.contains(e.en.split(' ').last)) {
              expect(i['salt_floor'], isTrue, reason: '${f.stem}: $en uses ${e.id}');
            }
          }
        }
      }
    }
  });

  test('a salt_floor line makes salt and sodium a floor, never an exact number', () {
    final base = open.firstWhere((f) => f.stem == 'aglio-e-olio').map;
    Map<String, Object?> copy({required bool floor}) {
      final m = jsonDecode(jsonEncode(base)) as Map<String, Object?>;
      final first = (m['ingredients'] as List).first as Map<String, Object?>;
      if (floor) first['salt_floor'] = true;
      return m;
    }

    expect(recipeSchemaErrors(copy(floor: true)), isEmpty);
    final exact = nutrientsPerServing(CatalogRecipe.fromMap(copy(floor: false)), table);
    final floored = nutrientsPerServing(CatalogRecipe.fromMap(copy(floor: true)), table);
    for (final id in saltNutrients) {
      expect(exact[id]!.isComplete, isTrue);
      expect(floored[id]!.isComplete, isFalse, reason: id);
      expect(floored[id]!.amount, exact[id]!.amount, reason: 'the known part is still summed');
    }
    expect(floored['energy_kcal']!.isComplete, isTrue, reason: 'only salt and sodium become a floor');
    final compiled = compiledRecipe(CatalogRecipe.fromMap(copy(floor: true)), table);
    final per = (compiled['computed']! as Map)['per_serving'] as Map;
    expect((per['salt_g'] as Map)['missing'], 1);
    expect((per['sodium_mg'] as Map)['missing'], 1);
    expect(((compiled['ingredients']! as List).first as Map)['salt_floor'], isTrue);
    final bad = copy(floor: false);
    ((bad['ingredients'] as List).first as Map)['salt_floor'] = false;
    expect(recipeSchemaErrors(bad), contains(contains('salt_floor')));
  });

  test('a recipe line that names a variant uses the exact CIQUAL food when one exists', () {
    // "Brown sugar" mapped to white sugar while CIQUAL has "Sugar, brown";
    // "canned peas" to frozen peas while it has "Garden peas, canned,
    // drained". A line fails when a CIQUAL food with the same head name
    // ("sugar", "garden peas") differs from the mapped one only by words the
    // line itself says. Exempt, with the reason, where the match is false.
    Set<String> words(String s) => {
      for (final w in s.toLowerCase().split(RegExp('[^a-z]+')))
        if (w.length > 2) w.endsWith('s') && w.length > 3 ? w.substring(0, w.length - 1) : w,
    };
    const exempt = {
      // CIQUAL's English "Pork, loin" is its French "échine" (the collar);
      // "rôti filet" (28480) is the loin.
      'pork loin',
      // Either cut, as the source says: stewing meat stands for both.
      'beef (blade or topside)',
      // Plum butter is not plum jam, and CIQUAL has no blackcurrant jam.
      'blackcurrant jam or plum butter',
    };
    final byHead = <String, List<int>>{};
    for (final n in names.entries) {
      byHead.putIfAbsent(n.value.split(',').first.trim(), () => []).add(n.key);
    }
    final failures = <String>[];
    for (final f in open) {
      for (final i in (f.map['ingredients'] as List).cast<Map>()) {
        final en = (i['name'] as Map)['en'] as String;
        if (exempt.contains(en)) continue;
        final code = int.parse((i['food'] as String).substring('ciqual:'.length));
        final mapped = names[code]!;
        final said = words(en).difference(words(mapped));
        for (final other in byHead[mapped.split(',').first.trim()] ?? const <int>[]) {
          if (other == code) continue;
          final extra = words(names[other]!).difference(words(mapped));
          if (extra.isNotEmpty && said.containsAll(extra)) {
            failures.add('${f.stem}: "$en" -> $mapped, not ${names[other]}');
          }
        }
      }
    }
    expect(failures, isEmpty);
  });

  test('brown sugar, canned peas, cherry tomatoes, new potatoes and red wine vinegar are their exact foods', () {
    expect(map.find('brown sugar')?.ciqual, 31017);
    expect(map.find('canned peas')?.ciqual, 20036);
    expect(map.find('cherry tomatoes')?.ciqual, 20172);
    expect(map.find('new potatoes')?.ciqual, 4023);
    expect(map.find('red wine vinegar')?.ciqual, 11220);
    expect(map.find('cider vinegar')?.ciqual, 11090);
    expect(map.find('sugar')?.ciqual, 31016);
    String food(String stem, String en) =>
        (open.firstWhere((f) => f.stem == stem).map['ingredients'] as List).cast<Map>().firstWhere(
              (i) => ((i['name'] as Map)['en'] as String) == en,
            )['food']
            as String;
    expect(food('carrot-cake', 'raw (brown) sugar'), 'ciqual:31017');
    expect(food('pork-stew-with-rice', 'canned peas, drained (optional)'), 'ciqual:20036');
  });
}
