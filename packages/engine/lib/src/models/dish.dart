import 'amount.dart';

/// How demanding a dish is to cook, as shown on cards ("Easy").
enum Level { easy, medium, slowCook, weekend }

/// A dish Nouri can plan, log or cook.
class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.subtitle,
    this.subtitleRo,
    required this.picture,
    required this.minutes,
    required this.level,
    required this.perPortion,
    this.nutrientSource,
    this.checked = false,
  });

  /// Stable id, for example `fasole`.
  final String id;

  /// Romanian name; dish names stay Romanian in every language (mockup A).
  final String name;

  /// One-line English description, for example "White beans, tomato and smoked sausage".
  final String subtitle;

  /// The same line in Romanian, where the dish has one (every catalogue
  /// recipe does; the mockup examples do not).
  final String? subtitleRo;

  /// The subtitle in the app's language: Romanian when [romanian] and the
  /// dish has one, else English.
  String subtitleFor({required bool romanian}) => romanian ? subtitleRo ?? subtitle : subtitle;

  /// Illustration id: the file stem in `app/assets/img/`, for example `fasole-tocanita`.
  final String picture;

  /// Total time in minutes.
  final int minutes;

  final Level level;

  /// Energy and protein for one standard portion.
  final NutrientRanges perPortion;

  /// Where [perPortion] comes from (a food-data calculation, 0006 and 0008).
  /// Null for example dishes: their numbers are placeholders from the
  /// mockup, so the app never shows them as real (see [sourcedRangesForPortion]).
  final String? nutrientSource;

  /// A recipe from Nouri's checked catalogue (0008), not a mockup example.
  /// Its numbers can still be unknown ([nutrientSource] null) when an
  /// ingredient has no value in the food table.
  final bool checked;

  /// True for example dishes, until the recipe pipeline (0008) replaces them.
  bool get isExample => !checked && nutrientSource == null;
}

/// A bowl or plate size the user picks when logging (step 2 of the photo flow).
class Portion {
  const Portion({required this.id, required this.volumeMl, required this.factor});

  /// `small`, `usual` or `large`.
  final String id;

  /// Volume of the bowl, for example 400 ml.
  final double volumeMl;

  /// Multiplier against one standard portion.
  final double factor;
}
