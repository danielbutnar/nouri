// Decision 0006 "Also part of food data": the specialist lists are knowledge
// files with sources (completeness critic, 2026-12-17: caffeine and tyramine
// lived only as engine code). The engine keeps its copy as code; this test
// keeps the copy equal to knowledge/food/specialist-lists.yaml, and checks
// that every list 0006 names is either built or recorded as not built.
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  final doc = loadYaml(File('../../knowledge/food/specialist-lists.yaml').readAsStringSync()) as YamlMap;

  test('caffeine food-list ids and name words equal the engine', () {
    final c = doc['caffeine'] as YamlMap;
    expect((c['taxa'] as YamlList).cast<String>().toSet(), caffeineTaxa);
    final words = (c['words'] as YamlList).cast<String>();
    expect(caffeineWordPattern, '(?<![a-zà-ÿ])(${words.join('|')})(?![a-zà-ÿ])');
    expect((c['sources'] as YamlList), isNotEmpty);
  });

  test('tyramine foods and kinds equal the engine, each in the food list', () {
    final t = doc['tyramine'] as YamlMap;
    final foods = {for (final e in (t['foods'] as YamlMap).entries) e.key as String: e.value as String};
    expect(foods, tyramineFoods);
    for (final id in foods.keys) {
      expect(FoodTaxonomy.standard.contains(id), isTrue, reason: id);
    }
    expect((t['sources'] as YamlList), isNotEmpty);
  });

  test('every 0006 specialist list is built or recorded as not built, with the reason', () {
    final notBuilt = [for (final e in doc['not_built'] as YamlList) e as YamlMap];
    for (final e in notBuilt) {
      expect((e['why'] as String).trim(), isNotEmpty, reason: e['list'] as String);
    }
    final named = notBuilt.map((e) => e['list'] as String).join(' | ');
    for (final list in ['caffeine amounts', 'phosphate', 'oxalate', 'purines', 'mineral-water sodium', 'FODMAP']) {
      expect(named, contains(list));
    }
    expect(doc.containsKey('caffeine') && doc.containsKey('tyramine'), isTrue);
  });
}
