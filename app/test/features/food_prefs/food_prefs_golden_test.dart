// Goldens of Me › Food preferences at 390 x 844. Not in mockup A (it had six
// dislike chips in Me); built from its tokens and widgets: Newsreader
// titles, Instrument Sans text, white cards, paprika for dislikes, olive for
// likes, ink for the avoid list, the sheet and the back button of Household.
// Regenerate: flutter test --update-goldens test/features/food_prefs
@Tags(['golden'])
library;

import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/food_prefs/food_prefs_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

Future<void> _pump(WidgetTester tester, String location, {UserDataRepository? store}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store),
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

/// The demo store with a richer set of choices.
UserDataRepository _withChoices() {
  final store = demoStore();
  final prefs = demoFoodPreferences()
      .withFood('sea-fish', const FoodMark.dislike())
      .withFood('tuna', const FoodMark.like())
      .withFood('aubergine', const FoodMark.like())
      .withFood('shrimp', const FoodMark.avoid(AvoidReason.allergy))
      .withAllergen(Allergen.milk, AvoidReason.intolerance)
      .withAllergen(Allergen.gluten, AvoidReason.medicalAdvice);
  unawaited(UserRecords(store, clock: () => demoNow).save(foodPreferencesRecord, prefs));
  return store;
}

void main() {
  testWidgets('food preferences, mockup dislikes', (tester) async {
    await _pump(tester, Routes.food);
    await _golden(tester, 'food_preferences');
  });

  testWidgets('food preferences, several choices', (tester) async {
    await _pump(tester, Routes.food, store: _withChoices());
    await _golden(tester, 'food_preferences_choices');
  });

  testWidgets('avoid list', (tester) async {
    await _pump(tester, Routes.foodAvoid, store: _withChoices());
    await _golden(tester, 'food_avoid');
  });

  testWidgets('search across levels', (tester) async {
    await _pump(tester, Routes.food, store: _withChoices());
    await tester.enterText(find.byType(TextField), 'peste');
    await tester.pumpAndSettle();
    await _golden(tester, 'food_search');
  });

  testWidgets('a category with a group choice and an override', (tester) async {
    await _pump(tester, Routes.foodGroup('fish-seafood'), store: _withChoices());
    // The sea fish: disliked as a group, tuna liked.
    await tester.ensureVisible(find.text('Ton'));
    await tester.pumpAndSettle();
    await _golden(tester, 'food_group');
  });

  testWidgets('the choice sheet for one food', (tester) async {
    await _pump(tester, Routes.foodGroup('fish-seafood'), store: _withChoices());
    await tester.ensureVisible(find.text('Somon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Somon'));
    await tester.pumpAndSettle();
    await _golden(tester, 'food_sheet');
  });

  testWidgets('the avoid sheet asks why', (tester) async {
    await _pump(tester, Routes.foodAvoid, store: _withChoices());
    await tester.ensureVisible(find.text('Sesame seeds'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sesame seeds'));
    await tester.pumpAndSettle();
    await _golden(tester, 'food_allergen_sheet');
  });
}
