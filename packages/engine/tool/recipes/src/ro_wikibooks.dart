/// Romanian Wikibooks, *Carte de bucate* (ro.wikibooks.org, CC BY-SA 4.0):
/// recipe pages in the `Carte de bucate:` namespace, read through the
/// MediaWiki API one request at a time with a pause. Pages flagged as
/// copied from elsewhere are skipped. Share-alike: private store only.
library;

import 'dart:convert';
import 'dart:io';

import 'import_common.dart';

/// Why a page is skipped as possibly copied, or null when it is not flagged.
String? copiedFlag(String wikitext) {
  final t = wikitext.toLowerCase();
  final template = RegExp(r'\{\{\s*(copyvio|copiat|plagiat|violare|drepturi de autor|sursă externă)').firstMatch(t);
  if (template != null) return 'template {{${template[1]}}}';
  final phrase = RegExp(
    r'preluat[ăa]? de (pe|la|din)|copiat[ăa]? de (pe|la|din)|sursa\s*:\s*(\[?https?://|www\.)|după o rețetă de pe',
  ).firstMatch(t);
  if (phrase != null) return 'text "${phrase[0]}"';
  return null;
}

/// The text of a wiki line without markup.
String stripWiki(String s) => s
    .replaceAll(RegExp(r'<!--.*?-->'), '')
    .replaceAll(RegExp(r'<ref[^>]*>.*?</ref>'), '')
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll(RegExp(r'\{\{[^}]*\}\}'), '')
    .replaceAllMapped(RegExp(r'\[\[(?:[^|\]]*\|)?([^\]]*)\]\]'), (m) => m[1]!)
    .replaceAllMapped(RegExp(r'\[https?://\S+\s+([^\]]*)\]'), (m) => m[1]!)
    .replaceAll(RegExp(r"'{2,}"), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// One recipe page.
class WikiRecipe {
  const WikiRecipe({
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.minutes,
    required this.servings,
  });

  final String title;
  final List<String> ingredients;
  final List<String> steps;
  final int? minutes;
  final int? servings;
}

/// Parses a page's wikitext: `== Ingrediente ==` and `== Mod de preparare ==`
/// (or `Preparare`) sections, list lines starting with `*` or `#`; the
/// `Infocaseta Rețetă` time and portions when given.
WikiRecipe parseWikiRecipe(String title, String wikitext) {
  String? section;
  final ingredients = <String>[];
  final steps = <String>[];
  for (final line in const LineSplitter().convert(wikitext)) {
    final heading = RegExp(r'^==+\s*(.*?)\s*==+\s*$').firstMatch(line);
    if (heading != null) {
      final h = heading[1]!.toLowerCase();
      section = h.startsWith('ingredient')
          ? 'ingredients'
          : RegExp('preparare|mod de|procedur|instruc').hasMatch(h)
          ? 'steps'
          : 'other';
      continue;
    }
    final item = RegExp(r'^[*#:]+\s*(.*)$').firstMatch(line);
    final text = item == null ? null : stripWiki(item[1]!);
    if (text == null || text.isEmpty) continue;
    if (section == 'ingredients') ingredients.add(text);
    if (section == 'steps') steps.add(text);
  }
  int? minutes;
  final time = RegExp(r'\|\s*timp_pregătire\s*=\s*([^\n|]*)').firstMatch(wikitext);
  if (time != null) {
    final t = time[1]!.toLowerCase();
    final h = RegExp(r'(\d+(?:[.,]\d+)?)\s*(h|ore|oră|ora)').firstMatch(t);
    final m = RegExp(r'(\d+)\s*(min|m\b)').firstMatch(t);
    if (h != null || m != null) {
      minutes =
          (h == null ? 0 : (double.parse(h[1]!.replaceAll(',', '.')) * 60).round()) +
          (m == null ? 0 : int.parse(m[1]!));
    }
  }
  final portions = RegExp(r'\|\s*(porții|portii)\s*=\s*(\d+)').firstMatch(wikitext);
  return WikiRecipe(
    title: title.replaceFirst('Carte de bucate:', ''),
    ingredients: ingredients,
    steps: steps,
    minutes: minutes,
    servings: portions == null ? null : int.parse(portions[2]!),
  );
}

/// The page history the quality note quotes: edits, distinct editors and
/// the first edit date.
class PageHistory {
  const PageHistory({required this.revisionId, required this.edits, required this.editors, required this.since});

  final int revisionId;
  final int edits;
  final int editors;
  final String since;
}

/// A page as a candidate. Pages give no servings line: 4 assumed, noted.
Candidate wikiCandidate(WikiRecipe r, IngredientMap map, {PageHistory? history}) {
  final servings = r.servings ?? 4;
  final title = r.title;
  final page = 'https://ro.wikibooks.org/wiki/${Uri.encodeComponent('Carte_de_bucate:${title.replaceAll(' ', '_')}')}';
  final url = history == null ? page : 'https://ro.wikibooks.org/w/index.php?oldid=${history.revisionId}';
  final historyUrl =
      'https://ro.wikibooks.org/w/index.php?title=${Uri.encodeComponent('Carte_de_bucate:${title.replaceAll(' ', '_')}')}'
      '&action=history';
  return Candidate(
    id: 'ro-${slugify(title)}',
    title: title,
    lang: 'ro',
    sourceName: 'Wikibooks în română, Carte de bucate',
    url: url,
    licence: 'CC-BY-SA-4.0',
    credit: 'Autorii Wikibooks, „$title”, Carte de bucate, ro.wikibooks.org (autori: $historyUrl); CC BY-SA 4.0',
    signal: 'community-wiki',
    signalNote: history == null
        ? 'Romanian Wikibooks cookbook page; page history not read (API unavailable).'
        : 'Romanian Wikibooks cookbook page since ${history.since}: ${history.edits} edits by '
              '${history.editors} editors. No ratings.',
    servings: servings,
    minutes: r.minutes,
    lines: mapLines([for (final l in r.ingredients) parseIngredientLine(l, map.units)], map, servings),
    steps: r.steps,
    extraNotes: [if (r.servings == null) 'servings not given by the page: 4 assumed'],
  );
}

/// Fetches pages politely: one request at a time, [pause] between
/// requests, `Retry-After` honoured on HTTP 429, a plain User-Agent.
class PoliteWikiClient {
  PoliteWikiClient({this.pause = const Duration(seconds: 5), this.maxRetries = 4, HttpClient? http})
    : _http = http ?? HttpClient();

  static const host = 'ro.wikibooks.org';
  static const userAgent = 'NouriRecipeImporter/0.1 (private, low-volume; one request at a time)';

  final Duration pause;
  final int maxRetries;
  final HttpClient _http;
  DateTime? _last;

  Future<String?> _get(Uri uri) async {
    if (uri.host != host) throw ImportError('Refusing to fetch from ${uri.host}');
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      final last = _last;
      if (last != null) {
        final wait = pause - DateTime.now().difference(last);
        if (!wait.isNegative) await Future<void>.delayed(wait);
      }
      _last = DateTime.now();
      final req = await _http.getUrl(uri);
      req.headers.set(HttpHeaders.userAgentHeader, userAgent);
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode == 200) return body;
      if (res.statusCode == 404) return null;
      if (res.statusCode == 429 || res.statusCode >= 500) {
        final after = int.tryParse(res.headers.value('retry-after') ?? '') ?? 30;
        await Future<void>.delayed(Duration(seconds: after.clamp(5, 300)));
        continue;
      }
      throw ImportError('HTTP ${res.statusCode} for $uri');
    }
    throw RateLimited(uri);
  }

  /// Page titles in a category, through the API (`list=categorymembers`).
  Future<List<String>> categoryMembers(String category) async {
    final titles = <String>[];
    String? cont;
    do {
      final uri = Uri.https(host, '/w/api.php', {
        'action': 'query',
        'list': 'categorymembers',
        'cmtitle': category,
        'cmlimit': '500',
        'format': 'json',
        'formatversion': '2',
        'cmcontinue': ?cont,
      });
      final body = await _get(uri);
      if (body == null) break;
      final json = jsonDecode(body) as Map<String, dynamic>;
      for (final m in (json['query']?['categorymembers'] as List? ?? const [])) {
        titles.add((m as Map)['title'] as String);
      }
      cont = (json['continue'] as Map?)?['cmcontinue'] as String?;
    } while (cont != null);
    return titles;
  }

  /// The page's current wikitext and history through the API
  /// (`prop=revisions`); null when the page does not exist. When the API
  /// keeps answering 429, the wikitext comes from `index.php?action=raw`
  /// (still one request, same pause) and the history is null.
  Future<(String, PageHistory?)?> page(String title) async {
    try {
      final latest = await _get(
        Uri.https(host, '/w/api.php', {
          'action': 'query',
          'prop': 'revisions',
          'titles': title,
          'rvprop': 'ids|content',
          'rvslots': 'main',
          'format': 'json',
          'formatversion': '2',
        }),
      );
      if (latest == null) return null;
      final pages = (jsonDecode(latest) as Map)['query']?['pages'] as List? ?? const [];
      if (pages.isEmpty || (pages.first as Map)['missing'] == true) return null;
      final rev = ((pages.first as Map)['revisions'] as List).first as Map;
      final text = (((rev['slots'] as Map)['main'] as Map)['content'] as String?) ?? '';
      PageHistory? history;
      try {
        final hist = await _get(
          Uri.https(host, '/w/api.php', {
            'action': 'query',
            'prop': 'revisions',
            'titles': title,
            'rvprop': 'user|timestamp',
            'rvlimit': '500',
            'rvdir': 'newer',
            'format': 'json',
            'formatversion': '2',
          }),
        );
        if (hist != null) history = parseHistory(hist, rev['revid'] as int);
      } on RateLimited {
        history = null;
      }
      return (text, history);
    } on RateLimited {
      final raw = await _get(Uri.https(host, '/w/index.php', {'title': title, 'action': 'raw'}));
      return raw == null ? null : (raw, null);
    }
  }

  void close() => _http.close();
}

/// The API kept answering 429 or 5xx.
class RateLimited implements Exception {
  RateLimited(this.uri);
  final Uri uri;
  @override
  String toString() => 'Rate limited: $uri';
}

/// The history the quality note quotes, from an API answer with
/// `rvprop=user|timestamp` (oldest first).
PageHistory parseHistory(String apiJson, int revisionId) {
  final pages = (jsonDecode(apiJson) as Map)['query']?['pages'] as List? ?? const [];
  final revs = pages.isEmpty ? const [] : ((pages.first as Map)['revisions'] as List? ?? const []);
  return PageHistory(
    revisionId: revisionId,
    edits: revs.length,
    editors: {for (final r in revs) (r as Map)['user']}.length,
    since: revs.isEmpty ? '?' : ((revs.first as Map)['timestamp'] as String).substring(0, 10),
  );
}
