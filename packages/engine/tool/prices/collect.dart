/// The weekly price collection (0006 "Prices: Daniel's override"; 0013 Q8,
/// Q10). Reads Monitorul Prețurilor politely for Nouri's shopping basket
/// and writes a private price pack (`nouri-prices/1`). How to run it, and
/// every condition with the code that enforces it: docs/data/prices.md.
///
/// Run from `packages/engine`:
///
///     dart run tool/prices/collect.dart --uat "NAME" [--ca-file intermediate.pem]
///     dart run tool/prices/collect.dart --fixtures test/fixtures/monitor --uat TESTOPOLIS [--force]   # dry run
///     dart run tool/prices/collect.dart --diagnose GetUATByName --param uatname=NAME   # one request, no pack
///
/// A live run needs a durable private store on its collector machine
/// (docs/data/private-store.md); weekly runs go through
/// `tool/private_store.sh weekly`, which saves the guard state after the run.
///
/// Options:
///   --uat NAME              the area (a town as the monitor lists it); required
///   --out FILE              output (default `~/.nouri/private/prices/DATE.json`; dry run: `.../dry-run/DATE.json`)
///   --prices-dir DIR        the private price folder (default ~/.nouri/private/prices)
///   --repo DIR              the repository (default ../..): classes.yaml and the stop switch
///   --interval-seconds N    pause between requests, at least 5 (can only be raised)
///   --daily-cap N           requests a day, at most 60 (can only be lowered)
///   --max-products-per-class N   1..8, default 4
///   --ca-file PEM           extra trusted certificate(s), e.g. a missing intermediate; verification stays on
///   --fixtures DIR          answer from fixture files instead of the network (a dry run; the pack is marked fixture)
///   --force                 with --fixtures only: run even if the last real pack is less than 6 days old
///   --diagnose ENDPOINT     one request to a retail endpoint the collector uses, through every guard; the
///                           answer is saved in the private log folder (never by hand: review finding 14)
///   --param KEY=VALUE       a query parameter of the --diagnose request (repeatable)
///   --collector-id FILE     this machine's collector id (default ~/.nouri/collector-id)
library;

import 'dart:io';

import '../recipes/src/import_common.dart' show privateRoot;
import 'src/collector.dart';

Future<void> main(List<String> args) async {
  String? option(String name) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  int? intOption(String name) {
    final v = option(name);
    if (v == null) return null;
    final n = int.tryParse(v);
    if (n == null) {
      stderr.writeln('--$name needs a whole number');
      exit(CollectExit.usage);
    }
    return n;
  }

  final fixtures = option('fixtures');
  final params = <String, String>{};
  for (var i = 0; i < args.length - 1; i++) {
    if (args[i] != '--param') continue;
    final kv = args[i + 1];
    final eq = kv.indexOf('=');
    if (eq < 1) {
      stderr.writeln('--param needs KEY=VALUE');
      exit(CollectExit.usage);
    }
    params[kv.substring(0, eq)] = kv.substring(eq + 1);
  }
  final now = DateTime.now();
  final options = CollectOptions(
    repo: option('repo') ?? '../..',
    pricesDir: option('prices-dir') ?? '${privateRoot()}/prices',
    today: DateTime.utc(now.year, now.month, now.day),
    out: option('out'),
    uat: option('uat'),
    intervalSeconds: intOption('interval-seconds') ?? minIntervalSeconds,
    dailyCap: intOption('daily-cap') ?? maxDailyRequests,
    maxProductsPerClass: intOption('max-products-per-class') ?? 4,
    force: args.contains('--force'),
    fixtures: fixtures != null,
    collectorIdPath: option('collector-id'),
    diagnose: option('diagnose'),
    diagnoseQuery: params,
  );
  final transport = fixtures != null ? FixtureTransport(fixtures) : HttpTransport(caFile: option('ca-file'));
  final collector = Collector(options: options, transport: transport, log: stdout.writeln);
  try {
    final result = await collector.run();
    for (final note in result.notes) {
      stdout.writeln(note);
    }
    stdout.writeln(
      options.diagnose != null
          ? 'Wrote ${result.outPath} (diagnosis, ${result.requests} requests). Private: never commit or paste it.'
          : 'Wrote ${result.outPath}: ${result.priceCount} prices from ${result.requests} requests. '
                'Private: never commit or publish it.',
    );
  } on CollectStop catch (e) {
    stderr.writeln(e.message);
    exitCode = e.exitCode;
  } finally {
    await transport.close();
  }
}
