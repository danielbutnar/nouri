import 'package:engine/engine.dart';
import 'package:test/test.dart';

final _t = FoodTaxonomy.standard;

FoodPreferences _prefs({Map<String, FoodMark> foods = const {}, Map<Allergen, AvoidReason> allergens = const {}}) =>
    FoodPreferences(foods: foods, allergens: allergens);

void main() {
  group('resolve', () {
    test('nothing chosen: nothing applies', () {
      expect(_t.resolve('tuna', FoodPreferences.none).isSet, isFalse);
    });

    test('a choice on a group covers every food in it, at any depth', () {
      final p = _prefs(foods: {'fish-seafood': const FoodMark.dislike()});
      for (final id in ['tuna', 'trout', 'shrimp', 'sea-fish']) {
        final r = _t.resolve(id, p);
        expect(r.choice, FoodChoice.dislike, reason: id);
        expect(r.fromFood, 'fish-seafood', reason: id);
      }
      expect(_t.resolve('chicken-breast', p).isSet, isFalse);
    });

    test('a choice on a single food overrides its group for that food only', () {
      final p = _prefs(foods: {'fish-seafood': const FoodMark.dislike(), 'tuna': const FoodMark.like()});
      expect(_t.resolve('tuna', p).choice, FoodChoice.like);
      expect(_t.resolve('tuna', p).fromFood, 'tuna');
      expect(_t.resolve('salmon', p).choice, FoodChoice.dislike);
    });

    test('the nearest choice wins: subgroup over group', () {
      final p = _prefs(
        foods: {'fish-seafood': const FoodMark.like(), 'molluscs': const FoodMark.avoid(AvoidReason.religionOrEthics)},
      );
      expect(_t.resolve('squid', p).choice, FoodChoice.avoid);
      expect(_t.resolve('squid', p).reason, AvoidReason.religionOrEthics);
      expect(_t.resolve('cod', p).choice, FoodChoice.like);
    });

    test('an avoided group outranks a like or dislike below it (a hard rule)', () {
      final p = _prefs(
        foods: {
          'fish-seafood': const FoodMark.avoid(AvoidReason.allergy),
          'tuna': const FoodMark.like(),
          'sea-fish': const FoodMark.dislike(),
        },
      );
      for (final id in ['tuna', 'cod', 'sea-fish']) {
        final r = _t.resolve(id, p);
        expect(r.choice, FoodChoice.avoid, reason: id);
        expect(r.fromFood, 'fish-seafood', reason: id);
        expect(r.reason, AvoidReason.allergy, reason: id);
      }
      expect(_t.check(['tuna'], p).fit, Fit.avoided);
    });

    test('an avoid lower down keeps its own reason', () {
      final p = _prefs(
        foods: {
          'fish-seafood': const FoodMark.avoid(AvoidReason.religionOrEthics),
          'tuna': const FoodMark.avoid(AvoidReason.allergy),
        },
      );
      expect(_t.resolve('tuna', p).reason, AvoidReason.allergy);
      expect(_t.resolve('cod', p).reason, AvoidReason.religionOrEthics);
    });

    test('an avoided food reaches the mixed foods made with it, whatever they are marked', () {
      final p = _prefs(
        foods: {'liver': const FoodMark.avoid(AvoidReason.medicalAdvice), 'pate': const FoodMark.like()},
      );
      final r = _t.resolve('pate', p);
      expect(r.choice, FoodChoice.avoid);
      expect(r.fromFood, 'liver');
      // A dislike does not travel into mixed foods for the row; the planner
      // still refuses a dish whose foods include it (check below).
      final d = _prefs(foods: {'chickpeas': const FoodMark.dislike()});
      expect(_t.resolve('hummus', d).isSet, isFalse);
      expect(_t.check(['hummus'], d).fit, Fit.disliked);
    });

    test('an avoided allergen reaches every food that carries it and outranks a like', () {
      final p = _prefs(foods: {'telemea': const FoodMark.like()}, allergens: {Allergen.milk: AvoidReason.allergy});
      final r = _t.resolve('telemea', p);
      expect(r.choice, FoodChoice.avoid);
      expect(r.fromAllergen, Allergen.milk);
      expect(r.reason, AvoidReason.allergy);
      expect(_t.resolve('papanasi', p).choice, FoodChoice.avoid);
      expect(_t.resolve('olive-oil', p).isSet, isFalse);
    });

    test('lactose intolerance keeps lactose-free milk; a milk allergy does not', () {
      final lactose = _prefs(allergens: {Allergen.lactose: AvoidReason.intolerance});
      expect(_t.resolve('milk', lactose).choice, FoodChoice.avoid);
      expect(_t.resolve('lactose-free-milk', lactose).isSet, isFalse);
      final milk = _prefs(allergens: {Allergen.milk: AvoidReason.allergy});
      expect(_t.resolve('lactose-free-milk', milk).choice, FoodChoice.avoid);
    });
  });

  group('check (a dish against preferences)', () {
    const sarmale = ['sauerkraut', 'pork-mince', 'rice', 'onion', 'cornmeal', 'sour-cream', 'sarmale'];

    test('ok when nothing in it is chosen; likes are counted', () {
      final c = _t.check(sarmale, _prefs(foods: {'rice': const FoodMark.like()}));
      expect(c.fit, Fit.ok);
      expect(c.liked, 1);
      expect(c.hits, isEmpty);
    });

    test('disliked when a food or its group is disliked', () {
      expect(_t.check(sarmale, _prefs(foods: {'pork': const FoodMark.dislike()})).fit, Fit.disliked);
      expect(_t.check(sarmale, _prefs(foods: {'sauerkraut': const FoodMark.dislike()})).fit, Fit.disliked);
    });

    test('a dislike of the dish itself reaches it', () {
      expect(_t.check(sarmale, _prefs(foods: {'sarmale': const FoodMark.dislike()})).fit, Fit.disliked);
    });

    test('avoided outranks disliked, and the hits say which food and why', () {
      final c = _t.check(
        sarmale,
        _prefs(foods: {'rice': const FoodMark.dislike()}, allergens: {Allergen.milk: AvoidReason.allergy}),
      );
      expect(c.fit, Fit.avoided);
      expect(c.hits.first.foodId, 'sour-cream');
      expect(c.hits.first.resolved.fromAllergen, Allergen.milk);
      expect(c.avoided.map((h) => h.foodId), ['sour-cream']);
    });

    test('follows what a food is made of: zacuscă has aubergine', () {
      final c = _t.check(['zacusca', 'white-bread'], _prefs(foods: {'aubergine': const FoodMark.dislike()}));
      expect(c.fit, Fit.disliked);
      expect(c.hits.single.foodId, 'aubergine');
    });

    test('unknown ids are reported, not matched', () {
      final c = _t.check(['tuna', 'dragon-fruit-xyz'], FoodPreferences.none);
      expect(c.fit, Fit.ok);
      expect(c.unknown, ['dragon-fruit-xyz']);
    });
  });

  group('FoodPreferences', () {
    test('withFood sets, replaces and clears; a changed mark moves to the end', () {
      var p = FoodPreferences.none
          .withFood('tuna', const FoodMark.dislike())
          .withFood('liver', const FoodMark.dislike());
      expect(p.marked(FoodChoice.dislike), ['tuna', 'liver']);
      p = p.withFood('tuna', const FoodMark.avoid(AvoidReason.allergy));
      expect(p.marked(FoodChoice.dislike), ['liver']);
      expect(p.marked(FoodChoice.avoid), ['tuna']);
      p = p.withFood('tuna', null);
      expect(p.foods.keys, ['liver']);
    });

    test('withAllergen adds and removes', () {
      final p = FoodPreferences.none.withAllergen(Allergen.gluten, AvoidReason.medicalAdvice);
      expect(p.allergens, {Allergen.gluten: AvoidReason.medicalAdvice});
      expect(p.withAllergen(Allergen.gluten, null).isEmpty, isTrue);
    });

    test('equality is by value', () {
      final a = FoodPreferences.none.withFood('tuna', const FoodMark.like());
      final b = FoodPreferences.none.withFood('tuna', const FoodMark.like());
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(FoodPreferences.none));
    });
  });

  group('tally', () {
    test('counts how the items of a group resolve', () {
      final p = _prefs(foods: {'sea-fish': const FoodMark.dislike(), 'tuna': const FoodMark.like()});
      final t = _t.tally('fish-seafood', p);
      expect(t.liked, 1);
      expect(t.disliked, _t.items('sea-fish').length - 1);
      expect(t.avoided, 0);
      expect(t.total, _t.items('fish-seafood').length);
    });
  });
}
