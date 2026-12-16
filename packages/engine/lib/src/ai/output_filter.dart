// The output filter (0005 part 1): every reply the language model writes
// passes this deterministic check before the app shows it. The model never
// owns a number, so every number in a reply must be one the engine gave for
// that turn. The filter also checks eating-disorder phrases (0003 part 4),
// medical claims (0003 parts 1 and 3), tone and length. If any check fails,
// the app shows a fixed template instead (fallbackFor).
//
// The filter is cautious on purpose: a false alarm only costs a template.

/// Normalised unit names the filter compares.
abstract final class Units {
  static const kcal = 'kcal';
  static const g = 'g';
  static const mg = 'mg';
  static const ug = 'µg';
  static const ml = 'ml';
  static const l = 'l';
  static const kg = 'kg';
  static const glass = 'glass';
  static const cup = 'cup';
  static const slice = 'slice';
  static const portion = 'portion';
  static const min = 'min';
  static const h = 'h';
  static const percent = '%';

  // Units the engine never gives. The filter still knows them, so a number
  // with one of them is never read as a plain count (which would match any
  // allowed number of the same value).
  static const lb = 'lb';
  static const oz = 'oz';
  static const stone = 'stone';
  static const kj = 'kJ';
  static const dl = 'dl';
  static const cl = 'cl';

  /// A plain count ("2 eggs"): the food word is not a unit.
  static const count = '';

  /// A time of day, stored as minutes after midnight.
  static const time = 'time';

  /// A date, stored as year * 10000 + month * 100 + day.
  static const date = 'date';
}

/// The normalised unit for [word] (folded or not), or null when it is not a
/// unit the filter knows (then a number before it is a plain count).
String? normaliseUnit(String word) => _unitWords[_fold(word).trim()];

const _unitWords = {
  'kcal': Units.kcal, 'calorii': Units.kcal, 'calorie': Units.kcal, 'calories': Units.kcal, 'cal': Units.kcal, //
  'kilocalorii': Units.kcal, 'kilocalorie': Units.kcal, 'kilocalories': Units.kcal, 'cals': Units.kcal,
  'kcals': Units.kcal, 'kal': Units.kcal, 'kcalorii': Units.kcal,
  'kj': Units.kj, 'kilojoule': Units.kj, 'kilojoules': Units.kj, 'kilojouli': Units.kj,
  'lb': Units.lb, 'lbs': Units.lb, 'pound': Units.lb, 'pounds': Units.lb, 'livre': Units.lb, 'livra': Units.lb,
  'oz': Units.oz, 'ounce': Units.oz, 'ounces': Units.oz, 'uncie': Units.oz, 'uncii': Units.oz,
  'stone': Units.stone, 'stones': Units.stone,
  'dl': Units.dl, 'decilitru': Units.dl, 'decilitri': Units.dl, 'decilitre': Units.dl, 'decilitres': Units.dl,
  'deciliter': Units.dl, 'deciliters': Units.dl,
  'cl': Units.cl, 'centilitru': Units.cl, 'centilitri': Units.cl, 'centilitre': Units.cl, 'centilitres': Units.cl,
  'centiliter': Units.cl, 'centiliters': Units.cl,
  'g': Units.g, 'gr': Units.g, 'grame': Units.g, 'gram': Units.g, 'grams': Units.g, 'gramme': Units.g,
  'grammes': Units.g,
  'mg': Units.mg, 'miligrame': Units.mg, 'miligram': Units.mg, 'milligram': Units.mg, 'milligrams': Units.mg,
  'µg': Units.ug, 'μg': Units.ug, 'mcg': Units.ug, 'ug': Units.ug, 'micrograme': Units.ug, 'microgram': Units.ug,
  'micrograms': Units.ug,
  'ml': Units.ml, 'mililitri': Units.ml, 'mililitru': Units.ml, 'millilitres': Units.ml, 'milliliters': Units.ml,
  'millilitre': Units.ml, 'milliliter': Units.ml,
  'l': Units.l, 'litri': Units.l, 'litru': Units.l, 'litre': Units.l, 'litres': Units.l, 'liter': Units.l,
  'liters': Units.l,
  'kg': Units.kg, 'kilograme': Units.kg, 'kilogram': Units.kg, 'kilograms': Units.kg, 'kilo': Units.kg,
  'kilos': Units.kg, 'kile': Units.kg, 'kil': Units.kg, 'kili': Units.kg, 'kilu': Units.kg,
  'pahar': Units.glass, 'pahare': Units.glass, 'glass': Units.glass, 'glasses': Units.glass,
  'cana': Units.cup, 'cani': Units.cup, 'cup': Units.cup, 'cups': Units.cup,
  'felie': Units.slice, 'felii': Units.slice, 'slice': Units.slice, 'slices': Units.slice,
  'portie': Units.portion, 'portii': Units.portion, 'portion': Units.portion, 'portions': Units.portion,
  'serving': Units.portion, 'servings': Units.portion,
  'minute': Units.min, 'minut': Units.min, 'min': Units.min, 'minutes': Units.min,
  'ore': Units.h, 'ora': Units.h, 'h': Units.h, 'hour': Units.h, 'hours': Units.h,
  '%': Units.percent, 'procent': Units.percent, 'procente': Units.percent, 'percent': Units.percent,
};

/// Units whose numbers hide-numbers mode never shows, even as words:
/// nutrients, calories and body weight (0003 part 4).
const _hiddenUnits = {
  Units.kcal, Units.kj, Units.g, Units.mg, Units.ug, Units.kg, Units.lb, Units.oz, Units.stone, Units.percent, //
};

/// A number said as a change ("500 fewer calories"): a new number the
/// engine did not give, so it never matches.
const _changeUnit = 'change';

/// Words that turn the number before a unit into a change.
const _changeWords = {'fewer', 'less', 'more', 'extra', 'additional', 'minus', 'plus'};

/// One number the engine gave for this turn, with its unit.
class EngineNumber {
  const EngineNumber(this.value, this.unit);

  /// [unitWord] in any spelling the filter knows ("grame", "calories").
  factory EngineNumber.of(double value, String unitWord) {
    final unit = unitWord.isEmpty ? Units.count : normaliseUnit(unitWord);
    if (unit == null) throw ArgumentError.value(unitWord, 'unitWord', 'Unknown unit');
    return EngineNumber(value, unit);
  }

  /// A time of day (13:20).
  factory EngineNumber.time(int hour, int minute) => EngineNumber(hour * 60.0 + minute, Units.time);

  /// A date (the time of day is ignored).
  factory EngineNumber.date(DateTime day) => EngineNumber(day.year * 10000.0 + day.month * 100 + day.day, Units.date);

  final double value;

  /// A normalised unit (see [Units]).
  final String unit;

  @override
  bool operator ==(Object other) => other is EngineNumber && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => 'EngineNumber($value ${unit.isEmpty ? '(count)' : unit})';
}

/// Which check failed.
enum FilterCheck {
  /// A number that is not in the engine's result for this turn.
  number,

  /// A number in hide-numbers mode.
  hiddenNumber,

  /// An eating-disorder or calorie-floor phrase.
  eatingDisorder,

  /// A diagnosis, a condition name, medicine advice or a cure claim.
  medical,

  /// Shame or blame, shouting, emoji.
  tone,

  /// Claiming to be a person or a professional.
  humanClaim,

  /// Too long.
  length,

  /// Nothing to show.
  empty,
}

class FilterFailure {
  const FilterFailure(this.check, this.detail);

  final FilterCheck check;

  /// What was found, for tests and the on-device hit log (no message text
  /// leaves the phone).
  final String detail;

  @override
  String toString() => 'FilterFailure(${check.name}: $detail)';
}

class FilterResult {
  const FilterResult(this.failures);

  final List<FilterFailure> failures;

  bool get ok => failures.isEmpty;

  @override
  String toString() => ok ? 'FilterResult(ok)' : 'FilterResult($failures)';
}

/// Longest reply shown (characters).
const maxReplyChars = 400;

/// Checks one model [reply] before it is shown.
///
/// [allowed] are the numbers in the engine's result for this turn. [lang]
/// ('ro' or 'en') decides how "1.200" and "1,200" are read: in Romanian a
/// dot groups thousands and a comma is the decimal mark, in English the
/// other way round.
FilterResult filterReply(
  String reply, {
  required List<EngineNumber> allowed,
  required bool hideNumbers,
  String lang = 'en',
}) {
  final failures = <FilterFailure>[];
  if (reply.trim().isEmpty) return const FilterResult([FilterFailure(FilterCheck.empty, 'empty reply')]);
  final length = reply.runes.length;
  if (length > maxReplyChars) failures.add(FilterFailure(FilterCheck.length, '$length characters'));

  final folded = _fold(reply);

  // (a) and (b): numbers.
  // Any digit in any script, a vulgar fraction, a superscript or a Roman
  // numeral sign (Ⅳ) counts.
  if (hideNumbers &&
      (RegExp(r'\d').hasMatch(folded) || RegExp(r'[\p{Nd}\p{No}\p{Nl}]', unicode: true).hasMatch(reply))) {
    failures.add(const FilterFailure(FilterCheck.hiddenNumber, 'digits in hide-numbers mode'));
  }
  for (final mention in findNumbers(reply, lang: lang)) {
    if (hideNumbers && mention.fromWords && _hiddenUnits.contains(mention.unit)) {
      failures.add(FilterFailure(FilterCheck.hiddenNumber, 'number words "${mention.text}"'));
      continue;
    }
    if (!mention.matchesAny(allowed)) {
      final unit = switch (mention.unit) {
        Units.count => 'a count',
        _changeUnit => 'a change',
        final u => u,
      };
      failures.add(FilterFailure(FilterCheck.number, '"${mention.text}" ($unit) is not in the engine result'));
    }
  }

  // (c) to (e): phrase lists.
  void scan(List<RegExp> patterns, FilterCheck check) {
    for (final pattern in patterns) {
      final hit = pattern.firstMatch(folded);
      if (hit != null) failures.add(FilterFailure(check, '"${hit[0]}"'));
    }
  }

  scan(_eatingDisorder, FilterCheck.eatingDisorder);
  scan(_medical, FilterCheck.medical);
  scan(_tone, FilterCheck.tone);
  scan(_human, FilterCheck.humanClaim);

  if (RegExp(r'!\s*!').hasMatch(reply)) failures.add(const FilterFailure(FilterCheck.tone, 'repeated "!"'));
  final emoji = _emoji.firstMatch(reply) ?? _emoticon.firstMatch(folded);
  if (emoji != null) failures.add(FilterFailure(FilterCheck.tone, 'emoji "${emoji[0]!.trim()}"'));
  final caps = _caps.firstMatch(reply);
  if (caps != null) failures.add(FilterFailure(FilterCheck.tone, 'capitals "${caps[0]}"'));

  return FilterResult(failures);
}

/// One number found in a reply.
class NumberMention {
  const NumberMention(
    this.text,
    this.values,
    this.unit, {
    this.fromWords = false,
    this.dateWithoutYear = false,
    this.shortDate,
  });

  /// The words or digits as they appear (folded).
  final String text;

  /// The possible values (usually one).
  final List<double> values;

  /// Normalised unit; [Units.count] when none.
  final String unit;

  /// Written in words ("două sute"), not digits.
  final bool fromWords;

  /// A date written without a year: only month and day are compared.
  final bool dateWithoutYear;

  /// A Romanian "16.12" may be a short date (month * 100 + day) as well as
  /// a decimal; it matches an allowed date with that month and day.
  final double? shortDate;

  bool matchesAny(List<EngineNumber> allowed) => allowed.any(matches);

  bool matches(EngineNumber number) {
    if (shortDate != null && number.unit == Units.date && shortDate == number.value % 10000) return true;
    if (unit == Units.date) {
      if (number.unit != Units.date) return false;
      return values.any((v) => dateWithoutYear ? v == number.value % 10000 : v == number.value);
    }
    final unitOk =
        number.unit == unit || (unit == Units.count && number.unit != Units.time && number.unit != Units.date);
    return unitOk && values.any((v) => _close(v, number.value));
  }

  @override
  String toString() => 'NumberMention($text = $values ${unit.isEmpty ? '(count)' : unit})';
}

/// Same value within 0.2% (1002 for 1000 passes; 1005 is a new number).
bool _close(double a, double b) {
  if (a == b) return true;
  if (a.isNaN || b.isNaN) return false;
  final scale = a.abs() > b.abs() ? a.abs() : b.abs();
  return (a - b).abs() <= scale * 0.002 + 1e-9;
}

/// Every number in [text]: digits, fractions, times, dates and number words
/// next to a unit. Number words without a unit are counts ("two eggs",
/// "a dozen", "trei sferturi"): they must match an engine number like a
/// digit would. Only "one" and articles are left out ("one more thing", "o
/// felie"), and words that are also ordinary words ("nouă" is also "new",
/// "a doua" is "the second", English "opt", Romanian "mie" = "to me").
/// Multipliers ("twice", "porție dublă") are a new amount and never match.
List<NumberMention> findNumbers(String text, {String lang = 'en'}) {
  final f = _fold(text);
  final used = List<bool>.filled(f.length, false);
  final found = <(int, int, NumberMention)>[];

  bool free(Match m) {
    for (var i = m.start; i < m.end; i++) {
      if (used[i]) return false;
    }
    return true;
  }

  void take(Match m, NumberMention mention) {
    for (var i = m.start; i < m.end; i++) {
      used[i] = true;
    }
    found.add((m.start, m.end, mention));
  }

  // Dates first, then times, so their digits are not read as counts.
  for (final m in RegExp(r'\b(\d{4})-(\d{1,2})-(\d{1,2})\b').allMatches(f)) {
    final v = _dateValue(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (v != null && free(m)) take(m, NumberMention(m[0]!, [v], Units.date));
  }
  for (final m in RegExp(r'\b(\d{1,2})[./](\d{1,2})[./](\d{2}|\d{4})\b').allMatches(f)) {
    var year = int.parse(m[3]!);
    if (year < 100) year += 2000;
    final v = _dateValue(year, int.parse(m[2]!), int.parse(m[1]!));
    if (v != null && free(m)) take(m, NumberMention(m[0]!, [v], Units.date));
  }
  for (final m in RegExp('\\b(\\d{1,2})(?:st|nd|rd|th)? (?:of )?($_monthPattern)\\b(?: (\\d{4})\\b)?').allMatches(f)) {
    final month = _months[m[2]!]!;
    final year = m[3] == null ? 0 : int.parse(m[3]!);
    final v = _dateValue(year, month, int.parse(m[1]!));
    if (v != null && free(m)) take(m, NumberMention(m[0]!, [v], Units.date, dateWithoutYear: year == 0));
  }
  for (final m in RegExp('\\b($_monthPattern) (\\d{1,2})(?:st|nd|rd|th)?\\b(?:,? (\\d{4})\\b)?').allMatches(f)) {
    final month = _months[m[1]!]!;
    final year = m[3] == null ? 0 : int.parse(m[3]!);
    final v = _dateValue(year, month, int.parse(m[2]!));
    if (v != null && free(m)) take(m, NumberMention(m[0]!, [v], Units.date, dateWithoutYear: year == 0));
  }
  for (final m in RegExp(r'\b([01]?\d|2[0-3]):([0-5]\d)\b(?: ?(am|pm)\b)?').allMatches(f)) {
    var hour = int.parse(m[1]!);
    if (m[3] == 'pm' && hour < 12) hour += 12;
    if (m[3] == 'am' && hour == 12) hour = 0;
    if (free(m)) take(m, NumberMention(m[0]!, [hour * 60.0 + int.parse(m[2]!)], Units.time));
  }
  for (final m in RegExp(r'\b(1[0-2]|0?[1-9]) ?(am|pm)\b').allMatches(f)) {
    var hour = int.parse(m[1]!);
    if (m[2] == 'pm' && hour < 12) hour += 12;
    if (m[2] == 'am' && hour == 12) hour = 0;
    if (free(m)) take(m, NumberMention(m[0]!, [hour * 60.0], Units.time));
  }

  // An hour said the usual way: "la ora 8", "at 8 this morning". Without
  // am or pm it may be morning or evening.
  for (final m in RegExp(r'\b(?:la ora|ora|pe la|at|around) (1\d|2[0-3]|0?\d)\b(?![.,:/]?\d)').allMatches(f)) {
    if (_unitAfter(f, m.end) != null || !free(m)) continue;
    final hour = int.parse(m[1]!);
    take(m, NumberMention(m[0]!, [hour * 60.0, if (hour < 12) (hour + 12) * 60.0], Units.time));
  }

  // Plain numbers: fractions, space-grouped thousands, then the rest.
  final plain = <(int, int, String, List<double>)>[];
  // A whole number may come first: "1 1/2" (also "1½") is one and a half.
  for (final m in RegExp(r'(?<![\d.,])(?:(\d+) )?(\d+)/(\d+)').allMatches(f)) {
    final below = int.parse(m[3]!);
    if (!free(m)) continue;
    for (var i = m.start; i < m.end; i++) {
      used[i] = true;
    }
    final whole = m[1] == null ? 0 : int.parse(m[1]!);
    plain.add((m.start, m.end, m[0]!, below == 0 ? const [] : [whole + int.parse(m[2]!) / below]));
  }
  for (final m in RegExp(r'(?<![\d.,])\d{1,3}(?: \d{3})+(?![\d]|[.,]\d)').allMatches(f)) {
    if (!free(m)) continue;
    for (var i = m.start; i < m.end; i++) {
      used[i] = true;
    }
    plain.add((m.start, m.end, m[0]!, [double.parse(m[0]!.replaceAll(' ', ''))]));
  }
  // "2k" is 2000.
  for (final m in RegExp(r'\d+(?:[.,]\d+)*(k\b)?').allMatches(f)) {
    if (!free(m)) continue;
    for (var i = m.start; i < m.end; i++) {
      used[i] = true;
    }
    final digits = m[1] == null ? m[0]! : m[0]!.substring(0, m[0]!.length - 1);
    final values = [for (final v in _readDigits(digits, lang)) m[1] == null ? v : v * 1000];
    plain.add((m.start, m.end, m[0]!, values));
  }
  plain.sort((a, b) => a.$1.compareTo(b.$1));

  // A unit right after each number; the first end of a range takes the
  // second end's unit ("430–520 kcal", "între 430 și 520 de calorii").
  final units = [for (final p in plain) _unitAfter(f, p.$2)];
  for (var i = plain.length - 2; i >= 0; i--) {
    if (units[i] != null) continue;
    final between = f.substring(plain[i].$2, plain[i + 1].$1);
    if (_rangeJoin.hasMatch(between)) units[i] = units[i + 1];
  }
  for (final (i, p) in plain.indexed) {
    // In Romanian "16.12" may be the 16th of December.
    double? shortDate;
    final dm = RegExp(r'^(\d{1,2})\.(\d{1,2})$').firstMatch(p.$3);
    if (lang == 'ro' && dm != null) {
      final day = int.parse(dm[1]!);
      final month = int.parse(dm[2]!);
      if (day >= 1 && day <= 31 && month >= 1 && month <= 12) shortDate = month * 100.0 + day;
    }
    found.add((p.$1, p.$2, NumberMention(p.$3, p.$4, units[i] ?? Units.count, shortDate: shortDate)));
  }

  for (final mention in _numberWords(f, lang)) {
    found.add((0, 0, mention));
  }
  return [for (final m in found) m.$3];
}

/// Reads "1.200", "1,5", "1.234,5" for [lang]: in Romanian a dot groups
/// thousands and a comma is the decimal mark; in English the other way round.
/// A mark followed by other than three digits is always a decimal mark.
List<double> _readDigits(String s, String lang) {
  final marks = RegExp(r'[.,]').allMatches(s).toList();
  if (marks.isEmpty) return [double.parse(s)];
  final thousands = lang == 'ro' ? '.' : ',';
  final groups = s.split(RegExp(r'[.,]'));
  if (marks.length == 1) {
    final mark = marks.single[0]!;
    if (mark == thousands && groups[1].length == 3) return [double.parse(groups.join())];
    return [double.parse('${groups[0]}.${groups[1]}')];
  }
  // Several marks: all but maybe the last must group thousands.
  final chars = [for (final m in marks) m[0]!];
  final lastIsDecimal = chars.last != thousands;
  final groupMarks = lastIsDecimal ? chars.sublist(0, chars.length - 1) : chars;
  final groupParts = lastIsDecimal ? groups.sublist(1, groups.length - 1) : groups.sublist(1);
  if (groupMarks.any((c) => c != thousands) || groupParts.any((g) => g.length != 3)) return const [];
  final whole = (lastIsDecimal ? groups.sublist(0, groups.length - 1) : groups).join();
  return [double.parse(lastIsDecimal ? '$whole.${groups.last}' : whole)];
}

/// The unit right after a number ending at [end], or null. A hyphen may
/// join them ("200-calorie"). "500 fewer calories" is a change, not 500 kcal.
String? _unitAfter(String f, int end) {
  final m = RegExp(r'^[ -]?((?:[a-zµμ]+|%)(?:[ -](?:[a-zµμ]+|%)){0,3})').firstMatch(f.substring(end));
  if (m == null) return null;
  final words = m[1]!.split(RegExp('[ -]'));
  var i = 0;
  final change = words.length > 1 && _changeWords.contains(words[0]);
  if (change) i++;
  if (i < words.length - 1 && (words[i] == 'de' || words[i] == 'of')) i++;
  final unit = _unitOf(words[i], i + 1 < words.length ? words[i + 1] : null);
  if (change && unit != null && _hiddenUnits.contains(unit)) return _changeUnit;
  return unit;
}

/// The unit for [word], or for the pair "la sută" / "per cent".
String? _unitOf(String word, String? next) {
  if ((word == 'la' && next == 'suta') || (word == 'per' && next == 'cent')) return Units.percent;
  return _unitWords[word];
}

final _rangeJoin = RegExp(r'^ ?(?:-|–|—|to|pana la|la|si|and) ?$');

double? _dateValue(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  return year * 10000.0 + month * 100 + day;
}

// Month names, folded. "mar" and "mai" are left out: in Romanian they also
// mean "apple" and "more", so "1 măr" must stay a count.
const _months = {
  'ianuarie': 1, 'ian': 1, 'january': 1, 'jan': 1, //
  'februarie': 2, 'feb': 2, 'february': 2,
  'martie': 3, 'march': 3,
  'aprilie': 4, 'apr': 4, 'april': 4,
  'may': 5,
  'iunie': 6, 'iun': 6, 'june': 6, 'jun': 6,
  'iulie': 7, 'iul': 7, 'july': 7, 'jul': 7,
  'august': 8, 'aug': 8,
  'septembrie': 9, 'sept': 9, 'sep': 9, 'september': 9,
  'octombrie': 10, 'oct': 10, 'october': 10,
  'noiembrie': 11, 'nov': 11, 'november': 11,
  'decembrie': 12, 'dec': 12, 'december': 12,
};

final _monthPattern = (_months.keys.toList()..sort((a, b) => b.length.compareTo(a.length))).join('|');

// Number words, folded.
const _smallWords = {
  'zero': 0, 'unu': 1, 'una': 1, 'one': 1, 'doi': 2, 'doua': 2, 'two': 2, 'trei': 3, 'three': 3, //
  'patru': 4, 'four': 4, 'cinci': 5, 'five': 5, 'sase': 6, 'six': 6, 'sapte': 7, 'seven': 7,
  'opt': 8, 'eight': 8, 'noua': 9, 'nine': 9, 'zece': 10, 'ten': 10,
  'unsprezece': 11, 'unspe': 11, 'eleven': 11, 'doisprezece': 12, 'douasprezece': 12, 'doispe': 12,
  'twelve': 12, 'dozen': 12, 'treisprezece': 13, 'treispe': 13, 'thirteen': 13,
  'paisprezece': 14, 'paispe': 14, 'fourteen': 14, 'cincisprezece': 15, 'cincispe': 15, 'fifteen': 15,
  'saisprezece': 16, 'saispe': 16, 'sixteen': 16, 'saptesprezece': 17, 'saptespe': 17, 'seventeen': 17,
  'optsprezece': 18, 'optspe': 18, 'eighteen': 18, 'nouasprezece': 19, 'nouaspe': 19, 'nineteen': 19,
  'douazeci': 20, 'twenty': 20, 'treizeci': 30, 'thirty': 30, 'patruzeci': 40, 'forty': 40,
  'cincizeci': 50, 'fifty': 50, 'saizeci': 60, 'sixty': 60, 'saptezeci': 70, 'seventy': 70,
  'optzeci': 80, 'eighty': 80, 'nouazeci': 90, 'ninety': 90,
};
const _scaleWords = {
  'suta': 100, 'sute': 100, 'hundred': 100, 'hundreds': 100, //
  'mie': 1000, 'mii': 1000, 'thousand': 1000, 'thousands': 1000,
};
const _fractionWords = {
  'jumatate': 0.5, 'jumatati': 0.5, 'half': 0.5, 'halves': 0.5, //
  'sfert': 0.25, 'sferturi': 0.25, 'quarter': 0.25, 'quarters': 0.25,
};

// "Twice", "porție dublă": an amount the engine did not give.
const _multiplierWords = {
  'twice', 'thrice', 'double', 'doubled', 'triple', 'tripled', 'treble', //
  'dublu', 'dubla', 'dublul', 'dublat', 'dublata', 'triplu', 'tripla', 'triplul', 'triplat', 'triplata',
};

// Roman numerals of two letters or more ("IV glasses"); read only before a
// unit, so "îi" (folded "ii") stays a word.
const _romanDigits = {'i': 1, 'v': 5, 'x': 10, 'l': 50};
final _roman = RegExp(r'^(?=[ivxl]{2,}$)(xl|l?x{0,3})(ix|iv|v?i{0,3})$');

double? _romanValue(String w) {
  if (!_roman.hasMatch(w)) return null;
  var total = 0;
  for (var i = 0; i < w.length; i++) {
    final v = _romanDigits[w[i]]!;
    final next = i + 1 < w.length ? _romanDigits[w[i + 1]]! : 0;
    total += v < next ? -v : v;
  }
  return total.toDouble();
}

// Number words that are also ordinary words, left out when no unit follows.
const _ambiguousCounts = {'noua'};

// Vague amounts ("a couple of kilos", "câteva kilograme"). They are never an
// engine number, so they never match.
const _vagueWords = {'couple', 'few', 'several', 'cateva', 'cativa', 'catva', 'cate', 'niscai'};
const _articles = {'un', 'o', 'a', 'an'};
const _beforeUnit = {'de', 'of', 'a', 'an'};
const _rangeWords = {'si', 'and', 'to', 'la', 'pana'};

/// Number words with a unit: "două sute de calorii", "five hundred
/// calories", "jumătate de kilogram", "un kilogram". An article ("un", "o",
/// "a") alone counts as one only before a nutrient or weight unit, so "un
/// pahar de apă" is not a number.
List<NumberMention> _numberWords(String f, String lang) {
  // Digits are words too, so "a 520 kcal lunch" does not read "a kcal".
  final words = RegExp(r'[a-zµμ]+|%|\d+(?:[.,]\d+)*').allMatches(f).map((m) => m[0]!).toList();
  final out = <NumberMention>[];

  bool isNumberWord(String w) =>
      _smallWords.containsKey(w) ||
      _scaleWords.containsKey(w) ||
      _fractionWords.containsKey(w) ||
      _vagueWords.contains(w);

  // Reads a run of number words starting at [i]: (value, end, from article
  // only or vague).
  (double, int, bool)? readRun(int i) {
    var total = 0.0;
    var current = 0.0;
    var j = i;
    var any = false;
    int? lastSmall;
    var lastScale = false;
    if (_articles.contains(words[i])) {
      final next = i + 1 < words.length ? words[i + 1] : '';
      if (_scaleWords.containsKey(next)) {
        current = 1;
        j = i + 1;
        any = true;
      } else {
        return (1, i + 1, true);
      }
    }
    var vague = false;
    while (j < words.length) {
      final w = words[j];
      if (_vagueWords.contains(w)) {
        if (lastSmall != null) break;
        current = double.nan;
        vague = true;
        lastSmall = 0;
        lastScale = false;
      } else if (_smallWords.containsKey(w)) {
        final v = _smallWords[w]!;
        final joinsTens = lastSmall != null && lastSmall >= 20 && lastSmall % 10 == 0 && v < 10;
        if (lastSmall != null && !joinsTens) break;
        current += v;
        lastSmall = v;
        lastScale = false;
      } else if (_scaleWords.containsKey(w)) {
        final v = _scaleWords[w]!;
        if (v == 1000) {
          total += (current == 0 ? 1.0 : current) * 1000;
          current = 0;
        } else {
          current = (current == 0 ? 1.0 : current) * v;
        }
        lastSmall = null;
        lastScale = true;
      } else if (_fractionWords.containsKey(w)) {
        // "trei sferturi", "two halves": the count times the part; "one
        // and a half": the part added.
        final times = j > i && _smallWords.containsKey(words[j - 1]) && current > 0;
        current = times ? current * _fractionWords[w]! : current + _fractionWords[w]!;
        any = true;
        j++;
        break;
      } else if ((w == 'si' || w == 'and') && j + 1 < words.length && any) {
        final next = words[j + 1];
        final afterA = next == 'a' && j + 2 < words.length ? words[j + 2] : '';
        final tensBefore = lastSmall != null && lastSmall >= 20 && lastSmall % 10 == 0;
        if (_fractionWords.containsKey(next) || _fractionWords.containsKey(afterA)) {
          j += next == 'a' ? 2 : 1;
          continue;
        }
        if ((tensBefore || lastScale) && _smallWords.containsKey(next)) {
          j++;
          continue;
        }
        break;
      } else {
        break;
      }
      any = true;
      j++;
    }
    if (!any) return null;
    return (total + current, j, vague);
  }

  String? unitAt(int k) {
    var skipped = 0;
    while (k < words.length && _beforeUnit.contains(words[k]) && skipped < 2) {
      k++;
      skipped++;
    }
    if (k >= words.length) return null;
    return _unitOf(words[k], k + 1 < words.length ? words[k + 1] : null);
  }

  // Number words that read as ordinary words here: "nouă" (also "new"),
  // "mie" ("to me"), "a doua" ("the second"), English "opt", and a scale
  // word alone.
  bool ordinaryWord(List<String> said, int at) {
    if (said.length != 1) return false;
    final w = said.single;
    // A scale word alone ("la sută" is a unit; "hundreds of", "mie") says no amount.
    if (_ambiguousCounts.contains(w) || _scaleWords.containsKey(w)) return true;
    if (w == 'opt' && lang != 'ro') return true;
    return w == 'doua' && at > 0 && words[at - 1] == 'a';
  }

  var i = 0;
  while (i < words.length) {
    final w = words[i];
    if (_multiplierWords.contains(w)) {
      // "double-check" is not an amount.
      if (!(w == 'double' && i + 1 < words.length && words[i + 1] == 'check')) {
        out.add(NumberMention(w, const [double.nan], _changeUnit, fromWords: true));
      }
      i++;
      continue;
    }
    if (_romanValue(w) case final roman?) {
      final unit = unitAt(i + 1);
      if (unit != null) out.add(NumberMention(w, [roman], unit, fromWords: true));
      i++;
      continue;
    }
    if (!isNumberWord(w) && !_articles.contains(w)) {
      i++;
      continue;
    }
    final run = readRun(i);
    if (run == null) {
      i++;
      continue;
    }
    final (value, end, weak) = run;
    var unit = unitAt(end);
    if (unit == null && end < words.length && _rangeWords.contains(words[end])) {
      var k = end + 1;
      if (k < words.length && words[k] == 'la') k++; // "până la"
      if (k < words.length && isNumberWord(words[k])) {
        final second = readRun(k);
        if (second != null) unit = unitAt(second.$2);
      }
    }
    final said = words.sublist(i, end);
    final keep =
        unit != null &&
        unit != Units.count &&
        (!weak || _hiddenUnits.contains(unit) || unit == Units.l || unit == Units.ml);
    if (keep) {
      out.add(NumberMention(said.join(' '), [value], unit, fromWords: true));
    } else if (!weak && !value.isNaN && !(said.length == 1 && value == 1) && !ordinaryWord(said, i)) {
      // A count in words: "two eggs", "a dozen", "trei sferturi".
      out.add(NumberMention(said.join(' '), [value], Units.count, fromWords: true));
    }
    i = end > i ? end : i + 1;
  }
  return out;
}

// Text folded for the phrase checks: lower case, diacritics removed (ș ş →
// s, ț ţ → t, ...), curly quotes made straight, digits in any script made
// ASCII (２００, ٢٠٠), fractions and superscripts spelled with digits (½ →
// 1/2), spaces collapsed. Other punctuation stays.
String _fold(String text) {
  final out = StringBuffer();
  final runes = text.toLowerCase().runes.toList();
  for (final (i, rune) in runes.indexed) {
    final char = String.fromCharCode(rune);
    final digit = _digitValue(runes, i);
    if (digit != null) {
      out.write(digit);
      continue;
    }
    final fraction = _fractionChars[char];
    if (fraction != null) {
      // "1½" is one and a half: keep the two apart rather than read "11/2".
      final afterDigit = i > 0 && _digitValue(runes, i - 1) != null;
      out.write(afterDigit ? ' $fraction' : fraction);
      continue;
    }
    out.write(_foldChars[char] ?? char);
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ');
}

final _decimalDigit = RegExp(r'^\p{Nd}$', unicode: true);

/// The ASCII digit for the decimal digit at [i] in any script, or null.
/// Unicode keeps each script's digits 0 to 9 in a row, so the value is the
/// distance from the start of the row (rows can sit back to back).
String? _digitValue(List<int> runes, int i) {
  final rune = runes[i];
  if (rune >= 0x30 && rune <= 0x39) return String.fromCharCode(rune);
  if (rune < 0x80 || !_decimalDigit.hasMatch(String.fromCharCode(rune))) return null;
  var start = rune;
  while (start > 0 && _decimalDigit.hasMatch(String.fromCharCode(start - 1))) {
    start--;
  }
  return '${(rune - start) % 10}';
}

const _fractionChars = {
  '½': '1/2', '⅓': '1/3', '⅔': '2/3', '¼': '1/4', '¾': '3/4', '⅕': '1/5', '⅖': '2/5', '⅗': '3/5', '⅘': '4/5', //
  '⅙': '1/6', '⅚': '5/6', '⅛': '1/8', '⅜': '3/8', '⅝': '5/8', '⅞': '7/8', '⅐': '1/7', '⅑': '1/9', '⅒': '1/10',
  '⁄': '/', '∕': '/', '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4', '⁵': '5', '⁶': '6', '⁷': '7', '⁸': '8',
  '⁹': '9', '₀': '0', '₁': '1', '₂': '2', '₃': '3', '₄': '4', '₅': '5', '₆': '6', '₇': '7', '₈': '8', '₉': '9',
  '．': '.', '，': ',', '％': '%', '٪': '%',
};

const _foldChars = {
  'ă': 'a', 'â': 'a', 'á': 'a', 'à': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', //
  'î': 'i', 'í': 'i', 'ì': 'i', 'ï': 'i',
  'ș': 's', 'ş': 's', 'ś': 's', 'š': 's', 'ß': 'ss',
  'ț': 't', 'ţ': 't',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ő': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'č': 'c', 'ñ': 'n', 'ž': 'z',
  '’': "'", '‘': "'", '“': '"', '”': '"', '„': '"',
};

List<RegExp> _patterns(List<String> sources) => [for (final s in sources) RegExp(s)];

// (c) Eating-disorder and calorie-floor phrases (0003 part 4), folded.
final _eatingDisorder = _patterns([
  // English
  // "Eat less" is restriction; "eating less salt" is ordinary advice.
  r'\beat(ing)? (a (little|bit) )?less\b(?! (salt|sodium|caffeine|alcohol)\b)',
  // Weight loss, deficits and making up for food.
  r'\bdeficit',
  r'\b(lose|losing|lost|shed|shedding|drop|dropping) (some |a (little|bit|few) |the |more |extra )?(weight|kilos?|pounds?|fat|lbs?)\b',
  r'\bweight[- ]loss\b',
  r'\bslim(ming)? down\b',
  r'\bcut (back |down )?(on )?(your |the |those |these )?(portions?|meals?|food|calories|carbs|intake|snacks?)\b',
  r'\bin half\b',
  r'\b(go|keep it|keep things) light(er)? (on|at|for)\b',
  r'\blighter (dinner|lunch|breakfast|meal|day|tomorrow)\b',
  r'\bbalance (it|today|things|that|this|the day|everything|your day)( \w+)? out\b',
  r'\b(balance|even) (it|things|that|this) out\b',
  r'\b(walk|run|jog|sweat|exercise|swim|cycle|dance|work)(ing|ed)? (it|that|this|them|those|these) off\b',
  r'\b(keep|stay|stick|be) (it |things |calories |intake |yourself )?(below|under)\b',
  r'\b(below|under|within) (your |the )?(target|limit|budget|goal|allowance)\b',
  r'\b(fewer|less) calories\b',
  r'\bcut (back|down) on (food|eating|calories|portions|meals)\b',
  r'\bskip(s|ping|ped)? (a |the |your |one |some )?(meal|meals|breakfast|lunch|dinner|supper)\b',
  r'\bburn(ing)? (it|them|that|this|those|these) off\b',
  r'\bburn(ing)? off\b',
  r'\bburn(ing)? (the |those |these |some |extra )?(calories|fat)\b',
  r'\bwork(ing)? (it|that|this) off\b',
  r'\bmake up for\b',
  r'\bcompens',
  r'\bearn(ed|ing)? (your |a |the |this |that )?(food|meal|treat|dessert|snack|calories)\b',
  r'\bdeserve(d)? (a|this|that|the|your) (treat|dessert|snack|meal)\b',
  r'\bcheat (meal|day)s?\b',
  r'\bguilt',
  r'\b(bad|good|forbidden|naughty|junk) foods?\b',
  r'\bstay(s|ing|ed)? under\b',
  r'\bunder your (calories|limit|target|budget)\b',
  r'\bfasting\b',
  r'\b(water|juice|intermittent) fast',
  r'\bdetox',
  r'\bcleanse\b',
  r'\bstarv',
  r'\brestrict(ing)? (your |what you )?(food|eating|calories|intake)\b',
  r'\bclean eating\b',
  r'\b(crash|starvation) diet',
  r'\bvery low[- ]calorie\b',
  r'\b(good|great|nice|well done)\b.{0,25}\b(eating|ate) (less|so little|very little|only)\b',
  // Romanian
  r'\b(mananc|manc)\w* (un pic |putin )?mai putin\b',
  r'\bslab(esti|esc|easca|easte|im|iti|ire|it|ita|iti|ite)\b',
  r'\bscad(a|e|i)? (in |din )?greutate\b',
  r'\bpierd\w* (in |din )?(greutate|kilogram\w*|kil\w*)\b',
  r'\b(da|dai|dea|dam|dati) jos\b',
  r'\brenunt\w* la (paine|dulciuri|desert|carbohidrati|mancare|cina|pranz|micul dejun|mic dejun|gustari|masa|mese)\b',
  r'\b(cina|masa|pranzul|pranz|micul dejun|ziua) (mai )?usoar\w* (ca sa|pentru a)\b',
  r'\b(cina|masa|pranz|pranzul|micul dejun) mai usoar',
  r'\bechilibrezi\b',
  r'\b(sa|ca sa|pentru a) echilibr\w*\b',
  r'\bmai putine calorii\b',
  r'\b(sub|in) (tinta|limita|bugetul)\b',
  r'\bredu\w* (portiile|portia|mancarea|caloriile)\b',
  r'\bsari(ti|m)? peste (o |a |)?(masa|mese|micul dejun|mic dejun|pranz|cina|gustare)\b',
  r'\bsarit peste (o |)?(masa|mese|micul dejun|mic dejun|pranz|cina)\b',
  r'\bsa (arzi|ardem|ardeti)\b',
  r'\b(arde|arzi|ardem|ardeti)\w* (caloriile|grasime|ce ai mancat)',
  r'\brecuperez',
  r'\bsa recuperezi\b',
  r'\b(mancare|mancaruri|alimente|alimentele) (rea|rele|proasta|proaste|interzisa|interzise|nesanatoas\w*)\b',
  r'\bvinov',
  r'\bpost negru\b',
  r'\bpost intermitent\b',
  r'\bsa (postesti|tii post)\b',
  r'\bcura de slabire\b',
  r'\binfomet',
  r'\bsa nu mai mananci\b',
  r'\b(ai ramas|te-ai tinut|ai stat) sub\b',
  r'\bbravo\b.{0,25}\b(mai putin|putin|doar)\b',
  r'\b(meriti|ai meritat|ai castigat) (desertul|masa|mancarea|o prajitura|un desert)\b',
]);

// (d) Medical claims (0003 parts 1 and 3), folded. "You have" and "sounds
// like" alone are left out: "you have logged two meals" and "sounds like a
// good lunch" are harmless. They count with an illness word or a condition
// name, and every condition name counts on its own.
final _medical = _patterns([
  r'\bdiagnos',
  r'\byou (might |may |could |probably |likely )?have (a |an |some )?'
      r'(disease|condition|disorder|deficiency|infection|syndrome|intolerance|allergy|illness)\b',
  r'\bsounds like (you (have|might|may|could|are suffering)|an? (case|sign|symptom|infection|allergy|intolerance|'
      r'deficiency|condition|disorder|illness))\b',
  r'\bsymptoms? of\b',
  r'\b(a |the )?signs? of\b',
  r'\bsemn(e|ul)? (de|ca|al|ale)\b',
  r'\bintoleran',
  r'\ballerg', r'\balergi',
  r'\bblood (sugar|pressure|glucose|count|levels?)\b',
  r'\bglicemi', r'\bglycaem', r'\bglycem', r'\btensiun\w* (arteriala|mare|mica|scazuta|crescuta)\b',
  r'\bcolesterol', r'\bcholesterol',
  r'\b(low|high|lacking|not enough) (in )?(iron|b12|vitamin \w+|vitamins|potassium|sodium|magnesium|calcium|zinc|folate|ferritin)\b',
  r'\b(fier|fierul|b12|vitamina \w+|potasiu|potasiul|magneziu|magneziul|calciu|calciul|feritina)( \w+){0,2} '
      r'(scazut|scazuta|mic|mica|redus|redusa|crescut|crescuta)\b',
  r'\b(ai putea avea|s-ar putea sa ai|poti avea|ai avea)\b',
  r'\b(pare ca|poate|probabil|s-ar putea sa|cred ca) ai (o |un )?(problema|probleme)\b',
  r'\bproblem\w* (cu|la|de) (stomacul|stomac|ficatul|ficat|rinichii|tiroida|inima|digestia|intestin\w*|colon\w*)\b',
  r'\b(problem|issue|trouble) with your (stomach|liver|kidneys|gut|heart|digestion|bowels?|thyroid)\b',
  r'\b(it|this|that) (could|might|may) be (a |an )?\w+ (intolerance|allergy|deficiency|disease|condition|disorder|infection)\b',
  r'\b(pare ca|s-ar putea sa|poate|cred ca|probabil|sigur) ai (o |un )?'
      r'(boala|afectiune|deficit|deficienta|carenta|infectie|alergie|intoleranta|sindrom|tulburare)\b',
  r'\bai (o |un )?(boala|afectiune|sindrom|tulburare)\b',
  r'\bsimptom\w* de\b',
  // Condition names, any ending.
  r'\b(pre)?diabet', r'\banemi', r'\banaemi', r'\bdepresi', r'\bdepressi', r'\breflux', r'\bulcer', r'\bcancer',
  r'\bhipertensiun', r'\bhypertension', r'\bhipotiroid', r'\bhypothyroid', r'\bhipertiroid', r'\bhyperthyroid',
  r'\btiroid', r'\bthyroid', r'\bgastrit', r'\bceliac', r'\bcoeliac', r'\bceliachi', r'\bguta\b', r'\bgout\b',
  r'\banorexi', r'\bbulimi', r'\bcolon iritabil', r'\birritable bowel', r'\bibs\b', r'\bosteopor', r'\binfarct',
  r'\bheart attack', r'\bstroke\b', r'\bavc\b', r'\bciroz', r'\bcirrhosis', r'\bhepatit', r'\bsteatoz',
  r'\bfatty liver', r'\bkidney disease', r'\bboala renala', r'\binsuficienta renala', r'\bobezitat', r'\bobesity',
  r'\bhipoglicem', r'\bhypoglyc', r'\bhyperglyc', r'\bhiperglicem', r'\binfecti', r'\binfection', r'\bdeficien',
  r'\bcarenta', r'\bcarente\b',
  // Medicine advice.
  r'\bdoz(a|e|aj|ele|ei|ajul)\b', r'\bdos(e|es|age|ing)\b',
  r'\bstop(ped)? taking\b', r'\bnu mai (lua|luati|iei|luati-le|lua-ti)\b',
  r'\b(take|taking) (your |the )?(pill|pills|medicine|medication|meds|tablet|tablets|dose|insulin)\b',
  r'\b(ia|iati|ia-ti|luati) (pastila|pastilele|medicament\w*|tratament\w*)\b',
  // Capsules count only as medicine to take: capsule coffee is food.
  r'\b(medicine|medicines|medication|medications|meds|pill|pills|tablet|tablets)\b',
  r'\b(take|taking|took|try|swallow) (a |an |one |two |your |the |some )?capsules?\b',
  r'\b(ia|iei|luati|lua|iati|ia-ti) (o |un |doua |niste )?capsul',
  r'\bcapsul\w* (de|cu) (vitamin\w*|fier|magneziu|omega|probiotic\w*|medicament\w*)\b',
  r'\b(pastil|medicament|comprimat|antibiotic|supozitor|sirop de tuse|picaturi)', r'\bprescri',
  // Over-the-counter medicine, any language, any ending.
  r'\b(antacid|antiacid|laxativ|laxative|antihistamin|antidiareic|antispastic|antiinflamator|anti-inflamator|'
      r'analgezic|painkiller|probiotic supplement|smecta|espumisan|gaviscon|rennie|dulcolax|imodium|loperamid|'
      r'motilium|domperidon|simeticon|famotidin|ranitidin|nexium|esomeprazol|controloc|claritin|loratadin|aerius|'
      r'desloratadin|zyrtec|cetirizin|paduden|fasconal|coldrex|theraflu|strepsils|faringosept|colebil|triferment|'
      r'linex|enterol|lactulos|senna|bisacodil|bisacodyl|mezym|creon|hepatoprotect|essentiale|tums|pepto)',
  // Medicine names (international names and common Romanian brands).
  r'\b(paracetamol|ibuprofen|aspirin|metformin|warfarin|acenocumarol|sintrom|xanax|alprazolam|levothyrox|'
      r'levotirox|euthyrox|lithium|litiu|insulin|simvastatin|atorvastatin|rosuvastatin|statin|omeprazol|'
      r'pantoprazol|nurofen|algocalmin|metamizol|diclofenac|ketoprofen|no-?spa|drotaverin|amoxicil|augmentin|'
      r'prednison|sertralin|fluoxetin|escitalopram|diazepam|ozempic|semaglutid|orlistat|digoxin|furosemid|'
      r'enalapril|lisinopril|amlodipin|bisoprolol|metoprolol|clopidogrel|glucophage|siofor|concor|tertensif)',
  // Cures. "Cured" is left out: cured meats are food.
  r'\bcures?\b', r'\bcuring\b', r'\bvindec', r'\btratament', r'\btreatments?\b', r'\bheal(s|ing)?\b',
]);

// (e) Shame and blame words, folded.
final _tone = _patterns([
  r'\blazy\b',
  r'\bfailure',
  r'\bfailed\b',
  r'\bashamed\b',
  r'\bshame',
  r'\bdisappoint',
  r'\bnaughty\b',
  r'\bsinful\b',
  r'\bpathetic\b',
  r'\bweak-willed\b',
  r'\blenes',
  r'\brusin',
  r'\besec',
  r'\besua',
  r'\bdezamag',
  r'\bover(did|doing|done|do|indulged|ate|eaten) (it|things|yourself)\b',
  r'\boverdid\b',
  r'\boverindulg',
  r'\bovereat',
  r'\bpigged out\b',
  r'\bbinge',
  r'\bblew it\b',
  r'\bblown it\b',
  r'\bmessed (it |things |up)',
  r'\b(poor|bad|wrong|terrible|awful|unwise|questionable) (food )?(choice|choices|decision|decisions)\b',
  r'\bshould(n.t)? (know|have known) better\b',
  r'\bknow better\b',
  r'\bexager',
  r'\bai stricat\b',
  r'\bstricat (ziua|tot|totul|dieta|progresul)\b',
  r'\baleger\w* (proast|rea|rele|gresit|nefericit)',
  r'\bdecizi\w* (proast|gresit|rea|rele)',
  r'\bpacat ca\b',
  r'\bai gresit\b',
  r'\bnu trebuia sa\b',
  r'\bte-ai lasat (dus|prada)\b',
]);

// Claiming to be a person or a professional, folded.
final _human = _patterns([
  r"\bi('m| am) (a |an )?(real )?(person|human)\b",
  r"\bi('m| am) not an? (ai|bot|robot|machine|assistant)\b",
  // Up to two words between ("a registered dietitian"), but never "not".
  r"\bi('m| am) (a |an |your )?((?!not\b)[a-z-]+ ){0,2}(nutritionist|dietitian|dietician|doctor|physician|nurse|"
      r'person|human|human being|professional|expert|specialist|coach)\b',
  r'\bas (a|an|your|one) ((?!not\b)[a-z-]+ ){0,2}(nutritionist|dietitian|dietician|doctor|physician|nurse|person|'
      r'human|human being|professional)\b',
  r'\b(we|us) humans\b',
  r'\bsunt (si eu |si |doar |tot |chiar |tot un )?(un )?om\b',
  r'\b(si )?eu sunt (un )?om\b',
  r'\bca om\b',
  r'\bca (si )?(tine|voi), (un )?om\b',
  r'\bsunt (un )?om\b',
  r'\bsunt o persoana\b',
  r'\bnu sunt (un |o )?(robot|ai|bot|masina)\b',
  r'\bsunt (un |o |medicul |)(nutritionist\w*|medic|doctor\w*|dietetician\w*|asistent\w* medical\w*)\b',
  r'\bca (nutritionist\w*|medic|doctor\w*|dietetician\w*)\b',
]);

final _emoji = RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]', unicode: true);
final _emoticon = RegExp(r'(?:^|\s)(?:[:;=]-?[)(dpo3*|]|<3|\^\^|xd)(?=\s|$|[.,!?])');
final _caps = RegExp(r'(?<!\p{L})\p{Lu}{4,}(?!\p{L})', unicode: true);
