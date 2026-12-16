import 'package:engine/engine.dart';
import 'package:test/test.dart';

final _t = FoodTaxonomy.standard;

void main() {
  group('the standard food list', () {
    test('has several hundred foods in groups, subgroups and items', () {
      final items = _t.nodes.where((n) => n.level == FoodLevel.item);
      expect(items.length, greaterThanOrEqualTo(400));
      expect(_t.groups.length, greaterThanOrEqualTo(14));
      expect(_t.nodes.where((n) => n.level == FoodLevel.subgroup).length, greaterThanOrEqualTo(50));
    });

    test('every id is kebab case and every node has both names', () {
      for (final node in _t.nodes) {
        expect(node.id, matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')), reason: node.id);
        expect(node.nameRo.trim(), isNotEmpty, reason: node.id);
        expect(node.nameEn.trim(), isNotEmpty, reason: node.id);
      }
    });

    test('groups sit at the top, subgroups under groups, items under either', () {
      for (final node in _t.nodes) {
        switch (node.level) {
          case FoodLevel.group:
            expect(node.parentId, isNull, reason: node.id);
            expect(_t.children(node.id), isNotEmpty, reason: node.id);
          case FoodLevel.subgroup:
            expect(_t[node.parentId!].level, FoodLevel.group, reason: node.id);
            expect(_t.children(node.id), isNotEmpty, reason: node.id);
          case FoodLevel.item:
            expect(node.parentId, isNotNull, reason: node.id);
            expect(_t.children(node.id), isEmpty, reason: node.id);
        }
      }
    });

    test('what a food is made of never leads back to itself', () {
      for (final node in _t.nodes) {
        final parts = _t.expand(node.contains);
        expect(parts, isNot(contains(node.id)), reason: node.id);
      }
    });

    test('covers each of the EU 14 allergens and lactose with at least one food', () {
      for (final allergen in Allergen.values) {
        expect(_t.itemsWith(allergen), isNotEmpty, reason: allergen.name);
      }
      expect(Allergen.values.where((a) => a.isEu14), hasLength(14));
    });

    test('rejects duplicate ids, unknown parents and unknown parts', () {
      const a = FoodNode(id: 'a', nameRo: 'A', nameEn: 'A', level: FoodLevel.group);
      expect(() => FoodTaxonomy([a, a]), throwsArgumentError);
      expect(
        () => FoodTaxonomy([const FoodNode(id: 'b', nameRo: 'B', nameEn: 'B', level: FoodLevel.item, parentId: 'x')]),
        throwsArgumentError,
      );
      expect(
        () => FoodTaxonomy([
          const FoodNode(id: 'c', nameRo: 'C', nameEn: 'C', level: FoodLevel.group, contains: ['nope']),
        ]),
        throwsArgumentError,
      );
    });
  });

  group('hierarchy', () {
    test('tuna sits in sea fish, in fish and seafood', () {
      expect(_t.path('tuna').map((n) => n.id), ['fish-seafood', 'sea-fish']);
      expect(_t.topGroup('tuna').id, 'fish-seafood');
      expect(_t.topGroup('fish-seafood').id, 'fish-seafood');
    });

    test('a group covers every item below it; an item covers itself', () {
      expect(_t.items('sea-fish'), containsAll(['tuna', 'salmon', 'cod']));
      expect(_t.items('fish-seafood'), containsAll(['tuna', 'trout', 'shrimp', 'mussels']));
      expect(_t.items('tuna'), ['tuna']);
      expect(_t.items('fish-seafood'), isNot(contains('sea-fish')));
    });
  });

  group('allergens', () {
    test('items inherit the allergens of their groups', () {
      expect(_t.allergensOf('tuna'), {Allergen.fish});
      expect(_t.allergensOf('shrimp'), {Allergen.crustaceans});
      expect(_t.allergensOf('squid'), {Allergen.molluscs});
      expect(_t.allergensOf('telemea'), {Allergen.milk, Allergen.lactose});
      expect(_t.allergensOf('walnuts'), {Allergen.treeNuts});
      expect(_t.allergensOf('peanut-butter'), {Allergen.peanuts});
      expect(_t.allergensOf('tofu'), {Allergen.soy});
    });

    test('oats count as a cereal with gluten (EU Annex II); rice and cornmeal do not', () {
      expect(_t.allergensOf('oats'), contains(Allergen.gluten));
      expect(_t.allergensOf('rice'), isEmpty);
      expect(_t.allergensOf('cornmeal'), isEmpty);
    });

    test('lactose-free milk keeps milk but not lactose', () {
      expect(_t.allergensOf('lactose-free-milk'), {Allergen.milk});
    });

    test('pine nuts and coconut are not EU tree nuts', () {
      expect(_t.allergensOf('pine-nuts'), isEmpty);
      expect(_t.allergensOf('coconut'), isEmpty);
    });

    test('a food made of others carries their allergens', () {
      expect(_t.allergensOf('hummus'), contains(Allergen.sesame));
      expect(_t.allergensOf('salata-de-boeuf'), containsAll([Allergen.eggs, Allergen.mustard]));
      expect(_t.allergensOf('papanasi'), containsAll([Allergen.milk, Allergen.eggs, Allergen.gluten]));
    });
  });

  group('search', () {
    test('folds Romanian diacritics both ways', () {
      expect(foldForSearch('Pește'), 'peste');
      expect(foldForSearch('Brânză de vaci'), 'branza de vaci');
      expect(foldForSearch('Țelină, rădăcină'), 'telina radacina');
      expect(foldForSearch('Ş ţ (cedilla)'), 's t cedilla');
      expect(foldForSearch('Crème fraîche'), 'creme fraiche');
      expect(_t.search('branza').map((n) => n.id), contains('cottage-cheese'));
      expect(_t.search('brânză').map((n) => n.id), contains('cottage-cheese'));
      expect(_t.search('BRANZA DE VACI').first.id, 'cottage-cheese');
    });

    test('finds a whole group and a single food at once', () {
      final fish = _t.search('peste').map((n) => n.id).toList();
      expect(fish, contains('fish-seafood'));
      final tuna = _t.search('ton');
      expect(tuna.first.id, 'tuna');
    });

    test('searches English names and aliases', () {
      expect(_t.search('tuna').first.id, 'tuna');
      expect(_t.search('eggplant').first.id, 'aubergine');
      expect(_t.search('mushrooms').first.id, 'mushrooms');
      expect(_t.search('mamaliga').map((n) => n.id), containsAll(['cornmeal', 'mamaliga']));
    });

    test('matches word starts, not the middle of words', () {
      expect(_t.search('ton').map((n) => n.id), isNot(contains('cotton')));
      expect(_t.search('par').map((n) => n.id), contains('pear'));
      expect(_t.search('ear'), isEmpty);
    });

    test('every word must match', () {
      final ids = _t.search('ceapa rosie').map((n) => n.id).toList();
      expect(ids.first, 'red-onion');
      expect(ids, isNot(contains('onion')));
    });

    test('groups rank before items on a tie, and a limit cuts the list', () {
      final hits = _t.search('ciuperci');
      expect(hits.first.id, 'mushrooms');
      expect(_t.search('a', limit: 5), hasLength(5));
      expect(_t.search('   '), isEmpty);
    });
  });
}
