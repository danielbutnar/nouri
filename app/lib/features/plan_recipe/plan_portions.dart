// The plan's own portions on the screens (whole-day portions slice,
// 2026-12-17): the planner raises a main meal whose serving is under the
// main-meal energy band a quarter at a time (to 6/4, within the 0003 limits;
// engine `planFromLibrary`), and the recipe, Plan, Today and Shop show and
// buy that portion. The engine owns every number (eatenQuarters,
// mealPotQuarters, servingsForQuarters); this file only words them.
//
// Behaviour evidence: none of its own. The label is an honest one (the
// person sees the portion the plan counted on, research/behaviour/02's
// ethical note: neutral words, no praise or blame for eating more), and the
// main-meal energy band is the planner's grade C design choice
// (research/planning/03 §4.3, 0013 Q7).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/repository.dart';
import '../chat_me/me_state.dart';
import 'plan_state.dart';

/// Quarters of a serving as a cook says them: 5 → "1¼", 6 → "1½", 3 → "¾",
/// 8 → "2".
String formatQuarters(int quarters) {
  final whole = quarters ~/ 4;
  final part = switch (quarters % 4) {
    1 => '¼',
    2 => '½',
    3 => '¾',
    _ => '',
  };
  if (whole == 0) return part.isEmpty ? '0' : part;
  return '$whole$part';
}

/// "1¼ portions for you" ("1¼ porții pentru tine"): the person's own
/// portion of [meal] when the plan moved it from their usual share; null
/// when it did not (the screens then say what they said before). [eaters]
/// is the planner's table, the person first.
String? ownPortionText(Meal meal, List<LibraryEater> eaters, {required bool romanian}) {
  if (eaters.isEmpty) return null;
  final me = eaters.first;
  if (meal.step(me.id) == standardQuarters) return null;
  final quarters = eatenQuarters(me.shareQuarters, meal.step(me.id));
  final amount = formatQuarters(quarters);
  if (romanian) return '$amount ${quarters == 4 ? 'porție' : 'porții'} pentru tine';
  return '$amount ${quarters == 4 ? 'portion' : 'portions'} for you';
}

/// "you 1½ · Ana 1¼ · Mihai ½": each eater's portion of [meal] as the plan
/// chose it (engine `mealPotQuarters`, named by `householdEaterMembers`),
/// or null when the plan kept everyone's usual share. A household pot then
/// says what the servings and the shopping list are made of, not the shares
/// the plan moved away from.
String? plannedPotText(Meal meal, List<LibraryEater> eaters, List<Member> members) {
  if (eaters.every((e) => meal.step(e.id) == standardQuarters)) return null;
  final who = householdEaterMembers(members);
  if (who.length != eaters.length) return null;
  final quarters = mealPotQuarters(meal, eaters);
  return [for (final (i, q) in quarters.indexed) '${i == 0 ? 'you' : who[i]!.name} ${formatQuarters(q)}'].join(' · ');
}

/// The planned meal of [dishId] from today on (the first one), or null when
/// the dish is not on the plan or the plan is the demo's.
final plannedMealProvider = Provider.family<Meal?, String>((ref, dishId) {
  if (ref.watch(repositoryProvider).library == null) return null;
  final today = ref.watch(currentDateProvider);
  return plannedMealOf([
    for (final day in ref.watch(planProvider))
      if (!day.date.isBefore(today)) day,
  ], dishId);
});

/// [ownPortionText] for the planned meal of [dishId], or null.
final ownPortionTextProvider = Provider.family<String?, String>((ref, dishId) {
  final meal = ref.watch(plannedMealProvider(dishId));
  if (meal == null) return null;
  final romanian = ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;
  return ownPortionText(meal, ref.watch(planEatersProvider), romanian: romanian);
});
