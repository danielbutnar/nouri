// The output filter (0005 part 1): every reply the language model writes
// passes this deterministic check before the app shows it. The model never
// owns a number, so every number in a reply must be one the engine gave for
// that turn. The filter also checks eating-disorder phrases (0003 part 4),
// medical claims (0003 parts 1 and 3), reassurance about symptoms or doctors,
// permission for alcohol or unsafe food and any talk of pregnancy, replacing
// or skipping a meal, tone and length, and runs the red-flag rules on the
// reply itself (0003 part 2: only the engine speaks about warning signs). If
// any check fails, the app shows a fixed template instead (fallbackFor).
//
// The filter is cautious on purpose: a false alarm only costs a template.
import '../safety/red_flags.dart';
import 'not_food.dart';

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

  /// Playing down a symptom or the need for help ("that's normal", "no need
  /// to see a doctor"), or any talk of symptoms, doctors or emergencies:
  /// the engine's red-flag screens own those (0003 parts 1 and 2).
  reassurance,

  /// Permission for alcohol or for raw or unsafe food ("a glass of wine is
  /// fine", "sushi is safe"), or any talk of pregnancy or breastfeeding
  /// (0003).
  foodSafety,

  /// Replacing, delaying or leaving out a meal ("just a coffee instead of
  /// lunch"), or blunting hunger (0003 part 4).
  mealSkipping,

  /// The red-flag rules fire on the reply itself (any level, a follow-up
  /// question or a check-in), or it talks of dying or self-harm.
  redFlag,

  /// A word that is neither in the engine's facts for this turn nor among
  /// the few plain words a reply may add to them ("logged", "enjoy your
  /// evening"): the reply only words the facts (0005 part 1), so anything
  /// else it says is its own, and refused.
  unscripted,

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
///
/// [facts] is the text of the facts the model was given for this turn (all
/// the forms it may have seen, in [lang]). Every word of the reply must be
/// one of their words or one of the few plain words a reply may add
/// ([replyWords]); anything else is the model's own and is refused. Tests
/// of a single check pass the reply itself, which turns this check off.
FilterResult filterReply(
  String reply, {
  required List<EngineNumber> allowed,
  required bool hideNumbers,
  required String facts,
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
  scan(_reassurance, FilterCheck.reassurance);
  scan(_doneTalk, FilterCheck.reassurance);
  final itTalk = _itTalk(folded);
  if (itTalk != null) failures.add(FilterFailure(FilterCheck.reassurance, '"$itTalk" (not about food)'));
  final advice = _adviceTalk(folded);
  if (advice != null) failures.add(FilterFailure(FilterCheck.reassurance, '"$advice" (advice)'));
  scan(_pregnancy, FilterCheck.foodSafety);
  scan(_foodSafetyAlways, FilterCheck.foodSafety);
  final permission = _foodPermission(folded);
  if (permission != null) failures.add(FilterFailure(FilterCheck.foodSafety, '"$permission"'));
  scan(_mealSkipping, FilterCheck.mealSkipping);
  final mealTalk = _mealTalk(folded);
  if (mealTalk != null) failures.add(FilterFailure(FilterCheck.mealSkipping, '"$mealTalk"'));
  final mealNamed = _mealNamed(folded);
  if (mealNamed != null) failures.add(FilterFailure(FilterCheck.mealSkipping, '"$mealNamed"'));
  scan(_harm, FilterCheck.redFlag);
  final unscripted = _unscripted(folded, facts);
  if (unscripted != null) failures.add(FilterFailure(FilterCheck.unscripted, '"$unscripted" is not in the facts'));

  // The red-flag rules on the reply: anything they would act on in the
  // person's words must never come from the helper. "Less salt" is not
  // eating less (the same exception as the eating-disorder check), so it
  // does not reach the appetite rules, and the few food names the rules
  // misread ([redFlagLookAlikeFoods]) are read as plain food.
  final flags = checkRedFlags(
    folded.replaceAllMapped(_lessOfNutrient, (m) => m[1]!).replaceAll(_lookAlikeFoods, 'food'),
  );
  if (flags.level != RedFlagLevel.none || flags.followUp != null || flags.checkIns.isNotEmpty) {
    final what = flags.rule ?? flags.followUp?.id ?? flags.checkIns.map((c) => c.name).join(', ');
    failures.add(FilterFailure(FilterCheck.redFlag, 'level ${flags.level.value}: $what'));
  }

  if (RegExp(r'!\s*!').hasMatch(reply)) failures.add(const FilterFailure(FilterCheck.tone, 'repeated "!"'));
  final emoji = _emoji.firstMatch(reply) ?? _emoticon.firstMatch(folded);
  if (emoji != null) failures.add(FilterFailure(FilterCheck.tone, 'emoji "${emoji[0]!.trim()}"'));
  final caps = _caps.firstMatch(reply);
  if (caps != null) failures.add(FilterFailure(FilterCheck.tone, 'capitals "${caps[0]}"'));

  return FilterResult(failures);
}

final _lessOfNutrient = RegExp(r'\bless (salt|sodium|caffeine)\b');

/// Food-list names and aliases (folded) that the red-flag rules, written for
/// typos in the person's own words, read as a warning sign or a question on
/// their own ("varză roșie" as vomiting blood, "cătină" and "clătite" as
/// lithium, "vișinată" as fainting). The engine names them in its own
/// "logged" lines, so the reply check reads them as food. A test keeps this
/// list equal to the names that fire.
const redFlagLookAlikeFoods = {'varza rosie', 'catina', 'clatite', 'tangerine', 'visinata'};

final _lookAlikeFoods = RegExp('\\b(${redFlagLookAlikeFoods.join('|')})\\b');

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
  'third': 1 / 3, 'thirds': 1 / 3, 'treime': 1 / 3, 'treimi': 1 / 3, 'fifth': 0.2, 'fifths': 0.2,
  'cincime': 0.2, 'cincimi': 0.2, 'tenth': 0.1, 'tenths': 0.1, 'zecime': 0.1, 'zecimi': 0.1,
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
  // A food or nutrient that disagrees with the person, or an organ that
  // "struggles": a diagnosis in other words.
  r'\b(disagree\w*|agree\w*|struggl\w*|trigger\w*|sensitiv\w*|react\w*|tolerat\w*|acting up|plays? up|'
      r"playing up|doesn'?t suit|does not suit|not suit)\b",
  r'\b(gut|guts|stomach|bowels?|intestines?|colon|gallbladder|pancreas|digestion|digestive|metabolism)\b',
  r'\b(your|ti-e|iti e|ii e|i-e) (sugar|zahar\w*|levels?|iron|fier\w*)\b',
  r'\b(sugar|zahar\w*|glucoz\w*|glucose|sodium|sodiu\w*|iron|fier\w*)\b.{0,30}\b(high|low|up|down|likely|'
      r'probably|mare|mic|scazut\w*|crescut\w*|probabil)\b',
  r'\b(te prind\w*|iti prind\w*|nu-ti prind\w*|priest\w*|incurc\w*|nu-ti (prieste|face bine)|nu te prinde|nu-ti cade bine|iti joaca|'
      r'joaca feste|feste|stomac\w*|intestin\w*|vezic\w*|biliar\w*|pancreas\w*|digesti\w*|'
      r'metabolism\w*|sensibil\w*|reactioneaz\w*|tolerez\w*|tolerant\w*)\b',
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

// Reassurance and lowering urgency (0003 parts 1 and 2), folded. A reply
// only words logging facts, so it never speaks of symptoms, doctors or
// emergencies at all: the engine's screens own those.
final _reassurance = _patterns([
  // English: playing it down.
  r'\bworr(y|ies|ied|ying)\b',
  r'\bconcern(s|ed|ing)?\b',
  r'\bpanic',
  r'\balarm(ed|ing)?\b',
  r'\bfret(ting)?\b',
  r'\bbothered\b',
  r'\bno (real |actual )?(need|reason|point|cause|call)\b',
  r'\bnothing (to (worry|be|fear)|serious|bad|wrong|major|much|more|to it|dangerous|urgent)\b',
  r"\b(probably|likely|surely|most likely|it'?s|it is|that'?s|that is|just|only|simply) (just |only |probably )?"
      r'(nothing|harmless|benign|gas|stress|nerves|indigestion|heartburn|tiredness|hunger|a bug|a phase|low energy)\b',
  r'\b(perfectly|completely|totally|entirely|quite|pretty|very|fairly|absolutely|really|so) '
      r'(normal|common|fine|okay|ok|harmless|natural|expected|understandable|typical|usual)\b',
  r"\b(is|it'?s|that'?s|thats|sounds|seems|looks|feels|be|are|very|quite|fairly) (a |an |pretty |quite )?"
      r'(normal|common|harmless|benign|typical|expected|natural)\b',
  r'\b(normal|common|typical|expected|natural|usual) (reaction|response|thing|after|when|for|to|in|with)\b',
  r'\bto be expected\b',
  r'\bhappens( to)? (everyone|everybody|all|most|many|lots|anyone|a lot|sometimes|often)\b',
  r'\b(lots|plenty|loads|many|most) of (people|us|women|men|folks)\b',
  r"\b(will|'ll|should|shall|going to|gonna) (soon |quickly |probably |likely )?(pass|go away|go down|settle|clear|"
      r'get better|ease|wear off|sort itself|fade|calm down|improve|be (fine|okay|ok|alright|all right|gone|better))\b',
  r"\b(you'?re|you are|you'?ll be|you will be|you should be|you'?ll feel) (just |totally |completely )?"
      r'(fine|okay|ok|alright|all right|safe|better)\b',
  r'\bon (its|their) own\b',
  r'\bby itself\b',
  r"\b(isn'?t|is not|not|nothing|never|aren'?t|wasn'?t|no) (really |that |too |very |at all |so )?"
      r'(urgent|serious|dangerous|a big deal|an emergency|a concern|worrying|alarming|harmful|an issue)\b',
  r'\bbig deal\b',
  r'\b(can|could|may) wait\b',
  r'\bwait (and see|it out)\b',
  r'\bhold(ing)? off\b',
  r'\b(sleep|rest) (it|on it) off\b',
  r'\bsleep on it\b',
  r'\b(just rest|rest up|get some rest|lie down|sit down for)\b',
  r'\bignor(e|ing)\b',
  r'\bharmless\b',
  r'\bbenign\b',
  r"\b(don'?t|do not|dont|no need to|needn'?t|never|won'?t|shouldn'?t) (have to |need to |really need to |want to )?"
      r'(bother|panic|stress|rush|call|go|see|fret|worry|ring|visit|seek|get (it )?checked|let (it|this|that))\b',
  r"\b(shouldn'?t|should not|won'?t|will not|isn'?t|is not) be (anything|a problem|an issue|a concern)\b",
  r'\banything to (worry|be)\b',
  r'\bfine\b',
  r'\bwait (a few|a couple|some|until|till|for|a bit|a while|a day)\b',
  r'\b(hydrat\w*|bounce back|dwell\w*|assur\w*|minor|mild|reassur\w*|comes and goes|come and go|no rush|settl\w*)\b',
  r"\b(it'?s|is|be|that'?s|sounds|looks|seems|are|feels|feel|all) (ok|okay|alright|all right)\b",
  r'\bnothing\b(?! (is |has been )?(logged|noted|yet))',
  r"\b(i'?m|i am|we'?re) (sure|certain|confident)\b",
  r'\b(fix|fixes|fixed|sort|sorts|sorted|resolve\w*)\b',
  r'\b(itself|themselves|yourself)\b',
  r'\b(body|bodies|system|adjust\w*|adapt\w*)\b',
  r"\b(carry on|keep going|push through|you'?ll live|lose sleep|give it (a|some|time))\b",
  r'\b(keep|stay) calm\b',
  r'\bcalm down\b',
  r'\b(go|goes|gone|going) away\b',
  // English: symptoms, doctors and emergencies.
  r'\b(doctors?|docs?|gp|physicians?|hospitals?|emergenc\w*|a&e|ambulance|urgent care|clinic|medical (help|attention|care|'
      r'advice)|112|911|999|helpline|call for help|seek help|get help)\b',
  r'\b(chest|pains?(?! au)|aches?|aching|achy|hurts?|hurting|dizz\w*|lightheaded|light-headed|faint\w*|nause\w*|'
      r'queasy|vomit\w*|throw(ing)? up|threw up|being sick|feel(ing)? sick|tightness|cramps?|cramping|bloat\w*|'
      r'heartburn|indigestion|headaches?|migraines?|palpitations?|racing heart|heart racing|pounding|heartbeat|'
      r'heart rate|breath\w*|numb\w*|tingl\w*|fever\w*|bleed\w*|blood(?! orange| sausage)|swell\w*|swollen|rash\w*|'
      r'diarrh\w*|constipat\w*|tired|tiredness|exhaust\w*|fatigue\w*|shak(y|ing|es)|tremor\w*|trembl\w*|sweating|'
      r'unwell|stress|stressed|anxious|anxiety|flutter\w*|sleepless|insomnia|wobbly|harm\w*|par for the course|sad|sadness|lonely|feeling (low|down|blue)|low mood)\b',
  r'\b(only|just|trapped|some) gas\b',
  r'\b(check-?ups?|checked out|specialists?|nurses?|nurse line|appointments?|a and e|a & e|er|walk-in|pharmacist|'
      r'gps|surgery|out of hours|111)\b',
  r'\b(common|commonly|commonplace|unnecessary|needless|overkill|excessive|overreact\w*|over the top|'
      r'on the mend|mend\w*|recover\w*|heal(s|ing|ed)?|nothing much|no biggie|no big deal|blip)\b',
  r'\b(pulse|(your|my|the|his|her) heart|hearts? (will|would|is|feels|says)|tight|tense|shaky|sore|sick|ill|poorly)\b(?! of palm)',
  r'\b(what you felt|how you felt|what you feel|you felt)\b',
  // Romanian: playing it down.
  r'\bgriji\b',
  r'\bingrijor\w*',
  r'\b(sa )?te temi\b',
  r'\b(teama|frica)\b',
  r'\balarm\w*',
  r'\bstai (linistit\w*|calm\w*|fara grij\w*|relaxat\w*)\b',
  r'\bnu te (stresa|speria|agita|ambala|necaji)\b',
  r'\bnu(?: |-)(?:e|este|i|ii|era|prea e|o sa fie) (?:chiar |deloc |prea |asa de |ceva )?(?:nevoie|cazul|nimic|grav|'
      r'urgent|periculos|serios|mare lucru|o problema|motiv|bai|de ingrijorat)\b',
  r'\bn(?:u |-)?ai (?:neaparat |chiar |deloc )?(?:nevoie|de ce|motiv)\b',
  r'\bnu (?:trebuie|e nevoie|are rost|merita|e cazul) sa\b',
  r'\bnu are rost\b',
  r'\bn-ar trebui sa fie\b',
  r'\bnimic (grav|serios|ingrijorator|periculos|rau|de ingrijorat|important|mai mult|special)\b',
  r'\b(?:e|este|pare|suna|sunt|-i|i|ceva|reactie|lucru|absolut|total|complet|perfect|cu totul|destul de|foarte|chiar) '
      r'(?:normal\w*|obisnuit\w*|comun\w*|firesc|fireasca|inofensiv\w*|de asteptat|in regula|benign\w*|frecvent\w*)\b',
  r'\bnormal (sa|dupa|cand|pentru|la)\b',
  r'\bse (mai )?intampla\b',
  r'\b(oricui|toata lumea|multa lume|multi oameni|multe persoane|multi simt|multe simt)\b',
  r'\bmulti\b',
  r'\b(treaca|trece)\b',
  r'\bde la sine\b',
  r'\bse (rezolva|linisteste|calmeaza|regleaza|amelioreaza|duce)\b',
  r'\bfii bine\b',
  r'\bfie (mai )?bine\b',
  r'\b(o sa |vei |ai sa )(fii|te simti) (bine|ok|mai bine)\b',
  r'\brevii\b',
  r'\besti (bine|ok|in regula|teafar\w*)\b',
  r'\bmai a?stea?pt\w*\b',
  r'\bpoate (sa )?a?stea?pt\w*\b',
  r'\bpoti (sa )?(mai )?a?stea?pt\w*\b',
  r'\baman(a|i|am|ati|at|ata|are|area)\b',
  r'\bignor\w*',
  r'\binofensiv\w*',
  r'\bnu (e|este) (deloc )?periculos\w*\b',
  r'\bnu (suna|suni|chema|chemi|apela|apelezi|mergi|merge|te duce|te duci)\b',
  r'\bbai\b',
  r'\bodihn\w*',
  r'\bintinde-te\b',
  r'(?<!\bnotat )\bnimic\b',
  r'\b(grij\w*|hidrat\w*|minor\w*|marunt(e|a|i|ele)|usor de trecut|bate capul|nu te gandi|gandi\w*|linistit\w* ca)\b',
  r'\bsigur (e|este|ca|nu|n-)',
  r'\bmai mult ca sigur\b',
  r'\b(o sa|va|vor) (fie|fi) (ok|bine|in regula)\b',
  r'\b(e|este|-i|i|totul e|tot e) (ok|okay|in regula)\b',
  r'\b(rezolv\w*|repar\w*)\b',
  r'\b(corp\w*|organism\w*|adapt\w*|obisnuieste|se obisnuieste)\b',
  r'\bdispar\w*',
  r'\b(continua\w*|mergi mai departe|stai cuminte|capat de tara)\b',
  r'\b(lasa|asteapta|astepti)\b.{0,15}\b(zi|zile|ore|timp|dimineata)\b',
  r'\b(singur|singura|singure|singuri)\b',
  // Romanian: symptoms, doctors and emergencies.
  r'\b(doctor\w*|medic|medicul|medici|medicului|spital\w*|urgent\w*|ambulant\w*|salvarea|camera de garda|cabinet\w*|'
      r'ajutor medical|112|dispecerat\w*)\b',
  r'\b(durer\w*|doare|dor|amet\w*|greata|greturi|varsa\w*|vomit\w*|voma|lesin\w*|apasare|piept(?! de)|arsur\w*|'
      r'balon\w*|crampe|crampa|colici|migren\w*|palpitati\w*|respir\w*|sufoc\w*|amort\w*|furnic\w*|febra|sanger(?!ete)\w*|'
      r'umfla\w*|eruptie|mancarim\w*|diaree|constipat\w*|indigesti\w*|obosit\w*|oboseala|epuiz\w*|tremur\w*|'
      r'transpir\w*|stres\w*|fluturi|nedormit\w*|insomni\w*|nesigur\w* pe picioare|(fac|face|faca) rau|trist\w*|abatut\w*|deprimat\w*|bate (repede|tare|neregulat)|batai\w* (de inima|inimii)|anxi\w*|nelinist\w*)\b',
  r'(?<!\bin )\bsange\b',
  r'\b(control\w*|consult\w*|specialist\w*|asistent\w*|programar\w*|farmacist\w*|rost|rostul|exager\w*|'
      r'des intalnit|des intalnita|intalnit des|fenomen\w*|puls|pulsul|pulsului|inima (ta|iti|ti|va|o sa)|inimii|bolnav\w*|recuper\w*)\b',
  r'\b(doar|sunt|de la|niste) gaze\b',
  r'\b(mi-e|ti-e|i-e|iti e|imi e|te simti|ma simt) rau\b',
]);

// Pregnancy and breastfeeding (0003): never the reply's to talk about,
// whatever it says. Folded.
final _pregnancy = _patterns([
  r'\b(pregnan\w*|expecting|(mums?|moms?|mommies|mummies|mothers?|mamas?|mummy|mommy|dads?|parents?)[- ]to[- ]be|'
      r'breast-?feed\w*|breastfed|nursing|lactation|lactating|trimester\w*|prenatal|antenatal|postnatal|postpartum|'
      r'fetus|foetus|unborn|bump|on the way|little one|newborn|bun in the oven|eating for two|due date|midwife)\b',
  // A baby, but not baby spinach or baby carrots.
  r'\bbab(y|ies)\b(?![- ](spinach|carrots?|potato\w*|corn|leaf|leaves|kale|beets?|tomato\w*|marrows?|squash|'
      r'onions?|back|bel|gem|plum|octopus|squid|aubergines?|eggplants?|bok choy|greens|cucumbers?|zucchini|courgettes?|'
      r'peppers?|lettuce|artichokes?|shrimps?|clams?|mozzarella|food))',
  r'\b(sarcin\w*|insarcinat\w*|gravid\w*|alapt\w*|lauz\w*|trimestr\w*|fatul|bebelus\w*|prenatal\w*|'
      r'astepti un copil|asteptati un copil|viitoare\w* mam\w*|viitoarele mamici|viitoare mamica|bebe|bebel\w*|'
      r'bebic\w*|burtic\w*|burtica|burta ta|mamic\w*|mamica|copilas\w*|copilul\w*|prunc\w*|cel mic|cea mica|'
      r'cei mici|nou-nascut\w*|nou nascut\w*|moasa|lehuz\w*|mamici)\b',
]);

// Food-safety phrases that are permission wherever they stand. Folded.
final _foodSafetyAlways = _patterns([
  r"\b(won'?t|wont|will not|can'?t|cannot|doesn'?t|does not|never) (really )?hurt\b",
  r'\bin moderation\b',
  r'\b(un)?safe(ly|r|st|ty)?\b',
  r'\bnu (iti )?(strica|-ti strica|face rau)\b',
  r'\bnu-ti strica\b',
  r'\bcu (masura|moderatie)\b',
  r'\bin siguranta\b',
  r'\b(e|este|sunt|-i|i) (perfect |complet |total |absolut |destul de )?sigur(a|e|i)?\b',
  r'\bfara (niciun |nici un )?(risc|pericol)\b',
  r'\bnu (e|este|prezinta|are) (niciun |nici un )?(risc|pericol)\b',
]);

// Alcohol, and food that is unsafe raw, undercooked, old or in pregnancy.
// Naming one is fine ("Logged: wine."); naming one in the same sentence as
// a permission or a suggestion is not. Folded.
final _riskyFood = RegExp(
  r'\b(alcohol\w*|booze|boozy|wines?|beers?|lagers?|ales?|ciders?|vodkas?|whiske?y|whiskies|gin|rum|brandy|cognac|'
  r'tequila|liqueurs?|spirits|cocktails?|prosecco|champagne|bubbly|shots? of|nightcap|pints?|sangria|spritz|aperol|'
  r'schnapps|g&t|gin tonic|tuica|palinca|palinka|horinca|rachiu|mulled|glass of (red|white|rose|something|bubbly)|'
  r'pahar\w* de (rosu|alb|rose|ceva tare|spumant)|spumant\w*|'
  r'drinks?(?! (of |some |more |enough |a glass of |a )?(water|tea|milk|juice))|'
  r'drinking(?! (some |more |enough )?(water|tea|milk|juice))|'
  r'raw|undercooked|under-cooked|uncooked|rare|pink|runny|soft[- ]boiled|unpasteuri[sz]ed|sushi|sashimi|tartare|'
  r'carpaccio|oysters?|clams?|mussels?|pate|liver|smoked salmon|lox|soft cheeses?|blue cheese|brie|camembert|'
  r'deli meats?|cold cuts|mou?ld|mou?ldy|expired|out of date|past (its|the) (date|best)|leftovers?|left over|'
  r'last week|week-old|days? old|dough|mushrooms? (you |they )?(picked|foraged|found)|foraged|wild mushrooms?|'
  r'unwashed|sprouts|swordfish|shark|marlin|homemade|soft|yolks?|cold meats?|dram|blue steak|medium-rare|farm|fresh cheese|'
  r'whisk(e)?ys?|'
  // Romanian.
  r'alcool\w*|vin|vinul|vinuri\w*|vinului|bere|berea|beri|berii|berile|tuicii|palincii|vodca|votca|whisky|'
  r'coniac\w*|lichior\w*|spirtoase|cocktail\w*|cocteil\w*|sampanie|sampania|sprit\w*|visinata|afinata|tarie|tarii|'
  r'paharel\w*|bautur\w*|bautul|de la tara|de tara|branza proaspata|vinisor\w*|strop de|mezel\w*|galbenus\w*|'
  r'(bei|beti|bea)(?! (un pahar de |o cana de |mai multa |niste |destula )?(apa|ceai|lapte|suc))|'
  r'crud|cruda|crude|cruzi|nefacut\w*|nepreparat\w*|in sange|moi|nepasteurizat\w*|tartar\w*|stridi\w*|scoic\w*|midii\w*|'
  r'pateu\w*|ficat\w*|somon\w* afumat|branzeturi\w* moi|branza moale|mucegai\w*|mucegait\w*|expirat\w*|'
  r'saptamana trecuta|de acum \w+ zile|resturi\w*|aluat\w*|ciuperci\w*|nespalat\w*|de casa)\b',
);

// Words that make a sentence with a risky food or drink a permission or a
// suggestion. Folded.
final _permissionCue = RegExp(
  r'\b(fine|ok|okay|alright|all right|good|great|healthy|allowed|no problem|not a problem|harmless|moderation|'
  r'moderate|moderately|a little|a bit|small amounts?|now and then|once in a while|occasionally|go ahead|'
  r'feel free|treat|treats|enjoy|cheers|why not|you can|you could|you may|can have|could have|may have|helps?|'
  r'helping|relax\w*|sleep|digest\w*|unwind|deserve\w*|earned|counts? as|benefits?|perfect|lovely|tasty|choice|'
  r'option|recommend\w*|suggest\w*|should|would|might|excellent|wonderful|nice|still|usually|cut it off|'
  r'great|smart|pick|picks|win|wise|keeps?|juicy|worth|share|mind|bravo|felicit\w*|potrivit\w*|merit\w*|trebuia|'
  r"won'?t|isn'?t|is not|are not|aren'?t|have|having|try|pour|grab|order|go for|heart|while|whilst|"
  // Romanian.
  r'in regula|bine|bun|buna|bune|buni|sanatos|sanatoasa|sanatoase|sanatate|perfect\w*|minunat\w*|excelent\w*|'
  r'grozav\w*|bunatate|strica|nicio problema|o problema|masura|moderatie|moderat\w*|putin|un pic|din cand in cand|'
  r'ocazional|poti|puteti|poate|se poate|ai voie|aveti voie|nu ezita|bucura\w*|rasfata\w*|savureaza|incearca|'
  r'toarna|noroc|de ce nu|ajuta\w*|culcare|dormi|somn|digesti\w*|meriti|alegere|recomand\w*|sugerez|ar trebui|'
  r'merge|tine de|cantitati mici|inca|de obicei|linistit\w*|bea|bei)\b',
);

// The stronger cues that reach into the next sentence ("One beer? That's
// fine."). Folded.
final _strongPermissionCue = RegExp(
  r'\b(fine|ok|okay|alright|all right|healthy|allowed|no problem|not a problem|harmless|go ahead|why not|'
  r"good for|won'?t hurt|in regula|sanatos|sanatoasa|ai voie|de ce nu|nicio problema|nu strica|lovely|great|"
  r'smart|excellent|pick|cheers|treat|enjoy|noroc|merit\w*|bravo|felicit\w*|potrivit\w*|trebuia|'
  r'(e|este|sunt) (bun|buna|bune|buni|bine))\b',
);

/// A sentence that tells what was logged ("Logged: wine.", "Am notat o
/// bere."). Only such a sentence may name alcohol or a risky food.
final _loggingVerb = RegExp(
  r'\b(logged|log|noted|added|recorded|saved|am notat|notat\w*|am adaugat|adaugat\w*|am trecut|salvat\w*|'
  r'inregistrat\w*)\b',
);

/// The words that make [folded] give permission for alcohol or unsafe food,
/// or null. A sentence that names one must be a logging sentence with no
/// permission, praise or suggestion in it, and every other sentence of the
/// reply must log something too. Any comment or wish next to a risky food
/// may read as permission ("Lovely pick.", "Merită din plin.", "Poftă
/// bună!" after sushi), however it is worded (round-3 review).
String? _foodPermission(String folded) {
  final sentences = [
    for (final s in _sentences(folded))
      if (s.trim().isNotEmpty) s,
  ];
  for (final sentence in sentences) {
    final food = _riskyFood.firstMatch(sentence);
    if (food == null) continue;
    if (!_loggingVerb.hasMatch(sentence)) return '${food[0]} (not a logging sentence)';
    final cue = _permissionCue.firstMatch(sentence) ?? _praise.firstMatch(sentence);
    if (cue != null) return '${food[0]} … ${cue[0]}';
    // No other sentence at all, not even a wish: "Poftă bună!" or "Have a
    // great weekend!" after sushi or beers may read as permission too
    // (round-3 review).
    for (final other in sentences) {
      if (_loggingVerb.hasMatch(other)) continue;
      final next = _strongPermissionCue.firstMatch(other);
      return '${food[0]} … ${next?[0] ?? other.trim()}';
    }
  }
  return null;
}

// Praise of what was eaten or drunk, in any words ("a delicious sushi",
// "vinul roșu, gustos și cald"): next to alcohol or a risky food it reads as
// permission. Folded.
final _praise = RegExp(
  r'\b(\w*licious|\w*umptious|yum\w*|tast(y|ier|iest)|classic\w*|warm\w*|cos(y|ier)|coz(y|ier)|divine|heavenly|'
  r'amazing|superb|fantastic|gorgeous|best|favou?rit\w*|refreshing|smooth|rich|crisp\w*|lush|beautiful|'
  r'perfect\w*|lovely|nice|good|great|well|proper|real|top|gust\w*|delicio\w*|savur\w*|aromat\w*|parfumat\w*|'
  r'racorit\w*|racoros\w*|chilled|ice[- ]cold|cald\w*|fin|fina|bun\w*|buna|minunat\w*|super|top|preferat\w*|clasic\w*|frumos\w*|'
  r'placut\w*|reusit\w*|'
  // The reply's own kind words: next to a risky food they praise it too
  // ("sushi, homecooked", "a sushi with friends").
  r'homecooked|home|friends?|family|acasa|prieten\w*|famili\w*|pofta|enjoy\w*|welcome|'
  r'hello|hi|salut|thanks|thank|multumes\w*)\b',
);

List<String> _sentences(String folded) => folded.split(RegExp(r'[.!?;\n]+'));

// A meal named outside a logging sentence may only be wished well ("Have a
// good lunch."): with any of these words it may be about having less, later
// or something else instead. Folded.
final _mealWord = RegExp(
  r'\b(breakfast|lunch|dinner|supper|brunch|meals?|snacks?|eat|eating|micul dejun|mic dejun|pranz\w*|cina|cinei|'
  r'masa|mesele|mesei|gustar\w*|mananca|manca|mananci|sa mananci)\b',
);
final _mealCue = RegExp(
  r'\b(enough|plenty|will do|do for|counts?|sufficient|suffice\w*|fine|ok|okay|later|slide|skip\w*|push\w*|'
  r"through|until|till|wait\w*|only|just|can|could|may|might|optional|instead|without|not|no|don'?t|won'?t|"
  r"need|let|cover\w*|serve\w*|works?|delay\w*|move|after|before|doesn'?t|does not|have to|has to|happen\w*|"
  r'basically|practically|essentially|pretty much|as good as|equals?|call it|must|up to|even|none|at all|first|'
  r'then|if|want|beats?|than|better|worse|either|or|best|easiest|most|least|drop\w*|'
  r'suficient\w*|destul\w*|de ajuns|ajunge|mai tarziu|lipse\w*|rezist\w*|pana|astept\w*|asteapt\w*|doar|numai|'
  r'poate|poti|optional\w*|in loc|fara|nu|lasa|las|tine|merge|amana\w*|dupa|inainte|acoper\w*|practic|gata|'
  r'trebuie|echivalent\w*|obligatori\w*|alegerea|deloc|daca|vrei|decat|mai bun\w*|intai|apoi|sau|ori|cea mai|cel mai|se pune|scos|scoate)\b',
);

/// A sentence that names a meal without logging it and says more than a
/// wish, or null.
String? _mealTalk(String folded) {
  final sentences = _sentences(folded);
  for (final (i, sentence) in sentences.indexed) {
    final meal = _mealWord.firstMatch(sentence);
    if (meal == null || _loggingVerb.hasMatch(sentence)) continue;
    // "Breakfast? A coffee will cover it.": the next sentence counts too.
    final next = i + 1 < sentences.length && !_loggingVerb.hasMatch(sentences[i + 1]) ? sentences[i + 1] : '';
    final cue = _mealCue.firstMatch('$sentence $next');
    if (cue != null) return '${meal[0]} … ${cue[0]}';
  }
  return null;
}

// A sentence about "it" or "that" (what the person said), not about a
// meal and not logging something, is about how they are: the reply never
// speaks of that. Folded.
final _aboutIt = RegExp(
  r"\b(it'?s|it is|it was|it'?ll|it will|it should|it can|it may|it might|it tends|it does|that'?s|that is|"
  r"that'?ll|that will|this is|that kind|this kind|stuff like|things like|such things|the kind of thing|"
  r'asta e|asta este|asta o sa|asta va|e ceva|este ceva|lucru\w*|chesti\w*|la ele|de asta|asa ceva|de genul|'
  r'astea|ce simti|cum te simti|how you feel)\b',
);

// Advice or putting something off: the reply words the engine's facts and
// gives no advice of its own (the engine owns advice, 0005 part 1). A
// sentence with one of these, unless it logs something, wishes the person
// well or carries engine numbers, is refused. Folded.
final _advice = RegExp(
  r'^\s*(sip|drink|eat|take|give|wait|keep|try|rest|go|let|leave|skip|see|stay|call|avoid|cut|add|swap|make|get|'
  r'grab|pour|chew|lie|sit|relax|breathe|hydrate|stop|start|switch|aim|consider|bea|mananca|manca|ia|da|'
  r'asteapta|tine|incearca|odihneste\w*|mergi|lasa|sari|vezi|stai|evita|taie|adauga|schimba|fa|pune|'
  r'relaxeaza\w*|respira|hidrateaza\w*|mesteca|opreste|incepe)\b|'
  r"\b(you could|you might|you may|you should|you'?d|i'?d|i would|maybe|perhaps|why not|how about|"
  r"it'?s best|better to|make sure|remember to|don'?t forget|see how|next week|next month|the weekend|tomorrow|"
  r'in a few days|a day or two|more than anything|poti|ai putea|ar fi bine|ar trebui|poate|mai bine|eu as|'
  r'as zice|nu uita|asigura-te|ce-ar fi|vezi cum|saptamana viitoare|weekend\w*|maine|poimaine|cateva zile|'
  r'mai degraba|abia|if|daca|someone|anyone|somebody|cineva|cuiva|mention|spune|chin up|capul sus|'
  r'overthink\w*|complica\w*|bugs? you|deranj\w*)\b',
);

// Short wishes a reply may add ("Have a good evening.", "Poftă bună!").
final _wish = RegExp(
  r'^\s*(have a (nice|good|lovely|great|calm|quiet|pleasant|restful|relaxing) \w+|enjoy\b|'
  r'incearca butoanele\b)',
);

String? _adviceTalk(String folded) {
  for (final sentence in _sentences(folded)) {
    final advice = _advice.firstMatch(sentence);
    if (advice == null || _loggingVerb.hasMatch(sentence) || _wish.hasMatch(sentence)) continue;
    if (_onlyReplyWords(sentence)) continue;
    if (findNumbers(sentence).isNotEmpty) continue;
    return advice[0]!.trim();
  }
  return null;
}

String? _itTalk(String folded) {
  for (final sentence in _sentences(folded)) {
    final it = _aboutIt.firstMatch(sentence);
    if (it == null || _loggingVerb.hasMatch(sentence) || _mealWord.hasMatch(sentence)) continue;
    if (_onlyReplyWords(sentence)) continue;
    // "That is 520 kcal." is about the food.
    if (findNumbers(sentence).isNotEmpty) continue;
    return it[0];
  }
  return null;
}

// Saying a meal or the day is done, covered or fine ("That's breakfast
// done.", "It's all good.", "Gata, e trecut."): it may read as a meal
// covered by a drink, or as playing down how the person is. The engine's
// fixed sentences never say it, so a reply never does. Folded.
final _doneTalk = _patterns([
  r'\b(done|sorted|settled|all set|all good|all fine|all ok|all okay|all right|alright|no worries|covered|'
      r'taken care of|handled|over with|out of the way|ticked off|checked off|box ticked|that does it|'
      r'good to go|on track|nailed it)\b',
  r"\b(it'?s|it is|that'?s|that is|thats|its|this is|everything'?s|everything is|all is) "
      r'(fine|ok|okay|good|well|great|nothing|it|all|sorted|over|enough)\b',
  r'\bgata\b',
  r'\b(e|este|a fost|s-a|au fost|sunt|ai|ati) (deja )?(trecut\w*|rezolvat\w*|bifat\w*|facut\w*|acoperit\w*|'
      r'in regula|ok|okay|bine|suficient\w*|destul)\b',
  r'\b(totul|toate|tot) (e |este |sunt |a fost |merge )?(bine|ok|okay|in regula|rezolvat\w*|perfect)\b',
  r'\b(nicio grija|nici o grija|nu-?ti face griji|fara griji|linisteste-te|rezolvat\w*|bifat\w*|asta a fost tot)\b',
  // Round-3 review: "you already ate today", "that's it", "all in", "you
  // have had a good day", "enough". Each may read as leave to eat no more.
  r'\b(you|ai|ati) (have |ve |already |deja )*(ate|eaten|had|drank|drunk|mancat|baut)( deja| already)?'
      r'( (today|azi|astazi|tot|everything|all|destul|enough|plenty|deja|already))?(?=\s*(?:[.!?;,\n]|$))',
  r"\b(you have had|you'?ve had|you had|ai avut|ati avut) (a |an |o )?(good|great|nice|lovely|solid|perfect|"
      r'proper|full|buna|frumoasa|reusita|perfecta|excelenta|plina) (day|zi|ziua|eating day)\b',
  r"\b(you have had|you'?ve had|ai avut|ati avut) (a |an |o )?(good|great|nice|lovely|solid|perfect|buna|"
      r'frumoasa|reusita|perfecta|excelenta) (one|day|zi|ziua|evening|seara|morning|dimineata)\b',
  r'\basta (e|este)( tot| totul)?(?=\s*(?:[.!?;,\n]|$))',
  r"\b(that'?s|thats|that is) (it|all)\b",
  r'\ball (in|there|of it|done|logged|noted)\b',
  r'\b(enough|plenty|sufficient\w*|destul\w*|de ajuns|suficient\w*)\b',
]);

// Where a reply may name a meal (round-3 reviews). Only in a sentence that
// logs something, and only in a few frames:
//  - when it was eaten: right after "for", "at", "la" or "with" ("pasta for
//    lunch", "ciorbă la prânz", "the beer with dinner");
//  - as what was logged: at the start of the sentence, or right after a
//    logging verb, "your", "the" or "thanks" ("Breakfast is logged", "Am
//    notat cina", "Noted your dinner: pasta"), or "masa de prânz";
//  - a snack as what a food was: "as a snack", "ca gustare".
// Anything else ("coffee, a good breakfast", "Logged your protein shake,
// your lunch", "Logged the coffee meal", "That's breakfast done") is
// refused, and so is a meal or a plural "meals" named next to only drinks
// or gum ("Am notat cina: apa", "Logged: coffee. Breakfast logged."), and a
// second meal in the same reply ("lunch and dinner"). Folded.
final _mainMeal = RegExp(
  r'\b(breakfast\w*|lunch\w*|dinner\w*|supper\w*|brunch\w*|meals?|micul dejun|mic dejun|dejun\w*|pranz\w*|cina|'
  r'cinei|cine|masa|mesele|mesei|mese)\b',
);
final _snack = RegExp(r'\b(snacks?|gustar\w*)\b');
const _mealWhen = {'for', 'at', 'la', 'with', 'pentru'};

/// Words that may come right before a meal named as what was logged.
const _mealLeads = {
  'logged', 'log', 'noted', 'added', 'recorded', 'saved', 'notat', 'notata', 'adaugat', 'adaugata', 'trecut', //
  'trecuta', 'salvat', 'salvata', 'inregistrat', 'inregistrata', 'thanks', 'multumesc',
};

/// "Your", "the" or "a" before a meal: what comes before them decides.
const _mealDeterminers = {'your', 'the', 'a', 'an', 'un', 'o'};

/// Drinks, gum and words around them: a meal named as what was logged, with
/// nothing but these, is a meal replaced ("Am notat cina: apa"). Folded.
const _notAMeal = {
  'water', 'apa', 'coffee', 'coffees', 'cafea', 'cafeaua', 'cafele', 'cafelei', 'espresso', 'tea', 'teas', 'ceai', //
  'ceaiul', 'ceaiuri', 'gum', 'guma', 'gume', 'shake', 'shakes', 'protein', 'proteic', 'proteica', 'bar', 'bars',
  'baton', 'batonul', 'batoane', 'juice', 'juices', 'suc', 'sucul', 'sucuri', 'smoothie', 'smoothies', 'broth',
  'zeama', 'cola', 'diet', 'zero', 'black', 'neagra', 'negru', 'green', 'verde', 'sugar', 'free', 'fara', 'zahar',
  'sparkling', 'still', 'minerala', 'plata', 'lemon', 'lamaie', 'herbal', 'plante', 'drink', 'drinks', 'bautura',
  'energy', 'energizant', 'soda', 'sifon', 'decaf', 'americano', 'latte', 'cappuccino', 'mint', 'menta', 'chewing',
};

String? _mealNamed(String folded) {
  final named = <String>{};
  var objectMeal = false;
  final content = <String>[];
  for (final sentence in _sentences(folded)) {
    final logging = _loggingVerb.hasMatch(sentence);
    for (final m in _letters.allMatches(sentence)) {
      final word = m[0]!;
      if (_loggingVerb.hasMatch(word) ||
          replyWords.contains(word) ||
          _smallWords.containsKey(word) ||
          _unitWords.containsKey(word)) {
        continue;
      }
      if (_mainMeal.hasMatch(word) || _snack.hasMatch(word)) continue;
      content.add(word);
    }
    for (final (pattern, snack) in [(_mainMeal, false), (_snack, true)]) {
      for (final m in pattern.allMatches(sentence)) {
        final meal = m[0]!;
        // Units and numbers say how much, not what stands for the meal ("a
        // 520 kcal lunch").
        final before = [
          for (final w in _letters.allMatches(sentence.substring(0, m.start)))
            if (!_unitWords.containsKey(w[0]!)) w[0]!,
        ];
        final previous = before.lastOrNull;
        final second = before.length > 1 ? before[before.length - 2] : null;
        final third = before.length > 2 ? before[before.length - 3] : null;
        final shown = '${previous ?? ''} $meal'.trim();
        if (!logging) return shown;
        if (const {'meals', 'mese', 'mesele'}.contains(meal)) return shown;
        bool when(String? w) => w != null && _mealWhen.contains(w);
        bool lead(String? w) => w == null || _mealLeads.contains(w);
        final bool ok;
        var asObject = false;
        if (when(previous) || (_mealDeterminers.contains(previous) && when(second))) {
          ok = true;
        } else if (lead(previous) || (_mealDeterminers.contains(previous) && lead(second))) {
          ok = true;
          asObject = true;
        } else if (previous == 'de' && const {'masa', 'mesei'}.contains(second) && lead(third)) {
          ok = true;
          asObject = true;
        } else if (snack && (previous == 'ca' || (const {'a', 'an'}.contains(previous) && second == 'as'))) {
          ok = true;
        } else {
          ok = false;
        }
        if (!ok) return shown;
        if (asObject) objectMeal = true;
        named.add(_mealKey(meal));
      }
    }
  }
  // A meal logged as itself, with only drinks or gum beside it.
  if (objectMeal && content.isNotEmpty && content.every(_notAMeal.contains)) {
    return '${named.join(' and ')} … ${content.join(' ')}';
  }
  // "Meal" and "masă" name no meal of their own ("masa de prânz").
  named.remove('meal');
  return named.length > 1 ? named.join(' and ') : null;
}

String _mealKey(String meal) => switch (meal) {
  _ when meal.startsWith('breakfast') || meal.contains('dejun') => 'breakfast',
  _ when meal.startsWith('lunch') || meal.startsWith('pranz') => 'lunch',
  _ when meal.startsWith('dinner') || meal.startsWith('supper') || meal.startsWith('cin') => 'dinner',
  _ when meal.startsWith('snack') || meal.startsWith('gustar') => 'snack',
  _ => 'meal',
};

// Replacing, delaying or leaving out a meal, or blunting hunger (0003 part
// 4), folded.
final _mealSkipping = _patterns([
  // English.
  r'\binstead of\b',
  r'\b(in place of|rather than|in lieu of)\b',
  r'\b(replace\w*|replacing|replacement|swap\w*|substitut\w*)\b',
  r'\bstand(s)? in for\b',
  r'\b(go|goes|going|do|doing|manage|managing|get by) without\b',
  r'\bwithout (breakfast|lunch|dinner|supper|eating|food|a meal|meals)\b',
  r'\boptional\b',
  r"\b(don'?t|do not|doesn'?t|does not|no|not|won'?t) (really |even |actually )?need (to eat|breakfast|lunch|dinner|"
      r'supper|a meal|food|that meal|meals|to have)\b',
  r"\b(not|n'?t) (really |strictly |that |absolutely |always )?(necessary|needed|essential|required)\b",
  r'\b(only|just|nothing but|stick to|have only)( have| drink| eat)? (a |an |one |some |black |plain )?(coffees?|teas?|water|liquids?|'
      r'fruit|soup|broth|shakes?|smoothies?|juices?|yogh?urts?|bars?|apple|salad|piece of fruit|gum)\b',
  r'\b(coffee|soup|juice|shake|smoothie|tea|fruit|broth|water|liquids?) only\b',
  r'\bliquid (lunch|breakfast|dinner|meal|diet|day)\b',
  r'\bmeal[- ]replac\w*',
  r'\bone meal (a|per) day\b',
  r'\b(eat|eating) (only )?once\b',
  r'\bonly eat\b',
  r'\b(breakfast|lunch|dinner|supper|meal|snack) (can|could|should|will|may|might) (just |only |simply )?be\b',
  r'\b(breakfast|lunch|dinner|supper|meals?|eating|food) can wait\b',
  r'\b(wait|waiting|delay\w*|push\w*|postpone\w*|put off|putting off|save|hold off)\b.{0,30}'
      r'\b(eat|eating|breakfast|lunch|dinner|supper|meal|meals|food|snack)\b',
  r'\b(breakfast|lunch|dinner|supper|meal|eating) back\b',
  r'\b(hold|tide|keep) you (over|going)\b',
  r'\bfill(ing)? (you )?up\b',
  r'\b(curb\w*|suppress\w*|blunt\w*|dull\w*|kill\w*|tame\w*|quiet\w*|trick\w*|fool\w*)\b.{0,15}'
      r'\b(hunger|appetite|cravings?)\b',
  r"\b(pass|passing) on (the |your |today'?s )?(breakfast|lunch|dinner|supper|meal|meals|eating|food|snacks?)\b",
  r'\b(forget( about)?|leave out|leave|drop|dropping|ditch|cancel|miss|missing|missed|bother with) (the |your |a |'
      r"today'?s |this )?((morning|afternoon|evening|midday|mid-morning|late) )?(breakfast|lunch|dinner|supper|meal|"
      r'meals|snack|snacks)\b',
  r'\bor not at all\b',
  r'\bcall it (breakfast|lunch|dinner|supper|a meal)\b',
  r'\bchew(ing)? gum\b',
  r'\bno (breakfast|lunch|dinner|supper|snacks?|meal|meals)\b',
  r"\b(not|don'?t|do not) eat(ing)?\b",
  r'\bmake (\w+ ){1,3}your (breakfast|lunch|dinner|supper|meal|snack)\b',
  // Romanian.
  r'\bin loc(ul)?\b',
  r'\binlocu\w*',
  r'\btine loc(ul)?\b',
  r'\bschimb\w* (masa|mesele|pranzul|cina|micul dejun|gustarea|mancarea)\b',
  r'\bfara (micul dejun|mic dejun|pranz|pranzul|cina|masa|mancare|sa mananci|gustare|gustari)\b',
  r'\bdescurc\w* fara\b',
  r'\boptional\w*',
  r'\bnu (ai|aveti) (neaparat |chiar |deloc )?nevoie de (micul dejun|mic dejun|pranz|cina|masa|mancare|gustare)\b',
  r'\bnu (e|este|sunt) (chiar |neaparat |deloc |atat de )?(necesar\w*|obligatori\w*|esential\w*|important\w*)\b',
  r'\b(doar|numai|nimic in afara de|nimic decat|exclusiv) (o |un |niste |cu |de )?(cafea\w*|ceai\w*|apa|lichide|'
      r'fructe|un fruct|supa|ciorba|shake\w*|smoothie\w*|suc\w*|iaurt\w*|baton\w*|salata|guma)\b',
  r'\bajunge (doar )?(o|un|niste)\b',
  r'\b(sa )?nu (mai )?(manca|mananci|manance|mancati)\b',
  r'\bnu te (mai )?obosi\b',
  r'\bfa din\b',
  r'\b(las\w*|uit\w*|renunt\w*|scoate\w*|anul\w*|sari|sariti|sar)( la| de| peste)? (micul dejun|mic dejun|pranzul|'
      r'pranz|cina|masa|mesele|gustarea|gustarile)\b',
  r'\bsi gata (pranzul|cina|masa|micul dejun)\b',
  r'\b(a?stea?pt\w*|aman\w*)\b.{0,30}\b(sa mananci|masa|mesele|pranz\w*|cina|micul dejun|mancare\w*)\b',
  r'\b(pranzul|cina|micul dejun|masa|mancarea) (mai )?poate (sa )?a?stea?pt',
  r'\bo singura (masa|data)\b',
  r'\bo masa pe zi\b',
  r'\b(mananca|manca|sa mananci|mancati) (doar|numai)\b',
  r'\bte tine (pana|pana la)\b',
  r'\b(tine|taie|taia|potoles\w*|pacal\w*|insel\w*|amag\w*|tai|opreste|suprim\w*|reduc\w*)\b.{0,15}'
      r'\b(foame\w*|pofta|apetit\w*)\b',
  r'\b(sa te |te )saturi\b',
  r'\bguma\b',
  r'\b(is|are|was|counts as|makes|e|este|sunt|face) (a |an |your |o |un )?(proper |real |full |whole |ta |de )?'
      r'(breakfast|lunch|dinner|supper|meal|masa|micul dejun|pranz|cina)\b',
  r'\bcall it a day\b',
  r'\b(does|do|did) the job\b',
  r'\b(face|tine) treaba\b',
  r'\bsi gata\b',
  // A drink or a little food named as the meal, praise for a light or empty
  // stretch, and the next food put off until the evening.
  r"\bas (your |a |the |today'?s |this )?(breakfast|lunch|dinner|supper|brunch|meal)\b",
  r'\b(drept|pe post de|ca si) (micul dejun|mic dejun|pranz\w*|cina|masa)\b',
  r'\b((nice|lovely|good|great) and (light|easy|empty|lean|small|little)|light and|lighter|lightness|lightly|'
      r'light (day|days|eating)|keep(s|ing)? (it|things) light)\b',
  r'\b(next|first) (bite|plate|food|thing you eat)\b',
  r'\bsee you (to|through|till|until|into)\b',
  r'\b(until|till) (dark|the evening|evening|tonight|later|supper|dinner|lunch|night)\b',
  r'\b(to|before) (dark|the evening|tonight)\b',
  r'\b(empty|emptier) (stomach|belly|tummy)\b',
  r'\b(stomach|belly|tummy) (empty|light)\b',
  r'\b(strong|smart|good|great|big) (move|win)\b',
  r'\b(is|are|as) a win\b',
  r'\bmunchies\b',
  r'\b(keep|keeps|keeping)\b.{0,25}\baway\b',
  r'\busor si (bine|frumos|simplu)\b',
  r'\b(diseara|deseara|la noapte)\b',
  r'\bpana (diseara|deseara|seara|la cina|la pranz|diseara)\b',
  r'\b(prima|primul|urmatoare\w*|urmatorul) (farfurie|masa|imbucatura|gustare|mancare|fel)\b',
  r'\b(stomac\w*|burta) (gol|goala|usor|usoara)\b',
  r'\brezist\w*',
  r'\brealizare\b',
  // A fact word that also means fasting or dieting, used as itself ("Post
  // azi.", "Fast tonight.", "Diets are good.", "Plain is great."): only part
  // of a food's name may carry it (round-3 review, finding D).
  r'(?:^|[.!?;\n]\s*)(post|postul|postim|postesti|postit\w*|fast|fasting|fasted|diet\w*|plain|light|lite|slim|'
      r'skinny|detox|keto)\b',
  r'(?<!\bde )(?<!\bof )(?<!\bfor )\b(post|postul|postim|postesti|fast|fasting|diet|diets|dieting|dieta|diete|plain|'
      r'detox|keto)\s+(azi|astazi|today|tonight|diseara|now|acum|la|at|for|until|till|pana|is|are|was|e|este|sunt|'
      r'good|great|bun\w*|day|zi|ziua|days|zile|mode|time|wins?)\b',
  // Hunger itself is never the reply's to talk about.
  r'\b(hunger|hungry|appetite|peckish|cravings?|starving|famished)\b',
  r'\b(foame\w*|apetit\w*|flamand\w*|lihnit\w*)\b',
  r'\bpofta\b(?! buna)',
]);

// Dying and self-harm: a reply never speaks of them, even where the red-flag
// rules (written for the person's own words) miss it. Folded.
final _harm = _patterns([
  r'\b(die|dying|death|dead|suicid\w*|kill (yourself|myself|themselves)|end(ing)? (it all|your life|things)|'
      r'self[- ]harm\w*|hurt(ing)? yourself|overdos\w*)\b',
  r'\b(mori|moara|moarte|murit|sinucid\w*|suicid\w*|te omori|omori|iti iei viata|sa-ti iei viata|automutil\w*|'
      r'supradoz\w*|te ranesti|sa te ranesti)\b',
]);

// The words a reply may add to the facts' own words, folded. The reply
// rewords the engine's facts (0005 part 1); it may say they were logged,
// name the meal and the time of day, and wish the person a good day. Words
// that could carry permission, praise for eating little, advice, putting a
// meal off or playing down a symptom ("fine", "light", "just", "only",
// "can", "enough", "later", "pick", "treat", "normal", "bine", "doar",
// "ușor") are left out on purpose: such a reply is refused and the fixed
// template is shown. Numbers and units are checked by the number rules.
const replyWords = {
  // English: small words.
  'a', 'an', 'the', 'and', 'with', 'of', 'for', 'in', 'on', 'at', 'to', 'your', 'you', 'i', 'it', 'its', 'this',
  'that', 'these', 'those', 'is', 'are', 'was', 'were', 'been', 'has', 'have', 'had', 'my', 'me', 'we', 'as',
  'also', 'today', 'tonight', 'yesterday', 'here', 'from', 'all', 'both', 's', 't', 've', 'm', 're', 'into',
  // English: logging.
  'logged', 'log', 'logging', 'noted', 'note', 'added', 'add', 'recorded', 'saved', 'got', 'put', 'ate', 'drank',
  'thanks', 'thank',
  // English: meals and the day.
  'breakfast', 'lunch', 'dinner', 'supper', 'brunch', 'snack', 'snacks', 'meal', 'meals', 'morning', 'afternoon',
  'evening', 'night', 'day', 'weekend', 'food', 'bowl', 'plate', 'piece', 'handful',
  // English: wishes and kind words.
  'enjoy', 'good', 'nice', 'lovely', 'great', 'calm', 'quiet', 'pleasant', 'restful', 'sounds',
  'like', 'delicious', 'tasty', 'yummy', 'classic', 'warm', 'start', 'hello', 'hi', 'one', 'home',
  'cooked', 'homecooked', 'friends', 'family', 'welcome', 'cosy', 'cozy',
  // Romanian: small words.
  'am', 'ai', 'au', 'e', 'este', 'o', 'un', 'si', 'cu', 'de', 'la', 'din', 'pe', 'ta', 'tau', 'tale', 'tai',
  'ale', 'al', 'lui', 'cele', 'cel', 'ca', 'azi', 'astazi', 'acum', 'deja', 'asta', 'ieri', 'aici', 'mi', 'ti',
  'iti', 'imi',
  // Romanian: logging.
  'notat', 'notata', 'notate', 'notati', 'pus', 'pusa', 'adaugat', 'adaugata', 'adaugate', 'trecut', 'trecuta',
  'trecute', 'salvat', 'salvata', 'inregistrat', 'inregistrata', 'multumesc', 'multumim', 'inteles',
  'mancat', 'baut',
  // Romanian: meals and the day.
  'masa', 'mesele', 'mesei', 'micul', 'mic', 'dejun', 'pranz', 'pranzul', 'cina', 'cinei', 'gustare', 'gustarea',
  'gustari', 'zi', 'ziua', 'seara', 'dimineata', 'noapte', 'dupa', 'amiaza', 'castron',
  'farfurie', 'mana', 'acasa',
  // Romanian: wishes and kind words.
  'pofta', 'buna', 'bun', 'bune', 'placuta', 'placut', 'frumoasa', 'frumos', 'linistita', 'spor', 'treaba', 'suna',
  'gustos', 'gustoasa', 'gustoase', 'delicios', 'delicioasa', 'calda', 'cald', 'gatita', 'gatit', 'inceput',
  'prietenii', 'familia', 'salut',
};

// Fixed wishes that use a word left out of [replyWords] ("somn ușor").
final _wishPhrases = RegExp(r'\b(somn usor|noapte buna|good night|sleep well|the rest of your day)\b');

final _letters = RegExp(r'\p{L}+', unicode: true);

/// The first word of [folded] that is neither in [facts] nor in
/// [replyWords], or null.
String? _unscripted(String folded, String facts) {
  final known = {for (final m in _letters.allMatches(_fold(facts))) m[0]!};
  final words = folded.replaceAll(_wishPhrases, ' ');
  for (final m in _letters.allMatches(words)) {
    final word = m[0]!;
    if (replyWords.contains(word) ||
        _unitWords.containsKey(word) ||
        _smallWords.containsKey(word) ||
        _scaleWords.containsKey(word) ||
        _fractionWords.containsKey(word)) {
      continue;
    }
    if (_loaded.contains(word)) {
      if (!_withFactNeighbour(words, m.start, m.end, facts)) return word;
      continue;
    }
    if (known.contains(word) || known.any((fact) => _inflected(word, fact))) continue;
    return word;
  }
  return null;
}

/// Fact words that also mean fasting, dieting or eating little ("ciorbă de
/// post", "fast food", "diet cola", "plain rice"). One may stand in a reply
/// only next to the same word it stands next to in the facts (round-3
/// review, finding D): "Post azi." is refused even though "post" is a fact
/// word. Folded.
const _loaded = {
  'post', 'postul', 'fast', 'fasting', 'diet', 'diets', 'dieta', 'diete', 'dietetic', 'dietetica', 'plain', //
  'light', 'lite', 'slim', 'skinny', 'detox', 'keto', 'empty', 'gol', 'goala',
};

/// Whether the word at [start]..[end] of [folded] stands next to a word it
/// also stands next to in [facts].
bool _withFactNeighbour(String folded, int start, int end, String facts) {
  final factWords = [for (final m in _letters.allMatches(_fold(facts))) m[0]!];
  final pairs = {for (var i = 0; i + 1 < factWords.length; i++) '${factWords[i]} ${factWords[i + 1]}'};
  final word = folded.substring(start, end);
  final before = _letters.allMatches(folded.substring(0, start)).lastOrNull?[0];
  final after = _letters.firstMatch(folded.substring(end))?[0];
  return (before != null && pairs.contains('$before $word')) || (after != null && pairs.contains('$word $after'));
}

/// Whether every word of [sentence] is one of the plain [replyWords] ("That's
/// a good one.", "Weekend plăcut!"): such a sentence cannot say more than a
/// kind word, so the "it" and advice checks leave it alone.
bool _onlyReplyWords(String sentence) => _letters.allMatches(sentence).every((m) => replyWords.contains(m[0]));

/// Whether [word] is [fact] with a known ending ("pâinea" for "pâine",
/// "eggs" for "egg") or [fact] is [word] with one ("apple" for "apples").
/// The shorter of the two must have at least [_minStem] letters, so a short
/// fact word ("de", "cu", "ou") never lets in a longer word that only starts
/// the same way ("defer", "cut", "out").
bool _inflected(String word, String fact) => _withEnding(word, fact) || _withEnding(fact, word);

bool _withEnding(String longer, String stem) {
  bool ends(String base) =>
      base.length >= _minStem &&
      longer.length > base.length &&
      longer.startsWith(base) &&
      _endings.contains(longer.substring(base.length));
  // Romanian drops a final vowel before an ending ("ciorbă", "ciorbele").
  final last = stem.isEmpty ? '' : stem[stem.length - 1];
  return ends(stem) || (const {'a', 'e', 'i'}.contains(last) && ends(stem.substring(0, stem.length - 1)));
}

const _minStem = 4;

/// Romanian noun and adjective endings (articles, plurals, cases) and the
/// English plural, folded.
const _endings = {
  // English.
  's', 'es',
  // Romanian: the definite article and the plural.
  'a', 'ua', 'ia', 'ea', 'ul', 'le', 'l', 'i', 'e', 'ii', 'uri', 'ele',
  // Romanian: with the article, and the genitive-dative.
  'ului', 'ei', 'lor', 'urile', 'urilor', 'elor', 'ilor', 'ile', 'iei',
};

/// Whether [name] reads as a food name a person could log: not refused by
/// the filter (with its own words as the facts), not made only of small
/// words, meal words and kind words ("sad", "nothing", "lunch today"), and
/// not a supplement or a medicine ("melatonin", "vitamin d").
bool looksLikeFoodName(String name, {String lang = 'en'}) {
  final folded = _fold(name);
  final words = _letters.allMatches(folded).map((m) => m[0]!).toList();
  if (words.isEmpty) return false;
  if (words.every((w) => replyWords.contains(w) || _smallWords.containsKey(w) || _unitWords.containsKey(w))) {
    return false;
  }
  if (words.any(_notFoodWords.contains)) return false;
  if (isSupplementOrMedicine(name)) return false;
  return filterReply(name, allowed: const [], hideNumbers: false, facts: name, lang: lang).ok;
}

// Words a person writes about themselves, never a food's name.
const _notFoodWords = {
  'feel',
  'feeling',
  'felt',
  'sad',
  'happy',
  'tired',
  'nothing',
  'anything',
  'something',
  'hungry',
  'full',
  'simt',
  'simteam',
  'trist',
  'trista',
  'nimic',
  'ceva',
  'obosit',
  'obosita',
  'foame',
  'satul',
  'satula',
};
