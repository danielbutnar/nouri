/// The logic behind `tool/build_foods.dart`: CIQUAL 2025 XML and USDA FoodData
/// Central CSV in, Nouri's food table (`foods.json`) and its gap report out.
///
/// Every rule comes from `knowledge/food/` (decision 0006, 0004): the nutrient
/// list, the fill order, the fortification guard and the reviewed pairs. No
/// food is ever matched by name: a gap is filled only through a reviewed pair.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:xml/xml_events.dart';
import 'package:yaml/yaml.dart';

/// Thrown when the inputs or the knowledge files break a rule. The build stops.
class FoodBuildError implements Exception {
  FoodBuildError(this.message);
  final String message;
  @override
  String toString() => 'FoodBuildError: $message';
}

// ---------------------------------------------------------------------------
// Cells

/// How a value is given.
enum CellKind {
  /// A number.
  value,

  /// CIQUAL "traces": present, too little to measure. Never 0, never a guess.
  trace,

  /// CIQUAL "< x": below the limit x. Kept with its bound.
  lessThan,
}

/// One nutrient value for one food, per 100 g.
class Cell {
  const Cell(this.kind, this.value, {this.source = 'ciqual', this.confidence});

  final CellKind kind;

  /// The number for [CellKind.value], the bound for [CellKind.lessThan], null for traces.
  final double? value;

  /// `ciqual` or `usda:<fdc_id>`.
  final String source;

  /// CIQUAL confidence code (A best .. D), when given.
  final String? confidence;
}

/// Parses a CIQUAL `teneur` text. Returns null for a missing value (`-` or empty).
Cell? parseCiqualValue(String? text, {String? confidence}) {
  final t = (text ?? '').trim();
  if (t.isEmpty || t == '-') return null;
  final conf = (confidence == null || confidence.trim().isEmpty) ? null : confidence.trim();
  if (t.toLowerCase() == 'traces') return Cell(CellKind.trace, null, confidence: conf);
  if (t.startsWith('<')) {
    return Cell(CellKind.lessThan, _parseNumber(t.substring(1)), confidence: conf);
  }
  return Cell(CellKind.value, _parseNumber(t), confidence: conf);
}

double _parseNumber(String text) {
  final t = text.trim().replaceAll(',', '.');
  final v = double.tryParse(t);
  if (v == null) throw FoodBuildError('Not a number: "$text"');
  if (v < 0) throw FoodBuildError('Negative value: "$text"');
  return v;
}

/// Rounds to at most 3 significant digits (whole numbers from 1000 up), so
/// the asset stays small. CIQUAL publishes about 3 significant digits.
num roundValue(double v) {
  if (v == 0) return 0;
  if (v.abs() >= 1000) return v.round();
  final digits = 3 - 1 - (math.log(v.abs()) / math.ln10).floor();
  final factor = math.pow(10, digits).toDouble();
  final r = (v * factor).round() / factor;
  final asString = r.toStringAsFixed(math.max(digits, 0));
  final parsed = double.parse(asString);
  return parsed == parsed.roundToDouble() ? parsed.round() : parsed;
}

// ---------------------------------------------------------------------------
// CIQUAL

class CiqualFood {
  CiqualFood({
    required this.code,
    required this.nameFr,
    required this.nameEn,
    required this.group,
    required this.subgroup,
    required this.subsubgroup,
  });

  final int code;
  final String nameFr;
  final String? nameEn;
  final String group;
  final String subgroup;
  final String subsubgroup;

  /// const_code -> cell. Missing values are absent.
  final Map<int, Cell> cells = {};
}

class GroupName {
  const GroupName(this.fr, this.en);
  final String fr;
  final String en;
}

class CiqualData {
  CiqualData({required this.foods, required this.constituents, required this.groups});

  final Map<int, CiqualFood> foods;

  /// const_code -> English name.
  final Map<int, String> constituents;

  /// Group code (2, 4 or 6 digits) -> names.
  final Map<String, GroupName> groups;
}

/// Reads the records of a CIQUAL XML table: one map per [recordTag] element,
/// field name -> trimmed text, or null when the field is empty or marked missing.
List<Map<String, String?>> readCiqualRecords(String xml, String recordTag) {
  final text = xml.startsWith('\uFEFF') ? xml.substring(1) : xml;
  final records = <Map<String, String?>>[];
  Map<String, String?>? record;
  String? field;
  final buffer = StringBuffer();
  for (final event in parseEvents(text)) {
    if (event is XmlStartElementEvent) {
      if (event.name == recordTag) {
        record = {};
      } else if (record != null) {
        if (event.isSelfClosing) {
          record[event.name] = null;
        } else {
          field = event.name;
          buffer.clear();
        }
      }
    } else if (event is XmlTextEvent || event is XmlCDATAEvent) {
      if (field != null) buffer.write(event is XmlTextEvent ? event.value : (event as XmlCDATAEvent).value);
    } else if (event is XmlEndElementEvent) {
      if (event.name == recordTag) {
        if (record != null) records.add(record);
        record = null;
      } else if (record != null && event.name == field) {
        final value = buffer.toString().trim();
        record[field!] = value.isEmpty ? null : value;
        field = null;
      }
    }
  }
  return records;
}

CiqualData parseCiqual({
  required String alimXml,
  required String groupXml,
  required String compoXml,
  required String constXml,
}) {
  final foods = <int, CiqualFood>{};
  for (final r in readCiqualRecords(alimXml, 'ALIM')) {
    final code = int.parse(r['alim_code']!);
    if (foods.containsKey(code)) throw FoodBuildError('Duplicate CIQUAL food $code');
    foods[code] = CiqualFood(
      code: code,
      nameFr: r['alim_nom_fr'] ?? (throw FoodBuildError('CIQUAL food $code has no French name')),
      nameEn: r['alim_nom_eng'],
      group: r['alim_grp_code'] ?? '',
      subgroup: r['alim_ssgrp_code'] ?? '',
      subsubgroup: r['alim_ssssgrp_code'] ?? '',
    );
  }
  final constituents = <int, String>{};
  for (final r in readCiqualRecords(constXml, 'CONST')) {
    constituents[int.parse(r['const_code']!)] = r['const_nom_eng'] ?? r['const_nom_fr'] ?? '';
  }
  final groups = <String, GroupName>{};
  void addGroup(String? code, String? fr, String? en) {
    if (code == null || code.replaceAll('0', '').isEmpty) return;
    groups[code] = GroupName(fr ?? '', en ?? '');
  }

  for (final r in readCiqualRecords(groupXml, 'ALIM_GRP')) {
    addGroup(r['alim_grp_code'], r['alim_grp_nom_fr'], r['alim_grp_nom_eng']);
    addGroup(r['alim_ssgrp_code'], r['alim_ssgrp_nom_fr'], r['alim_ssgrp_nom_eng']);
    addGroup(r['alim_ssssgrp_code'], r['alim_ssssgrp_nom_fr'], r['alim_ssssgrp_nom_eng']);
  }
  for (final r in readCiqualRecords(compoXml, 'COMPO')) {
    final food = foods[int.parse(r['alim_code']!)];
    if (food == null) throw FoodBuildError('Composition for unknown CIQUAL food ${r['alim_code']}');
    final cell = parseCiqualValue(r['teneur'], confidence: r['code_confiance']);
    if (cell != null) food.cells[int.parse(r['const_code']!)] = cell;
  }
  return CiqualData(foods: foods, constituents: constituents, groups: groups);
}

// ---------------------------------------------------------------------------
// USDA

/// Parses RFC 4180 CSV (quoted fields, doubled quotes, newlines in quotes).
List<List<String>> parseCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  var i = 0;
  final s = text.startsWith('\uFEFF') ? text.substring(1) : text;
  while (i < s.length) {
    final c = s[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < s.length && s[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(c);
      }
    } else if (c == '"') {
      inQuotes = true;
    } else if (c == ',') {
      row.add(field.toString());
      field.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < s.length && s[i + 1] == '\n') i++;
      row.add(field.toString());
      field.clear();
      rows.add(row);
      row = <String>[];
    } else {
      field.write(c);
    }
    i++;
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    rows.add(row);
  }
  return rows;
}

/// CSV rows as maps keyed by the header.
List<Map<String, String>> csvRecords(String text) {
  final rows = parseCsv(text);
  if (rows.isEmpty) return const [];
  final header = rows.first;
  return [
    for (final row in rows.skip(1))
      if (!(row.length == 1 && row.first.isEmpty))
        {for (var i = 0; i < header.length; i++) header[i]: i < row.length ? row[i] : ''},
  ];
}

class UsdaFood {
  UsdaFood({required this.fdcId, required this.dataType, required this.description, required this.categoryId});
  final int fdcId;
  final String dataType;
  final String description;
  final int? categoryId;

  /// nutrient id -> amount per 100 g.
  final Map<int, double> amounts = {};
}

class UsdaData {
  UsdaData({required this.foods, required this.nutrientUnits});
  final Map<int, UsdaFood> foods;

  /// nutrient id -> unit name (G, MG, UG, KCAL, ...).
  final Map<int, String> nutrientUnits;
}

/// One USDA FDC CSV dataset (a folder of the download).
class UsdaDataset {
  const UsdaDataset({
    required this.foodCsv,
    required this.foodNutrientCsv,
    required this.nutrientCsv,
    this.foundationFoodCsv,
  });
  final String foodCsv;
  final String foodNutrientCsv;
  final String nutrientCsv;

  /// For the Foundation download: the list of foundation food ids (the rest are samples).
  final String? foundationFoodCsv;
}

/// Data types a pair may point at. Samples and market acquisitions are not foods to use.
const usdaFoodDataTypes = {'sr_legacy_food', 'foundation_food'};

/// Loads the given datasets. Nutrient amounts are read only for [wantedIds].
UsdaData parseUsda(List<UsdaDataset> datasets, {required Set<int> wantedIds}) {
  final foods = <int, UsdaFood>{};
  final units = <int, String>{};
  for (final d in datasets) {
    for (final r in csvRecords(d.nutrientCsv)) {
      final id = int.parse(r['id']!);
      final unit = r['unit_name']!;
      final known = units[id];
      if (known != null && known != unit) throw FoodBuildError('USDA nutrient $id has units $known and $unit');
      units[id] = unit;
    }
    final foundation = d.foundationFoodCsv == null
        ? null
        : {for (final r in csvRecords(d.foundationFoodCsv!)) int.parse(r['fdc_id']!)};
    for (final r in csvRecords(d.foodCsv)) {
      final id = int.parse(r['fdc_id']!);
      final type = r['data_type']!;
      if (!usdaFoodDataTypes.contains(type)) continue;
      if (foundation != null && !foundation.contains(id)) continue;
      foods[id] = UsdaFood(
        fdcId: id,
        dataType: type,
        description: r['description']!,
        categoryId: int.tryParse(r['food_category_id'] ?? ''),
      );
    }
    for (final r in csvRecords(d.foodNutrientCsv)) {
      final id = int.parse(r['fdc_id']!);
      if (!wantedIds.contains(id)) continue;
      final food = foods[id];
      final amount = double.tryParse(r['amount'] ?? '');
      if (food == null || amount == null) continue;
      if (amount < 0) throw FoodBuildError('USDA food $id has a negative amount for nutrient ${r['nutrient_id']}');
      food.amounts[int.parse(r['nutrient_id']!)] = amount;
    }
  }
  return UsdaData(foods: foods, nutrientUnits: units);
}

// ---------------------------------------------------------------------------
// Knowledge (knowledge/food/*.yaml)

class NutrientSpec {
  const NutrientSpec({
    required this.id,
    required this.unit,
    required this.ciqual,
    this.ciqualIntrinsic,
    this.ciqualAdded,
    this.usdaId,
    this.usdaUnit,
    this.usdaReason,
  });
  final String id;
  final String unit;
  final int ciqual;
  final int? ciqualIntrinsic;
  final int? ciqualAdded;
  final int? usdaId;
  final String? usdaUnit;
  final String? usdaReason;
}

class GuardRule {
  const GuardRule({
    required this.id,
    required this.nutrients,
    required this.sources,
    required this.groups,
    required this.reason,
  });
  final String id;
  final Set<String> nutrients;
  final Set<String> sources;
  final List<String> groups;
  final String reason;

  /// Whether this rule covers [food] (by group prefix: '05' covers '0501').
  bool coversFood(CiqualFood food) => groups.any((g) => food.subgroup.startsWith(g));

  bool blocks(CiqualFood food, String nutrient, String source) =>
      sources.contains(source) && nutrients.contains(nutrient) && coversFood(food);
}

class UsdaPair {
  const UsdaPair({
    required this.ciqual,
    required this.ciqualName,
    required this.usda,
    required this.usdaName,
    required this.reason,
    required this.reviewer,
    this.skip = const {},
  });
  final int ciqual;
  final String ciqualName;
  final int usda;
  final String usdaName;
  final String reason;
  final String reviewer;
  final Set<String> skip;
}

class SourceRecord {
  const SourceRecord({required this.id, required this.usable, this.name, this.citation, this.licence, this.url});
  final String id;
  final bool usable;
  final String? name;
  final String? citation;
  final String? licence;
  final String? url;
}

class FoodKnowledge {
  const FoodKnowledge({
    required this.nutrients,
    required this.order,
    required this.guards,
    required this.fortifiedCategories,
    required this.fortifiedPatterns,
    required this.pairs,
    required this.noPair,
    required this.sources,
    required this.commonFoods,
  });
  final List<NutrientSpec> nutrients;
  final List<String> order;
  final List<GuardRule> guards;
  final Set<int> fortifiedCategories;
  final List<RegExp> fortifiedPatterns;
  final List<UsdaPair> pairs;

  /// Reviewed foods with no pair, and why.
  final Map<int, String> noPair;
  final Map<String, SourceRecord> sources;

  /// code -> CIQUAL English name, as written in common-foods.yaml.
  final Map<int, String> commonFoods;
}

/// Nouri unit -> the FoodData Central unit name with the same scale.
const _usdaUnitFor = {'g': 'G', 'mg': 'MG', 'µg': 'UG', 'kcal': 'KCAL'};

/// 0006 licence gate for Fineli: the record must be read on the Fineli/THL site
/// itself (not a third-party snippet), dated, signed and quoted, and say an
/// attribution-only licence (CC BY 4.0 or equally open). A `usable: true` flag
/// alone does not open the gate.
void _checkFineliGate(YamlMap m) {
  final read = m['licence_read'];
  if (read is! YamlMap) throw FoodBuildError('sources.yaml: fineli is usable but has no licence_read record');
  for (final key in ['on', 'where', 'by', 'quote']) {
    final v = read[key];
    if (v is! String || v.trim().isEmpty) throw FoodBuildError('sources.yaml: fineli licence_read.$key is missing');
  }
  if (DateTime.tryParse(read['on'] as String) == null) {
    throw FoodBuildError('sources.yaml: fineli licence_read.on is not a date');
  }
  final where = (read['where'] as String).toLowerCase();
  if (!RegExp(r'(^|[^a-z0-9.-])(www\.)?(fineli\.fi|thl\.fi)(?![a-z0-9.-])').hasMatch(where)) {
    throw FoodBuildError('sources.yaml: fineli licence must be read on fineli.fi or thl.fi, not "${read['where']}"');
  }
  final licence = m['licence'].toString().toUpperCase().replaceAll(RegExp(r'[\s-]+'), ' ').trim();
  if (licence != 'CC BY 4.0') {
    throw FoodBuildError('sources.yaml: fineli licence "${m['licence']}" is not CC BY 4.0; a person must review it');
  }
}

T _req<T>(Map<dynamic, dynamic> m, String key, String where) {
  final v = m[key];
  if (v is! T) throw FoodBuildError('$where: "$key" missing or not ${T.toString()}');
  return v;
}

FoodKnowledge parseKnowledge({
  required String nutrientsYaml,
  required String fillYaml,
  required String sourcesYaml,
  required String commonFoodsYaml,
}) {
  final nYaml = loadYaml(nutrientsYaml) as YamlMap;
  final nutrients = <NutrientSpec>[];
  for (final n in _req<YamlList>(nYaml, 'nutrients', 'nutrients.yaml')) {
    final m = n as YamlMap;
    final id = _req<String>(m, 'id', 'nutrients.yaml');
    final usda = m['usda'];
    final alt = m['ciqual_alternative'];
    if (usda == null && m['usda_reason'] == null) {
      throw FoodBuildError('nutrients.yaml: $id has usda: null without usda_reason');
    }
    nutrients.add(
      NutrientSpec(
        id: id,
        unit: _req<String>(m, 'unit', id),
        ciqual: _req<int>(m, 'ciqual', id),
        ciqualIntrinsic: alt is YamlMap ? _req<int>(alt, 'intrinsic', id) : null,
        ciqualAdded: alt is YamlMap ? _req<int>(alt, 'added', id) : null,
        usdaId: usda is YamlMap ? _req<int>(usda, 'id', id) : null,
        usdaUnit: usda is YamlMap ? _req<String>(usda, 'unit', id) : null,
        usdaReason: m['usda_reason'] as String?,
      ),
    );
    final last = nutrients.last;
    // USDA values are copied without conversion, so the USDA unit must be the nutrient's own unit.
    if (last.usdaUnit != null && _usdaUnitFor[last.unit] != last.usdaUnit) {
      throw FoodBuildError('nutrients.yaml: $id is in ${last.unit} but its USDA unit is ${last.usdaUnit}');
    }
  }
  final ids = nutrients.map((n) => n.id).toSet();
  if (ids.length != nutrients.length) throw FoodBuildError('nutrients.yaml: duplicate nutrient id');
  void checkNutrient(String id, String where) {
    if (!ids.contains(id)) throw FoodBuildError('$where: unknown nutrient "$id"');
  }

  final sYaml = loadYaml(sourcesYaml) as YamlMap;
  final sources = <String, SourceRecord>{};
  for (final e in sYaml.entries) {
    final m = e.value as YamlMap;
    final usable = m['usable'] == true;
    if (usable && (m['licence'] == null || m['url'] == null)) {
      throw FoodBuildError('sources.yaml: ${e.key} is usable but has no licence record');
    }
    if (usable && e.key == 'fineli') _checkFineliGate(m);
    sources[e.key as String] = SourceRecord(
      id: e.key as String,
      usable: usable,
      name: m['name'] as String?,
      citation: (m['citation_required'] ?? m['citation_suggested']) as String?,
      licence: m['licence'] as String?,
      url: m['url'] as String?,
    );
  }

  final fYaml = loadYaml(fillYaml) as YamlMap;
  final order = [for (final s in _req<YamlList>(fYaml, 'order', 'fill.yaml')) s as String];
  if (order.isEmpty || order.first != 'ciqual') throw FoodBuildError('fill.yaml: order must start with ciqual');
  for (final s in order) {
    if (!sources.containsKey(s)) throw FoodBuildError('fill.yaml: source "$s" has no record in sources.yaml');
  }
  final guards = <GuardRule>[];
  for (final g in _req<YamlList>(fYaml, 'guard', 'fill.yaml')) {
    final m = g as YamlMap;
    final id = _req<String>(m, 'id', 'guard');
    final rule = GuardRule(
      id: id,
      nutrients: {for (final n in _req<YamlList>(m, 'nutrients', id)) n as String},
      sources: {for (final s in _req<YamlList>(m, 'sources', id)) s as String},
      groups: [for (final s in _req<YamlList>(m, 'ciqual_groups', id)) s.toString()],
      reason: _req<String>(m, 'reason', id),
    );
    for (final n in rule.nutrients) {
      checkNutrient(n, 'guard $id');
    }
    if (rule.sources.contains('ciqual')) throw FoodBuildError('guard $id: CIQUAL is the base, it cannot be guarded');
    // A misspelt source would silently switch the guard off for the real one.
    for (final s in rule.sources) {
      if (!sources.containsKey(s)) throw FoodBuildError('guard $id: source "$s" has no record in sources.yaml');
    }
    if (rule.nutrients.isEmpty || rule.sources.isEmpty || rule.groups.isEmpty) {
      throw FoodBuildError('guard $id: nutrients, sources and ciqual_groups must not be empty');
    }
    for (final g in rule.groups) {
      if (!RegExp(r'^(\d{2}|\d{4})$').hasMatch(g)) {
        throw FoodBuildError('guard $id: CIQUAL group "$g" must be a 2-digit group or 4-digit sub-group code');
      }
    }
    guards.add(rule);
  }
  final fg = _req<YamlMap>(fYaml, 'usda_fortified_grain', 'fill.yaml');
  final pairs = <UsdaPair>[];
  final seen = <int>{};
  for (final p in _req<YamlList>(fYaml, 'usda_pairs', 'fill.yaml')) {
    final m = p as YamlMap;
    final code = _req<int>(m, 'ciqual', 'usda_pairs');
    if (!seen.add(code)) throw FoodBuildError('fill.yaml: CIQUAL $code has more than one USDA pair');
    final where = 'usda_pairs ciqual $code';
    final skip = {for (final s in (m['skip'] as YamlList?) ?? const []) s as String};
    for (final n in skip) {
      checkNutrient(n, where);
    }
    if (skip.isNotEmpty && m['skip_reason'] == null) throw FoodBuildError('$where: skip without skip_reason');
    pairs.add(
      UsdaPair(
        ciqual: code,
        ciqualName: _req<String>(m, 'ciqual_name', where),
        usda: _req<int>(m, 'usda', where),
        usdaName: _req<String>(m, 'usda_name', where),
        reason: _req<String>(m, 'reason', where),
        reviewer: _req<String>(m, 'reviewer', where),
        skip: skip,
      ),
    );
  }
  final noPair = <int, String>{};
  for (final p in (fYaml['usda_no_pair'] as YamlList?) ?? const []) {
    final m = p as YamlMap;
    final code = _req<int>(m, 'ciqual', 'usda_no_pair');
    if (seen.contains(code)) throw FoodBuildError('fill.yaml: CIQUAL $code is both paired and in usda_no_pair');
    noPair[code] = _req<String>(m, 'reason', 'usda_no_pair $code');
  }
  final cYaml = loadYaml(commonFoodsYaml) as YamlMap;
  final common = <int, String>{};
  for (final f in _req<YamlList>(cYaml, 'foods', 'common-foods.yaml')) {
    final m = f as YamlMap;
    final code = _req<int>(m, 'ciqual', 'common-foods.yaml');
    if (common.containsKey(code)) throw FoodBuildError('common-foods.yaml: duplicate $code');
    common[code] = _req<String>(m, 'name', 'common-foods.yaml $code');
  }
  return FoodKnowledge(
    nutrients: nutrients,
    order: order,
    guards: guards,
    fortifiedCategories: {for (final c in _req<YamlList>(fg, 'categories', 'usda_fortified_grain')) c as int},
    fortifiedPatterns: [
      for (final p in _req<YamlList>(fg, 'description_patterns', 'usda_fortified_grain'))
        RegExp(p as String, caseSensitive: false),
    ],
    pairs: pairs,
    noPair: noPair,
    sources: sources,
    commonFoods: common,
  );
}

// ---------------------------------------------------------------------------
// Build

/// A food in the output, with its final cells (nutrient id -> cell).
class BuiltFood {
  BuiltFood(this.food);
  final CiqualFood food;
  final Map<String, Cell> cells = {};

  /// Nutrient id -> guard rule ids that kept this empty cell empty.
  final Map<String, Set<String>> guarded = {};

  /// Nutrient id -> the reviewed pair's value where CIQUAL already has one
  /// (0006 point 1: the person may "pick the other available source"). Never
  /// a guarded nutrient or one the pair skips; never used by the table
  /// itself.
  final Map<String, Cell> alternatives = {};
}

class BuildResult {
  BuildResult({required this.foods, required this.json, required this.report, required this.warnings});
  final List<BuiltFood> foods;
  final Map<String, Object?> json;
  final String report;
  final List<String> warnings;

  /// The asset text: compact JSON, one food per line (diff-friendly), ending in a newline.
  String get jsonText => encodeFoodsJson(json);
}

/// Whether [food] is a fortified US grain product per the knowledge rule.
bool isFortifiedUsGrain(UsdaFood food, FoodKnowledge k) =>
    k.fortifiedCategories.contains(food.categoryId) && k.fortifiedPatterns.any((p) => p.hasMatch(food.description));

Cell? _ciqualCell(CiqualFood food, NutrientSpec n) {
  final main = food.cells[n.ciqual];
  if (main != null || n.ciqualIntrinsic == null) return main;
  final intrinsic = food.cells[n.ciqualIntrinsic!];
  if (intrinsic == null) return null;
  final added = food.cells[n.ciqualAdded!];
  final addedAmount = (added != null && added.kind == CellKind.value) ? added.value! : 0.0;
  if (addedAmount > 0 && intrinsic.kind == CellKind.value) {
    return Cell(CellKind.value, intrinsic.value! + addedAmount, confidence: intrinsic.confidence);
  }
  if (addedAmount > 0) {
    // Intrinsic is traces or "< x" but folic acid was added: the total is about the added amount.
    return Cell(CellKind.value, addedAmount, confidence: added!.confidence);
  }
  return intrinsic;
}

BuildResult buildFoods({required CiqualData ciqual, required UsdaData? usda, required FoodKnowledge knowledge}) {
  final k = knowledge;
  final warnings = <String>[];

  // Every CIQUAL code named in the knowledge exists.
  for (final n in k.nutrients) {
    for (final code in [n.ciqual, n.ciqualIntrinsic, n.ciqualAdded].whereType<int>()) {
      if (!ciqual.constituents.containsKey(code)) throw FoodBuildError('nutrients.yaml: CIQUAL const $code not found');
    }
  }
  for (final MapEntry(key: code, value: name) in k.commonFoods.entries) {
    final f = ciqual.foods[code];
    if (f == null) throw FoodBuildError('common-foods.yaml: CIQUAL food $code not found');
    if (f.nameEn != name) throw FoodBuildError('common-foods.yaml: $code is "${f.nameEn}", not "$name"');
  }
  for (final g in k.guards) {
    for (final code in g.groups) {
      if (!ciqual.groups.containsKey(code)) throw FoodBuildError('guard ${g.id}: CIQUAL group $code not found');
    }
  }
  for (final code in k.noPair.keys) {
    if (!ciqual.foods.containsKey(code)) throw FoodBuildError('usda_no_pair: CIQUAL food $code not found');
  }

  // 1. CIQUAL base.
  final built = <int, BuiltFood>{};
  for (final food in (ciqual.foods.values.toList()..sort((a, b) => a.code.compareTo(b.code)))) {
    final b = BuiltFood(food);
    for (final n in k.nutrients) {
      final cell = _ciqualCell(food, n);
      if (cell != null) b.cells[n.id] = cell;
    }
    built[food.code] = b;
  }

  // 2. Gap sources in order, each behind its licence gate.
  final pairFills = <int, List<String>>{};
  for (final source in k.order.skip(1)) {
    final record = k.sources[source]!;
    if (!record.usable) {
      warnings.add('Source "$source" skipped: no usable licence record (gate closed).');
      continue;
    }
    switch (source) {
      case 'usda':
        if (usda == null) throw FoodBuildError('USDA is in the fill order but no USDA data was given');
        _fillFromUsda(built, ciqual, usda, k, pairFills, warnings);
      default:
        throw FoodBuildError('No loader for gap source "$source". Add one before marking it usable.');
    }
  }

  // 3. Guard flags: guarded cells that are empty stay empty and are flagged.
  for (final b in built.values) {
    for (final rule in k.guards) {
      if (!rule.coversFood(b.food)) continue;
      for (final n in rule.nutrients) {
        if (!b.cells.containsKey(n)) b.guarded.putIfAbsent(n, () => {}).add(rule.id);
      }
    }
  }

  final foods = built.values.toList();
  final json = _toJson(foods, ciqual, k);
  final report = _report(foods, ciqual, usda, k, pairFills, warnings);
  return BuildResult(foods: foods, json: json, report: report, warnings: warnings);
}

void _fillFromUsda(
  Map<int, BuiltFood> built,
  CiqualData ciqual,
  UsdaData usda,
  FoodKnowledge k,
  Map<int, List<String>> pairFills,
  List<String> warnings,
) {
  for (final n in k.nutrients.where((n) => n.usdaId != null)) {
    final unit = usda.nutrientUnits[n.usdaId];
    if (unit != n.usdaUnit) {
      throw FoodBuildError('USDA nutrient ${n.usdaId} (${n.id}) has unit $unit, nutrients.yaml says ${n.usdaUnit}');
    }
  }
  for (final pair in k.pairs) {
    final b = built[pair.ciqual];
    if (b == null) throw FoodBuildError('usda_pairs: CIQUAL food ${pair.ciqual} not found');
    if (b.food.nameEn != pair.ciqualName) {
      throw FoodBuildError('usda_pairs: CIQUAL ${pair.ciqual} is "${b.food.nameEn}", not "${pair.ciqualName}"');
    }
    final u = usda.foods[pair.usda];
    if (u == null) throw FoodBuildError('usda_pairs: USDA food ${pair.usda} not found (SR Legacy or Foundation)');
    if (u.description != pair.usdaName) {
      throw FoodBuildError('usda_pairs: USDA ${pair.usda} is "${u.description}", not "${pair.usdaName}"');
    }
    if (isFortifiedUsGrain(u, k)) {
      throw FoodBuildError('usda_pairs: USDA ${pair.usda} "${u.description}" is a fortified US grain product');
    }
    final filled = <String>[];
    for (final n in k.nutrients) {
      if (n.usdaId == null || pair.skip.contains(n.id)) continue;
      if (k.guards.any((g) => g.blocks(b.food, n.id, 'usda'))) continue;
      final amount = u.amounts[n.usdaId];
      if (amount == null) continue;
      if (b.cells.containsKey(n.id)) {
        // CIQUAL has this one: the pair's value is only offered as the other
        // available source on the food view.
        b.alternatives[n.id] = Cell(CellKind.value, amount, source: 'usda:${pair.usda}');
        continue;
      }
      b.cells[n.id] = Cell(CellKind.value, amount, source: 'usda:${pair.usda}');
      filled.add(n.id);
    }
    pairFills[pair.ciqual] = filled;
    if (filled.isEmpty) warnings.add('Pair CIQUAL ${pair.ciqual} -> USDA ${pair.usda} fills nothing.');
  }
}

Object? _cellJson(Cell? c) {
  if (c == null) return null;
  switch (c.kind) {
    case CellKind.value:
      return roundValue(c.value!);
    case CellKind.trace:
      return 'tr';
    case CellKind.lessThan:
      return '<${roundValue(c.value!)}';
  }
}

Map<String, Object?> _toJson(List<BuiltFood> foods, CiqualData ciqual, FoodKnowledge k) {
  final usedGroups = <String>{};
  final foodsJson = <Map<String, Object?>>[];
  for (final b in foods) {
    final f = b.food;
    usedGroups.addAll([f.group, f.subgroup, f.subsubgroup]);
    final sources = <String, String>{};
    final q = StringBuffer();
    final values = <Object?>[];
    for (final n in k.nutrients) {
      final c = b.cells[n.id];
      values.add(_cellJson(c));
      q.write(c?.confidence ?? '-');
      if (c != null && c.source != 'ciqual') sources[n.id] = c.source;
    }
    foodsJson.add({
      'c': f.code,
      'fr': f.nameFr,
      'en': f.nameEn,
      'g': [f.group, f.subgroup, f.subsubgroup],
      'v': values,
      'q': q.toString(),
      if (sources.isNotEmpty) 's': sources,
      if (b.guarded.isNotEmpty)
        'gd': [
          for (final n in k.nutrients)
            if (b.guarded.containsKey(n.id)) n.id,
        ],
      if (b.alternatives.isNotEmpty)
        'a': {
          for (final n in k.nutrients)
            if (b.alternatives[n.id] case final c?) n.id: [roundValue(c.value!), c.source],
        },
    });
  }
  final groupCodes = ciqual.groups.keys.where(usedGroups.contains).toList()..sort();
  return {
    'format': 'nouri-foods/1',
    'about':
        'Per 100 g edible part. v: one value per nutrient, a number, "tr" (traces), "<x" (below x) or null (missing). '
        'q: CIQUAL confidence code per nutrient (A best .. D, - none). s: nutrient -> source where not CIQUAL. '
        'gd: empty cells kept empty by the fortification guard (0006). '
        'a: nutrient -> [value, source] from a reviewed pair where CIQUAL also has a value, offered only as the '
        'other available source on the food view (0006 point 1), never used by the table.',
    'sources': {
      for (final s in k.order)
        if (k.sources[s]!.usable)
          s: {
            'name': k.sources[s]!.name,
            'licence': k.sources[s]!.licence,
            'url': k.sources[s]!.url,
            'citation': k.sources[s]!.citation,
          },
    },
    'nutrients': [
      for (final n in k.nutrients) {'id': n.id, 'unit': n.unit},
    ],
    'groups': {
      for (final g in groupCodes) g: {'fr': ciqual.groups[g]!.fr, 'en': ciqual.groups[g]!.en},
    },
    'foods': foodsJson,
  };
}

/// Compact JSON with one food per line, so a data change shows as a small diff.
String encodeFoodsJson(Map<String, Object?> json) {
  final out = StringBuffer('{\n');
  final entries = json.entries.toList();
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    final last = i == entries.length - 1;
    if (e.key == 'foods') {
      out.write('${jsonEncode(e.key)}:[\n');
      final foods = e.value! as List;
      for (var j = 0; j < foods.length; j++) {
        out.write(jsonEncode(foods[j]));
        out.write(j == foods.length - 1 ? '\n' : ',\n');
      }
      out.write(']');
    } else {
      out.write('${jsonEncode(e.key)}:${jsonEncode(e.value)}');
    }
    out.write(last ? '\n' : ',\n');
  }
  out.write('}\n');
  return out.toString();
}

// ---------------------------------------------------------------------------
// Report (docs/data/food-gaps.md)

String _report(
  List<BuiltFood> foods,
  CiqualData ciqual,
  UsdaData? usda,
  FoodKnowledge k,
  Map<int, List<String>> pairFills,
  List<String> warnings,
) {
  final out = StringBuffer()
    ..writeln('# Food table gaps')
    ..writeln()
    ..writeln(
      'Generated by `packages/engine/tool/build_foods.dart` from CIQUAL 2025 and the rules in `knowledge/food/` '
      '(decision 0006). Do not edit by hand; rebuild instead.',
    )
    ..writeln()
    ..writeln('- Foods: ${foods.length} (all of CIQUAL 2025). Nutrients: ${k.nutrients.length}.')
    ..writeln('- Fill order: ${k.order.join(' → ')}.');
  for (final s in k.order.skip(1)) {
    final r = k.sources[s]!;
    out.writeln(
      '- ${s.toUpperCase()}: ${r.usable ? 'used, through reviewed pairs only' : 'not used, licence gate closed'}.',
    );
  }
  for (final w in warnings) {
    out.writeln('- Note: $w');
  }
  out
    ..writeln()
    ..writeln('## Per nutrient, all CIQUAL foods')
    ..writeln()
    ..writeln(
      '"Value", "traces" and "< x" are CIQUAL cells. "Missing in CIQUAL" counts foods with none of these. '
      '"Filled (USDA)" are gaps filled through a reviewed pair. "Guarded" are empty cells the fortification guard '
      'keeps empty and flags. "Still empty" is what the app shows as unknown.',
    )
    ..writeln()
    ..writeln(
      '| Nutrient | Unit | Value | Traces | < x | Missing in CIQUAL | Filled (USDA) | Guarded | Still empty | USDA fill |',
    )
    ..writeln('|---|---|---:|---:|---:|---:|---:|---:|---:|---|');
  for (final n in k.nutrients) {
    var value = 0, trace = 0, less = 0, filled = 0, guarded = 0, empty = 0;
    for (final b in foods) {
      final c = b.cells[n.id];
      if (c == null) {
        empty++;
        if (b.guarded.containsKey(n.id)) guarded++;
      } else if (c.source != 'ciqual') {
        filled++;
      } else if (c.kind == CellKind.trace) {
        trace++;
      } else if (c.kind == CellKind.lessThan) {
        less++;
      } else {
        value++;
      }
    }
    final missing = filled + empty;
    final fill = n.usdaId == null ? 'never: ${n.usdaReason}' : 'yes (FDC nutrient ${n.usdaId})';
    out.writeln('| `${n.id}` | ${n.unit} | $value | $trace | $less | $missing | $filled | $guarded | $empty | $fill |');
  }

  // Common foods.
  final common = foods.where((b) => k.commonFoods.containsKey(b.food.code)).toList();
  out
    ..writeln()
    ..writeln('## Everyday Romanian ingredients (`knowledge/food/common-foods.yaml`)')
    ..writeln()
    ..writeln(
      '${common.length} foods. For each nutrient USDA can fill, the foods still empty after the fill, and why. '
      'Nutrients USDA never fills (energy, macronutrients, water, salt, vitamin A, vitamin K2) are counted in the '
      'table above only.',
    )
    ..writeln()
    ..writeln('| Nutrient | Missing in CIQUAL | Filled (USDA) | Still empty |')
    ..writeln('|---|---:|---:|---:|');
  final fillable = k.nutrients.where((n) => n.usdaId != null).toList();
  for (final n in fillable) {
    final missing = common.where((b) => b.cells[n.id]?.source != 'ciqual').length;
    final filled = common.where((b) => (b.cells[n.id]?.source ?? 'ciqual') != 'ciqual').length;
    out.writeln('| `${n.id}` | $missing | $filled | ${missing - filled} |');
  }
  out
    ..writeln()
    ..writeln('### Common foods with a fillable nutrient still empty')
    ..writeln()
    ..writeln('| CIQUAL | Food | Still empty | Why |')
    ..writeln('|---:|---|---|---|');
  var anyLeft = false;
  for (final b in common) {
    final left = [
      for (final n in fillable)
        if (!b.cells.containsKey(n.id)) n.id,
    ];
    if (left.isEmpty) continue;
    anyLeft = true;
    final why = <String>[];
    final guardIds = {for (final n in left) ...?b.guarded[n]};
    if (guardIds.isNotEmpty) why.add('guard: ${(guardIds.toList()..sort()).join(', ')}');
    final pair = k.pairs.where((p) => p.ciqual == b.food.code).firstOrNull;
    if (pair != null) {
      final skipped = left.where(pair.skip.contains).toList();
      if (skipped.isNotEmpty) why.add('pair skips ${skipped.join(', ')}');
      final noValue = left.where((n) => !pair.skip.contains(n) && !(b.guarded[n]?.isNotEmpty ?? false)).toList();
      if (noValue.isNotEmpty) why.add('USDA ${pair.usda} has no value for ${noValue.join(', ')}');
    } else if (k.noPair.containsKey(b.food.code)) {
      why.add('no pair: ${k.noPair[b.food.code]}');
    } else {
      why.add('not reviewed yet');
    }
    out.writeln('| ${b.food.code} | ${b.food.nameEn} | ${left.join(', ')} | ${why.join('; ')} |');
  }
  if (!anyLeft) out.writeln('| | none | | |');

  out
    ..writeln()
    ..writeln('## Reviewed pairs (`knowledge/food/fill.yaml`)')
    ..writeln()
    ..writeln('| CIQUAL | USDA FDC | Filled | Reason |')
    ..writeln('|---:|---:|---|---|');
  for (final p in k.pairs) {
    final filled = pairFills[p.ciqual];
    final text = filled == null ? '(USDA not used)' : (filled.isEmpty ? 'nothing' : filled.join(', '));
    out.writeln('| ${p.ciqual} ${p.ciqualName} | ${p.usda} ${p.usdaName} | $text | ${p.reason} |');
  }
  out
    ..writeln()
    ..writeln('## Fortification and feed guard')
    ..writeln()
    ..writeln('| Rule | Nutrients | Sources | CIQUAL groups | Empty cells flagged | Reason |')
    ..writeln('|---|---|---|---|---:|---|');
  for (final g in k.guards) {
    final flagged = foods.fold<int>(0, (sum, b) => sum + b.guarded.values.where((s) => s.contains(g.id)).length);
    out.writeln(
      '| ${g.id} | ${g.nutrients.join(', ')} | ${g.sources.join(', ')} | ${g.groups.join(', ')} | $flagged | '
      '${g.reason.replaceAll('\n', ' ').trim()} |',
    );
  }
  return out.toString();
}
