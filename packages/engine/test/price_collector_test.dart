// The weekly price collector (0006 "Prices: Daniel's override" conditions;
// 0013 Q8, Q10), run against fixtures we wrote in the documented XML shape
// (test/fixtures/monitor/README.md). No request leaves the machine here.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/prices/src/collector.dart';
import '../tool/prices/src/monitor_xml.dart';
import '../tool/prices/src/robots.dart';

final _engine = Directory.current.path.endsWith('engine') ? '.' : 'packages/engine';
final _repo = '$_engine/../..';
final _fixtures = '$_engine/test/fixtures/monitor';
final _today = DateTime.utc(2026, 12, 16);

/// A transport that answers from the fixtures, with overrides per endpoint.
class _Transport implements MonitorTransport {
  _Transport({this.overrides = const {}, this.fail = const {}});

  final Map<String, TransportResponse> overrides;
  final Set<String> fail;
  final seen = <Uri>[];
  final agents = <String>{};

  @override
  Future<TransportResponse> get(Uri uri, {required String userAgent}) async {
    seen.add(uri);
    agents.add(userAgent);
    final name = uri.path == '/robots.txt' ? 'robots.txt' : uri.pathSegments.last;
    if (fail.contains(name)) throw const HandshakeException('unable to get local issuer certificate');
    if (overrides[name] case final o?) return o;
    final file = File('$_fixtures/${name == 'robots.txt' ? name : '$name.xml'}');
    return file.existsSync() ? (status: 200, body: file.readAsStringSync()) : (status: 404, body: '');
  }

  @override
  Future<void> close() async {}
}

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('nouri-prices-'));
  tearDown(() => tmp.deleteSync(recursive: true));

  /// A copy of the repository's knowledge with the stop switch set as given.
  String repoWith({required String stopSwitch}) {
    final repo = Directory('${tmp.path}/repo/knowledge/shop')..createSync(recursive: true);
    File('$_repo/knowledge/shop/classes.yaml').copySync('${repo.path}/classes.yaml');
    File('${repo.path}/prices_stop.yaml').writeAsStringSync(stopSwitch);
    return '${tmp.path}/repo';
  }

  CollectOptions options({
    String? repo,
    String? pricesDir,
    String? out,
    String uat = 'TESTOPOLIS',
    int interval = 5,
    int cap = 60,
    bool force = false,
    bool fixtures = false,
    DateTime? today,
  }) => CollectOptions(
    repo: repo ?? _repo,
    pricesDir: pricesDir ?? '${tmp.path}/prices',
    out: out,
    today: today ?? _today,
    uat: uat,
    intervalSeconds: interval,
    dailyCap: cap,
    force: force,
    fixtures: fixtures,
  );

  Future<(Collector, CollectResult)> run(CollectOptions o, {_Transport? transport}) async {
    var clock = DateTime.utc(2026, 12, 16, 7);
    final c = Collector(
      options: o,
      transport: transport ?? _Transport(),
      now: () => clock,
      sleep: (d) async => clock = clock.add(d),
    );
    return (c, await c.run());
  }

  Future<CollectStop> stopOf(CollectOptions o, {_Transport? transport}) async {
    try {
      await run(o, transport: transport);
    } on CollectStop catch (e) {
      return e;
    }
    fail('expected the run to stop');
  }

  group('a run against the fixtures', () {
    test('writes a valid private pack: dated, sourced, medians of regular prices', () async {
      final (collector, result) = await run(options());
      expect(result.outPath, '${tmp.path}/prices/2026-12-16.json');
      final json = jsonDecode(File(result.outPath).readAsStringSync()) as Map<String, dynamic>;
      expect(json['format'], 'nouri-prices/1');
      expect(json['robotsAllowed'], isTrue);
      expect(json['robotsCheckedOn'], '2026-12-16');
      expect(json['source'], 'Monitorul Prețurilor (Consiliul Concurenței)');
      expect(json['notice'], contains('Never commit'));
      final pack = PricePack.fromJson(json);
      expect(pack.stores, {Store.kaufland, Store.lidl});
      // Kaufland potatoes: the promotion in store 101 is left out; the lower
      // median of 8.49 and 8.29 lei, dated by the older shelf date.
      final potato = pack.productsAt(Store.kaufland, 'potato').single;
      expect(potato.bani, 829);
      expect(potato.seenOn, DateTime.utc(2026, 12, 12));
      expect(potato.storeCount, 2);
      expect(potato.size, const PackSize(2000, SizeUnit.g));
      // Kaufland writes "BUC" for loose onions: no size, so no price, never a guess.
      expect(pack.productsAt(Store.kaufland, 'onion'), isEmpty);
      expect(pack.productsAt(Store.lidl, 'onion').single.size, const PackSize(1000, SizeUnit.g, loose: true));
      // A bunch sold by the piece.
      expect(pack.productsAt(Store.lidl, 'parsley').single.size, const PackSize(1, SizeUnit.piece, loose: true));
      // Look-alikes stay out: powdered milk, quail eggs, wholemeal flour.
      expect(
        pack.productsFor('milk').values.expand((l) => l).map((p) => p.product),
        isNot(contains('Lapte praf 400g')),
      );
      expect(pack.classIds, isNot(contains('garlic'))); // the only garlic price is older than 30 days
      final skipped = json['skipped'] as Map;
      expect(skipped['chain not in Nouri (CORA)'], 2);
      expect(skipped['promotion (validity unknown, 0013 Q8)'], 2);
      expect(skipped['older than 30 days'], 1);
      expect(skipped['pack size not readable'], greaterThan(0));
      expect(collector.requested.first.path, '/robots.txt');
      // The fixture's crawl delay (2 s) is shorter than our own 5 s: 5 s it is.
      expect(collector.pauses, everyElement(const Duration(seconds: 5)));
      expect(collector.pauses.length, collector.requested.length - 1);
    });

    test('only the monitor host, only the basket categories, a generic User-Agent', () async {
      final transport = _Transport();
      final (collector, _) = await run(options(), transport: transport);
      expect(transport.seen.map((u) => u.host).toSet(), {'monitorulpreturilor.info'});
      expect(transport.seen.every((u) => u.scheme == 'https'), isTrue);
      expect(transport.agents, {userAgent});
      expect(userAgent, startsWith('NouriPriceCollector/'));
      expect(userAgent, isNot(contains('@')));
      expect(userAgent.toLowerCase(), isNot(contains('daniel')));
      final products = transport.seen.firstWhere((u) => u.path.endsWith('GetStoresForProductsByUat'));
      expect(products.query, contains('csvnetworkids=&'));
      expect(products.query, contains('csvprodids=5001,5002'));
      expect(collector.requested.length, lessThan(12));
    });

    test('rate limit: the crawl delay of robots.txt when longer than 5 s', () async {
      var clock = DateTime.utc(2026, 12, 16, 7);
      final stamps = <DateTime>[];
      final transport = _Transport(overrides: {'robots.txt': (status: 200, body: 'User-agent: *\nCrawl-delay: 9\n')});
      final c = Collector(
        options: options(),
        transport: transport,
        now: () {
          stamps.add(clock);
          return clock;
        },
        sleep: (d) async => clock = clock.add(d),
      );
      await c.run();
      expect(c.pauses, everyElement(const Duration(seconds: 9)));
      expect(c.pauses.length, c.requested.length - 1);
    });

    test('the interval can only be raised, the daily cap only lowered', () async {
      expect((await stopOf(options(interval: 4))).exitCode, CollectExit.usage);
      expect((await stopOf(options(cap: 61))).exitCode, CollectExit.usage);
      final (c, _) = await run(options(interval: 7));
      expect(c.pauses, everyElement(const Duration(seconds: 7)));
    });

    test('the daily cap stops the run before the request that would pass it, and no pack is written', () async {
      final stop = await stopOf(options(cap: 4));
      expect(stop.exitCode, CollectExit.dailyCap);
      expect(Directory('${tmp.path}/prices').listSync().whereType<File>(), isEmpty);
      // The ledger carries over to a second run the same day.
      final again = await stopOf(options(cap: 4));
      expect(again.exitCode, CollectExit.dailyCap);
    });
  });

  group('robots.txt', () {
    test('a disallowed path stops the run before any API request', () async {
      final transport = _Transport(
        overrides: {'robots.txt': (status: 200, body: 'User-agent: *\nDisallow: /pmonsvc/\n')},
      );
      final stop = await stopOf(options(), transport: transport);
      expect(stop.exitCode, CollectExit.robots);
      expect(transport.seen.map((u) => u.path), ['/robots.txt']);
    });

    test('a group for our own token wins over *', () async {
      final transport = _Transport(
        overrides: {
          'robots.txt': (
            status: 200,
            body: 'User-agent: *\nAllow: /\n\nUser-agent: NouriPriceCollector\nDisallow: /pmonsvc/Retail/GetStores\n',
          ),
        },
      );
      expect((await stopOf(options(), transport: transport)).exitCode, CollectExit.robots);
    });

    test('robots.txt unreachable (5xx) means disallow; missing (404) means allow', () async {
      final down = _Transport(overrides: {'robots.txt': (status: 503, body: '')});
      expect((await stopOf(options(), transport: down)).exitCode, CollectExit.robots);
      final missing = _Transport(overrides: {'robots.txt': (status: 404, body: '')});
      final (_, result) = await run(options(), transport: missing);
      expect((jsonDecode(File(result.outPath).readAsStringSync()) as Map)['robots'], containsPair('status', 404));
    });

    test('a TLS failure on robots.txt stops with a hint about --ca-file, verification stays on', () async {
      final stop = await stopOf(options(), transport: _Transport(fail: {'robots.txt'}));
      expect(stop.exitCode, CollectExit.blocked);
      expect(stop.message, contains('--ca-file'));
    });

    test('parser: longest match wins, Allow wins a tie, wildcards', () {
      final r = parseRobots('''
User-agent: other
Disallow: /

User-agent: *
Disallow: /pmonsvc/
Allow: /pmonsvc/Retail/
Disallow: /*.php\$
Crawl-delay: 3
''', 'NouriPriceCollector');
      expect(r.group, '*');
      expect(r.allows('/pmonsvc/Retail/GetRetailNetworks'), isTrue);
      expect(r.allows('/pmonsvc/Gas/GetGasNetworks'), isFalse);
      expect(r.allows('/index.php'), isFalse);
      expect(r.allows('/index.php?x=1'), isTrue);
      expect(r.crawlDelaySeconds, 3);
      expect(parseRobots('User-agent: *\nDisallow:\n', 'x').allows('/anything'), isTrue);
      expect(parseRobots('', 'x').allows('/'), isTrue);
      expect(parseRobots('User-agent: *\nDisallow: /p\nAllow: /p\n', 'x').allows('/p'), isTrue);
    });

    test('a byte order mark or CR line ends never turn a disallow into allow-all', () {
      const path = '/pmonsvc/Retail/GetStoresForProductsByUat';
      expect(parseRobots('\uFEFFUser-agent: *\nDisallow: /\n', userAgentToken).allows(path), isFalse);
      expect(parseRobots('User-agent: *\rDisallow: /pmonsvc/\r', userAgentToken).allows(path), isFalse);
      expect(parseRobots('User-agent: *\r\nDisallow: /pmonsvc/\r\n', userAgentToken).allows(path), isFalse);
    });

    test('a group naming our token with a version still applies to us', () {
      final r = parseRobots(
        'User-agent: *\nAllow: /\n\nUser-agent: NouriPriceCollector/1.0\nDisallow: /\n',
        userAgentToken,
      );
      expect(r.group, userAgentToken);
      expect(r.allows('/pmonsvc/Retail/GetRetailNetworks'), isFalse);
    });

    test('a robots.txt with a byte order mark that disallows the API stops the run', () async {
      final transport = _Transport(
        overrides: {'robots.txt': (status: 200, body: '\uFEFFUser-agent: *\nDisallow: /pmonsvc/\n')},
      );
      expect((await stopOf(options(), transport: transport)).exitCode, CollectExit.robots);
      expect(transport.seen.length, 1);
    });
  });

  group('technical blocks', () {
    for (final status in [403, 429]) {
      test('HTTP $status stops the run at once, without retrying', () async {
        final transport = _Transport(overrides: {'GetProductCategoriesNetwork': (status: status, body: '')});
        final stop = await stopOf(options(), transport: transport);
        expect(stop.exitCode, CollectExit.blocked);
        expect(transport.seen.where((u) => u.path.endsWith('GetProductCategoriesNetwork')).length, 1);
        expect(transport.seen.last.path, endsWith('GetProductCategoriesNetwork'));
      });
    }

    test('a server error or a redirect also stops it', () async {
      for (final status in [500, 302]) {
        final transport = _Transport(overrides: {'GetRetailNetworks': (status: status, body: '')});
        expect((await stopOf(options(), transport: transport)).exitCode, CollectExit.blocked);
      }
    });
  });

  group('stop switch', () {
    test('stopped: true ends the run before any request', () async {
      final repo = repoWith(stopSwitch: 'stopped: true\nreason: "The Council asked us to stop on 2027-01-05"\n');
      final transport = _Transport();
      final stop = await stopOf(options(repo: repo), transport: transport);
      expect(stop.exitCode, CollectExit.stopped);
      expect(stop.message, contains('The Council asked us to stop'));
      expect(transport.seen, isEmpty);
    });

    test('a missing or broken stop switch also stops it (fail closed)', () async {
      final repo = repoWith(stopSwitch: 'stopped: maybe\n');
      expect((await stopOf(options(repo: repo))).exitCode, CollectExit.stopped);
      File('$repo/knowledge/shop/prices_stop.yaml').deleteSync();
      expect((await stopOf(options(repo: repo))).exitCode, CollectExit.stopped);
    });

    test('the repository ships with the switch present and off', () {
      expect(readStopSwitch(_repo).stopped, isFalse);
    });
  });

  group('weekly guard', () {
    void lastPack(String date) {
      Directory('${tmp.path}/prices').createSync(recursive: true);
      File('${tmp.path}/prices/$date.json').writeAsStringSync('{}');
    }

    test('refuses a run within 6 days of the last pack', () async {
      lastPack('2026-12-11');
      expect((await stopOf(options())).exitCode, CollectExit.weeklyGuard);
    });

    test('allows it after 6 days', () async {
      lastPack('2026-12-10');
      final (_, result) = await run(options());
      expect(File(result.outPath).existsSync(), isTrue);
    });

    test('--force is only for a dry run against fixtures, and the dry run is marked', () async {
      lastPack('2026-12-15');
      expect((await stopOf(options(force: true))).exitCode, CollectExit.usage);
      expect((await stopOf(options(fixtures: true))).exitCode, CollectExit.weeklyGuard);
      final (_, result) = await run(options(force: true, fixtures: true));
      expect(result.outPath, '${tmp.path}/prices/dry-run/2026-12-16.json');
      expect(result.notes.single, contains('Weekly guard overridden'));
      final json = jsonDecode(File(result.outPath).readAsStringSync()) as Map<String, dynamic>;
      expect(json['fixture'], isTrue);
      expect(() => PricePack.fromJson(json), throwsFormatException, reason: 'the app never loads a dry run');
      // A dry run does not count as a real pack for the guard.
      expect(newestPackDate('${tmp.path}/prices'), DateTime.utc(2026, 12, 15));
    });
  });

  group('weekly guard counts every real run', () {
    test('a pack written elsewhere with --out still counts: no second run that week', () async {
      final (_, first) = await run(options(out: '${tmp.path}/elsewhere/prices.json'));
      expect(first.outPath, '${tmp.path}/elsewhere/prices.json');
      expect(newestPackDate('${tmp.path}/prices'), isNull, reason: 'no dated pack in the prices folder');
      final stop = await stopOf(options(today: DateTime.utc(2026, 12, 19)));
      expect(stop.exitCode, CollectExit.weeklyGuard);
      final (_, later) = await run(options(today: DateTime.utc(2026, 12, 22)));
      expect(File(later.outPath).existsSync(), isTrue);
    });

    test('a technical block counts as the week\'s run: no retry the next day', () async {
      final blocked = _Transport(overrides: {'GetRetailNetworks': (status: 429, body: '')});
      expect((await stopOf(options(), transport: blocked)).exitCode, CollectExit.blocked);
      final transport = _Transport();
      final stop = await stopOf(options(today: DateTime.utc(2026, 12, 17)), transport: transport);
      expect(stop.exitCode, CollectExit.weeklyGuard);
      expect(transport.seen, isEmpty);
    });

    test('a network error is not a block: the run can be repeated (for example with --ca-file)', () async {
      final failing = _Transport(fail: {'robots.txt'});
      expect((await stopOf(options(), transport: failing)).exitCode, CollectExit.blocked);
      final (_, result) = await run(options());
      expect(File(result.outPath).existsSync(), isTrue);
    });

    test('dry runs never count, and an unreadable record counts as today (fail closed)', () async {
      await run(options(fixtures: true));
      expect(lastRunDate('${tmp.path}/prices', today: _today), isNull);
      File(lastRunPath('${tmp.path}/prices'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('not json');
      expect((await stopOf(options())).exitCode, CollectExit.weeklyGuard);
    });
  });

  group('output stays private', () {
    test('refuses an output path inside the repository', () async {
      final stop = await stopOf(options(out: '$_repo/app/assets/private/prices.json'));
      expect(stop.exitCode, CollectExit.outputRefused);
    });

    test('refuses a prices folder inside any git working tree', () async {
      Directory('${tmp.path}/other/.git').createSync(recursive: true);
      final stop = await stopOf(options(pricesDir: '${tmp.path}/other/prices'));
      expect(stop.exitCode, CollectExit.outputRefused);
    });
  });

  test('the area must match exactly one place', () async {
    final stop = await stopOf(options(uat: 'TESTO'));
    expect(stop.exitCode, CollectExit.usage);
    expect(stop.message, contains('TESTOPOLIS NORD'));
  });

  group('the live shape (first live run, 2026-12-17)', () {
    // The live monitor left every product's category empty and wrote the
    // area as "place, county"; the fixtures below are ours, edited into
    // that shape (no collected data).
    String products({bool emptyCategory = true}) {
      final xml = File('$_fixtures/GetCatalogProductsByNameNetwork.xml').readAsStringSync();
      return emptyCategory
          ? xml.replaceAll(
              RegExp(r'<Prodcateg><Id>\d+</Id></Prodcateg>'),
              '<Prodcateg><Id></Id><Name></Name></Prodcateg>',
            )
          : xml;
    }

    const uats =
        '<UATs xmlns="http://schemas.datacontract.org/2004/07/pmonsvc.Models.Protos"><Items>'
        '<UAT><Bounds /><Id>999</Id><Name>TESTOPOLIS, Testjudet</Name><RouteId>1</RouteId><Wkt></Wkt></UAT>'
        '</Items></UATs>';

    test('products without a category count in the categories asked for: the same prices as with one', () async {
      final transport = _Transport(
        overrides: {
          'GetCatalogProductsByNameNetwork': (status: 200, body: products()),
          'GetUATByName': (status: 200, body: uats),
        },
      );
      expect(products(), isNot(contains('<Prodcateg><Id>9')));
      final (_, result) = await run(options(), transport: transport);
      final json = jsonDecode(File(result.outPath).readAsStringSync()) as Map<String, dynamic>;
      final pack = PricePack.fromJson(json);
      expect(json['area'], 'TESTOPOLIS, Testjudet');
      expect(pack.productsAt(Store.kaufland, 'potato').single.bani, 829);
      expect(
        pack.productsFor('milk').values.expand((l) => l).map((p) => p.product),
        isNot(contains('Lapte praf 400g')),
        reason: 'the class name rules still keep look-alikes out',
      );
      expect((json['skipped'] as Map)['classes with no monitor product'], isA<List>());
    });

    test('no product matched: the run stops, writes no pack and does not take the week', () async {
      final transport = _Transport(
        overrides: {
          'GetCatalogProductsByNameNetwork': (
            status: 200,
            body:
                '<CatalogProducts xmlns="http://schemas.datacontract.org/2004/07/pmonsvc.Models.Protos"><Items>'
                '<CatalogProduct><Id>1</Id><Name></Name><Prodcateg><Id></Id></Prodcateg></CatalogProduct>'
                '<CatalogProduct><Id>2</Id><Name>Bere blonda 0.5l</Name><Prodcateg><Id></Id></Prodcateg></CatalogProduct>'
                '</Items></CatalogProducts>',
          ),
        },
      );
      final stop = await stopOf(options(), transport: transport);
      expect(stop.exitCode, CollectExit.noProducts);
      expect(Directory('${tmp.path}/prices').listSync().whereType<File>(), isEmpty);
      expect(lastRunDate('${tmp.path}/prices', today: _today), isNull);
      expect(transport.seen.map((u) => u.path), isNot(contains(endsWith('GetStoresForProductsByUat'))));
    });
  });

  group('XML readers', () {
    test('prices: lei to bani exactly, dates in three forms, zero and dateless prices skipped', () {
      expect(parseBani('12.49'), 1249);
      expect(parseBani('12,4'), 1240);
      expect(parseBani('7'), 700);
      expect(parseBani('1.999'), isNull);
      expect(parseBani('abc'), isNull);
      expect(parseMonitorDate('14.12.2026 09:30'), DateTime.utc(2026, 12, 14));
      expect(parseMonitorDate('14/12/2026'), DateTime.utc(2026, 12, 14));
      expect(parseMonitorDate('2026-12-14T09:30:00'), DateTime.utc(2026, 12, 14));
      expect(parseMonitorDate('31.02.2026'), isNull);
      final prices = parseStorePrices(File('$_fixtures/GetStoresForProductsByUat.xml').readAsStringSync());
      expect(prices.where((p) => p.productId == 5032), isEmpty, reason: 'price 0 = not carried');
      expect(prices.where((p) => p.promo).length, 2);
    });

    test('forbidden control-character references are dropped, not fatal', () {
      const xml =
          '<RetailNetworks xmlns="http://schemas.datacontract.org/2004/07/pmonsvc.Models.Protos"><Items>'
          '<RetailNetwork><Id>X</Id><Name>A&#x1C;B</Name></RetailNetwork></Items></RetailNetworks>';
      expect(parseNetworks(xml).single.name, 'AB');
    });

    test('chains map by name or id; unknown chains are not guessed', () {
      expect(storeForNetwork('4055329000008', 'LIDL DISCOUNT SRL'), Store.lidl);
      expect(storeForNetwork('KAUFLAND', null), Store.kaufland);
      expect(storeForNetwork('x', 'MEGA IMAGE SRL'), Store.megaImage);
      expect(storeForNetwork('CORA', 'CORA'), isNull);
      expect(storeForNetwork('SUPECO', 'SUPECO'), isNull);
    });

    test('lower median in whole bani', () {
      expect(lowerMedian([300, 100, 200]), 200);
      expect(lowerMedian([849, 829]), 829);
      expect(lowerMedian([5]), 5);
    });
  });

  test('a URL to any other host is refused (retailer websites are never fetched)', () async {
    final c = Collector(options: options(), transport: _Transport());
    expect(monitorUri('GetRetailNetworks', {}).host, monitorHost);
    // The only way out is _fetch; it checks the host on every request.
    expect(
      () => c.debugFetch(Uri.parse('https://www.kaufland.ro/')),
      throwsA(isA<CollectStop>().having((e) => e.message, 'message', contains('only reads'))),
    );
  });
}
