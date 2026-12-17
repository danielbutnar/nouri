/// The weekly price collector (0006 "Prices: Daniel's override"; 0013 Q8,
/// Q10): reads the Competition Council's Monitorul Prețurilor for the
/// basket of Nouri's shopping classes only, politely, and writes a private
/// price pack (`nouri-prices/1`) outside the repository. Every condition of
/// 0006 is enforced here; docs/data/prices.md lists them with the code that
/// enforces each.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:yaml/yaml.dart';

import '../../recipes/src/import_common.dart' show ImportError, refuseRepoPath;
import '../../src/recipe_build.dart';
import 'monitor_xml.dart';
import 'robots.dart';

/// The only host the collector ever contacts. Retailer websites are never
/// fetched (0006: Carrefour, Mega Image and Profi forbid copying; the
/// collector reads none of them).
const monitorHost = 'monitorulpreturilor.info';

/// The monitor's retail API.
const retailPath = '/pmonsvc/Retail';

/// The robots.txt product token.
const userAgentToken = 'NouriPriceCollector';

/// An honest, generic User-Agent: the tool and what it does, no person, no
/// e-mail, no account, and no count that goes stale.
const userAgent =
    '$userAgentToken/1.0 (weekly basket of food classes for a private, non-commercial nutrition app; '
    'at most one run a week)';

/// The shortest pause between two requests. It can only be raised.
const minIntervalSeconds = 5;

/// The most requests on one day. It can only be lowered.
const maxDailyRequests = 60;

/// Days that must pass between two real packs.
const weeklyGuardDays = 6;

/// Shelf prices older than this many days are left out.
const staleDays = 30;

const _source = 'Monitorul Prețurilor (Consiliul Concurenței)';
const _sourceUrl = 'https://monitorulpreturilor.info/';
const _categoryBatch = 8;
const _productBatch = 50;

/// The paths the collector needs; robots.txt must allow every one.
const neededPaths = [
  '$retailPath/GetRetailNetworks',
  '$retailPath/GetProductCategoriesNetwork',
  '$retailPath/GetCatalogProductsByNameNetwork',
  '$retailPath/GetUATByName',
  '$retailPath/GetStoresForProductsByUat',
];

/// The URL of a retail API [endpoint]: every parameter written out, also
/// an empty one (`csvnetworkids=`), commas in lists left as commas, as the
/// documented calls show them.
Uri monitorUri(String endpoint, Map<String, String> query) {
  final q = [
    for (final MapEntry(key: k, value: v) in query.entries)
      '${Uri.encodeQueryComponent(k)}=${Uri.encodeQueryComponent(v).replaceAll('%2C', ',')}',
  ].join('&');
  return Uri.parse('https://$monitorHost$retailPath/$endpoint${q.isEmpty ? '' : '?$q'}');
}

/// Exit codes of the command.
abstract final class CollectExit {
  static const ok = 0;
  static const usage = 2;
  static const stopped = 3;
  static const weeklyGuard = 4;
  static const robots = 5;
  static const blocked = 6;
  static const outputRefused = 7;
  static const dailyCap = 8;

  /// No monitor product matched any shopping class: no pack is written (the
  /// requests sent still take the week's run).
  static const noProducts = 9;

  /// A live run outside a durable private store on its collector machine
  /// (docs/data/private-store.md): the weekly guard's state would be lost.
  static const noDurableStore = 10;
}

/// The file at the root of a durable private store (docs/data/private-store.md),
/// written by `tool/private_store.sh init`.
const storeMarkerName = 'nouri-private-store.json';

/// The marker's format id.
const storeMarkerFormat = 'nouri-private-store/1';

/// Why a live run may not use [pricesDir], or null when it may.
///
/// The weekly guard and the daily ledger live in `prices/log/`; they only
/// protect the monitor if they outlive the machine. So a live run needs:
/// - the parent of [pricesDir] to be a durable store: it holds
///   [storeMarkerName] with this format, the private git remote it is saved
///   to and the id of its one collector machine;
/// - this machine to be that collector: [collectorIdPath] (outside the
///   store, never committed) holds the same id.
/// A throwaway development container has neither (2026-12-17: a live run
/// from one lost its guard state; review finding 3).
String? durableStoreProblem(String pricesDir, {required String collectorIdPath}) {
  final root = Directory(pricesDir).absolute.parent.path;
  final marker = File('$root/$storeMarkerName');
  const how = 'see docs/data/private-store.md';
  if (!marker.existsSync()) {
    return 'No durable private store: $root has no $storeMarkerName, so the weekly guard would not outlive this '
        'machine. Live runs happen only on the collector machine of the private store ($how).';
  }
  try {
    final json = jsonDecode(marker.readAsStringSync());
    if (json is! Map || json['format'] != storeMarkerFormat) {
      return 'The store marker ${marker.path} is not $storeMarkerFormat ($how).';
    }
    final remote = json['remote'];
    if (remote is! String || remote.trim().isEmpty) {
      return 'The store marker names no private remote the store is saved to ($how).';
    }
    final id = json['collectorId'];
    if (id is! String || id.trim().isEmpty) {
      return 'The private store names no collector machine: run tool/private_store.sh init --collector on the '
          'machine that runs the weekly collection ($how).';
    }
    final idFile = File(collectorIdPath);
    if (!idFile.existsSync() || idFile.readAsStringSync().trim() != id.trim()) {
      return 'This machine is not the private store\'s collector machine ($collectorIdPath does not hold its id), '
          'so no live run here ($how).';
    }
  } on Object catch (e) {
    return 'The store marker ${marker.path} cannot be read ($e).';
  }
  return null;
}

/// Why a run ended early.
class CollectStop implements Exception {
  CollectStop(this.exitCode, this.message);
  final int exitCode;
  final String message;
  @override
  String toString() => message;
}

/// An HTTP answer.
typedef TransportResponse = ({int status, String body});

/// How the collector reaches the network; tests and dry runs use
/// [FixtureTransport].
abstract interface class MonitorTransport {
  Future<TransportResponse> get(Uri uri, {required String userAgent});
  Future<void> close();
}

/// Whether the monitor's area [name] is the folded name [wanted]: the whole
/// name, or its place before the county ("Municipiul Bucureşti, Bucuresti"
/// is how the live monitor writes an area, seen on 2026-12-17).
bool uatMatches(String name, String wanted) {
  final folded = foldName(name);
  return folded == wanted || foldName(folded.split(',').first) == wanted;
}

/// The one area [uats] names as [asked], or null when none or several do.
/// The whole name wins over the place before the county.
MonitorUat? pickUat(List<MonitorUat> uats, String asked) {
  final wanted = foldName(asked);
  final whole = uats.where((u) => foldName(u.name) == wanted).toList();
  if (whole.length == 1) return whole.single;
  if (whole.length > 1) return null;
  final place = uats.where((u) => uatMatches(u.name, wanted)).toList();
  return place.length == 1 ? place.single : null;
}

/// The real network: dart:io with certificate verification always on.
/// [caFile] adds a PEM file of trusted certificates (for example the
/// intermediate the monitor's server leaves out of its chain); it never
/// turns verification off. The machine's own proxy settings
/// (`HTTPS_PROXY`, `NO_PROXY`) are honoured, as for any other tool; TLS still
/// runs end to end with the monitor through the proxy's tunnel.
class HttpTransport implements MonitorTransport {
  HttpTransport({String? caFile}) : _client = HttpClient(context: _context(caFile)) {
    _client
      ..connectionTimeout = const Duration(seconds: 30)
      ..findProxy = HttpClient.findProxyFromEnvironment;
  }

  static SecurityContext _context(String? caFile) {
    final context = SecurityContext(withTrustedRoots: true);
    if (caFile != null) context.setTrustedCertificates(caFile);
    return context;
  }

  final HttpClient _client;

  @override
  Future<TransportResponse> get(Uri uri, {required String userAgent}) async {
    final request = await _client.getUrl(uri);
    request
      ..followRedirects = false
      ..headers.set(HttpHeaders.userAgentHeader, userAgent)
      ..headers.set(HttpHeaders.acceptHeader, 'application/xml, text/xml, text/plain');
    final response = await request.close().timeout(const Duration(seconds: 60));
    final body = await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 60));
    return (status: response.statusCode, body: body);
  }

  @override
  Future<void> close() async => _client.close(force: true);
}

/// Answers from files written by us in the documented shape: `robots.txt`
/// for /robots.txt and `Endpoint.xml` for `/pmonsvc/Retail/Endpoint`.
/// A missing file is a 404. Never collected data.
class FixtureTransport implements MonitorTransport {
  FixtureTransport(this.dir);

  final String dir;
  final requested = <Uri>[];

  @override
  Future<TransportResponse> get(Uri uri, {required String userAgent}) async {
    requested.add(uri);
    final name = uri.path == '/robots.txt' ? 'robots.txt' : '${uri.pathSegments.last}.xml';
    final file = File('$dir/$name');
    if (!file.existsSync()) return (status: 404, body: '');
    return (status: 200, body: file.readAsStringSync());
  }

  @override
  Future<void> close() async {}
}

/// What a run is told to do.
class CollectOptions {
  CollectOptions({
    required this.repo,
    required this.pricesDir,
    required this.today,
    this.out,
    this.uat,
    this.intervalSeconds = minIntervalSeconds,
    this.dailyCap = maxDailyRequests,
    this.maxProductsPerClass = 4,
    this.force = false,
    this.fixtures = false,
    String? collectorIdPath,
    this.diagnose,
    this.diagnoseQuery = const {},
  }) : collectorIdPath = collectorIdPath ?? '${Directory(pricesDir).absolute.parent.parent.path}/collector-id';

  final String repo;
  final String pricesDir;
  final DateTime today;
  final String? out;
  final String? uat;
  final int intervalSeconds;
  final int dailyCap;
  final int maxProductsPerClass;
  final bool force;
  final bool fixtures;

  /// The file naming this machine's collector id (default: next to the
  /// private store, `~/.nouri/collector-id`; never inside the store).
  final String collectorIdPath;

  /// A diagnosis: one request to this retail endpoint (one of
  /// [neededPaths]) through every guard, its answer saved privately; no
  /// pack. Replaces ad-hoc requests by hand (review finding 14).
  final String? diagnose;

  /// The diagnosis request's query parameters.
  final Map<String, String> diagnoseQuery;

  String get todayIso => today.toIso8601String().substring(0, 10);
}

/// What a run did.
class CollectResult {
  CollectResult({required this.outPath, required this.requests, required this.priceCount, required this.notes});
  final String outPath;
  final int requests;
  final int priceCount;
  final List<String> notes;
}

/// The stop switch (`knowledge/shop/prices_stop.yaml`): `stopped: true`
/// with a reason ends every run before its first request. A missing or
/// unreadable file also stops it (fail closed).
({bool stopped, String reason}) readStopSwitch(String repo) {
  final file = File('$repo/knowledge/shop/prices_stop.yaml');
  if (!file.existsSync()) return (stopped: true, reason: 'the stop switch file ${file.path} is missing');
  try {
    final yaml = loadYaml(file.readAsStringSync());
    if (yaml is! Map || yaml['stopped'] is! bool) {
      return (stopped: true, reason: 'the stop switch file has no stopped: true/false');
    }
    return (stopped: yaml['stopped'] as bool, reason: '${yaml['reason'] ?? ''}'.trim());
  } on Object catch (e) {
    return (stopped: true, reason: 'the stop switch file cannot be read ($e)');
  }
}

/// The newest real pack in [pricesDir] (`YYYY-MM-DD.json`), or null.
DateTime? newestPackDate(String pricesDir) {
  final dir = Directory(pricesDir);
  if (!dir.existsSync()) return null;
  DateTime? newest;
  for (final f in dir.listSync().whereType<File>()) {
    final m = RegExp(r'(\d{4})-(\d{2})-(\d{2})\.json$').firstMatch(f.uri.pathSegments.last);
    if (m == null || f.uri.pathSegments.last.length != 15) continue;
    final d = DateTime.utc(int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
    if (newest == null || d.isAfter(newest)) newest = d;
  }
  return newest;
}

/// The record of the last real run that got any answer from the retail API
/// (whatever the outcome: a pack, also one written with `--out`, no product
/// matched, an unknown area, the daily cap, an error answer) or met a
/// technical block: `log/last-run.json` in the prices folder. The weekly
/// guard counts it like a pack, so neither `--out` nor a retry makes a
/// second run within the week. Only a run that failed before any API
/// answer (robots.txt unreadable, a TLS or network error) is not counted.
String lastRunPath(String pricesDir) => '$pricesDir/log/last-run.json';

/// The record that a diagnosis request was sent on [dayIso]: at most one a
/// day (`--diagnose`; written before the request, so a failed one counts).
String diagnosisMarkerPath(String pricesDir, String dayIso) => '$pricesDir/log/diagnosis-$dayIso.json';

/// The date in [lastRunPath], or null when there is none. An unreadable
/// record counts as today (fail closed).
DateTime? lastRunDate(String pricesDir, {required DateTime today}) {
  final file = File(lastRunPath(pricesDir));
  if (!file.existsSync()) return null;
  try {
    final date = (jsonDecode(file.readAsStringSync()) as Map)['date'] as String;
    final parsed = DateTime.parse(date);
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  } on Object {
    return today;
  }
}

/// Maps a monitor network to one of Nouri's chains by its name or id;
/// null for a chain Nouri does not list (Cora, Supeco, ...).
Store? storeForNetwork(String? id, String? name) {
  final text = foldName('${name ?? ''} ${id ?? ''}');
  const tokens = {
    'auchan': Store.auchan,
    'carrefour': Store.carrefour,
    'kaufland': Store.kaufland,
    'lidl': Store.lidl,
    'mega image': Store.megaImage,
    'penny': Store.penny,
    'profi': Store.profi,
    'selgros': Store.selgros,
  };
  for (final MapEntry(key: token, value: store) in tokens.entries) {
    if (text.contains(token)) return store;
  }
  return null;
}

/// Which classes a product belongs to: those whose categories hold
/// [categoryId] and whose patterns match the folded [name].
///
/// The live monitor leaves a product's category empty (first live run,
/// 2026-12-17), so a product without one counts as in any of [requested],
/// the categories of the request that returned it; its name must still
/// match the class.
List<ShopClass> classesForProduct(
  String name,
  int? categoryId,
  ShopCatalog catalog,
  Map<String, Set<int>> classCategories, {
  Set<int> requested = const {},
}) {
  final folded = foldName(name);
  final categories = categoryId != null ? {categoryId} : requested;
  return [
    for (final c in catalog.classes)
      if (c.monitor != null &&
          (classCategories[c.id]?.any(categories.contains) ?? false) &&
          c.monitor!.matchesName(folded))
        c,
  ];
}

/// Category paths ("LACTATE > LAPTE") to ids.
Map<String, int> categoryPaths(List<MonitorCategory> categories) {
  final byId = {for (final c in categories) c.id: c};
  String path(MonitorCategory c) {
    final parts = <String>[];
    MonitorCategory? at = c;
    final seen = <int>{};
    while (at != null && seen.add(at.id)) {
      parts.add(at.name.trim().toUpperCase());
      at = at.parentId == null ? null : byId[at.parentId];
    }
    return parts.reversed.join(' > ');
  }

  return {for (final c in categories) path(c): c.id};
}

/// The lower median of [values] (whole bani, no rounding).
int lowerMedian(List<int> values) {
  final sorted = [...values]..sort();
  return sorted[(sorted.length - 1) ~/ 2];
}

/// Runs one collection.
class Collector {
  Collector({
    required this.options,
    required this.transport,
    Future<void> Function(Duration)? sleep,
    DateTime Function()? now,
    void Function(String)? log,
  }) : _sleep = sleep ?? ((d) => Future<void>.delayed(d)),
       _now = now ?? DateTime.now,
       _log = log ?? ((_) {});

  final CollectOptions options;
  final MonitorTransport transport;
  final Future<void> Function(Duration) _sleep;
  final DateTime Function() _now;
  final void Function(String) _log;

  /// The pauses the rate limit asked for, in order (tests read them).
  final pauses = <Duration>[];

  /// Every URL requested, in order.
  final requested = <Uri>[];

  DateTime? _last;
  late Duration _interval;
  late RobotsRules _robots;
  int _requestsToday = 0;
  String _lastError = '';
  bool _counted = false;

  String get _ledgerPath => options.fixtures
      ? '${options.pricesDir}/dry-run/log/requests-${options.todayIso}.json'
      : '${options.pricesDir}/log/requests-${options.todayIso}.json';

  /// Runs the collection; throws [CollectStop] when a rule stops it.
  Future<CollectResult> run() async {
    // 1. Stop switch, before anything else.
    final stop = readStopSwitch(options.repo);
    if (stop.stopped) {
      throw CollectStop(CollectExit.stopped, 'Stopped by knowledge/shop/prices_stop.yaml: ${stop.reason}');
    }
    // 2. Options: limits can only be made stricter.
    if (options.intervalSeconds < minIntervalSeconds) {
      throw CollectStop(CollectExit.usage, 'The interval can only be raised: at least $minIntervalSeconds s');
    }
    if (options.dailyCap < 1 || options.dailyCap > maxDailyRequests) {
      throw CollectStop(CollectExit.usage, 'The daily cap can only be lowered: 1 to $maxDailyRequests requests');
    }
    if (options.maxProductsPerClass < 1 || options.maxProductsPerClass > 8) {
      throw CollectStop(CollectExit.usage, 'Products per class: 1 to 8');
    }
    if (options.force && !options.fixtures) {
      throw CollectStop(CollectExit.usage, '--force works only for a dry run against fixtures (--fixtures DIR)');
    }
    if (options.diagnose == null && (options.uat == null || options.uat!.trim().isEmpty)) {
      throw CollectStop(CollectExit.usage, 'Name the area with --uat (a town as the monitor lists it)');
    }
    // 3. The output stays private: never inside the repository or any git
    // working tree.
    final out =
        options.out ??
        (options.fixtures
            ? '${options.pricesDir}/dry-run/${options.todayIso}.json'
            : '${options.pricesDir}/${options.todayIso}.json');
    try {
      refuseRepoPath(out, repoRoot: options.repo);
      refuseRepoPath(options.pricesDir, repoRoot: options.repo);
    } on ImportError catch (e) {
      throw CollectStop(CollectExit.outputRefused, e.message);
    }
    // 4. Live runs only where the guard state persists: a durable private
    // store, on its collector machine.
    if (!options.fixtures) {
      final problem = durableStoreProblem(options.pricesDir, collectorIdPath: options.collectorIdPath);
      if (problem != null) throw CollectStop(CollectExit.noDurableStore, problem);
    }
    // A full day stops the run before the weekly guard is even asked.
    _requestsToday = _readLedger();
    _refuseFullDay();
    if (options.diagnose != null) return _diagnose();
    // 5. Weekly guard.
    final notes = <String>[];
    final packDate = newestPackDate(options.pricesDir);
    final runDate = lastRunDate(options.pricesDir, today: options.today);
    final last = packDate == null || (runDate != null && runDate.isAfter(packDate)) ? runDate : packDate;
    if (last != null) {
      final age = options.today.difference(last).inDays;
      if (age < weeklyGuardDays) {
        if (!(options.force && options.fixtures)) {
          throw CollectStop(
            CollectExit.weeklyGuard,
            'The last run (a pack, or any run the API answered) is from ${last.toIso8601String().substring(0, 10)} '
            '($age days ago); '
            'the collector runs at most once every $weeklyGuardDays days',
          );
        }
        notes.add('Weekly guard overridden for a dry run against fixtures (last real pack $age days old).');
      }
    }
    _interval = Duration(seconds: options.intervalSeconds);

    final catalog = ShopCatalog.fromJson(
      jsonDecode(encodeShop(buildShop(File('${options.repo}/knowledge/shop/classes.yaml').readAsStringSync()).json))
          as Map<String, dynamic>,
    );

    // 6. robots.txt first, honoured for every path.
    final robotsStatus = await _readRobots(notes);
    final robotsCheckedOn = options.todayIso;

    // 7. Chains, categories, the basket's products.
    final networks = parseNetworks((await _api('GetRetailNetworks', {})).body);
    final networkStore = {for (final n in networks) n.id: storeForNetwork(n.id, n.name)};
    final paths = categoryPaths(parseCategories((await _api('GetProductCategoriesNetwork', {})).body));
    final classCategories = <String, Set<int>>{};
    final unresolved = <String>{};
    for (final c in catalog.classes) {
      final m = c.monitor;
      if (m == null) continue;
      for (final p in m.categories) {
        final id = paths[p.trim().toUpperCase()];
        if (id == null) {
          unresolved.add(p);
        } else {
          (classCategories[c.id] ??= {}).add(id);
        }
      }
    }
    final categoryIds = {for (final s in classCategories.values) ...s}.toList()..sort();
    final products = <int, MonitorProduct>{};
    final requestedFor = <int, Set<int>>{};
    var withoutCategory = 0;
    for (var i = 0; i < categoryIds.length; i += _categoryBatch) {
      final batch = categoryIds.skip(i).take(_categoryBatch).toSet();
      final answer = await _api('GetCatalogProductsByNameNetwork', {'CSVcategids': batch.join(',')});
      for (final p in parseProducts(answer.body)) {
        if (p.name.trim().isEmpty) continue;
        if (p.categoryId == null) {
          withoutCategory++;
          products[p.id] = p;
          (requestedFor[p.id] ??= {}).addAll(batch);
        } else if (batch.contains(p.categoryId)) {
          products[p.id] = p;
        }
      }
    }
    if (withoutCategory > 0) {
      notes.add(
        '$withoutCategory products came without a category; each counts as in the categories it was asked '
        'for, and its name must match the class.',
      );
    }
    final byClass = <String, List<MonitorProduct>>{};
    final ambiguous = <String>[];
    for (final p in products.values) {
      final classes = classesForProduct(
        p.name,
        p.categoryId,
        catalog,
        classCategories,
        requested: requestedFor[p.id] ?? const {},
      );
      if (classes.length == 1) {
        (byClass[classes.single.id] ??= []).add(p);
      } else if (classes.length > 1) {
        ambiguous.add('${p.name} (${classes.map((c) => c.id).join(', ')})');
      }
    }
    final chosen = <int, ShopClass>{};
    for (final MapEntry(key: id, value: list) in byClass.entries) {
      list.sort((a, b) {
        final sa = parsePackSize(a.name) != null ? 0 : 1;
        final sb = parsePackSize(b.name) != null ? 0 : 1;
        return sa != sb ? sa.compareTo(sb) : a.id.compareTo(b.id);
      });
      for (final p in list.take(options.maxProductsPerClass)) {
        chosen[p.id] = catalog[id]!;
      }
    }

    if (chosen.isEmpty) {
      throw CollectStop(
        CollectExit.noProducts,
        'No monitor product matched any shopping class (${products.length} products read from '
        '${categoryIds.length} categories). Nothing written; the mapping or the answer\'s shape needs a look.',
      );
    }
    final unmatched = [
      for (final c in catalog.classes)
        if (c.monitor != null && !byClass.containsKey(c.id)) c.id,
    ];

    // 8. The area.
    final uats = parseUats((await _api('GetUATByName', {'uatname': options.uat ?? ''})).body);
    final uat = pickUat(uats, options.uat ?? '');
    if (uat == null) {
      final wanted = foldName(options.uat ?? '');
      final count = uats.where((u) => uatMatches(u.name, wanted)).length;
      throw CollectStop(
        CollectExit.usage,
        'The area "${options.uat}" matched $count places: '
        '${uats.take(12).map((u) => '"${u.name}"').join('; ')}. Name it exactly with --uat.',
      );
    }

    // 9. Prices for the chosen products in that area.
    final productIds = chosen.keys.toList()..sort();
    final observations = <MonitorPrice>[];
    for (var i = 0; i < productIds.length; i += _productBatch) {
      final batch = productIds.skip(i).take(_productBatch).toSet();
      final answer = await _api('GetStoresForProductsByUat', {
        'uatId': '${uat.id}',
        'csvprodids': batch.join(','),
        'csvnetworkids': '',
        'OrderBy': 'price',
      });
      observations.addAll(parseStorePrices(answer.body).where((o) => batch.contains(o.productId)));
    }

    // 10. Medians per chain and product, dated, regular prices only.
    final skipped = <String, int>{};
    void skip(String why) => skipped[why] = (skipped[why] ?? 0) + 1;
    final grouped = <(Store, int), List<MonitorPrice>>{};
    for (final o in observations) {
      final store = networkStore[o.networkId] ?? storeForNetwork(o.networkId, o.networkName);
      if (store == null) {
        skip('chain not in Nouri (${o.networkName ?? o.networkId})');
        continue;
      }
      if (o.promo) {
        skip('promotion (validity unknown, 0013 Q8)');
        continue;
      }
      if (o.date.isAfter(options.today)) {
        skip('shelf date after today');
        continue;
      }
      if (options.today.difference(o.date).inDays > staleDays) {
        skip('older than $staleDays days');
        continue;
      }
      (grouped[(store, o.productId)] ??= []).add(o);
    }
    final stores = <String, Map<String, List<Map<String, Object?>>>>{};
    var priceCount = 0;
    final keys = grouped.keys.toList()
      ..sort((a, b) => a.$1.index != b.$1.index ? a.$1.index.compareTo(b.$1.index) : a.$2.compareTo(b.$2));
    for (final key in keys) {
      final (store, productId) = key;
      final obs = grouped[key]!;
      final product = products[productId]!;
      final shopClass = chosen[productId]!;
      final units = <String, int>{};
      for (final o in obs) {
        units[o.unit] = (units[o.unit] ?? 0) + 1;
      }
      final unit =
          (units.entries.toList()
                ..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key)))
              .first
              .key;
      final size = parsePackSize(product.name, unit: unit, loosePiece: shopClass.monitor?.loose == 'piece');
      if (size == null) {
        skip('pack size not readable');
        continue;
      }
      final oldest = obs.map((o) => o.date).reduce((a, b) => a.isBefore(b) ? a : b);
      final entry = <String, Object?>{
        'product': product.name,
        'productId': productId,
        'sizeValue': size.value == size.value.roundToDouble() ? size.value.round() : size.value,
        'sizeUnit': switch (size.unit) {
          SizeUnit.g => 'g',
          SizeUnit.ml => 'ml',
          SizeUnit.piece => 'piece',
        },
        if (size.loose) 'loose': true,
        'bani': lowerMedian([for (final o in obs) o.bani]),
        'seenOn': oldest.toIso8601String().substring(0, 10),
        'stores': obs.map((o) => o.storeId).toSet().length,
      };
      ((stores[store.name] ??= {})[shopClass.id] ??= []).add(entry);
      priceCount++;
    }

    final pack = <String, Object?>{
      'format': pricePackFormat,
      if (options.fixtures) 'fixture': true,
      'source': options.fixtures ? 'FIXTURE (dry run, not real prices) in the shape of $_source' : _source,
      'sourceUrl': _sourceUrl,
      'collectedOn': options.todayIso,
      'robotsCheckedOn': robotsCheckedOn,
      'robotsAllowed': true,
      'robots': {'status': robotsStatus, 'group': _robots.group, 'crawlDelaySeconds': _robots.crawlDelaySeconds},
      'area': uat.name,
      'notice':
          'Private. Shelf prices from $_source, collected weekly for personal, non-commercial use '
          '(decision 0006, "Prices: Daniel\'s override"). Each price is the median over the chain\'s stores in the '
          'area, dated by its oldest shelf date. Never commit, publish or share this file.',
      'collector': {
        'tool': 'packages/engine/tool/prices/collect.dart',
        'userAgent': userAgent,
        'intervalSeconds': _interval.inSeconds,
        'requests': requested.length,
      },
      'stores': stores,
      'skipped': {
        for (final k in skipped.keys.toList()..sort()) k: skipped[k],
        if (unresolved.isNotEmpty) 'unresolved categories': (unresolved.toList()..sort()),
        if (ambiguous.isNotEmpty) 'products matching two classes': (ambiguous..sort()),
        if (unmatched.isNotEmpty) 'classes with no monitor product': unmatched,
      },
    };
    // The engine must accept what we write.
    PricePack.fromJson(jsonDecode(jsonEncode(pack)) as Map<String, dynamic>, allowFixture: options.fixtures);
    File(out)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(pack)}\n');
    _recordRun('pack', out);
    return CollectResult(outPath: out, requests: requested.length, priceCount: priceCount, notes: notes);
  }

  /// Reads robots.txt and sets the rules; stops when a needed path is not
  /// allowed. Returns the HTTP status.
  Future<int> _readRobots(List<String> notes) async {
    final robotsResponse = await _fetch(Uri.https(monitorHost, '/robots.txt'), checkRobots: false, robotsFetch: true);
    final robotsStatus = robotsResponse.status;
    if (robotsStatus == 599) {
      throw CollectStop(
        CollectExit.blocked,
        'robots.txt could not be read ($_lastError). Nothing collected. If the error is about the certificate '
        'chain, pass the missing intermediate certificate with --ca-file (verification stays on).',
      );
    }
    if (robotsStatus == 200) {
      _robots = parseRobots(robotsResponse.body, userAgentToken);
    } else if (robotsStatus >= 400 && robotsStatus < 500 && robotsStatus != 429) {
      _robots = RobotsRules.allowAll();
    } else {
      _robots = RobotsRules.disallowAll();
    }
    final refused = [
      for (final p in neededPaths)
        if (!_robots.allows(p)) p,
    ];
    if (refused.isNotEmpty) {
      throw CollectStop(
        CollectExit.robots,
        'robots.txt (HTTP $robotsStatus, group ${_robots.group}) does not allow: ${refused.join(', ')}. Nothing collected.',
      );
    }
    final delay = _robots.crawlDelaySeconds;
    if (delay != null && delay > options.intervalSeconds) {
      _interval = Duration(seconds: delay);
      notes.add('robots.txt asks for a crawl delay of $delay s; used.');
    }
    return robotsStatus;
  }

  /// A full day's ledger stops the run before any request.
  void _refuseFullDay() {
    if (_requestsToday >= options.dailyCap) {
      throw CollectStop(
        CollectExit.dailyCap,
        'Daily cap of ${options.dailyCap} requests already reached today; nothing sent',
      );
    }
  }

  /// A diagnosis: robots.txt, then one request to [CollectOptions.diagnose]
  /// through every guard (stop switch, durable store, robots.txt, interval,
  /// daily cap, host, technical blocks). The answer is saved in the private
  /// log folder, whatever its status; no pack is written, and the request
  /// does not take the week's run unless it meets a technical block. At most
  /// one diagnosis a day ([diagnosisMarkerPath]), so diagnoses can never add
  /// up to more than one request a day beside the weekly run.
  Future<CollectResult> _diagnose() async {
    final endpoint = options.diagnose!;
    if (!neededPaths.contains('$retailPath/$endpoint')) {
      throw CollectStop(
        CollectExit.usage,
        'Diagnose only an endpoint the collector uses: ${neededPaths.map((p) => p.split('/').last).join(', ')}',
      );
    }
    // At most one diagnosis a day (a diagnosis does not take the week's run,
    // so without this cap it would allow up to the daily cap every day).
    final marker = File(diagnosisMarkerPath(options.pricesDir, options.todayIso));
    if (!options.fixtures && marker.existsSync()) {
      throw CollectStop(
        CollectExit.dailyCap,
        'A diagnosis was already sent today (${marker.path}); at most one a day. Nothing sent.',
      );
    }
    _interval = Duration(seconds: options.intervalSeconds);
    final notes = <String>[];
    await _readRobots(notes);
    if (!options.fixtures) {
      marker
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(jsonEncode({'date': options.todayIso, 'endpoint': endpoint}));
    }
    final answer = await _fetch(monitorUri(endpoint, options.diagnoseQuery), countsAsRun: false);
    final out =
        '${options.pricesDir}${options.fixtures ? '/dry-run' : ''}/log/diagnose-${options.todayIso}-$endpoint.xml';
    File(out)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(answer.body);
    notes.add(
      'Diagnosis: HTTP ${answer.status}, ${answer.body.length} characters from $endpoint, saved privately. '
      'Never commit or paste it.',
    );
    return CollectResult(outPath: out, requests: requested.length, priceCount: 0, notes: notes);
  }

  /// One request through every guard except robots.txt (tests check the
  /// host guard with it).
  Future<TransportResponse> debugFetch(Uri uri) => _fetch(uri, checkRobots: false);

  Future<TransportResponse> _api(String endpoint, Map<String, String> query) async {
    final uri = monitorUri(endpoint, query);
    final response = await _fetch(uri);
    if (response.status != 200) {
      throw CollectStop(
        CollectExit.blocked,
        'HTTP ${response.status} from $endpoint: treated as a block or an error. The run stops here, '
        'without retrying, and writes no pack.',
      );
    }
    return response;
  }

  Future<TransportResponse> _fetch(
    Uri uri, {
    bool checkRobots = true,
    bool robotsFetch = false,
    bool countsAsRun = true,
  }) async {
    if (uri.scheme != 'https' || uri.host != monitorHost) {
      throw CollectStop(CollectExit.usage, 'Refusing $uri: the collector only reads $monitorHost');
    }
    if (checkRobots && !_robots.allows(uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path)) {
      throw CollectStop(CollectExit.robots, 'robots.txt does not allow $uri');
    }
    if (_requestsToday >= options.dailyCap) {
      throw CollectStop(CollectExit.dailyCap, 'Daily cap of ${options.dailyCap} requests reached; no pack written');
    }
    final last = _last;
    if (last != null) {
      final wait = _interval - _now().difference(last);
      if (wait > Duration.zero) {
        pauses.add(wait);
        await _sleep(wait);
      }
    }
    _requestsToday++;
    _writeLedger();
    requested.add(uri);
    _log('GET $uri');
    TransportResponse response;
    try {
      response = await transport.get(uri, userAgent: userAgent);
    } on Object catch (e) {
      _last = _now();
      _lastError = '$e';
      if (robotsFetch) return (status: 599, body: '');
      throw CollectStop(CollectExit.blocked, 'Request failed ($e). The run stops; no pack written.');
    }
    _last = _now();
    if (response.status == 429 || response.status == 403 || response.status == 401) {
      _recordRun('blocked (HTTP ${response.status})', uri.toString());
      throw CollectStop(
        CollectExit.blocked,
        'HTTP ${response.status} for $uri: a technical block. The collector stops and does not retry; '
        'the weekly guard now counts this run. If it repeats, set the stop switch (knowledge/shop/prices_stop.yaml).',
      );
    }
    // Any answer from the retail API takes the week's run, whatever comes
    // next (review finding 6): only a failure before any API answer is free.
    if (!robotsFetch && countsAsRun && !_counted) {
      _counted = true;
      _recordRun('requests answered (run in progress or stopped after an answer)', uri.toString());
    }
    return response;
  }

  /// Records a real run for the weekly guard; dry runs never count.
  void _recordRun(String outcome, String detail) {
    if (options.fixtures) return;
    File(lastRunPath(options.pricesDir))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({'date': options.todayIso, 'outcome': outcome, 'detail': detail}));
  }

  int _readLedger() {
    try {
      final f = File(_ledgerPath);
      if (!f.existsSync()) return 0;
      return ((jsonDecode(f.readAsStringSync()) as Map)['requests'] as num).toInt();
    } on Object {
      // An unreadable ledger counts as a full day: fail closed.
      return options.dailyCap;
    }
  }

  void _writeLedger() {
    File(_ledgerPath)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({'date': options.todayIso, 'requests': _requestsToday}));
  }
}
