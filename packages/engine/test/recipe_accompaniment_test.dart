// Phase 3 completeness review (2026-12-17), honest labels on real data:
// a main meal whose source serves it with a starch (rice, bread, pasta, ...)
// has that starch as an ingredient line, so the engine's numbers per serving
// and the shopping list include it; an optional line says it is not counted;
// and a recipe whose steps bone the meat at home buys it with bone.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/src/recipe_build.dart';

const _repo = '../..';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('$_repo/app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;

/// Starches a source names as what a dish is served or eaten with.
const _starches = [
  'rice',
  'bread',
  'pasta',
  'spaghetti',
  'noodles',
  'tortillas',
  'polenta',
  'couscous',
  'potatoes',
  'rösti',
];

/// "Serve with boiled rice", "served with rice", "for tacos or rice",
/// "eaten with plain rice": the starch words named after it.
final _servedWith = RegExp(r'\b(serve[sd]?|eaten|for tacos)\b[^.;]*?\b(with|over|or)\b([^.;]*)', caseSensitive: false);

void main() {
  final files = readRecipeDir('$_repo/knowledge/recipes/open');

  group('a main meal served with a starch has it as a line', () {
    for (final f in files) {
      final meals = (f.map['meals'] as List).cast<String>();
      if (!meals.any((m) => m == 'dinner' || m == 'lunch')) continue;
      test(f.stem, () {
        final texts = [
          for (final s in (f.map['steps'] as List).cast<Map>()) s['en'] as String,
          (f.map['subtitle'] as Map)['en'] as String,
          for (final c in ((f.map['source'] as Map)['changes'] as List)) c as String,
        ];
        final lines = [
          for (final i in (f.map['ingredients'] as List).cast<Map>())
            ((i['name'] as Map)['en'] as String).toLowerCase(),
        ];
        for (final t in texts) {
          expect(t, isNot(contains('not counted here')), reason: 'nothing a source serves is left uncounted silently');
          for (final m in _servedWith.allMatches(t)) {
            final tail = m.group(3)!.toLowerCase();
            final named = [
              for (final s in _starches)
                if (RegExp('\\b$s\\b').hasMatch(tail)) s,
            ];
            if (named.isEmpty) continue;
            expect(
              named.any(
                (s) => lines.any(
                  (l) =>
                      l.contains(s) ||
                      (s == 'spaghetti' && l.contains('pasta')) ||
                      (s == 'rösti' && l.contains('potato')),
                ),
              ),
              isTrue,
              reason: '"${m.group(0)}" names ${named.join('/')} but no ingredient line has it',
            );
          }
        }
      });
    }
  });

  test('the dishes the review found now count their starch', () {
    final per = {
      for (final r in (_json('recipes.json')['recipes'] as List).cast<Map<String, dynamic>>())
        r['id'] as String: (r['computed'] as Map)['per_serving'] as Map,
    };
    double kcal(String id) => ((per[id]!['energy_kcal'] as Map)['v'] as num).toDouble();
    // 75 g of raw white rice is about 270 kcal; these were 279, 250 and 262.
    expect(kcal('pumpkin-coconut-curry'), greaterThan(500));
    expect(kcal('chicken-paprikash'), greaterThan(350));
    expect(kcal('taco-meat'), greaterThan(500));
    for (final id in ['korv-stroganoff', 'pumpkin-coconut-curry', 'taco-meat', 'exotic-ginger-cumin-chicken']) {
      final f = files.firstWhere((f) => f.stem == id);
      final rice = (f.map['ingredients'] as List).cast<Map>().where((i) => i['food'] == 'ciqual:9100').toList();
      expect(rice, hasLength(1), reason: id);
      expect(rice.single['optional'], isFalse, reason: id);
      expect(rice.single['g'], 75 * (f.map['servings'] as int), reason: '$id: 75 g raw a serving');
    }
  });

  test('an optional line says it is not in the numbers or the list', () {
    final library = RecipeLibrary(
      foods: FoodTable.fromJson(_json('foods.json')),
      shop: ShopCatalog.fromJson(_json('shop.json')),
      public: RecipePack.fromJson(_json('recipes.json')),
    );
    final soup = library.recipe('bacon-and-cabbage-soup');
    final bread = soup.ingredients.singleWhere((i) => i.nameEn.startsWith('brown bread'));
    expect(bread.nameEn, 'brown bread, to serve$optionalNoteEn');
    expect(bread.name, 'pâine integrală, pentru servit $optionalNoteRo');
    // A source that wrote "(optional)" into the name is not labelled twice.
    final peas = library
        .recipe('pork-stew-with-rice')
        .ingredients
        .singleWhere((i) => i.nameEn.startsWith('canned peas'));
    expect(peas.nameEn, 'canned peas, drained$optionalNoteEn');
    expect(peas.name, 'mazăre din conservă, scursă $optionalNoteRo');
  });

  test('Zurich-style sauté: "serve with rösti or potatoes" is an optional, labelled potato line', () {
    final library = RecipeLibrary(
      foods: FoodTable.fromJson(_json('foods.json')),
      shop: ShopCatalog.fromJson(_json('shop.json')),
      public: RecipePack.fromJson(_json('recipes.json')),
    );
    final saute = library.recipe('zurich-style-meat-saute');
    final potatoes = saute.ingredients.singleWhere((i) => i.nameEn.startsWith('potatoes or rösti'));
    expect(
      library.recipes['zurich-style-meat-saute']!.ingredients.singleWhere((i) => i.food == 4008).optional,
      isTrue,
      reason: 'a choice, so not counted (the phase\'s accompaniments rule)',
    );
    expect(potatoes.nameEn, 'potatoes or rösti, to serve$optionalNoteEn');
    expect(potatoes.name, 'cartofi sau rösti, pentru servit $optionalNoteRo');
    final raw = files.firstWhere((f) => f.stem == 'zurich-style-meat-saute').map;
    final line = (raw['ingredients'] as List).cast<Map>().singleWhere((i) => i['food'] == 'ciqual:4008');
    expect(line['g'], 200 * (raw['servings'] as int), reason: '200 g a serving');
    expect(((raw['source'] as Map)['changes'] as List).join(' '), contains('optional line of potatoes'));
  });

  // Completeness critic (2026-12-17): plain mămăligă was planned as a dinner
  // although its source tags it a side and says "Polenta is not to be eaten
  // alone". A recipe whose own text or source says so is a side, never a main
  // meal; where a local clone of based.cooking exists, its tags are checked too.
  group('a dish its source does not serve alone is a side', () {
    final notAlone = RegExp(r'not (to be )?eaten alone|tag(s|ged)? (it )?(as )?a side', caseSensitive: false);
    bool mainMeal(Map r) => (r['meals'] as List).any((m) => m == 'dinner' || m == 'lunch');
    bool saysSide(Map r) => [
      (r['subtitle'] as Map)['en'] as String,
      for (final c in ((r['source'] as Map)['changes'] as List)) c as String,
      for (final s in (r['steps'] as List).cast<Map>()) s['en'] as String,
    ].any(notAlone.hasMatch);

    test('no main meal says it is not eaten alone', () {
      final failures = [
        for (final f in files)
          if (mainMeal(f.map) && saysSide(f.map)) f.stem,
      ];
      expect(failures, isEmpty);
    });

    test('corn-polenta is a side; a main meal with the source\'s words is caught', () {
      final polenta = files.firstWhere((f) => f.stem == 'corn-polenta').map;
      expect(polenta['meals'], ['side']);
      expect(saysSide(polenta), isTrue);
      final asMain = jsonDecode(jsonEncode(polenta)) as Map;
      asMain['meals'] = ['dinner', 'lunch'];
      expect(mainMeal(asMain) && saysSide(asMain), isTrue, reason: 'the check finds the case it was written for');
    });

    final clone = Directory('${Platform.environment['HOME']}/.nouri/downloads/basedcooking-11800/content');
    test('based.cooking recipes tagged side by their source are not main meals', () {
      final failures = <String>[];
      for (final f in files) {
        final url = (f.map['source'] as Map)['url'] as String;
        if (!url.startsWith('https://based.cooking/')) continue;
        final md = File('${clone.path}/${f.stem}.md');
        if (!md.existsSync()) continue;
        final tags = RegExp(r'^tags:(.*)$', multiLine: true).firstMatch(md.readAsStringSync())?.group(1) ?? '';
        if (RegExp(r"'side'").hasMatch(tags) && mainMeal(f.map)) failures.add(f.stem);
      }
      expect(failures, isEmpty);
    }, skip: clone.existsSync() ? false : 'no local based.cooking clone');
  });

  group('meat boned at home is bought with bone', () {
    // The fixture was scallion-braised-chicken-thighs until it left the public
    // set on 2026-12-17 (its source follows a video it does not name;
    // research/recipes/provenance.yaml). The same shape: italian-roast-chicken
    // with a first step that bones the legs at home.
    Map<String, Object?> boned() {
      final r = jsonDecode(
        jsonEncode(files.firstWhere((f) => f.stem == 'italian-roast-chicken').map),
      ) as Map<String, Object?>;
      (r['steps']! as List).insert(0, {
        'ro': 'Dezosează pulpele cu foarfeca de bucătărie.',
        'en': 'Bone the legs with kitchen scissors.',
        'timer_min': 0,
      });
      return r;
    }

    Map<String, Object?> legsOf(Map<String, Object?> r) =>
        (r['ingredients']! as List).cast<Map<String, Object?>>().firstWhere((i) => i['food'] == 'ciqual:36002');

    test('legs boned at home: bought on the bone (1 kg for 4 legs), edible 0.73, and the check passes', () {
      final legs = legsOf(boned());
      expect(legs['g'], 1000);
      expect(legs['edible'], 0.73);
      expect(recipeSchemaErrors(boned()), isEmpty);
    });

    test('a boned name with a step that bones the meat fails the recipe check', () {
      final r = boned();
      final legs = legsOf(r);
      legs.remove('edible');
      legs['name'] = {'ro': 'carne de pulpă de pui, dezosată', 'en': 'boned chicken leg meat'};
      expect(recipeSchemaErrors(r), contains(contains('bones the meat at home')));
    });

    test('a boned name without such a step passes', () {
      final r = boned();
      final legs = legsOf(r);
      legs.remove('edible');
      legs['name'] = {'ro': 'carne de pulpă de pui, dezosată', 'en': 'boned chicken leg meat'};
      (r['steps']! as List).removeAt(0);
      expect(recipeSchemaErrors(r), isEmpty);
    });
  });
}
