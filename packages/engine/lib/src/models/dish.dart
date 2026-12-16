import 'amount.dart';

/// How demanding a dish is to cook, as shown on cards ("Easy").
enum Level { easy, medium, slowCook, weekend }

/// A dish Nouri can plan, log or cook.
class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.picture,
    required this.minutes,
    required this.level,
    required this.perPortion,
  });

  /// Stable id, for example `fasole`.
  final String id;

  /// Romanian name; dish names stay Romanian in every language (mockup A).
  final String name;

  /// One-line English description, for example "White beans, tomato and smoked sausage".
  final String subtitle;

  /// Illustration id: the file stem in `app/assets/img/`, for example `fasole-tocanita`.
  final String picture;

  /// Total time in minutes.
  final int minutes;

  final Level level;

  /// Energy and protein for one standard portion.
  final NutrientRanges perPortion;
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
