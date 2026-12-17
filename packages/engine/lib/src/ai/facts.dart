// Facts are what the engine says for one turn, and the fixed templates the
// app shows (0005 part 1). Since round 3 every reply is template-only: the
// app shows [templateReply] in the reply language and no longer asks the
// model to word the facts (the Worker's reply task is unused). The output
// filter stays as a guard on each template line and for any future use.
import 'meal_reading.dart';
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
    this.briefEn,
    this.briefRo,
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

  /// The same fact with no names and no numbers ("Logged."), for when a
  /// name in [textEn] or [textRo] fails the filter. Null when there is none.
  final String? briefEn;
  final String? briefRo;

  final List<EngineNumber> numbers;

  String? brief(String lang) => lang == 'ro' ? briefRo : briefEn;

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
    briefEn: 'Logged.',
    briefRo: 'Am notat.',
    numbers: numbers,
  );
}

/// One logged item as a reply names it: the food list's English and
/// Romanian names (round-3 finding G: an English reply names "Eggs", a
/// Romanian one "Ouă"), the count said and the size.
class LoggedName {
  const LoggedName({required this.en, required this.ro, this.count = 0, this.hint = PortionHint.unknown});

  /// [item]'s food list names, or the person's own words in both languages
  /// when the food list has no match.
  factory LoggedName.of(ReadItem item) {
    final food = item.food;
    final said = _capitalise(item.said.trim());
    return LoggedName(en: food?.nameEn ?? said, ro: food?.nameRo ?? said, count: item.count, hint: item.hint);
  }

  final String en;
  final String ro;

  /// The count said (0 or 1 = none shown).
  final int count;

  final PortionHint hint;

  /// The name in [lang] with its size, without the count ("Eggs (small)",
  /// "Ouă (porție mică)").
  String name(String lang) {
    final base = lang == 'ro' ? ro : en;
    final size = switch (hint) {
      PortionHint.small => lang == 'ro' ? 'porție mică' : 'small',
      PortionHint.large => lang == 'ro' ? 'porție mare' : 'large',
      _ => '',
    };
    return size.isEmpty ? base : '$base ($size)';
  }
}

String _capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// "Logged: 2 × Eggs, Bread." in English and "Am notat: 2 × Ouă, Pâine." in
/// Romanian: [factLogged] with each name in the reply's language.
Fact factLoggedItems(List<LoggedName> items) => factLogged(
  [for (final i in items) i.name('en')],
  namesRo: [for (final i in items) i.name('ro')],
  counts: [for (final i in items) i.count],
);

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

/// The whole reply for one turn, from the engine's own sentences only: one
/// line per fact, in [lang] ('ro' or 'en'), words-only in hide-numbers mode.
/// This is what the app shows (template-only replies, round 3); no model
/// words it.
///
/// Each line still passes the output filter as a guard. A line that fails
/// falls back to the fact's brief form ("Logged.") and is left out when that
/// fails too; when nothing is left the "can't help here" line is shown.
String templateReply(List<Fact> facts, {required String lang, required bool hideNumbers}) {
  final lines = <String>[];
  bool passes(String line, Fact fact) =>
      filterReply(line, allowed: fact.numbers, hideNumbers: hideNumbers, facts: line, lang: lang).ok;
  for (final fact in facts) {
    final full = hideNumbers ? fact.words(lang) : fact.text(lang);
    final brief = fact.brief(lang);
    final line = [
      for (final candidate in [full, brief])
        if (candidate != null && candidate.trim().isNotEmpty && passes(candidate, fact)) candidate,
    ].firstOrNull;
    if (line == null) continue;
    if ([...lines, line].join('\n').runes.length > maxReplyChars) break;
    lines.add(line);
  }
  return lines.isEmpty ? factCantHelp().text(lang) : lines.join('\n');
}

/// The fixed template shown when a model reply fails the filter: the same
/// as [templateReply].
String fallbackFor(List<Fact> facts, {required bool hideNumbers, String lang = 'en'}) =>
    templateReply(facts, lang: lang, hideNumbers: hideNumbers);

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
