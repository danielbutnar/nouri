/// A small robots.txt reader (RFC 9309): the group for our user-agent
/// token, or `*`; the longest matching rule wins, Allow wins a tie; `*`
/// and `$` wildcards. Crawl-delay is read too (not in the RFC, honoured
/// when it asks for more than our own interval).
library;

/// The rules that apply to one user agent.
class RobotsRules {
  RobotsRules({required this.rules, required this.group, this.crawlDelaySeconds});

  /// Nothing is disallowed (no robots.txt, HTTP 4xx: RFC 9309 2.3.1.3).
  RobotsRules.allowAll() : rules = const [], group = 'none', crawlDelaySeconds = null;

  /// Everything is disallowed (robots.txt unreachable, HTTP 5xx: RFC 9309
  /// 2.3.1.4).
  RobotsRules.disallowAll()
    : rules = const [(allow: false, pattern: '/')],
      group = 'unreachable',
      crawlDelaySeconds = null;

  final List<({bool allow, String pattern})> rules;

  /// Which group applied: the user-agent token, `*`, `none` or `unreachable`.
  final String group;
  final int? crawlDelaySeconds;

  /// Whether [path] (with its query) may be fetched.
  bool allows(String path) {
    ({bool allow, String pattern})? best;
    for (final rule in rules) {
      if (rule.pattern.isEmpty) continue; // "Disallow:" with nothing allows all
      if (!_matches(rule.pattern, path)) continue;
      final longer = best == null || rule.pattern.length > best.pattern.length;
      final tieAllow = best != null && rule.pattern.length == best.pattern.length && rule.allow;
      if (longer || tieAllow) best = rule;
    }
    return best?.allow ?? true;
  }
}

/// Parses [text] for the product token [agent] (case-insensitive).
RobotsRules parseRobots(String text, String agent) {
  final token = agent.toLowerCase();
  final groups = <({List<String> agents, List<({bool allow, String pattern})> rules, int? delay})>[];
  List<String>? agents;
  var rules = <({bool allow, String pattern})>[];
  int? delay;
  var lastWasAgent = false;
  void close() {
    final a = agents;
    if (a != null) groups.add((agents: a, rules: rules, delay: delay));
  }

  // A byte order mark (common on Windows servers) must not hide the first
  // group: that would read a disallow as allow-all.
  final body = text.startsWith('\uFEFF') ? text.substring(1) : text;
  for (final raw in body.split(RegExp(r'\r\n|\r|\n'))) {
    final line = raw.split('#').first.trim();
    final colon = line.indexOf(':');
    if (colon <= 0) continue;
    final key = line.substring(0, colon).trim().toLowerCase();
    final value = line.substring(colon + 1).trim();
    if (key == 'user-agent') {
      if (!lastWasAgent) {
        close();
        agents = [];
        rules = [];
        delay = null;
      }
      // The product token only: "NouriPriceCollector/1.0" names us too.
      agents!.add(value.split(RegExp(r'[/\s]')).first.toLowerCase());
      lastWasAgent = true;
      continue;
    }
    lastWasAgent = false;
    if (agents == null) continue;
    if (key == 'allow' || key == 'disallow') rules.add((allow: key == 'allow', pattern: value));
    if (key == 'crawl-delay') delay = double.tryParse(value)?.ceil();
  }
  close();

  // The groups naming our token, else the `*` groups; several groups for
  // the same agent are merged (RFC 9309 2.2.1).
  var chosen = groups.where((g) => g.agents.contains(token)).toList();
  var name = agent;
  if (chosen.isEmpty) {
    chosen = groups.where((g) => g.agents.contains('*')).toList();
    name = '*';
  }
  if (chosen.isEmpty) return RobotsRules(rules: const [], group: 'none');
  final delays = [for (final g in chosen) ?g.delay];
  return RobotsRules(
    rules: [for (final g in chosen) ...g.rules],
    group: name,
    crawlDelaySeconds: delays.isEmpty ? null : delays.reduce((a, b) => a > b ? a : b),
  );
}

bool _matches(String pattern, String path) {
  final anchored = pattern.endsWith(r'$');
  final body = anchored ? pattern.substring(0, pattern.length - 1) : pattern;
  final regex = StringBuffer('^');
  for (final part in body.split('*').indexed) {
    if (part.$1 > 0) regex.write('.*');
    regex.write(RegExp.escape(part.$2));
  }
  if (anchored) regex.write(r'$');
  return RegExp(regex.toString()).hasMatch(path);
}
