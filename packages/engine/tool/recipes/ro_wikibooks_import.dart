/// Drafts candidate recipes from Romanian Wikibooks, *Carte de bucate*
/// (ro.wikibooks.org, CC BY-SA 4.0), through the MediaWiki API: one request at
/// a time with a pause (default 5 s), `Retry-After` honoured. Pages flagged
/// as copied from elsewhere are skipped. Share-alike: drafts go to the
/// private store only.
///
/// Run from `packages/engine`:
///
///     dart run tool/recipes/ro_wikibooks_import.dart [--titles "Carte de bucate:Zacuscă,..."]
///         [--category "Categorie:Bucătărie românească"] [--pause 5] [--out DIR]
///
/// Default output `~/.nouri/private/recipes/candidates/ro-wikibooks`; the raw
/// wikitext is cached next to it (`_raw/`) so a rerun does not fetch again.
library;

import 'dart:io';

import 'src/cli.dart';
import 'src/import_common.dart';
import 'src/ro_wikibooks.dart';

Future<void> main(List<String> args) async {
  final out = option(args, 'out', '${privateRoot()}/recipes/candidates/ro-wikibooks');
  final repo = option(args, 'repo', '../..');
  final category = option(args, 'category', 'Categorie:Bucătărie românească');
  final pause = Duration(seconds: int.parse(option(args, 'pause', '5')));
  final given = option(args, 'titles', '').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  try {
    refuseRepoPath(out, repoRoot: findRepoRoot());
  } on ImportError catch (e) {
    stderr.writeln(e.message);
    exit(3);
  }
  final map = loadMap(repo);
  final client = PoliteWikiClient(pause: pause);
  final cache = Directory('$out/_raw')..createSync(recursive: true);
  try {
    final titles = given.isNotEmpty ? given : await client.categoryMembers(category);
    final candidates = <Candidate>[];
    final skipped = <String>[];
    for (final title in titles.where((t) => t.startsWith('Carte de bucate:'))) {
      final slug = slugify(title.replaceFirst('Carte de bucate:', ''));
      final cached = File('${cache.path}/$slug.wiki');
      final meta = File('${cache.path}/$slug.meta');
      String text;
      PageHistory? history;
      if (cached.existsSync()) {
        text = cached.readAsStringSync();
        final m = meta.existsSync() ? meta.readAsLinesSync() : const <String>[];
        if (m.length == 4) {
          history = PageHistory(
            revisionId: int.parse(m[0]),
            edits: int.parse(m[1]),
            editors: int.parse(m[2]),
            since: m[3],
          );
        }
      } else {
        final page = await client.page(title);
        if (page == null) {
          skipped.add('$title: no such page');
          continue;
        }
        text = page.$1;
        history = page.$2;
        cached.writeAsStringSync(text);
        final h = history;
        if (h != null) meta.writeAsStringSync('${h.revisionId}\n${h.edits}\n${h.editors}\n${h.since}\n');
      }
      final flag = copiedFlag(text);
      if (flag != null) {
        skipped.add('$title: flagged as copied ($flag)');
        continue;
      }
      candidates.add(wikiCandidate(parseWikiRecipe(title, text), map, history: history));
    }
    final results = filterAll(candidates);
    writeCandidates(out, results, private: true, repoRoot: findRepoRoot(), title: 'Romanian Wikibooks import');
    if (skipped.isNotEmpty) File('$out/SKIPPED.md').writeAsStringSync('${skipped.map((s) => '- $s').join('\n')}\n');
    final passed = results.where((r) => r.$2.isEmpty).length;
    stdout.writeln('$passed of ${results.length} passed, ${skipped.length} skipped; drafts in $out');
  } finally {
    client.close();
  }
}
