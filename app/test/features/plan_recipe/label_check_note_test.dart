// Independent review of phase 3, finding 9: a recipe with a food whose
// allergens differ by brand (stock cube, sausage, bread) tells the cook to
// check the pack label; a recipe without one shows no such note.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/catalog.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(_json('foods.json')),
    shop: ShopCatalog.fromJson(_json('shop.json')),
    public: RecipePack.fromJson(_json('recipes.json')),
  );

  Future<void> open(WidgetTester tester, String id) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...testOverrides(), repositoryProvider.overrideWithValue(CatalogRepository(library))],
        child: NouriApp(initialLocation: Routes.recipe(id)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a dish with a label-check food tells the cook to check the pack label', (tester) async {
    final id = library.recipes.keys.firstWhere((id) => library.labelCheck(id).isNotEmpty);
    await open(tester, id);
    final note = library.labelCheckNote(id)!;
    expect(find.text(note), findsOneWidget);
    expect(note, startsWith('Check the pack label for allergens: '));
  });

  testWidgets('a dish whose allergens are all known shows no label note', (tester) async {
    final id = library.recipes.keys.firstWhere((id) => library.labelCheck(id).isEmpty);
    await open(tester, id);
    expect(find.textContaining('Check the pack label'), findsNothing);
    expect(find.text(library.dish(id).name), findsOneWidget);
  });
}
