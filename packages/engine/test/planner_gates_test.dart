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

  test('the heuristic equals the exact solver on every date (gaps on no tier)', () {
    // 41 of 48 on 2026-12-17, then 23 of 48 once two 15-minute stir-fries
    // counted their rice: the one-day neighbourhoods plateaued on the banded
    // T6 time tier. With the raw tier values as the search's tie-break, 48 of
    // 48 (`dart run tool/planner_gates.dart --dates 48`, 2026-12-17).
    expect(report.gapTiers, isEmpty, reason: report.describe());
    expect(report.equal, report.cases.length, reason: report.describe());
  });

  test('every other slot set the app can plan (lunch main, breakfasts, two main meals, whole days) equals the exact '
      'solver', () {
    // 0013 Q2 slot sets (2026-12-17): the exhaustive search really
    // exhaustive at each set's length, and the heuristic equal to it.
    expect(report.slotSets.length, report.cases.length * gateSlotSets.length);
    expect(report.slotSets.every((c) => c.exactWasExact), isTrue, reason: report.describe());
    expect(report.slotSetsBetter, 0, reason: report.describe());
    expect(report.slotSetsEqual, report.slotSets.length, reason: report.describe());
  });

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
