// Measures the 0013 Q14 release gates that can be measured here:
// 1. the gap between the planner's heuristic and an exact solver at the
//    app's real size (a 7-day dinner plan on the public catalogue: 3 cooking
//    evenings, every dinner recipe a candidate), the exact solver being the
//    planner's own exhaustive search with its limit raised above the
//    candidate product, so both optimise the same objective;
// 2. the time per plan (7 and 14 days) on this machine; run the same file
//    compiled to JavaScript (`dart compile js`) under Node for a JS engine.
// Timing on a low-end phone and in Safari cannot be measured here.
//
//     dart run tool/planner_gates.dart [--dates 24]
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';

import 'src/planner_gates.dart';

void main(List<String> args) {
  final i = args.indexOf('--dates');
  final dates = i >= 0 ? int.parse(args[i + 1]) : 24;
  Map<String, dynamic> json(String name) =>
      jsonDecode(File('../../app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(json('foods.json')),
    shop: ShopCatalog.fromJson(json('shop.json')),
    public: RecipePack.fromJson(json('recipes.json')),
  );
  final report = measureGates(library, dates: dates);
  stdout.writeln(report.describe());
}
