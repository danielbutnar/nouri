// 0013 Q14 release gates measured at the app's real size (phase 3
// completeness review, 2026-12-17): the planner's heuristic against an exact
// solver (its own exhaustive search with the limit raised above the
// candidate product, so both optimise the same objective) on 7-day dinner
// plans from the public catalogue, and the time per plan on this machine.
// `dart run tool/planner_gates.dart --dates 48` prints the full record.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/src/planner_gates.dart';

void main() {
  Map<String, dynamic> json(String name) =>
      jsonDecode(File('../../app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(json('foods.json')),
    shop: ShopCatalog.fromJson(json('shop.json')),
    public: RecipePack.fromJson(json('recipes.json')),
  );
  final report = measureGates(library, dates: 10);

  test('the exact solver is really exhaustive at real size', () {
    expect(report.cases.every((c) => c.exactWasExact), isTrue);
  });

  test('the heuristic never beats the exact solver (else the exact one is wrong)', () {
    expect(report.better, 0, reason: report.describe());
  });

  test(
    'where the heuristic falls short, never on empty slots, caps, nutrients, weeknight time, use-soon or budget',
    () {
      const allowed = {'time', 'preferences', 'variety'};
      expect(report.gapTiers.difference(allowed), isEmpty, reason: report.describe());
      // Equal on half the dates at least. Measured 41 of 48 on 2026-12-17;
      // 23 of 48 once two 15-minute stir-fries counted their rice (20
      // minutes): the heuristic then loses one 15-minute band of the T6
      // total on the other dates (a plateau of the banded score), nothing
      // above it. This share is a regression pin, not a 0013 Q14 gate.
      expect(report.equal, greaterThanOrEqualTo(report.cases.length ~/ 2), reason: report.describe());
    },
  );

  test('the nutrient-tier gap meets the Q14 gates (median <= 5 %, 95th percentile <= 10 %)', () {
    final gaps = [for (final c in report.cases) c.nutrientGapPercent];
    expect(report.percentile(gaps, 50), lessThanOrEqualTo(5), reason: report.describe());
    expect(report.percentile(gaps, 95), lessThanOrEqualTo(10), reason: report.describe());
  });

  test('a 14-day dinner plan and a 7-day plan of 3 meals take under a second on this machine', () {
    for (final c in report.cases) {
      expect(c.micros14, lessThan(1000000), reason: report.describe());
      expect(c.micros7x3, lessThan(1000000), reason: report.describe());
    }
  });

  test('exactTuning differs from the default only in the exhaustive limit', () {
    final e = exactTuning();
    expect(e.exactLimit, 1000000);
    expect(e.iterationBudget, defaultPlannerTuning.iterationBudget);
    expect(e.tiers, same(defaultPlannerTuning.tiers));
    expect(e.relaxOrder, same(defaultPlannerTuning.relaxOrder));
  });
}
