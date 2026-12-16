// Words for Water on Today and its page. Every number comes from the engine
// (hydration.dart); these functions only write it out. The wording follows
// 0012 (no "should", "must", "missed" or "failed", no streaks, no guilt)
// and 0003 part 1 (never a diagnosis; a doctor decides where fluid is
// medical). Sources are research/areas/08-hydration.md, cited by its R and
// rule numbers.
import 'package:engine/engine.dart';

import '../../common/format.dart';

/// "glass" / "glasses".
String drinkNoun(DrinkSize size, num count) {
  final one = count == 1;
  return switch (size) {
    DrinkSize.cup => one ? 'cup' : 'cups',
    DrinkSize.glass => one ? 'glass' : 'glasses',
    DrinkSize.bottle => one ? 'bottle' : 'bottles',
  };
}

/// "Cup", "Glass", "Bottle".
String drinkName(DrinkSize size) => switch (size) {
  DrinkSize.cup => 'Cup',
  DrinkSize.glass => 'Glass',
  DrinkSize.bottle => 'Bottle',
};

/// Millilitres as litres with a decimal comma: 1750 -> "1,75 l".
String litres(int ml) => '${formatDecimal(double.parse((ml / 1000).toStringAsFixed(2)))} l';

/// Litres without the unit, for the big number: 1250 -> "1,25".
String litresValue(int ml) => formatDecimal(double.parse((ml / 1000).toStringAsFixed(2)));

/// "5" (or "4,6" after a size change).
String drinkCount(int ml, DrinkSize size) => formatDecimal(drinksOf(ml, size));

/// The range in litres: "1,75 to 2 l", "about 3 l", "at least 2 l".
/// Null without a range.
String? rangeLitres(FluidTarget target) {
  if (!target.hasRange) return null;
  final low = target.lowMl!;
  return switch (target.highMl) {
    null => 'at least ${litres(low)}',
    final high when high == low => 'about ${litres(low)}',
    final high => '${litresValue(low)} to ${litres(high)}',
  };
}

/// The range in drinks of [size]: "7–8 glasses", "about 6 glasses",
/// "8+ glasses". Null without a range.
String? rangeDrinks(FluidTarget target, DrinkSize size) {
  final range = drinksRange(target, size);
  if (range == null) return null;
  final (low, high) = range;
  return switch (high) {
    null => '$low+ ${drinkNoun(size, 2)}',
    final h when h == low => 'about $low ${drinkNoun(size, low)}',
    final h => '$low–$h ${drinkNoun(size, 2)}',
  };
}

/// The small text after Today's big number: "of 7–8 glasses", or
/// "glasses today" when there is no range.
String cardUnit(FluidTarget target, int ml, DrinkSize size) => switch (rangeDrinks(target, size)) {
  final range? => 'of $range',
  null => '${drinkNoun(size, drinksOf(ml, size))} today',
};

/// How many drops the Today card draws: the top of the range in drinks, or
/// none when there is no range or it would not fit (over 10).
int cardDrops(FluidTarget target, DrinkSize size) {
  final range = drinksRange(target, size);
  if (range == null) return 0;
  final count = range.$2 ?? range.$1;
  return count > 10 ? 0 : count;
}

/// What the chat says after adding water: "Water on Today now shows 7 of
/// 7–8 glasses."
String chatWaterReply(FluidTarget target, int ml, DrinkSize size) =>
    'Added. Water on Today now shows ${drinkCount(ml, size)} ${cardUnit(target, ml, size)}.';

/// One paragraph per reason the range is what it is (or why there is
/// none), in the engine's order.
List<String> basisText(FluidTarget target) => [
  for (final basis in target.basis)
    switch (basis) {
      FluidBasis.efsaMen =>
        'The EU reference (EFSA) for men is about 2.5 litres of water a day from drinks and food together. '
            'Food gives 20 to 30% of it, so drinks come to about 1.75 to 2 litres.',
      FluidBasis.efsaWomen =>
        'The EU reference (EFSA) for women is about 2 litres of water a day from drinks and food together. '
            'Food gives 20 to 30% of it, so drinks come to about 1.4 to 1.6 litres.',
      FluidBasis.efsaEither =>
        "EFSA's values differ by sex at birth (2 litres a day for women, 2.5 for men, drinks and food "
            'together), and you did not say yours, so the range covers both.',
      FluidBasis.namMen => 'The US reference (National Academies) for men is about 3 litres of drinks a day.',
      FluidBasis.namWomen => 'The US reference (National Academies) for women is about 2.2 litres of drinks a day.',
      FluidBasis.namEither =>
        'The US reference (National Academies) is about 2.2 litres of drinks a day for women and 3 for men; '
            'you did not say your sex at birth, so the range covers both.',
      FluidBasis.pregnancy => 'Pregnancy adds about 0.3 litres a day (EFSA).',
      FluidBasis.breastfeeding => 'Breastfeeding adds about 0.6 to 0.7 litres a day (EFSA).',
      FluidBasis.olderAdult =>
        'From 65, thirst gets quieter, so European guidance for older adults (ESPEN) offers at least 1.6 litres '
            'of drinks a day for women and 2 for men, unless a doctor has said otherwise. A drink with each meal '
            'and one in between makes it easy.',
      FluidBasis.clinicianLimit => switch (target.clinicianNote) {
        final note? when note.isNotEmpty =>
          'Your doctor set how much you drink: “$note”. Nouri follows that, never suggests drinking more, '
              'and here only counts.',
        _ =>
          'You told Nouri a doctor set how much you drink. Nouri follows your doctor, never suggests drinking '
              'more, and here only counts.',
      },
      FluidBasis.askClinician =>
        'You told Nouri about a heart, kidney or liver condition. With these, how much to drink is for your '
            'doctor to say: some people need a limit and others do not. So Nouri sets no target here and only '
            'counts. If your doctor gave you a limit, add it under Your answers.',
      FluidBasis.neutralLogging =>
        'Nouri counts drinks here without a target. Add them if it helps; leave it if it does not.',
    },
];

/// Why a range and not one number (research conflict 1).
const whyARange =
    'These reference values come from what healthy people drink, not from a proven best amount, so Nouri '
    'shows a range, not one number. The range is for drinks only: soup, fruit and vegetables add the rest.';

/// Heat and exercise (R10, R11, R15, R25; rules 9, 10, 14). Shown only
/// where Nouri may encourage drinking (never under a clinician's limit).
const heatAndExercise = [
  'In hot weather and when you sweat you need more than this range. On hot days drink regularly, and go easy '
      'on alcohol and sugary drinks.',
  'During exercise, drinking when you are thirsty is the safest guide. More than about 1 litre an hour is not '
      'advised, and weighing more after a long run or hike than before means you drank too much.',
];

/// What counts as fluid (R7, R8, R9).
const whatCounts = [
  'Water, coffee, tea, milk, juice and soft drinks all count, one to one. Milk keeps you hydrated a little '
      'longer than water. (The two trials behind this studied only men.)',
  'For every day, water or unsweetened tea beats sugary drinks. Diet drinks are not the healthier swap, and '
      'alcohol is not a way to drink more.',
  'Caffeine: up to 400 mg a day suits most adults, and 200 mg in pregnancy or while breastfeeding (EFSA).',
];

/// When to get help (the research's red flags). Never a diagnosis: what to
/// do, not what it is.
const whenToGetHelp = [
  'Confusion, vomiting, a bad headache or a fit after drinking a lot, or after a long race or hike: call 112, '
      'and do not drink more.',
  'Very little urine for many hours, fainting, a racing heart at rest, or vomiting or diarrhoea that does not '
      'settle: get medical help, sooner for older people and anyone on water tablets.',
  'Being very thirsty all the time and passing a lot of urine: see your GP.',
];

/// Over 5 litres in a day (rule 14): gentle, no alarm, no praise.
const overdrinkingNote =
    'That is a lot for one day. Unless it was hot or you exercised for a long time, there is no need for more: '
    'very large amounts can upset the salt balance in your blood.';

/// Under the week: empty days are just empty (0012).
const weekNote = 'A day with nothing added just stays empty.';
