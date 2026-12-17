// The Plan words added in phase 3 (real data), in English and Romanian
// (docs/directions.md 2026-12-15: both languages from day one). The rest of
// the Plan screen ("Your plan", "Fixed", "Draft") is still English only, as
// most of the app's own copy is; the phase record lists what is left.
//
// Behaviour evidence: the free main meals follow 0013 Q3 and
// research/planning/03 (three cooking sessions a week; the other main meals
// easy or eaten out, never a failure); breakfasts unplanned by default and an
// unplanned meal never shown as a gap follow 0013 Q2. The breakfast limit
// note, the medicines note and the "Meals" chips have no behaviour evidence
// of their own: they are honest labels (0003: say what Nouri does not check;
// 0013 Q2 for which meals are planned), plain design choices. Neutral words
// that do not moralise food follow research/behaviour/02's ethical note.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chat_me/me_state.dart';
import 'plan_state.dart';
import 'recipe_format.dart';

/// Whether the app's language is Romanian.
final romanianProvider = Provider<bool>(
  (ref) => ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian,
);

/// A meal's name in the app's language ("Dinner", "Cina").
String slotName(MealSlot slot, {required bool romanian}) => !romanian
    ? slotLabel(slot)
    : switch (slot) {
        MealSlot.breakfast => 'Micul dejun',
        MealSlot.lunch => 'Prânzul',
        MealSlot.dinner => 'Cina',
        MealSlot.snack => 'Gustarea',
      };

/// A meal's name after "a" / "o" ("a dinner", "o cină").
String _slotObject(MealSlot slot, {required bool romanian}) => !romanian
    ? 'a ${slotLabel(slot).toLowerCase()}'
    : switch (slot) {
        MealSlot.breakfast => 'un mic dejun',
        MealSlot.lunch => 'un prânz',
        MealSlot.dinner => 'o cină',
        MealSlot.snack => 'o gustare',
      };

/// The plan's note on real data: what is planned (0013 Q2, Q3) and that no
/// recipe has been cooked for Nouri yet.
String realPlanNote(PlanMeals meals, {bool romanian = false}) {
  if (romanian) {
    final main = meals.mainAtLunch
        ? 'Trei zile de gătit pe săptămână, cu masa principală la prânz, din rețete verificate din colecții '
              'deschise; celelalte zile rămân libere.'
        : 'Trei seri de gătit pe săptămână, din rețete verificate din colecții deschise; celelalte seri rămân '
              'libere.';
    final breakfasts = meals.breakfasts ? ' În fiecare zi e planificat și un mic dejun, cum ai cerut.' : '';
    return '$main$breakfasts Nimeni nu a gătit încă aceste rețete pentru Nouri: fiecare spune de unde vine.';
  }
  final main = meals.mainAtLunch
      ? 'Three cooking days a week, the main meal at lunch, from checked recipes of open collections; the other '
            'days stay free.'
      : 'Three cooking evenings a week from checked recipes of open collections; the other evenings stay free.';
  final breakfasts = meals.breakfasts ? ' A breakfast is planned each day, as you asked.' : '';
  return '$main$breakfasts Nobody has cooked these recipes for Nouri yet: each one says where it comes from.';
}

/// The plan's note when breakfasts are on but few of Nouri's breakfasts fit
/// the person's rules on the plan's days ([breakfastsLimitedProvider]).
const breakfastLimitNote =
    "Few of Nouri's breakfasts fit your food rules on these days yet (most have egg or milk, so few suit a fast "
    'day or a vegan pattern). Breakfasts repeat or stay yours until more are in; an empty breakfast is not a gap.';

/// [breakfastLimitNote] in Romanian.
const breakfastLimitNoteRo =
    'Deocamdată puține micuri dejunuri din Nouri se potrivesc regulilor tale în aceste zile (cele mai multe au ou '
    'sau lapte, așa că puține merg într-o zi de post sau la o alimentație vegană). Micul dejun se repetă sau rămâne '
    'al tău până apar mai multe; un mic dejun gol nu e un gol în plan.';

/// The plan's note for anyone who added medicines: no medicine is checked
/// against the recipes yet.
const planMedicinesNote =
    'You added medicines. Nouri does not check recipes against medicines yet, so this plan does not take yours '
    'into account. Your doctor or pharmacist can tell you about any food to watch with them.';

/// [planMedicinesNote] in Romanian.
const planMedicinesNoteRo =
    'Ai adăugat medicamente. Nouri nu verifică încă rețetele față de medicamente, așa că acest plan nu le ia în '
    'seamă pe ale tale. Medicul sau farmacistul îți pot spune la ce alimente să fii atent cu ele.';

/// The free main meal's eyebrow, title, line and button: an evening when the
/// main meal is dinner, a day when it is lunch (0013 Q2, Q3).
({String eyebrow, String title, String text, String button}) freeSlotCopy(
  MealSlot slot, {
  required bool today,
  bool romanian = false,
}) {
  final name = slotName(slot, romanian: romanian);
  final pick = romanian ? 'Alege ${_slotObject(slot, romanian: true)}' : 'Pick ${_slotObject(slot, romanian: false)}';
  if (romanian) {
    return slot == MealSlot.lunch
        ? (
            eyebrow: '$name · zi liberă',
            title: 'Ceva simplu, resturi sau o masă în oraș',
            text:
                'Nouri planifică trei zile de gătit pe săptămână, cu masa principală la prânz, așa că celelalte '
                'rămân ușoare. ${today ? 'Vrei să gătești azi?' : 'Vrei să gătești în ziua aceea?'}',
            button: pick,
          )
        : (
            eyebrow: '$name · seară liberă',
            title: 'Ceva simplu, resturi sau o masă în oraș',
            text:
                'Nouri planifică trei seri de gătit pe săptămână, așa că celelalte rămân ușoare. '
                '${today ? 'Vrei să gătești diseară?' : 'Vrei să gătești în seara aceea?'}',
            button: pick,
          );
  }
  return slot == MealSlot.lunch
      ? (
          eyebrow: '$name · free day',
          title: 'Something easy, leftovers or eating out',
          text:
              'Nouri plans three cooking days a week, the main meal at lunch, so the others stay light. '
              '${today ? 'Want to cook today?' : 'Want to cook that day?'}',
          button: pick,
        )
      : (
          eyebrow: '$name · free evening',
          title: 'Something easy, leftovers or eating out',
          text:
              'Nouri plans three cooking evenings a week, so the others stay light. '
              '${today ? 'Want to cook tonight?' : 'Want to cook that evening?'}',
          button: pick,
        );
}

/// The card for slots no dish fits: title, line and button.
({String title, String text, String button}) openSlotsCopy(List<MealSlot> slots, {bool romanian = false}) {
  final names = [for (final s in slots) slotName(s, romanian: romanian).toLowerCase()];
  final and = romanian ? 'și' : 'and';
  final listed = names.length == 1
      ? names.single
      : '${names.sublist(0, names.length - 1).join(', ')} $and ${names.last}';
  final capital = '${listed[0].toUpperCase()}${listed.substring(1)}';
  if (romanian) {
    return (
      title:
          '$capital ${names.length == 1 ? 'e' : 'sunt'} încă ${names.length == 1 ? _openRo(slots.single) : 'libere'}',
      text: 'Niciunul dintre felurile lui Nouri nu se potrivește încă preferințelor tale. Vin rețete noi.',
      button: 'Preferințe alimentare',
    );
  }
  return (
    title: '$capital ${names.length == 1 ? 'is' : 'are'} still open',
    text: "None of Nouri's dishes fit your food preferences yet. More recipes are coming.",
    button: 'Food preferences',
  );
}

/// "liber" or "liberă", by the meal's gender in Romanian.
String _openRo(MealSlot slot) => switch (slot) {
  MealSlot.dinner || MealSlot.snack => 'liberă',
  MealSlot.breakfast || MealSlot.lunch => 'liber',
};

/// The plan length sheet's "Meals" group (0013 Q2): label and chips.
({String label, String breakfasts, String lunch}) mealsChipsCopy({bool romanian = false}) => romanian
    ? (label: 'Mese', breakfasts: 'Adaugă micul dejun', lunch: 'Masa principală la prânz')
    : (label: 'Meals', breakfasts: 'Add breakfasts', lunch: 'Main meal at lunch');

/// The plan length sheet's sentence on which meals are planned.
String plannedMealsSummary(PlanMeals meals, {bool romanian = false}) {
  if (romanian) {
    final main = meals.mainAtLunch ? 'prânzul' : 'cina';
    return meals.breakfasts
        ? 'Nouri planifică masa principală ($main) și un mic dejun în fiecare zi.'
        : 'Nouri planifică masa principală ($main); micul dejun și gustările rămân ale tale și nu apar ca goluri.';
  }
  final main = meals.mainAtLunch ? 'lunch' : 'dinner';
  return meals.breakfasts
      ? 'Nouri plans the main meal ($main) and a breakfast each day.'
      : 'Nouri plans the main meal ($main); breakfasts and snacks stay yours, never shown as gaps.';
}
