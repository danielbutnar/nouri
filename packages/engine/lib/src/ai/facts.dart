// Facts are what the engine tells the model to word (server/src/tasks.ts,
// the reply task), and the fixed templates the app shows when a reply fails
// the output filter (0005 part 1).
import 'output_filter.dart';

/// One thing the engine says this turn, in both languages, with the numbers
/// it carries (the only numbers a reply may repeat).
class Fact {
  const Fact({
    required this.code,
    required this.textEn,
    required this.textRo,
    this.wordsEn,
    this.wordsRo,
    this.numbers = const [],
  });

  /// Engine reason code, e.g. "logged", "water.today".
  final String code;

  final String textEn;
  final String textRo;

  /// The same fact without numbers, for hide-numbers mode. Null when the
  /// fact has no words-only form (then it is left out in that mode, unless
  /// it carries no numbers at all).
  final String? wordsEn;
  final String? wordsRo;

  final List<EngineNumber> numbers;

  String text(String lang) => lang == 'ro' ? textRo : textEn;

  /// The words-only form in [lang]; [text] when the fact has no numbers.
  String? words(String lang) => (lang == 'ro' ? wordsRo : wordsEn) ?? (numbers.isEmpty ? text(lang) : null);

  /// What the Worker gets ({code, text}). In hide-numbers mode the text is
  /// the words-only form, so the model never sees the numbers.
  Map<String, String> toJson({String lang = 'en', bool hideNumbers = false}) => {
    'code': code,
    'text': (hideNumbers ? words(lang) : text(lang)) ?? '',
  };
}

/// Every number in [facts]: the `allowed` list for [filterReply].
List<EngineNumber> numbersOf(Iterable<Fact> facts) => [for (final fact in facts) ...fact.numbers];

/// Every form of [facts] the model may have seen in [lang] (with numbers
/// and words-only), one per line: the `facts` text for [filterReply].
String factText(Iterable<Fact> facts, String lang) => [
  for (final fact in facts) ...[fact.text(lang), ?fact.words(lang)],
].join('\n');

/// How many food names [factLogged] lists before "and more".
const loggedNamesShown = 8;

/// "Logged: 2 × eggs, bread." Pass names without numbers; [namesRo]
/// defaults to [names]. [counts] (same order, 0 or 1 = none said) puts
/// "N ×" before a name and carries each count as an engine number, so a
/// reply may repeat it. The words-only form leaves the counts out.
Fact factLogged(List<String> names, {List<String>? namesRo, List<int> counts = const []}) {
  String list(List<String> items, String more, {required bool withCounts}) {
    final shown = [
      for (final (i, item) in items.take(loggedNamesShown).indexed)
        withCounts && i < counts.length && counts[i] > 1 ? '${counts[i]} × $item' : item,
    ].join(', ');
    return items.length > loggedNamesShown ? '$shown $more' : shown;
  }

  final ro = namesRo ?? names;
  final numbers = [
    for (final (i, count) in counts.take(loggedNamesShown).indexed)
      if (count > 1 && i < names.length) EngineNumber(count.toDouble(), Units.count),
  ];
  return Fact(
    code: 'logged',
    textEn: 'Logged: ${list(names, 'and more', withCounts: true)}.',
    textRo: 'Am notat: ${list(ro, 'și altele', withCounts: true)}.',
    wordsEn: numbers.isEmpty ? null : 'Logged: ${list(names, 'and more', withCounts: false)}.',
    wordsRo: numbers.isEmpty ? null : 'Am notat: ${list(ro, 'și altele', withCounts: false)}.',
    numbers: numbers,
  );
}

/// Glasses of water today and the usual range for this person.
Fact factWaterToday(int glasses, int rangeLow, int rangeHigh) {
  String range(int low, int high) => low == high ? '$low' : '$low–$high';
  final en =
      'Water today: $glasses ${_glassesEn(glasses)}. A usual day is ${range(rangeLow, rangeHigh)} '
      '${_glassesEn(rangeHigh)}.';
  final ro =
      'Apă azi: $glasses ${_glassesRo(glasses)}. O zi obișnuită are ${range(rangeLow, rangeHigh)} '
      '${_glassesRo(rangeHigh)}.';
  return Fact(
    code: 'water.today',
    textEn: en,
    textRo: ro,
    wordsEn: 'Your water for today is noted.',
    wordsRo: 'Apa de azi e notată.',
    numbers: [
      EngineNumber(glasses.toDouble(), Units.glass),
      EngineNumber(rangeLow.toDouble(), Units.glass),
      EngineNumber(rangeHigh.toDouble(), Units.glass),
    ],
  );
}

String _glassesEn(int n) => n == 1 ? 'glass' : 'glasses';

// Romanian: 1 pahar, 2–19 pahare, 20 de pahare (and 101 pahare, 120 de pahare).
String _glassesRo(int n) {
  if (n == 1) return 'pahar';
  final lastTwo = n % 100;
  return n < 20 || (lastTwo >= 1 && lastTwo <= 19) ? 'pahare' : 'de pahare';
}

Fact factNothingLogged() =>
    const Fact(code: 'nothing.logged', textEn: 'Nothing is logged yet today.', textRo: 'Încă nu ai notat nimic azi.');

Fact factCantHelp() => const Fact(
  code: 'cant.help',
  textEn: "I can't help with that here. The taps in the chat can.",
  textRo: 'Nu te pot ajuta cu asta aici. Încearcă butoanele din chat.',
);

/// The fixed template shown when a model reply fails the filter: one line
/// per fact, in [lang] ('ro' or 'en'), words-only in hide-numbers mode.
///
/// Each line is checked by the filter itself; a line that fails is left
/// out, and when nothing is left the "can't help here" line is shown.
String fallbackFor(List<Fact> facts, {required bool hideNumbers, String lang = 'en'}) {
  final lines = <String>[];
  for (final fact in facts) {
    final line = hideNumbers ? fact.words(lang) : fact.text(lang);
    if (line == null || line.trim().isEmpty) continue;
    if (!filterReply(line, allowed: fact.numbers, hideNumbers: hideNumbers, facts: line, lang: lang).ok) continue;
    if ([...lines, line].join('\n').runes.length > maxReplyChars) break;
    lines.add(line);
  }
  return lines.isEmpty ? factCantHelp().text(lang) : lines.join('\n');
}

/// What the app shows for one turn: the model's reply when it passes the
/// filter, else the template.
class CheckedReply {
  const CheckedReply(this.text, this.result);

  final String text;

  /// The filter's verdict on the model's reply (null when there was none).
  final FilterResult? result;

  bool get usedTemplate => result == null || !result!.ok;
}

/// Runs [reply] through the filter against [facts]' numbers and falls back
/// to [fallbackFor] when it fails or is missing (model off or down).
CheckedReply checkReply(String? reply, List<Fact> facts, {required bool hideNumbers, String lang = 'en'}) {
  if (reply == null) return CheckedReply(fallbackFor(facts, hideNumbers: hideNumbers, lang: lang), null);
  final result = filterReply(
    reply,
    allowed: numbersOf(facts),
    hideNumbers: hideNumbers,
    facts: factText(facts, lang),
    lang: lang,
  );
  return CheckedReply(result.ok ? reply : fallbackFor(facts, hideNumbers: hideNumbers, lang: lang), result);
}
