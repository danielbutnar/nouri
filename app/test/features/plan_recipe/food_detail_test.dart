// The food detail view and the recipe's computed tags (phase 3; 0006 point
// 1, 0008 point 3, 0013 Q8): from a recipe ingredient, the food's nutrients
// per 100 g with their sources and the CIQUAL citation; "your value" stored
// under `foodOverrides` and labelled wherever it is in use; the cost per
// serving only from a loaded price pack (made up here), dated and sourced.
import 'dart:async';
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/private_data/private_data.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/food_detail_screen.dart';
import 'package:nouri/features/plan_recipe/food_detail_state.dart';
import 'package:nouri/features/plan_recipe/recipe_screen.dart';
import 'package:nouri/features/plan_recipe/widgets/recipe_tags.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart' show phone;
import '../../support/seed.dart';

const _sarma = 'sarma-sour-cabbage-rolls';
const _onion = 20034;

Future<ProviderContainer> _pump(
  WidgetTester tester,
  String location,
  MemoryUserDataRepository store, {
  bool numbers = true,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...testOverrides(store: store, demo: false),
        if (!numbers) numbersShownProvider.overrideWithValue(false),
      ],
      child: NouriApp(initialLocation: location),
    ),
  );
  await _settle(tester);
  return ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);

void main() {
  group('helpers', () {
    test('own values: decimal comma or point, never negative, within 100 g or 900 kcal per 100 g', () {
      expect(parseOwnValue('12,5', 'g'), 12.5);
      expect(parseOwnValue(' 250 ', 'mg'), 250);
      expect(parseOwnValue('-1', 'mg'), isNull);
      expect(parseOwnValue('abc', 'mg'), isNull);
      expect(parseOwnValue('101', 'g'), isNull);
      expect(parseOwnValue('901', 'kcal'), isNull);
      expect(parseOwnValue('5000', 'mg'), 5000);
      // More than 100 g in 100 g, whatever the unit, is a typing slip.
      expect(parseOwnValue('100001', 'mg'), isNull);
      expect(parseOwnValue('100000001', 'ug'), isNull);
      expect(parseOwnValue('Infinity', 'ug'), isNull);
      expect(parseOwnValue('NaN', 'kcal'), isNull);
    });

    test('amounts: mcg, decimal comma, fewer digits for bigger numbers', () {
      expect(formatNutrientAmount(12.345, 'g'), '12,3 g');
      expect(formatNutrientAmount(0.456, 'mg'), '0,46 mg');
      expect(formatNutrientAmount(250.4, 'mg'), '250 mg');
      expect(formatNutrientAmount(3, 'ug'), '3 mcg');
      expect(formatNutrientAmount(0.00019, 'mg'), '< 0,01 mg');
      expect(formatNutrientAmount(0, 'mg'), '0 mg');
    });

    test('below a detection limit: "< limit", and a limit under 0,005 is "< 0,01", never "< < 0,01"', () {
      expect(formatNutrientAmount(12.345, 'g', lessThan: true), '< 12,3 g');
      expect(formatNutrientAmount(0.004, 'mg', lessThan: true), '< 0,01 mg');
      const tiny = NutrientValue(nutrient: 'vit_d_ug', unit: 'ug', kind: NutrientValueKind.lessThan, amount: 0.001);
      expect(valueLabel(tiny), '< 0,01 mcg');
    });

    test('the foodOverrides record round-trips and drops foods with no value', () {
      final store = MemoryUserDataRepository();
      final records = UserRecords(store, clock: () => DateTime.utc(2026, 12, 17));
      records.save(foodOverridesRecord, {
        _onion: {'potassium_mg': 250.0},
        1: <String, double>{},
      });
      expect(jsonDecode(store.documents['foodOverrides']!)['data'], {
        'foods': {
          '$_onion': {'potassium_mg': 250.0},
        },
      });
      expect(records.load(foodOverridesRecord), {
        _onion: {'potassium_mg': 250.0},
      });
    });

    test('a stored value the engine refuses is dropped on load and refused on save (review of finding 22)', () {
      // Before: 150 g of salt in 100 g loaded and then made the engine throw
      // in every plan; folate in µg had no bound at all.
      final store = MemoryUserDataRepository();
      final records = UserRecords(store, clock: () => DateTime.utc(2026, 12, 17));
      store.documents['foodOverrides'] = jsonEncode({
        'version': 1,
        'savedAt': '2026-12-17T00:00:00.000Z',
        'data': {
          'foods': {
            '$_onion': {'salt_g': 150, 'potassium_mg': 250, 'folate_ug': 2e8, 'energy_kcal': 950},
          },
        },
      });
      expect(records.load(foodOverridesRecord), {
        _onion: {'potassium_mg': 250.0},
      });
      expect(parseOwnValue('200000000', '\u00b5g'), isNull);
      final container = ProviderContainer(overrides: [userDataProvider.overrideWithValue(store)]);
      addTearDown(container.dispose);
      final overrides = container.read(foodOverridesProvider.notifier);
      expect(() => overrides.set(_onion, 'salt_g', 150), throwsArgumentError);
      expect(() => overrides.set(_onion, 'folate_ug', 2e8), throwsArgumentError);
    });
  });

  testWidgets('recipe: per-serving tags with honest labels, and no price without a pack', (tester) async {
    final app = await _pump(tester, Routes.recipe(_sarma), setUpStore());
    final library = app.read(repositoryProvider).library!;
    expect(library.recipes.containsKey(_sarma), isTrue);
    await _scrollTo(tester, find.text('Per serving'));
    await _scrollTo(tester, find.byKey(const ValueKey('recipe-tyramine')));
    expect(find.textContaining('Cost: no price.'), findsOneWidget);
    expect(find.textContaining('sour cabbage'), findsWidgets);
    expect(find.textContaining('(fermented vegetable)'), findsOneWidget);
    expect(find.textContaining('Potassium: '), findsOneWidget);
    expect(find.textContaining('Vitamin K1: '), findsOneWidget);
    expect(find.textContaining('Nouri has no medicine rules yet'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('recipe: a loaded price pack gives a dated, sourced cost per serving at the chosen chain', (
    tester,
  ) async {
    final app = await _pump(tester, Routes.recipe(_sarma), setUpStore());
    final recipe = app.read(repositoryProvider).library!.recipes[_sarma]!;
    final pack = {
      'format': 'nouri-prices/1',
      'source': 'Monitorul Prețurilor (Consiliul Concurenței)',
      'sourceUrl': 'https://monitorulpreturilor.info/',
      'collectedOn': '2026-12-14',
      'robotsCheckedOn': '2026-12-14',
      'robotsAllowed': true,
      'stores': {
        'lidl': {
          for (final i in recipe.ingredients)
            if (i.shop != null)
              i.shop!: [
                {'product': '${i.shop} 1 kg', 'sizeValue': 1000, 'sizeUnit': 'g', 'bani': 1000, 'seenOn': '2026-12-13'},
              ],
        },
      },
    };
    await app.read(privateDataProvider.notifier).loadFile(jsonEncode(pack));
    await _settle(tester);
    final grams = recipe.ingredients.where((i) => !i.optional && i.shop != null).fold(0.0, (s, i) => s + i.grams);
    final bani = (grams / recipe.servings).round();
    expect(bani, 613);
    await _scrollTo(tester, find.byKey(const ValueKey('recipe-cost')));
    final text = tester.widget<Text>(find.byKey(const ValueKey('recipe-cost'))).data!;
    expect(text, contains('≈ 6,13 lei a serving at Lidl'));
    expect(text, contains('14 December 2026'));
    expect(text, contains('Monitorul Prețurilor'));
    expect(text, contains('not what you pay'));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('ingredient → food view: sources, citation, your value stored and labelled everywhere', (tester) async {
    final store = setUpStore();
    final app = await _pump(tester, Routes.recipe(_sarma), store);
    await _scrollTo(tester, find.text('ceapă'));
    // To the middle of the screen, clear of the bottom bar ("Start cooking").
    await Scrollable.ensureVisible(tester.element(find.text('ceapă')), alignment: 0.5);
    await _settle(tester);
    await tester.tap(find.text('ceapă'));
    await _settle(tester);
    expect(find.text('FOOD · PER 100 G EDIBLE PART'), findsOneWidget);
    expect(find.textContaining('code $_onion'), findsOneWidget);
    // Titled by the recipe line's own names (Romanian, English gloss), as
    // the row tapped; the food tables' names follow, English first.
    final onion = app
        .read(repositoryProvider)
        .library!
        .recipes[_sarma]!
        .ingredients
        .firstWhere((i) => i.food == _onion);
    expect(find.text(onion.name.ro), findsWidgets);
    expect(find.text(onion.name.en), findsOneWidget);
    final food = app.read(repositoryProvider).library!.foods.food(_onion)!;
    expect(find.text('In CIQUAL: ${food.nameEn} · ${food.nameFr} (code $_onion)'), findsOneWidget);
    expect(find.textContaining('CIQUAL 2025'), findsWidgets);
    final table = app.read(repositoryProvider).library!.foods;
    final potassium = table.nutrientsFor(_onion, 100)['potassium_mg']!;
    expect(potassium.kind, NutrientValueKind.value, reason: 'the case under test has a table value');

    final row = find.byKey(const ValueKey('nutrient-potassium_mg'));
    await _scrollTo(tester, row);
    await Scrollable.ensureVisible(tester.element(row), alignment: 0.3);
    await _settle(tester);
    await tester.tap(find.descendant(of: row, matching: find.text('Potassium')));
    await _settle(tester);
    await tester.enterText(find.byKey(const ValueKey('own-potassium_mg')), '-3');
    await tester.tap(find.text('Save my value'));
    await _settle(tester);
    expect(find.textContaining('Type a number from 0 to'), findsOneWidget);
    expect(app.read(foodOverridesProvider), isEmpty);

    await tester.enterText(find.byKey(const ValueKey('own-potassium_mg')), '250,5');
    await tester.tap(find.text('Save my value'));
    await _settle(tester);
    expect(app.read(foodOverridesProvider), {
      _onion: {'potassium_mg': 250.5},
    });
    expect(storedJson(store, 'foodOverrides')!['data'], {
      'foods': {
        '$_onion': {'potassium_mg': 250.5},
      },
    });
    expect(find.descendant(of: row, matching: find.text('250,5 mg')), findsOneWidget);
    expect(find.descendant(of: row, matching: find.text('Your value · on this phone only')), findsOneWidget);
    expect(find.descendant(of: row, matching: find.textContaining('Food table: ')), findsOneWidget);
    expect(find.textContaining('Your values are in use for 1 nutrient'), findsOneWidget);
    await _scrollTo(tester, find.text('Sources'));
    expect(find.text(table.sources['ciqual']!), findsOneWidget);

    // Back on the recipe, the override is named.
    GoRouter.of(tester.element(find.byType(FoodDetailScreen))).pop();
    await _settle(tester);
    await _scrollTo(tester, find.byKey(const ValueKey('recipe-own-values')));
    expect(find.textContaining('Your own values for onion are used'), findsOneWidget);

    // Going back to the table removes it.
    unawaited(GoRouter.of(tester.element(find.byType(RecipeScreen))).push(Routes.recipeFood(_sarma, _onion)));
    await _settle(tester);
    await _scrollTo(tester, find.text('Use the food table'));
    await tester.tap(find.text('Use the food table'));
    await _settle(tester);
    expect(app.read(foodOverridesProvider), isEmpty);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the other available source (a reviewed USDA pair) can be picked, and is labelled as the pick', (
    tester,
  ) async {
    const pasta = 9810;
    final store = setUpStore();
    final app = await _pump(tester, Routes.recipeFood('aglio-e-olio', pasta), store);
    final food = app.read(repositoryProvider).library!.foods.food(pasta)!;
    final other = food.alternatives['potassium_mg']!;
    expect(other.source, startsWith('usda:'));
    final row = find.byKey(const ValueKey('nutrient-potassium_mg'));
    await _scrollTo(tester, row);
    await Scrollable.ensureVisible(tester.element(row), alignment: 0.3);
    await _settle(tester);
    expect(find.descendant(of: row, matching: find.textContaining('Also: ')), findsOneWidget);
    expect(find.descendant(of: row, matching: find.textContaining('reviewed pair')), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('pick-potassium_mg')));
    await _settle(tester);
    expect(app.read(foodOverridesProvider), {
      pasta: {'potassium_mg': other.per100g},
    });
    expect(find.descendant(of: row, matching: find.text('Your pick')), findsOneWidget);
    expect(
      find.descendant(
        of: row,
        matching: find.text(
          'Your pick: USDA FoodData Central (FDC ${other.source!.substring(5)}), reviewed pair · on this phone only',
        ),
      ),
      findsOneWidget,
    );
    // A nutrient with no other source offers no pick.
    expect(food.alternatives.containsKey('energy_kcal'), isFalse);
    expect(find.byKey(const ValueKey('pick-energy_kcal')), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('your value wins in every dish range (Plan, Today), not only on the recipe', (tester) async {
    final store = setUpStore();
    final app = await _pump(tester, Routes.recipe('aglio-e-olio'), store);
    final library = app.read(repositoryProvider).library!;
    final table = library.dish('aglio-e-olio');
    app.read(foodOverridesProvider.notifier).set(9810, 'energy_kcal', 600);
    await _settle(tester);
    final mine = app.read(repositoryProvider).dish('aglio-e-olio');
    expect(mine.perPortion.kcal.max, greaterThan(table.perPortion.kcal.max));
    expect(mine.nutrientSource, contains('your own values'));
    expect(app.read(repositoryProvider).dishes['aglio-e-olio']!.perPortion.kcal, mine.perPortion.kcal);
    // The library's shared numbers stay the table's.
    expect(library.dish('aglio-e-olio').perPortion.kcal, table.perPortion.kcal);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a food code Nouri does not have says so', (tester) async {
    await _pump(tester, Routes.recipeFood(_sarma, 999999999), setUpStore());
    expect(find.text('Nouri has no data for this food'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets("your value changes the recipe's numbers, and only for you", (tester) async {
    final store = setUpStore();
    final app = await _pump(tester, Routes.recipe(_sarma), store);
    final library = app.read(repositoryProvider).library!;
    String potassiumLine() => tester.widget<Text>(find.byKey(const ValueKey('recipe-potassium'))).data!;
    await _scrollTo(tester, find.byKey(const ValueKey('recipe-potassium')));
    final before = potassiumLine();
    final tableAmount = library.perServing(_sarma)['potassium_mg']!.amount!;
    app.read(foodOverridesProvider.notifier).set(_onion, 'potassium_mg', 90000);
    await _settle(tester);
    final after = potassiumLine();
    expect(after, isNot(before));
    expect(after, contains('Potassium: high'));
    final mine = library.perServing(_sarma, overrides: app.read(foodOverridesProvider))['potassium_mg']!.amount!;
    expect(mine, greaterThan(tableAmount));
    // The shared numbers (the plan's) stay the table's.
    expect(library.perServing(_sarma)['potassium_mg']!.amount, tableAmount);
    expect(library.dish(_sarma).nutrientSource, isNot(contains('your own values')));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a stored value for a nutrient the table does not have is left out, not a crash', (tester) async {
    final store = setUpStore();
    await UserRecords(store, clock: () => DateTime.utc(2026, 12, 17)).save(foodOverridesRecord, {
      _onion: {'no_such_nutrient': 3.0, 'potassium_mg': 10.0},
    });
    await _pump(tester, Routes.recipeFood(_sarma, _onion), store);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Your values are in use for 1 nutrient'), findsOneWidget);
    // Back on the recipe, its numbers use the known one.
    GoRouter.of(tester.element(find.byType(FoodDetailScreen))).go(Routes.recipe(_sarma));
    await _settle(tester);
    await _scrollTo(tester, find.byKey(const ValueKey('recipe-own-values')));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Your own values for onion are used'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('numbers off (0003 part 4): no amounts on the food view or in the bands, sources still shown', (
    tester,
  ) async {
    final store = setUpStore();
    await UserRecords(store, clock: () => DateTime.utc(2026, 12, 17)).save(foodOverridesRecord, {
      _onion: {'potassium_mg': 250.0},
    });
    await _pump(tester, Routes.recipeFood(_sarma, _onion), store, numbers: false);
    expect(find.textContaining('Numbers are off'), findsOneWidget);
    expect(find.textContaining(' kcal'), findsNothing);
    expect(find.textContaining(RegExp(r'\d (mg|g|mcg)\b')), findsNothing);
    expect(find.text('Your value · on this phone only'), findsOneWidget);
    expect(find.text('Change your value'), findsNothing);
    // Tapping a nutrient opens no number field.
    final row = find.byKey(const ValueKey('nutrient-energy_kcal'));
    await tester.tap(find.descendant(of: row, matching: find.text('Energy')));
    await _settle(tester);
    expect(find.byType(EditableText), findsNothing);

    GoRouter.of(tester.element(find.byType(FoodDetailScreen))).go(Routes.recipe(_sarma));
    await _settle(tester);
    await _scrollTo(tester, find.byKey(const ValueKey('recipe-tyramine')));
    for (final line in find.textContaining(RegExp(r'^(Potassium|Vitamin K1): ')).evaluate()) {
      final text = (line.widget as Text).data!;
      expect(text, isNot(contains(RegExp(r'\d ?(mg|mcg)'))), reason: text);
    }
    expect(find.textContaining('mcg'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  test('a band line: a floor below the top band says "or more"; numbers off has no amount', () {
    BandTag tag(double amount, List<int> missing) =>
        BandTag(limits: vitaminK1Limits, band: vitaminK1Limits.bandOf(amount), amount: amount, missingFrom: missing);
    expect(bandLine('Vitamin K1', tag(30, [0])), 'Vitamin K1: high or more (at least 30 mcg a serving).');
    expect(bandLine('Vitamin K1', tag(30, [])), 'Vitamin K1: high (≈ 30 mcg a serving).');
    expect(bandLine('Vitamin K1', tag(200, [0])), 'Vitamin K1: very high (at least 200 mcg a serving).');
    expect(bandLine('Vitamin K1', tag(30, [0]), numbers: false), 'Vitamin K1: high or more.');
    expect(
      bandLine(
        'Potassium',
        const BandTag(limits: potassiumLimits, band: null, amount: 120, missingFrom: [1]),
        numbers: false,
      ),
      isNot(contains('120')),
    );
  });
}
