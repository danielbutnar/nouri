import 'dart:io';

import 'package:test/test.dart';

import '../tool/src/food_build.dart';

// A tiny CIQUAL: a vegetable, a milk, a bread and a fortified-cereal-like grain.
const _alim = '''\uFEFF<?xml version="1.0" encoding="utf-8" ?>
<TABLE>
   <ALIM><alim_code> 1 </alim_code><alim_nom_fr> Tomate, crue </alim_nom_fr><alim_nom_eng> Tomato, raw </alim_nom_eng>
      <alim_grp_code> 02 </alim_grp_code><alim_ssgrp_code> 0201 </alim_ssgrp_code><alim_ssssgrp_code> 000000 </alim_ssssgrp_code></ALIM>
   <ALIM><alim_code> 2 </alim_code><alim_nom_fr> Lait entier </alim_nom_fr><alim_nom_eng> Milk, whole </alim_nom_eng>
      <alim_grp_code> 05 </alim_grp_code><alim_ssgrp_code> 0501 </alim_ssgrp_code><alim_ssssgrp_code> 000000 </alim_ssssgrp_code></ALIM>
   <ALIM><alim_code> 3 </alim_code><alim_nom_fr> Pain </alim_nom_fr><alim_nom_eng missing=" " />
      <alim_grp_code> 03 </alim_grp_code><alim_ssgrp_code> 0302 </alim_ssgrp_code><alim_ssssgrp_code> 000000 </alim_ssssgrp_code></ALIM>
   <ALIM><alim_code> 4 </alim_code><alim_nom_fr> P&#xE2;tes s&#xE8;ches </alim_nom_fr><alim_nom_eng> Pasta, dry </alim_nom_eng>
      <alim_grp_code> 03 </alim_grp_code><alim_ssgrp_code> 0301 </alim_ssgrp_code><alim_ssssgrp_code> 000000 </alim_ssssgrp_code></ALIM>
</TABLE>''';

const _groups = '''<TABLE>
   <ALIM_GRP><alim_grp_code> 02 </alim_grp_code><alim_grp_nom_fr> fruits </alim_grp_nom_fr><alim_grp_nom_eng> fruits </alim_grp_nom_eng>
      <alim_ssgrp_code> 0201 </alim_ssgrp_code><alim_ssgrp_nom_fr> légumes </alim_ssgrp_nom_fr><alim_ssgrp_nom_eng> vegetables </alim_ssgrp_nom_eng>
      <alim_ssssgrp_code> 000000 </alim_ssssgrp_code><alim_ssssgrp_nom_fr> - </alim_ssssgrp_nom_fr><alim_ssssgrp_nom_eng> - </alim_ssssgrp_nom_eng></ALIM_GRP>
   <ALIM_GRP><alim_grp_code> 03 </alim_grp_code><alim_grp_nom_fr> g03 </alim_grp_nom_fr><alim_grp_nom_eng> g03 </alim_grp_nom_eng>
      <alim_ssgrp_code> 0301 </alim_ssgrp_code><alim_ssgrp_nom_fr> pasta </alim_ssgrp_nom_fr><alim_ssgrp_nom_eng> pasta </alim_ssgrp_nom_eng>
      <alim_ssssgrp_code> 000000 </alim_ssssgrp_code><alim_ssssgrp_nom_fr> - </alim_ssssgrp_nom_fr><alim_ssssgrp_nom_eng> - </alim_ssssgrp_nom_eng></ALIM_GRP>
   <ALIM_GRP><alim_grp_code> 03 </alim_grp_code><alim_grp_nom_fr> g03 </alim_grp_nom_fr><alim_grp_nom_eng> g03 </alim_grp_nom_eng>
      <alim_ssgrp_code> 0302 </alim_ssgrp_code><alim_ssgrp_nom_fr> breads </alim_ssgrp_nom_fr><alim_ssgrp_nom_eng> breads </alim_ssgrp_nom_eng>
      <alim_ssssgrp_code> 000000 </alim_ssssgrp_code><alim_ssssgrp_nom_fr> - </alim_ssssgrp_nom_fr><alim_ssssgrp_nom_eng> - </alim_ssssgrp_nom_eng></ALIM_GRP>
   <ALIM_GRP><alim_grp_code> 05 </alim_grp_code><alim_grp_nom_fr> g05 </alim_grp_nom_fr><alim_grp_nom_eng> g05 </alim_grp_nom_eng>
      <alim_ssgrp_code> 0501 </alim_ssgrp_code><alim_ssgrp_nom_fr> milk </alim_ssgrp_nom_fr><alim_ssgrp_nom_eng> milk </alim_ssgrp_nom_eng>
      <alim_ssssgrp_code> 000000 </alim_ssssgrp_code><alim_ssssgrp_nom_fr> - </alim_ssssgrp_nom_fr><alim_ssssgrp_nom_eng> - </alim_ssssgrp_nom_eng></ALIM_GRP>
</TABLE>''';

const _const = '''<TABLE>
   <CONST><const_code> 328 </const_code><const_nom_fr> Energie </const_nom_fr><const_nom_eng> Energy </const_nom_eng></CONST>
   <CONST><const_code> 10530 </const_code><const_nom_fr> Iode </const_nom_fr><const_nom_eng> Iodine </const_nom_eng></CONST>
   <CONST><const_code> 52100 </const_code><const_nom_fr> Vit D </const_nom_fr><const_nom_eng> Vitamin D </const_nom_eng></CONST>
   <CONST><const_code> 54101 </const_code><const_nom_fr> Vit K1 </const_nom_fr><const_nom_eng> Vitamin K1 </const_nom_eng></CONST>
   <CONST><const_code> 56700 </const_code><const_nom_fr> Folates </const_nom_fr><const_nom_eng> Folate </const_nom_eng></CONST>
   <CONST><const_code> 56704 </const_code><const_nom_fr> Folates intr </const_nom_fr><const_nom_eng> Intrinsic </const_nom_eng></CONST>
   <CONST><const_code> 56708 </const_code><const_nom_fr> Acide folique </const_nom_fr><const_nom_eng> Folic acid </const_nom_eng></CONST>
</TABLE>''';

String _compo(List<(int, int, String, String?)> rows) {
  final b = StringBuffer('<TABLE>\n');
  for (final (food, c, value, conf) in rows) {
    b.write('<COMPO><alim_code> $food </alim_code><const_code> $c </const_code><teneur> $value </teneur>');
    b.write('<min missing=" " /><max missing=" " />');
    b.write(conf == null ? '<code_confiance missing=" " />' : '<code_confiance> $conf </code_confiance>');
    b.write('<source_code> 1 </source_code></COMPO>\n');
  }
  return '$b</TABLE>';
}

final _compoRows = [
  (1, 328, '19,3', 'A'),
  (1, 10530, '&lt; 20', 'B'),
  (1, 52100, '-', null), // missing: USDA pair may fill
  (1, 54101, '-', null), // missing: USDA pair may fill
  (1, 56700, '-', null),
  (1, 56704, '22', 'C'), // folate from intrinsic, no folic acid
  (1, 56708, '&lt; 1', 'C'),
  (2, 328, '64', 'A'),
  (2, 10530, '-', null), // guarded: iodine in dairy
  (2, 52100, '-', null), // guarded: vitamin D in milk
  (2, 54101, 'traces', 'D'),
  (3, 328, '250', 'A'),
  (3, 56700, '-', null), // guarded: folate in grain products
  (3, 56704, '-', null),
  (4, 328, '350', 'A'),
  (4, 56704, '18', 'A'),
  (4, 56708, '100', 'A'), // fortified: total = 118
];

const _nutrientsYaml = '''
nutrients:
  - {id: energy_kcal, unit: kcal, ciqual: 328, usda: null, usda_reason: different factors}
  - {id: iodine_ug, unit: µg, ciqual: 10530, usda: {id: 1100, unit: UG}}
  - {id: vit_d_ug, unit: µg, ciqual: 52100, usda: {id: 1114, unit: UG}}
  - {id: vit_k1_ug, unit: µg, ciqual: 54101, usda: {id: 1185, unit: UG}}
  - id: folate_ug
    unit: µg
    ciqual: 56700
    ciqual_alternative: {intrinsic: 56704, added: 56708}
    usda: {id: 1177, unit: UG}
''';

const _sourcesYaml = '''
ciqual: {name: CIQUAL, licence: Etalab 2.0, url: https://doi.org/10.57745/RDMHWY, citation_required: Anses 2025, usable: true}
usda: {name: USDA, licence: CC0 1.0, url: https://fdc.nal.usda.gov/, usable: true}
fineli: {name: Fineli, licence: null, url: https://fineli.fi/, usable: false}
''';

String _fillYaml({String pairs = _pairs, String order = '[ciqual, fineli, usda]'}) =>
    '''
order: $order
guard:
  - {id: vit_d_milk, nutrients: [vit_d_ug], sources: [fineli, usda], ciqual_groups: ['0501'], reason: fortified}
  - {id: iodine_dairy, nutrients: [iodine_ug], sources: [fineli, usda], ciqual_groups: ['05', '0302'], reason: feed}
  - {id: folate_grain, nutrients: [folate_ug], sources: [usda], ciqual_groups: ['03'], reason: folic acid}
usda_fortified_grain:
  categories: [20]
  description_patterns: ['(?<!un)enriched', '(?<!not |un)fortified']
usda_pairs:
$pairs
usda_no_pair:
  - {ciqual: 3, reason: US bread is enriched.}
''';

const _pairs = '''
  - {ciqual: 1, ciqual_name: 'Tomato, raw', usda: 100, usda_name: 'Tomatoes, raw', reason: same, reviewer: test}
  - {ciqual: 2, ciqual_name: 'Milk, whole', usda: 200, usda_name: 'Milk, whole, with added vitamin D', reason: test guard, reviewer: test}
''';

const _commonYaml = '''
foods:
  - {ciqual: 1, name: "Tomato, raw"}
  - {ciqual: 2, name: "Milk, whole"}
''';

const _usdaFood = '''"fdc_id","data_type","description","food_category_id","publication_date"
"100","sr_legacy_food","Tomatoes, raw","11","2019-04-01"
"200","sr_legacy_food","Milk, whole, with added vitamin D","1","2019-04-01"
"300","sr_legacy_food","Pasta, dry, enriched","20","2019-04-01"
"301","sr_legacy_food","Pasta, dry, unenriched","20","2019-04-01"
"400","sample_food","Tomatoes, raw, sample","11","2019-04-01"
''';

const _usdaNutrient = '''"id","name","unit_name","nutrient_nbr","rank"
"1100","Iodine, I","UG","314","6150.0"
"1114","Vitamin D (D2 + D3)","UG","328","8700.0"
"1185","Vitamin K (phylloquinone)","UG","430","8800.0"
"1177","Folate, total","UG","417","6900.0"
''';

const _usdaFoodNutrient = '''"id","fdc_id","nutrient_id","amount","data_points","derivation_id","min","max","median","footnote","min_year_acquired"
"1","100","1114","0","1","1","","","","",""
"2","100","1185","7.9","1","1","","","","",""
"3","100","1100","3","1","1","","","","",""
"4","200","1114","1.3","1","1","","","","",""
"5","200","1100","38","1","1","","","","",""
"6","200","1185","0.3","1","1","","","","",""
"7","300","1177","237","1","1","","","","",""
''';

CiqualData _ciqual() => parseCiqual(alimXml: _alim, groupXml: _groups, compoXml: _compo(_compoRows), constXml: _const);

UsdaData _usda() => parseUsda(
  [const UsdaDataset(foodCsv: _usdaFood, foodNutrientCsv: _usdaFoodNutrient, nutrientCsv: _usdaNutrient)],
  wantedIds: {100, 200, 300, 301},
);

FoodKnowledge _knowledge({String pairs = _pairs, String sources = _sourcesYaml, String common = _commonYaml}) =>
    parseKnowledge(
      nutrientsYaml: _nutrientsYaml,
      fillYaml: _fillYaml(pairs: pairs),
      sourcesYaml: sources,
      commonFoodsYaml: common,
    );

BuildResult _build({String pairs = _pairs, String sources = _sourcesYaml}) => buildFoods(
  ciqual: _ciqual(),
  usda: _usda(),
  knowledge: _knowledge(pairs: pairs, sources: sources),
);

Map<String, Cell> _cells(BuildResult r, int code) => r.foods.firstWhere((f) => f.food.code == code).cells;

void main() {
  group('CIQUAL values', () {
    test('numbers with decimal commas, traces and "< x" are distinct; "-" is missing', () {
      expect(parseCiqualValue('59,7')!.value, 59.7);
      expect(parseCiqualValue(' 59,7 ', confidence: ' A ')!.confidence, 'A');
      final trace = parseCiqualValue('traces')!;
      expect(trace.kind, CellKind.trace);
      expect(trace.value, isNull);
      final less = parseCiqualValue('< 0,5')!;
      expect(less.kind, CellKind.lessThan);
      expect(less.value, 0.5);
      expect(parseCiqualValue('0')!.kind, CellKind.value);
      expect(parseCiqualValue('0')!.value, 0);
      expect(parseCiqualValue('-'), isNull);
      expect(parseCiqualValue(null), isNull);
      expect(() => parseCiqualValue('abc'), throwsA(isA<FoodBuildError>()));
    });

    test('rounds to at most 3 significant digits', () {
      expect(roundValue(59.74), 59.7);
      expect(roundValue(0.012345), 0.0123);
      expect(roundValue(1140.4), 1140);
      expect(roundValue(274), 274);
      expect(roundValue(0), 0);
      expect(roundValue(3.0), 3);
    });

    test('reads the XML: BOM, entities, missing fields', () {
      final c = _ciqual();
      expect(c.foods.length, 4);
      expect(c.foods[3]!.nameEn, isNull);
      expect(c.foods[4]!.nameFr, 'Pâtes sèches');
      expect(c.foods[2]!.subgroup, '0501');
      expect(c.groups['0201']!.en, 'vegetables');
      expect(c.groups.containsKey('000000'), isFalse);
    });

    test('CSV with quoted commas and doubled quotes', () {
      final rows = parseCsv('"a","b, c","say ""hi"""\n"1","2","3"\n');
      expect(rows, [
        ['a', 'b, c', 'say "hi"'],
        ['1', '2', '3'],
      ]);
    });
  });

  group('build', () {
    test('CIQUAL is the base and keeps its confidence; folate falls back to intrinsic + folic acid', () {
      final r = _build();
      final tomato = _cells(r, 1);
      expect(tomato['energy_kcal']!.value, 19.3);
      expect(tomato['energy_kcal']!.confidence, 'A');
      expect(tomato['iodine_ug']!.kind, CellKind.lessThan);
      expect(tomato['iodine_ug']!.source, 'ciqual');
      expect(tomato['folate_ug']!.value, 22); // folic acid "< 1" counts as none added
      expect(_cells(r, 4)['folate_ug']!.value, 118); // fortified: intrinsic + folic acid
    });

    test('a reviewed pair fills only empty cells, with the USDA source on each value', () {
      final tomato = _cells(_build(), 1);
      expect(tomato['vit_d_ug']!.value, 0);
      expect(tomato['vit_d_ug']!.source, 'usda:100');
      expect(tomato['vit_k1_ug']!.value, 7.9);
      expect(tomato['vit_k1_ug']!.source, 'usda:100');
      // CIQUAL's own "< 20" is not replaced by USDA's 3.
      expect(tomato['iodine_ug']!.source, 'ciqual');
    });

    test('the guard keeps foreign values out of fortification-dependent cells and flags them', () {
      final r = _build();
      final milk = r.foods.firstWhere((f) => f.food.code == 2);
      expect(milk.cells.containsKey('vit_d_ug'), isFalse); // USDA milk has 1.3 (US fortification): refused
      expect(milk.cells.containsKey('iodine_ug'), isFalse); // USDA milk has 38: refused
      expect(milk.guarded.keys, containsAll(['vit_d_ug', 'iodine_ug']));
      expect(milk.cells['vit_k1_ug']!.kind, CellKind.trace); // CIQUAL traces stay, not USDA 0.3
      final bread = r.foods.firstWhere((f) => f.food.code == 3);
      expect(bread.guarded['folate_ug'], {'folate_grain'});
      final gd = (r.json['foods'] as List).cast<Map>().firstWhere((f) => f['c'] == 2)['gd'];
      expect(gd, ['iodine_ug', 'vit_d_ug']);
    });

    test('no pair, no fill: nothing is matched by name', () {
      // Without pairs, the tomato's gaps stay empty although USDA has "Tomatoes, raw".
      final r = _build(pairs: '  []');
      expect(_cells(r, 1).containsKey('vit_k1_ug'), isFalse);
      expect(_cells(r, 1).containsKey('vit_d_ug'), isFalse);
    });

    test('a pair whose names do not match the sources exactly fails the build', () {
      expect(
        () => _build(
          pairs:
              "  - {ciqual: 1, ciqual_name: 'Tomato', usda: 100, usda_name: 'Tomatoes, raw', reason: x, reviewer: t}",
        ),
        throwsA(isA<FoodBuildError>()),
      );
      expect(
        () => _build(
          pairs:
              "  - {ciqual: 1, ciqual_name: 'Tomato, raw', usda: 100, usda_name: 'Tomatoes', reason: x, reviewer: t}",
        ),
        throwsA(isA<FoodBuildError>()),
      );
      // A sample (not an SR Legacy or Foundation food) cannot be paired.
      expect(
        () => _build(
          pairs: "  - {ciqual: 1, ciqual_name: 'Tomato, raw', usda: 400, usda_name: 'Tomatoes, raw, sample', reason: x, reviewer: t}",
        ),
        throwsA(isA<FoodBuildError>()),
      );
    });

    test('a pair with a fortified US grain product fails the build; the unenriched one is allowed', () {
      expect(
        () => _build(
          pairs: "  - {ciqual: 4, ciqual_name: 'Pasta, dry', usda: 300, usda_name: 'Pasta, dry, enriched', reason: x, reviewer: t}",
        ),
        throwsA(isA<FoodBuildError>()),
      );
      final r = _build(
        pairs: "  - {ciqual: 4, ciqual_name: 'Pasta, dry', usda: 301, usda_name: 'Pasta, dry, unenriched', reason: x, reviewer: t}",
      );
      expect(r.warnings, contains(contains('fills nothing')));
    });

    test('a pair can skip nutrients, with a reason', () {
      final r = _build(
        pairs:
            "  - {ciqual: 1, ciqual_name: 'Tomato, raw', usda: 100, usda_name: 'Tomatoes, raw', reason: x, reviewer: t, "
            'skip: [vit_k1_ug], skip_reason: test}',
      );
      expect(_cells(r, 1).containsKey('vit_k1_ug'), isFalse);
      expect(_cells(r, 1)['vit_d_ug']!.source, 'usda:100');
      expect(
        () => _build(
          pairs: "  - {ciqual: 1, ciqual_name: 'Tomato, raw', usda: 100, usda_name: 'Tomatoes, raw', reason: x, reviewer: t, skip: [vit_k1_ug]}",
        ),
        throwsA(isA<FoodBuildError>()),
      );
    });

    test('one pair per food', () {
      expect(
        () => _build(
          pairs:
              "  - {ciqual: 1, ciqual_name: 'Tomato, raw', usda: 100, usda_name: 'Tomatoes, raw', reason: x, reviewer: t}\n"
              "  - {ciqual: 1, ciqual_name: 'Tomato, raw', usda: 100, usda_name: 'Tomatoes, raw', reason: x, reviewer: t}",
        ),
        throwsA(isA<FoodBuildError>()),
      );
    });

    test('Fineli stays out while its licence gate is closed; a usable source without a loader fails', () {
      final r = _build();
      expect(r.warnings, contains(contains('"fineli" skipped')));
      expect((r.json['sources'] as Map).keys, ['ciqual', 'usda']);
      final open = _sourcesYaml.replaceFirst(
        'fineli: {name: Fineli, licence: null, url: https://fineli.fi/, usable: false}',
        'fineli: {name: Fineli, licence: CC BY 4.0, url: https://fineli.fi/, usable: true}',
      );
      expect(() => _build(sources: open), throwsA(isA<FoodBuildError>()));
      final noRecord = _sourcesYaml.replaceFirst(
        'licence: null, url: https://fineli.fi/, usable: false',
        'usable: true',
      );
      expect(() => _build(sources: noRecord), throwsA(isA<FoodBuildError>()));
    });

    test('USDA off: no foreign value anywhere', () {
      final off = _sourcesYaml.replaceFirst('url: https://fdc.nal.usda.gov/, usable: true', 'url: x, usable: false');
      final r = buildFoods(
        ciqual: _ciqual(),
        usda: null,
        knowledge: _knowledge(sources: off),
      );
      expect(r.foods.expand((f) => f.cells.values).every((c) => c.source == 'ciqual'), isTrue);
    });

    test('common foods must name the CIQUAL food exactly', () {
      expect(
        () => buildFoods(
          ciqual: _ciqual(),
          usda: _usda(),
          knowledge: _knowledge(common: 'foods: [{ciqual: 1, name: Tomato}]'),
        ),
        throwsA(isA<FoodBuildError>()),
      );
    });

    test('JSON: markers, sources, nulls; the report counts gaps per nutrient', () {
      final r = _build();
      final foods = (r.json['foods'] as List).cast<Map<String, Object?>>();
      final tomato = foods.firstWhere((f) => f['c'] == 1);
      expect(tomato['v'], [19.3, '<20', 0, 7.9, 22]);
      expect(tomato['q'], 'AB--C');
      expect(tomato['s'], {'vit_d_ug': 'usda:100', 'vit_k1_ug': 'usda:100'});
      final milk = foods.firstWhere((f) => f['c'] == 2);
      expect(milk['v'], [64, null, null, 'tr', null]);
      expect(r.jsonText, endsWith('}\n'));
      expect(r.report, contains('| `vit_k1_ug` | µg | 0 | 1 | 0 | 3 | 1 | 0 | 2 |'));
      expect(r.report, contains('| 1 Tomato, raw | 100 Tomatoes, raw | vit_d_ug, vit_k1_ug |'));
      // The same inputs always give the same bytes.
      expect(_build().jsonText, r.jsonText);
    });
  });

  group('knowledge rules that would otherwise fail silently', () {
    FoodKnowledge knowledgeWith({String? fill, String? nutrients}) => parseKnowledge(
      nutrientsYaml: nutrients ?? _nutrientsYaml,
      fillYaml: fill ?? _fillYaml(),
      sourcesYaml: _sourcesYaml,
      commonFoodsYaml: _commonYaml,
    );

    test('a guard naming an unknown source fails (a typo would switch the guard off)', () {
      final typo = _fillYaml().replaceFirst(
        '{id: vit_d_milk, nutrients: [vit_d_ug], sources: [fineli, usda]',
        '{id: vit_d_milk, nutrients: [vit_d_ug], sources: [fineli, usdaa]',
      );
      expect(() => knowledgeWith(fill: typo), throwsA(isA<FoodBuildError>()));
    });

    test('a guard with a group code that can never match fails', () {
      final sixDigits = _fillYaml().replaceFirst("ciqual_groups: ['0501']", "ciqual_groups: ['050101']");
      expect(() => knowledgeWith(fill: sixDigits), throwsA(isA<FoodBuildError>()));
      final empty = _fillYaml().replaceFirst("ciqual_groups: ['0501']", 'ciqual_groups: []');
      expect(() => knowledgeWith(fill: empty), throwsA(isA<FoodBuildError>()));
      // Well-formed but absent from CIQUAL: caught when building against the data.
      final unknown = _fillYaml().replaceFirst("ciqual_groups: ['0501']", "ciqual_groups: ['0599']");
      expect(
        () => buildFoods(
          ciqual: _ciqual(),
          usda: _usda(),
          knowledge: knowledgeWith(fill: unknown),
        ),
        throwsA(isA<FoodBuildError>().having((e) => e.message, 'message', contains('0599'))),
      );
    });

    test('a USDA unit on another scale than the nutrient fails (values are copied without conversion)', () {
      final mg = _nutrientsYaml.replaceFirst('usda: {id: 1114, unit: UG}', 'usda: {id: 1114, unit: MG}');
      expect(() => knowledgeWith(nutrients: mg), throwsA(isA<FoodBuildError>()));
      final iu = _nutrientsYaml.replaceFirst('usda: {id: 1114, unit: UG}', 'usda: {id: 1114, unit: IU}');
      expect(() => knowledgeWith(nutrients: iu), throwsA(isA<FoodBuildError>()));
    });

    test('the Fineli gate opens only on a dated, signed licence record read on fineli.fi or thl.fi (0006)', () {
      String fineli(String record) => _sourcesYaml.replaceFirst(
        'fineli: {name: Fineli, licence: null, url: https://fineli.fi/, usable: false}',
        'fineli: {name: Fineli, url: https://fineli.fi/, usable: true, $record}',
      );
      FoodKnowledge parse(String record) => parseKnowledge(
        nutrientsYaml: _nutrientsYaml,
        fillYaml: _fillYaml(),
        sourcesYaml: fineli(record),
        commonFoodsYaml: _commonYaml,
      );
      const read = "on: '2027-01-05', where: https://fineli.fi/fineli/en/ohje/19, by: Daniel, quote: 'CC BY 4.0'";
      final ok = parse('licence: CC BY 4.0, licence_read: {$read}');
      expect(ok.sources['fineli']!.usable, isTrue);
      final refused = {
        'flag and licence only': 'licence: CC BY 4.0',
        'third-party page': 'licence: CC BY 4.0, licence_read: {${read.replaceFirst('fineli.fi', 'helsinki.fi')}}',
        'look-alike host':
            'licence: CC BY 4.0, licence_read: {${read.replaceFirst('fineli.fi', 'fineli.fi.example.com')}}',
        'no reader': 'licence: CC BY 4.0, licence_read: {${read.replaceFirst('by: Daniel', "by: ''")}}',
        'no date': 'licence: CC BY 4.0, licence_read: {${read.replaceFirst("on: '2027-01-05'", 'on: soon')}}',
        'no quote': 'licence: CC BY 4.0, licence_read: {${read.replaceFirst(", quote: 'CC BY 4.0'", '')}}',
        'share-alike': 'licence: CC BY-SA 4.0, licence_read: {$read}',
        'non-commercial': 'licence: CC BY-NC 4.0, licence_read: {$read}',
      };
      for (final MapEntry(key: why, value: record) in refused.entries) {
        expect(() => parse(record), throwsA(isA<FoodBuildError>()), reason: why);
      }
    });

    test('the real knowledge files pass these rules', () {
      final k = parseKnowledge(
        nutrientsYaml: File('../../knowledge/food/nutrients.yaml').readAsStringSync(),
        fillYaml: File('../../knowledge/food/fill.yaml').readAsStringSync(),
        sourcesYaml: File('../../knowledge/food/sources.yaml').readAsStringSync(),
        commonFoodsYaml: File('../../knowledge/food/common-foods.yaml').readAsStringSync(),
      );
      expect(k.sources['fineli']!.usable, isFalse, reason: 'Fineli licence gate is closed');
      expect(k.guards.expand((g) => g.sources), isNot(contains('ciqual')));
      // 0006: USDA never fills folate in grain products.
      final folate = k.guards.where((g) => g.nutrients.contains('folate_ug') && g.sources.contains('usda'));
      expect(folate.expand((g) => g.groups), contains('03'));
    });
  });
}
