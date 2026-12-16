import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

Map<String, dynamic> _fixture() =>
    jsonDecode(File('test/fixtures/foods_fixture.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  late FoodTable table;
  setUp(() => table = FoodTable.fromJson(_fixture()));

  group('FoodTable.fromJson', () {
    test('loads nutrients in order, foods and citations', () {
      expect(table.nutrients.map((n) => n.id), ['energy_kcal', 'protein_g', 'iodine_ug', 'vit_d_ug', 'vit_k1_ug']);
      expect(table.nutrients[2].unit, 'µg');
      expect(table.length, 3);
      expect(table.sources['ciqual'], 'Anses. 2025. Ciqual fixture.');
    });

    test('food lookup by CIQUAL code, with names and groups', () {
      final carrot = table.food(20009)!;
      expect(carrot.nameFr, 'Carotte, crue');
      expect(carrot.nameEn, 'Carrot, raw');
      expect(carrot.groupCode, '02');
      expect(carrot.subgroupCode, '0201');
      expect(carrot.subsubgroupCode, '020101');
      expect(table.food(19024)!.nameEn, isNull);
      expect(table.food(1), isNull);
    });

    test('keeps traces and "< x" as markers, distinct from 0 and from missing', () {
      final carrot = table.food(20009)!.cells;
      expect(carrot['iodine_ug']!.kind, NutrientValueKind.lessThan);
      expect(carrot['iodine_ug']!.per100g, 20);
      expect(carrot['vit_d_ug']!.kind, NutrientValueKind.trace);
      expect(carrot['vit_d_ug']!.per100g, isNull);
      final tomato = table.food(20385)!.cells;
      expect(tomato['vit_d_ug']!.kind, NutrientValueKind.value);
      expect(tomato['vit_d_ug']!.per100g, 0);
      expect(tomato['iodine_ug']!.kind, NutrientValueKind.missing);
      expect(tomato['iodine_ug']!.source, isNull);
    });

    test('records the source and the CIQUAL confidence per value', () {
      final tomato = table.food(20385)!.cells;
      expect(tomato['energy_kcal']!.source, 'ciqual');
      expect(tomato['energy_kcal']!.confidence, 'A');
      expect(tomato['vit_k1_ug']!.source, 'usda:170457');
      expect(tomato['vit_k1_ug']!.confidence, isNull);
      expect(table.food(20009)!.cells['energy_kcal']!.confidence, 'D');
    });

    test('marks guarded cells, which stay empty', () {
      final milk = table.food(19024)!.cells;
      expect(milk['vit_d_ug']!.guarded, isTrue);
      expect(milk['vit_d_ug']!.kind, NutrientValueKind.missing);
      expect(milk['vit_k1_ug']!.guarded, isFalse);
    });

    test('rejects broken data', () {
      Map<String, dynamic> broken(void Function(Map<String, dynamic> j) change) => _fixture()..let(change);
      expect(() => FoodTable.fromJson(broken((j) => j['format'] = 'other/1')), throwsFormatException);
      expect(
        () => FoodTable.fromJson(broken((j) => ((j['foods'] as List)[0] as Map)['v'] = [1, 2])),
        throwsFormatException,
      );
      expect(
        () => FoodTable.fromJson(broken((j) => ((j['foods'] as List)[0] as Map)['v'] = [-1, 0, 0, 0, 0])),
        throwsFormatException,
      );
      expect(
        () => FoodTable.fromJson(broken((j) => ((j['foods'] as List)[0] as Map)['v'] = ['x', 0, 0, 0, 0])),
        throwsFormatException,
      );
      // Not finite numbers and limits are not values.
      for (final bad in [double.nan, double.infinity, '<NaN', '<Infinity', '<']) {
        expect(
          () => FoodTable.fromJson(broken((j) => ((j['foods'] as List)[0] as Map)['v'] = [bad, 0, 0, 0, 0])),
          throwsFormatException,
          reason: '$bad',
        );
      }
      // A guarded cell may never carry a value.
      expect(
        () => FoodTable.fromJson(broken((j) => ((j['foods'] as List)[2] as Map)['gd'] = ['energy_kcal'])),
        throwsFormatException,
      );
      // A foreign source without a value is a build error.
      expect(
        () => FoodTable.fromJson(broken((j) => ((j['foods'] as List)[2] as Map)['s'] = {'iodine_ug': 'usda:1'})),
        throwsFormatException,
      );
    });

    test('rejects confidence codes that do not line up with the nutrients', () {
      Map<String, dynamic> withQ(String q) => _fixture()..let((j) => ((j['foods'] as List)[0] as Map)['q'] = q);
      // One short: every code after the gap would sit on the wrong nutrient.
      for (final bad in ['DAB-', 'DAB-AA', 'DAB-E', 'dab-a', '']) {
        expect(() => FoodTable.fromJson(withQ(bad)), throwsFormatException, reason: bad);
      }
      // No q at all means no confidence anywhere.
      final none = FoodTable.fromJson(_fixture()..let((j) => ((j['foods'] as List)[0] as Map).remove('q')));
      expect(none.food(20009)!.cells.values.every((c) => c.confidence == null), isTrue);
    });

    test('every foreign value names a source with a citation, and CIQUAL is always cited', () {
      Map<String, dynamic> withSource(String s) =>
          _fixture()..let((j) => ((j['foods'] as List)[1] as Map)['s'] = {'vit_k1_ug': s});
      for (final bad in ['fineli:1', 'usda', 'usda:', 'ciqual:1', 'user:1', 'USDA:170457', 'usda:17x']) {
        expect(() => FoodTable.fromJson(withSource(bad)), throwsFormatException, reason: bad);
      }
      expect(FoodTable.fromJson(withSource('usda:1')).food(20385)!.cells['vit_k1_ug']!.source, 'usda:1');
      // Without CIQUAL's citation the table may not be shown (Etalab 2.0 requires credit).
      expect(
        () => FoodTable.fromJson(_fixture()..let((j) => (j['sources'] as Map).remove('ciqual'))),
        throwsFormatException,
      );
      expect(
        () => FoodTable.fromJson(_fixture()..let((j) => ((j['sources'] as Map)['ciqual'] as Map)['citation'] = ' ')),
        throwsFormatException,
      );
    });
  });

  group('nutrientsFor', () {
    test('scales per-100 g values to the grams asked', () {
      final n = table.nutrientsFor(20385, 150);
      expect(n['energy_kcal']!.amount, closeTo(28.95, 1e-9));
      expect(n['energy_kcal']!.unit, 'kcal');
      expect(n['energy_kcal']!.source, 'ciqual');
      expect(n['vit_k1_ug']!.amount, closeTo(11.85, 1e-9));
      expect(n['vit_k1_ug']!.source, 'usda:170457');
      expect(n.keys, table.nutrients.map((x) => x.id));
    });

    test('flags missing, traces and limits; never turns them into 0', () {
      final n = table.nutrientsFor(20009, 50);
      expect(n['vit_d_ug']!.isTrace, isTrue);
      expect(n['vit_d_ug']!.amount, isNull);
      expect(n['iodine_ug']!.isLessThan, isTrue);
      expect(n['iodine_ug']!.amount, 10);
      final tomato = table.nutrientsFor(20385, 100);
      expect(tomato['iodine_ug']!.isMissing, isTrue);
      expect(tomato['iodine_ug']!.amount, isNull);
      expect(table.nutrientsFor(19024, 200)['vit_d_ug']!.guarded, isTrue);
    });

    test('a person\'s own value wins for that call only and is marked as theirs', () {
      final mine = table.nutrientsFor(19024, 200, overrides: {'vit_d_ug': 1.5, 'energy_kcal': 60});
      expect(mine['vit_d_ug']!.amount, 3);
      expect(mine['vit_d_ug']!.isUserValue, isTrue);
      expect(mine['vit_d_ug']!.isMissing, isFalse);
      expect(mine['energy_kcal']!.amount, 120);
      expect(mine['protein_g']!.source, 'ciqual');
      // The table itself is unchanged: another person still sees the shared values.
      final theirs = table.nutrientsFor(19024, 200);
      expect(theirs['vit_d_ug']!.isMissing, isTrue);
      expect(theirs['energy_kcal']!.amount, 128);
    });

    test('rejects unknown foods, bad grams and bad overrides', () {
      expect(() => table.nutrientsFor(1, 100), throwsArgumentError);
      expect(() => table.nutrientsFor(20009, -1), throwsArgumentError);
      expect(() => table.nutrientsFor(20009, double.nan), throwsArgumentError);
      expect(() => table.nutrientsFor(20009, 100, overrides: {'nope': 1}), throwsArgumentError);
      expect(() => table.nutrientsFor(20009, 100, overrides: {'protein_g': -1}), throwsArgumentError);
    });

    test('zero grams gives zero amounts but keeps markers', () {
      final n = table.nutrientsFor(20009, 0);
      expect(n['energy_kcal']!.amount, 0);
      expect(n['vit_d_ug']!.isTrace, isTrue);
    });
  });
}

extension<T> on T {
  T let(void Function(T) change) {
    change(this);
    return this;
  }
}
