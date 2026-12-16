// Words for food preferences. Kind and plain (0012): a choice is never
// good or bad, there is no count of "too many", and avoiding a food needs
// no proof and gets no comment (0003: Nouri does not diagnose).
import 'package:engine/engine.dart';

const choiceLabels = {FoodChoice.like: 'Like', FoodChoice.dislike: 'Dislike', FoodChoice.avoid: 'Avoid'};

const reasonLabels = {
  AvoidReason.allergy: 'Allergy',
  AvoidReason.intolerance: 'Intolerance',
  AvoidReason.medicalAdvice: 'Medical advice',
  AvoidReason.religionOrEthics: 'Religion or ethics',
};

/// What each choice does, shown under the choices in the sheet.
const choiceEffects = {
  FoodChoice.like: 'Nouri suggests dishes with it a little more often.',
  FoodChoice.dislike: "Nouri won't suggest dishes with it. You can still log it any time.",
  FoodChoice.avoid: "Nouri never plans or suggests it. Keep reading labels: Nouri can't see every product.",
};

/// The past tense for the undo line ("Ton: disliked").
const choicePast = {FoodChoice.like: 'liked', FoodChoice.dislike: 'disliked', FoodChoice.avoid: 'avoided'};

/// "Ton" or "Pește (all 41)".
String foodLabel(FoodTaxonomy taxonomy, String id) {
  final node = taxonomy[id];
  return node.isGroup ? '${node.nameRo} (all ${taxonomy.items(id).length})' : node.nameRo;
}

/// The English name under the Romanian one, when it says something more.
String? englishGloss(FoodNode node) => foldEquals(node.nameEn, node.nameRo) ? null : node.nameEn;

bool foldEquals(String a, String b) => foldForSearch(a) == foldForSearch(b);

/// One line for Me: "2 dislikes · 1 like". The avoid list has its own row.
String preferencesSummary(FoodPreferences p) {
  final dislikes = p.marked(FoodChoice.dislike).length;
  final likes = p.marked(FoodChoice.like).length;
  final parts = [
    if (dislikes > 0) '$dislikes ${dislikes == 1 ? 'dislike' : 'dislikes'}',
    if (likes > 0) '$likes ${likes == 1 ? 'like' : 'likes'}',
  ];
  return parts.isEmpty ? 'Nothing picked yet' : parts.join(' · ');
}

/// "Milk, gluten and 2 more", for the avoid list row in Me.
String avoidSummary(FoodTaxonomy taxonomy, FoodPreferences p) {
  final names = [
    for (final allergen in p.allergens.keys) allergen.shortName.toLowerCase(),
    for (final id in p.marked(FoodChoice.avoid)) taxonomy[id].nameRo.toLowerCase(),
  ];
  if (names.isEmpty) return 'Allergies, intolerances and other reasons';
  final shown = names.take(3).join(', ');
  final text = names.length > 3 ? '$shown and ${names.length - 3} more' : shown;
  return '${text[0].toUpperCase()}${text.substring(1)}';
}

/// Where a choice comes from, for a row: "Disliked with Pește", "Avoided: milk allergy".
String? inheritedNote(FoodTaxonomy taxonomy, String id, ResolvedChoice r) {
  if (!r.isSet) return null;
  if (r.fromAllergen case final allergen?) {
    return 'Avoided with ${allergen.shortName.toLowerCase()} (${reasonLabels[r.reason]!.toLowerCase()})';
  }
  if (r.fromFood == id) return null;
  final past = choicePast[r.choice]!;
  return '${past[0].toUpperCase()}${past.substring(1)} with ${taxonomy[r.fromFood!].nameRo}';
}
