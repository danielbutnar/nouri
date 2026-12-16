// Tap-through tests for Me › Food preferences: search across levels with or
// without diacritics, group choices with per-food overrides, the separate
// avoid list with a reason, undo, the summary, category browsing, and the
// planner, swap ideas, Today and the recipe page following the choices.
import 'dart:async';
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/food_prefs/food_prefs_state.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<ProviderContainer> _open(WidgetTester tester, String location, {UserDataRepository? store}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: testOverrides(store: store));
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pumpAndSettle();
}

GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first));

String _location(WidgetTester tester) => _router(tester).routerDelegate.currentConfiguration.last.matchedLocation;

/// The row of a food, by its Romanian name (the first match).
Finder _row(String name) => find.text(name).first;

Set<String> _planned(ProviderContainer c) => {
  for (final day in c.read(planProvider))
    for (final meal in day.meals) meal.dishId,
};

/// A store with no data, so the plan and summary start empty.
MemoryUserDataRepository _empty() => MemoryUserDataRepository();

void main() {
  group('Food preferences', () {
    testWidgets('search ignores diacritics; a choice applies at once and Undo takes it back', (tester) async {
      final c = await _open(tester, Routes.food, store: _empty());
      expect(find.text('Nothing picked yet. Search above, or browse a category below.'), findsOneWidget);

      await _search(tester, 'branza de vaci');
      await _tap(tester, _row('Brânză de vaci'));
      await _tap(tester, find.text('Dislike'));
      expect(c.read(foodPreferencesProvider).foods['cottage-cheese'], const FoodMark.dislike());
      await _tap(tester, find.text('Done'));
      expect(find.text('Brânză de vaci: disliked'), findsOneWidget);

      await _tap(tester, find.text('Undo'));
      expect(c.read(foodPreferencesProvider), FoodPreferences.none);
      expect(find.text('Brânză de vaci: disliked'), findsNothing);
    });

    testWidgets('a group choice covers its foods; one food can differ', (tester) async {
      final c = await _open(tester, Routes.foodGroup('fish-seafood'), store: _empty());
      await _tap(tester, find.text('All of Pește și fructe de mare'));
      await _tap(tester, find.text('Dislike'));
      await _tap(tester, find.text('Done'));
      // Tuna shows where its choice comes from.
      expect(find.text('Disliked with Pește și fructe de mare'), findsWidgets);
      expect(_planned(c), isNot(contains('pastrav')));

      await _tap(tester, _row('Ton'));
      expect(find.textContaining('A choice here is just for Ton'), findsOneWidget);
      await _tap(tester, find.text('Like'));
      await _tap(tester, find.text('Done'));
      final taxonomy = c.read(foodTaxonomyProvider);
      final prefs = c.read(foodPreferencesProvider);
      expect(taxonomy.resolve('tuna', prefs).choice, FoodChoice.like);
      expect(taxonomy.resolve('trout', prefs).choice, FoodChoice.dislike);
    });

    testWidgets('No preference clears a choice', (tester) async {
      final c = await _open(tester, Routes.food);
      expect(find.text('Ficat'), findsWidgets);
      await _tap(tester, find.text('Ficat'));
      await _tap(tester, find.text('No preference'));
      await _tap(tester, find.text('Done'));
      expect(c.read(foodPreferencesProvider).foods.keys, ['mushrooms']);
    });

    testWidgets('categories open their foods, and Back returns', (tester) async {
      await _open(tester, Routes.food, store: _empty());
      await _tap(tester, find.text('Pește și fructe de mare'));
      expect(_location(tester), Routes.foodGroup('fish-seafood'));
      expect(find.text('Păstrăv'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.food);
    });

    testWidgets('a group found by search opens its foods from the sheet', (tester) async {
      await _open(tester, Routes.food, store: _empty());
      await _search(tester, 'ciuperci');
      await _tap(tester, _row('Ciuperci'));
      await _tap(tester, find.text('See the 6 foods'));
      expect(_location(tester), Routes.foodGroup('vegetables'));
    });

    testWidgets('search says so when nothing matches, and the clear button empties it', (tester) async {
      await _open(tester, Routes.food, store: _empty());
      await _search(tester, 'zzzz');
      expect(find.textContaining('Nothing found for'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Clear search'));
      expect(find.textContaining('Nothing found for'), findsNothing);
      expect(find.text('BROWSE BY CATEGORY'), findsOneWidget);
    });
  });

  group('Avoid list', () {
    testWidgets('an allergen asks why, then no planned dish carries it', (tester) async {
      final c = await _open(tester, Routes.foodAvoid, store: _empty());
      await _tap(tester, find.text('Milk'));
      expect(find.text('WHY DO YOU AVOID IT?'), findsOneWidget);
      await _tap(tester, find.text('Allergy'));
      expect(c.read(foodPreferencesProvider).allergens, {Allergen.milk: AvoidReason.allergy});
      await _tap(tester, find.text('Done'));
      expect(find.text('Lapte · Allergy'), findsOneWidget);

      final taxonomy = c.read(foodTaxonomyProvider);
      final recipes = c.read(dishFitProvider);
      for (final id in _planned(c)) {
        expect(recipes[id]!.isOk, isTrue, reason: id);
        expect(taxonomy.check(['sour-cream'], c.read(foodPreferencesProvider)).fit, Fit.avoided);
      }
      expect(_planned(c), isNot(contains('ciorba')));
      expect(_planned(c), isNot(contains('sarmale')));

      await _tap(tester, find.text('Milk'));
      await _tap(tester, find.text('Not avoiding'));
      expect(c.read(foodPreferencesProvider).allergens, isEmpty);
    });

    testWidgets('a food found from the avoid list opens on Avoid and takes a reason', (tester) async {
      final c = await _open(tester, Routes.foodAvoid, store: _empty());
      await _tap(tester, find.text('Add a food to avoid'));
      await _search(tester, 'ton');
      await _tap(tester, _row('Ton'));
      expect(find.text('WHY DO YOU AVOID IT?'), findsOneWidget);
      // Nothing is saved until a reason is picked.
      expect(c.read(foodPreferencesProvider).foods, isEmpty);
      await _tap(tester, find.text('Religion or ethics'));
      expect(c.read(foodPreferencesProvider).foods['tuna'], const FoodMark.avoid(AvoidReason.religionOrEthics));
      await _tap(tester, find.text('Done'));
      await _tap(tester, find.bySemanticsLabel('Clear search'));
      expect(find.text('Ton'), findsOneWidget);
    });

    testWidgets('Avoid without a reason saves nothing and says so; Done comes with the reason', (tester) async {
      final c = await _open(tester, Routes.food, store: _empty());
      await _search(tester, 'ton');
      await _tap(tester, _row('Ton'));
      await _tap(tester, find.text('Avoid'));
      expect(find.text('Pick a reason to add it to your avoid list.'), findsOneWidget);
      expect(find.text('Done'), findsNothing);
      await _tap(tester, find.text('Not now'));
      expect(c.read(foodPreferencesProvider).foods, isEmpty);

      await _tap(tester, _row('Ton'));
      await _tap(tester, find.text('Avoid'));
      await _tap(tester, find.text('Allergy'));
      expect(find.text('Pick a reason to add it to your avoid list.'), findsNothing);
      await _tap(tester, find.text('Done'));
      expect(c.read(foodPreferencesProvider).foods['tuna'], const FoodMark.avoid(AvoidReason.allergy));
    });

    testWidgets('a like below an avoided group cannot lift the avoid', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(
            foodPreferencesRecord,
            FoodPreferences.none.withFood('fish-seafood', const FoodMark.avoid(AvoidReason.allergy)),
          ),
        );
      });
      final c = await _open(tester, Routes.foodGroup('fish-seafood'), store: store);
      await _tap(tester, _row('Ton'));
      expect(find.textContaining('It stays avoided while that is on your avoid list'), findsOneWidget);
      await _tap(tester, find.text('Like'));
      expect(find.textContaining('Until then Nouri never plans it'), findsOneWidget);
      await _tap(tester, find.text('Done'));
      final taxonomy = c.read(foodTaxonomyProvider);
      expect(taxonomy.resolve('tuna', c.read(foodPreferencesProvider)).choice, FoodChoice.avoid);
      expect(_planned(c), isNot(contains('pastrav')));
    });

    testWidgets('search finds allergens too', (tester) async {
      await _open(tester, Routes.foodAvoid, store: _empty());
      await _search(tester, 'gluten');
      expect(find.text('Cereals with gluten'), findsOneWidget);
      expect(find.text('Cereale cu gluten'), findsOneWidget);
    });
  });

  group('suggestions follow the choices', () {
    testWidgets('swap ideas never show a disliked dish', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(foodPreferencesRecord, FoodPreferences.none.withFood('trout', const FoodMark.dislike())),
        );
      });
      final c = await _open(tester, Routes.swap(0, MealSlot.dinner), store: store);
      expect(find.text('Păstrăv la grătar'), findsNothing);
      expect(_planned(c), isNot(contains('pastrav')));
      expect(find.text('Three ideas that fit your week'), findsOneWidget);
    });

    testWidgets('Today says dinner is open when nothing fits, and links to the preferences', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(foodPreferencesRecord, FoodPreferences.none.withFood('vegetables', const FoodMark.dislike())),
        );
      });
      final c = await _open(tester, Routes.today, store: store);
      expect(c.read(tonightProvider), isNull);
      expect(find.text('Dinner is still open'), findsOneWidget);
      await _tap(tester, find.text('Food preferences'));
      expect(_location(tester), Routes.food);
    });

    testWidgets('Plan says which meals are open when nothing fits, and links to the preferences', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(foodPreferencesRecord, FoodPreferences.none.withFood('vegetables', const FoodMark.dislike())),
        );
      });
      await _open(tester, Routes.plan, store: store);
      expect(find.textContaining('still open'), findsOneWidget);
      await _tap(tester, find.text('Food preferences'));
      expect(_location(tester), Routes.food);
    });

    testWidgets('the recipe page says kindly why Nouri will not plan it', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(foodPreferencesRecord, FoodPreferences.none.withFood('onion', const FoodMark.dislike())),
        );
      });
      await _open(tester, Routes.recipe('fasole'), store: store);
      expect(find.text("Has ceapă, which you'd rather not eat. Nouri won't suggest it."), findsOneWidget);
      await _tap(tester, find.text('Food preferences'));
      expect(_location(tester), Routes.food);
    });

    testWidgets('likes put a dish first among swap ideas', (tester) async {
      final store = storeWith((records) {
        unawaited(
          records.save(foodPreferencesRecord, FoodPreferences.none.withFood('aubergine', const FoodMark.like())),
        );
      });
      await _open(tester, Routes.swap(0, MealSlot.dinner), store: store);
      final first = tester.getTopLeft(find.text('Salată de vinete')).dy;
      final other = tester.getTopLeft(find.text('Păstrăv la grătar')).dy;
      expect(first, lessThan(other));
    });
  });

  group('storage', () {
    test('choices with reasons survive a round trip; unknown ids are dropped', () {
      final store = MemoryUserDataRepository();
      final records = UserRecords(store, clock: () => demoNow);
      final prefs = FoodPreferences.none
          .withFood('tuna', const FoodMark.avoid(AvoidReason.medicalAdvice))
          .withFood('fish-seafood', const FoodMark.dislike())
          .withFood('rice', const FoodMark.like())
          .withAllergen(Allergen.lactose, AvoidReason.intolerance);
      unawaited(records.save(foodPreferencesRecord, prefs));
      expect(records.load(foodPreferencesRecord), prefs);

      final json = jsonDecode(store.documents['foodPreferences']!) as Map<String, Object?>;
      ((json['data'] as Map<String, Object?>)['foods'] as Map<String, Object?>)['no-such-food'] = {'choice': 'like'};
      store.documents['foodPreferences'] = jsonEncode(json);
      expect(records.load(foodPreferencesRecord), prefs);
    });

    test('the six dislikes of the first build are carried over once', () {
      final store = MemoryUserDataRepository({
        'settings': jsonEncode({
          'version': 1,
          'savedAt': '2026-12-16T09:00:00.000',
          'data': {
            'numbers': true,
            'language': 'english',
            'address': 'informal',
            'reminders': 1,
            'store': 'lidl',
            'usualBowl': 'large',
            'avoid': ['ficat', 'telemea'],
            'garmin': true,
          },
        }),
      });
      final c = ProviderContainer(overrides: testOverrides(store: store));
      addTearDown(c.dispose);
      // Settings still read (version 1 is upgraded), and the dislikes moved.
      expect(c.read(settingsProvider).usualBowl, 'large');
      expect(c.read(foodPreferencesProvider).marked(FoodChoice.dislike), ['liver', 'telemea']);
      expect(store.documents.containsKey('foodPreferences'), isTrue);
      // A changed setting is saved without them; the preferences keep them.
      c.read(settingsProvider.notifier).toggleNumbers();
      final settings = jsonDecode(store.documents['settings']!) as Map<String, Object?>;
      expect(settings['version'], 2);
      expect((settings['data'] as Map<String, Object?>).containsKey('avoid'), isFalse);
      final again = ProviderContainer(overrides: testOverrides(store: store));
      addTearDown(again.dispose);
      expect(again.read(foodPreferencesProvider).marked(FoodChoice.dislike), ['liver', 'telemea']);
    });
  });
}
