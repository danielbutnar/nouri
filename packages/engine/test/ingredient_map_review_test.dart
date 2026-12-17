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
          // A line the map itself resolves to an exact (non-floor) entry on
          // the same food, as "capers in vinegar", is not the stand-in.
          final own = map.find(en);
          if (own != null && !own.saltFloor && i['food'] == 'ciqual:${own.ciqual}') continue;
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

  // Completeness critic (2026-12-17): "lean smoked bacon" was on CIQUAL
  // "Lardoons, smoked, raw" while CIQUAL has "Bacon, back"; the head-name test
  // above missed it because the heads differ (lardoons, bacon). Here a line
  // fails when every word of another CIQUAL food's name (bar raw, homemade,
  // prepacked, average) is in the line, and the mapped food's name lacks one
  // of them. "Lean" bacon is back bacon (UK and New Zealand usage).
  Set<String> foldedWords(String s) {
    const fold = {
      'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
      'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'û': 'u', 'ü': 'u', 'ç': 'c',
    };
    final folded = s.toLowerCase().split('').map((c) => fold[c] ?? c).join();
    return {
      for (final w in folded.split(RegExp('[^a-z]+')))
        if (w.length > 2) w.endsWith('s') && w.length > 3 ? w.substring(0, w.length - 1) : w,
    };
  }

  const lineSynonyms = {
    'lean': {'back'},
  };
  const notNaming = {'raw', 'homemade', 'prepacked', 'average'};

  test('a recipe line whose words name another CIQUAL food in full uses that food', () {
    const exempt = {
      // A mix of seeds: counted as the first one named.
      'mixed seeds (pumpkin, sunflower)',
      // As in the head-name test above.
      'beef (blade or topside)',
      'pork loin',
      // CIQUAL's "Frying oil" is a French blended product; Romanian kitchens
      // fry in sunflower oil.
      'oil for frying (1 l in the pot; 80 g counted as absorbed)',
      // Any of three smoked meats, optional: counted as bacon.
      'smoked meat (ribs, bacon or sausage), between the layers',
      // CIQUAL "Lemon zest, raw" has no energy value, so 3 g of zest counted
      // as zest would leave the cake's energy a floor; lemon stands for it.
      'grated lemon zest',
      // Sultanas are named first: counted as raisins.
      'sultanas (or other dried fruit)',
    };
    final failures = <String>[];
    for (final f in open) {
      for (final i in (f.map['ingredients'] as List).cast<Map>()) {
        final en = (i['name'] as Map)['en'] as String;
        if (exempt.contains(en)) continue;
        final code = int.parse((i['food'] as String).substring('ciqual:'.length));
        final mapped = foldedWords(names[code]!);
        final said = foldedWords(en);
        for (final w in said.toList()) {
          said.addAll(lineSynonyms[w] ?? const <String>{});
        }
        for (final other in names.entries) {
          if (other.key == code) continue;
          final named = foldedWords(other.value).difference(notNaming);
          if (named.length < 2) continue;
          if (said.containsAll(named) && !mapped.containsAll(named)) {
            failures.add('${f.stem}: "$en" -> ${names[code]}, not ${other.value} (${other.key})');
          }
        }
      }
    }
    expect(failures, isEmpty);
  });

  test('a map name that is a CIQUAL food\'s whole name maps to that food, unless a stand-in', () {
    const exempt = {
      // Sources' "garden peas" are frozen peas, the kind sold in Romania.
      'garden peas',
      // Rolled oats; CIQUAL "Oat, raw" is the grain.
      'oats',
      // CIQUAL "Milk, whole, raw" is unpasteurised milk.
      'whole milk',
      // Bought with bone: the leg's reviewed edible fraction (0.73) applies;
      // a drumstick's has not been reviewed.
      'chicken drumsticks',
      // CIQUAL has both "Pork, shoulder, raw" (mapped) and "Pork shoulder, raw".
      'pork shoulder',
      // As in the head-name test above.
      'pork loin',
    };
    String key(Set<String> w) => (w.toList()..sort()).join(' ');
    final foods = <String, List<int>>{};
    for (final n in names.entries) {
      foods.putIfAbsent(key(foldedWords(n.value)..remove('raw')), () => []).add(n.key);
    }
    final failures = <String>[];
    for (final e in map.entries.values) {
      if (e.ciqual == null || e.isStandIn) continue;
      for (final name in e.names) {
        if (exempt.contains(name)) continue;
        for (final c in foods[key(foldedWords(name))] ?? const <int>[]) {
          if (c != e.ciqual) failures.add('${e.id}: "$name" -> ${names[e.ciqual!]}, not ${names[c]} ($c)');
        }
      }
    }
    expect(failures, isEmpty);
  });

  // Completeness critic (2026-12-17): every pepper colour was on CIQUAL 20041
  // "Sweet pepper, green, yellow or red, raw" (an average), so a green pepper
  // dish counted about 4.5 times its vitamin C and no pepper dish knew its
  // vitamin K1. The head-name test missed it ("red" is in the average's name)
  // and the full-name test did too (the line does not say "sweet"). Here a
  // colour the line or map name says must be the only colour of the mapped
  // food's name whenever CIQUAL has a food of the same head in that colour.
  const colours = {'red', 'green', 'yellow', 'white', 'black', 'orange', 'purple', 'brown'};
  Set<String> coloursOf(String s) => foldedWords(s).intersection(colours);
  bool setEquals(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);
  String head(String n) => n.split(',').first.trim();
  final byHeadAll = <String, List<int>>{};
  for (final n in names.entries) {
    byHeadAll.putIfAbsent(head(n.value), () => []).add(n.key);
  }
  String? colourMismatch(String said, int code) {
    final c = coloursOf(said);
    if (c.length != 1) return null;
    final mapped = names[code]!;
    if (setEquals(coloursOf(mapped), c)) return null;
    for (final other in byHeadAll[head(mapped)] ?? const <int>[]) {
      if (setEquals(coloursOf(names[other]!), c)) return '"$said" -> $mapped, not ${names[other]} ($other)';
    }
    return null;
  }

  test('a colour the line says is the colour of its CIQUAL food, when CIQUAL has that colour', () {
    final failures = <String>[];
    for (final f in open) {
      for (final i in (f.map['ingredients'] as List).cast<Map>()) {
        final en = (i['name'] as Map)['en'] as String;
        final m = colourMismatch(en, int.parse((i['food'] as String).substring('ciqual:'.length)));
        if (m != null) failures.add('${f.stem}: $m');
      }
    }
    for (final e in map.entries.values) {
      if (e.ciqual == null || e.isStandIn) continue;
      for (final name in [e.en, ...e.names]) {
        final m = colourMismatch(name, e.ciqual!);
        if (m != null) failures.add('map ${e.id}: $m');
      }
    }
    expect(failures, isEmpty);
    // The check finds the case it was written for.
    expect(colourMismatch('green peppers', 20041), contains('Sweet pepper, green, raw'.toLowerCase()));
    expect(colourMismatch('red pepper', 20041), contains('(20087)'));
    expect(colourMismatch('bell pepper', 20041), isNull, reason: 'no colour said: the average is right');
  });

  test('pepper colours and feta are their exact CIQUAL foods (critic 2026-12-17)', () {
    expect(map.find('red pepper')?.ciqual, 20087);
    expect(map.find('ardei rosu')?.ciqual, 20087);
    expect(map.find('ardei kapia')?.ciqual, 20087);
    expect(map.find('green peppers')?.ciqual, 20085);
    expect(map.find('ardei verde')?.ciqual, 20085);
    expect(map.find('yellow pepper')?.ciqual, 20168);
    expect(map.find('bell pepper')?.ciqual, 20041);
    expect(map.find('ardei')?.ciqual, 20041);
    expect(map.find('feta')?.ciqual, 12066);
    expect(names[12066], startsWith('feta cheese'));
    final telemea = map.find('telemea')!;
    expect(telemea.ciqual, 12060);
    expect(telemea.isStandIn, isTrue, reason: 'CIQUAL has no telemea');
    final lines = [
      for (final f in open)
        for (final i in (f.map['ingredients'] as List).cast<Map>()) i,
    ];
    // 35 pepper lines: 11 green, 19 red, 1 yellow, and 4 that name no colour
    // (the hot-and-sour potatoes' "one green, one red" is now two lines). Was
    // 9 green and 12 red before the 11 classic staples were wired in
    // (2026-12-17): they add 2 green and 7 red lines, each on its exact food.
    int count(int code) => lines.where((i) => i['food'] == 'ciqual:$code').length;
    expect([count(20085), count(20087), count(20168), count(20041)], [11, 19, 1, 4]);
    // Green pepper has far less vitamin C than the average of all colours.
    final green = table.nutrientsFor(20085, 100)['vit_c_mg']!.amount!;
    final average = table.nutrientsFor(20041, 100)['vit_c_mg']!.amount!;
    expect(green * 3, lessThan(average));
  });

  test('back bacon, pancetta, red onion and salted capers (critic 2026-12-17)', () {
    expect(map.find('lean smoked bacon')?.ciqual, 28727);
    expect(map.find('lean bacon')?.ciqual, 28727);
    expect(map.find('smoked bacon')?.ciqual, 28720);
    expect(map.find('pancetta')?.ciqual, 28858);
    expect(map.find('red onion')?.ciqual, 20238);
    final salted = map.find('salted capers')!;
    expect(salted.isStandIn, isTrue);
    expect(salted.saltFloor, isTrue, reason: 'capers in vinegar leave out the salt of salted capers');
    expect(map.find('capers')!.isStandIn, isFalse);
    final soup = (open.firstWhere((f) => f.stem == 'bacon-and-cabbage-soup').map['ingredients'] as List).cast<Map>();
    expect(soup.first['food'], 'ciqual:28727');
    final library = RecipeLibrary(
      foods: table,
      shop: ShopCatalog.fromJson(
        jsonDecode(File('$_repo/app/assets/data/shop.json').readAsStringSync()) as Map<String, dynamic>,
      ),
      public: RecipePack.fromJson(
        jsonDecode(File('$_repo/app/assets/data/recipes.json').readAsStringSync()) as Map<String, dynamic>,
      ),
    );
    final per = library.perServing('bacon-and-cabbage-soup');
    expect(per['salt_g']!.isComplete, isTrue);
    expect(per['salt_g']!.amount, lessThanOrEqualTo(mainMealMaxSalt));
    expect(per['energy_kcal']!.amount, greaterThanOrEqualTo(mainMealMinKcal));
    final compiled = library.recipes['bacon-and-cabbage-soup']!;
    expect(compiled.ingredients.first.food, 28727, reason: 'recipes.json is recompiled from the source file');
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
