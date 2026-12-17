// The Plan words added in phase 3 (real data), in English and Romanian
// (docs/directions.md 2026-12-15: both languages from day one). The rest of
// the Plan screen ("Your plan", "Fixed", "Draft") is still English only, as
// most of the app's own copy is; the phase record lists what is left.
//
// Behaviour evidence: the free main meals follow 0013 Q3 and
// research/planning/03 (three cooking sessions a week; the other main meals
// easy or eaten out, never a failure); breakfasts unplanned by default and an
// unplanned meal never shown as a gap follow 0013 Q2. The What-to-plan words
// follow 0013 Q2 too: the main meal pre-filled, the other main meal, the
// breakfasts and whole days each one tap away and never pushed (Mills 2017,
// PMID 28818089: the benefit sits with home-cooked main meals; every extra
// input competes for limited effort, research/behaviour/02; whole days stay
// opt-in, Wing 1996 came with weekly human support). The supply note, the
// medicines note and the whole-day note have no behaviour evidence of their
// own: they are honest labels (0003: say what Nouri does not check; never a
// number or "below" about a day's food, 0012), plain design choices. Neutral
// words that do not moralise food follow research/behaviour/02's ethical
// note.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/format.dart';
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
    final second = meals.second
        ? ' În fiecare zi e planificat${meals.mainAtLunch ? 'ă și o cină' : ' și un prânz'}, cum ai cerut.'
        : '';
    final breakfasts = meals.breakfasts ? ' În fiecare zi e planificat și un mic dejun, cum ai cerut.' : '';
    return '$main$second$breakfasts Nimeni nu a gătit încă aceste rețete pentru Nouri: fiecare spune de unde vine.';
  }
  final main = meals.mainAtLunch
      ? 'Three cooking days a week, the main meal at lunch, from checked recipes of open collections; the other '
            'days stay free.'
      : 'Three cooking evenings a week from checked recipes of open collections; the other evenings stay free.';
  final second = meals.second
      ? ' ${meals.mainAtLunch ? 'A dinner' : 'A lunch'} is planned each day too, as you asked.'
      : '';
  final breakfasts = meals.breakfasts ? ' A breakfast is planned each day, as you asked.' : '';
  return '$main$second$breakfasts Nobody has cooked these recipes for Nouri yet: each one says where it comes from.';
}

/// The plan's note for a planned meal too few of Nouri's recipes fit
/// ([SlotSupply], [slotSupplyProvider]): how many fit, that some days
/// repeat, or that none fits yet and the meal stays the person's own. Never
/// a gap, never padded with another meal's dishes (0013 Q2).
String slotSupplyNote(SlotSupply supply, {bool romanian = false}) {
  final n = supply.fitting;
  final slot = supply.slot;
  if (romanian) {
    final (one, many, none, own, noneOfThem) = switch (slot) {
      MealSlot.dinner || MealSlot.snack => ('o cină', 'cine', 'nicio cină', 'cina rămâne a ta', 'niciuna'),
      MealSlot.breakfast => (
        'un mic dejun',
        'micuri dejunuri',
        'niciun mic dejun',
        'micul dejun rămâne al tău',
        'niciunul',
      ),
      MealSlot.lunch => ('un prânz', 'prânzuri', 'niciun prânz', 'prânzul rămâne al tău', 'niciunul'),
    };
    if (supply.none) return 'Încă $none nu se potrivește setărilor tale, așa că $own. Vin rețete noi.';
    final empty = supply.emptyDays > 0 ? ' În zilele în care nu se potrivește $noneOfThem, $own.' : '';
    if (n >= supply.days) return 'În unele zile nu se potrivește $noneOfThem setărilor tale, așa că $own.';
    if (n == 1) return 'Doar $one se potrivește setărilor tale, așa că se repetă.$empty';
    final of = n % 100 >= 20 || n % 100 == 0 ? ' de' : '';
    return 'Doar $n$of $many se potrivesc setărilor tale, așa că unele se repetă.$empty';
  }
  final name = slotLabel(slot).toLowerCase();
  final plural = name == 'lunch' ? 'lunches' : '${name}s';
  if (supply.none) return 'No $name fits your settings yet, so $plural stay yours. More recipes are coming.';
  final empty = supply.emptyDays > 0 ? ' On days none fits, $name stays yours.' : '';
  if (n >= supply.days) return 'On some days no $name fits your settings, so $name stays yours those days.';
  if (n == 1) return 'Only 1 $name fits your settings, so it repeats.$empty';
  return 'Only $n $plural fit your settings, so some days repeat.$empty';
}

/// A whole day ([PlanMeals.wholeDays]) that is not counted as complete:
/// the engine's own words, no number and no "below" (0003 part 4.2; 0012).
String incompleteDayNote({required bool notModelled, bool romanian = false}) => notModelled
    ? LibraryPlan.floorNotModelledNote(romanian: romanian)
    : LibraryPlan.incompleteDayNote(romanian: romanian);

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

/// The What-to-plan card's and Plan settings' words (0013 Q2).
typedef WhatToPlanCopy = ({
  String title,
  String mainMeal,
  String alsoPlan,
  String dinner,
  String lunch,
  String addOther,
  String addOtherNote,
  String breakfasts,
  String breakfastsNote,
  String wholeDays,
  String wholeDaysNote,
  String household,
  String change,
});

/// [WhatToPlanCopy] for [meals] in the app's language: the second switch is
/// "Add lunch" when the main meal is dinner, "Add dinner" when it is lunch.
WhatToPlanCopy whatToPlanCopy(PlanMeals meals, {bool romanian = false}) => romanian
    ? (
        title: 'Ce planifică Nouri',
        mainMeal: 'Masa principală',
        alsoPlan: 'Planifică și',
        dinner: 'Cina',
        lunch: 'Prânzul',
        addOther: meals.mainAtLunch ? 'Adaugă cina' : 'Adaugă prânzul',
        addOtherNote: meals.mainAtLunch ? 'O cină în fiecare zi' : 'Un prânz în fiecare zi',
        breakfasts: 'Adaugă micul dejun',
        breakfastsNote: 'Un mic dejun în fiecare zi',
        wholeDays: 'Planifică zile întregi',
        wholeDaysNote: 'Micul dejun, prânzul și cina; gustările rămân ale tale',
        household: 'Pentru toată gospodăria: orice adult îl poate schimba.',
        change: 'Schimbă',
      )
    : (
        title: 'What to plan',
        mainMeal: 'Main meal',
        alsoPlan: 'Also plan',
        dinner: 'Dinner',
        lunch: 'Lunch',
        addOther: meals.mainAtLunch ? 'Add dinner' : 'Add lunch',
        addOtherNote: meals.mainAtLunch ? 'A dinner every day too' : 'A lunch every day too',
        breakfasts: 'Add breakfasts',
        breakfastsNote: 'A breakfast every day',
        wholeDays: 'Plan whole days',
        wholeDaysNote: 'Breakfast, lunch and dinner; snacks stay yours',
        household: 'For the whole household: any adult can change it.',
        change: 'Change',
      );

/// The sentence on which meals are planned (the What-to-plan card and Plan
/// settings).
String plannedMealsSummary(PlanMeals meals, {bool romanian = false}) {
  if (romanian) {
    final main = meals.mainAtLunch ? 'prânzul' : 'cina';
    if (meals.wholeDays) return 'Nouri planifică zile întregi: micul dejun, prânzul și cina. Gustările rămân ale tale.';
    final also = [if (meals.second) meals.mainAtLunch ? 'o cină' : 'un prânz', if (meals.breakfasts) 'un mic dejun'];
    if (also.isEmpty) {
      return 'Nouri planifică masa principală ($main); micul dejun și gustările rămân ale tale și nu apar ca goluri.';
    }
    final rest = meals.breakfasts ? 'gustările rămân ale tale' : 'micul dejun și gustările rămân ale tale';
    return 'Nouri planifică masa principală ($main) și ${also.join(' și ')} în fiecare zi; $rest.';
  }
  final main = meals.mainAtLunch ? 'lunch' : 'dinner';
  if (meals.wholeDays) return 'Nouri plans whole days: breakfast, lunch and dinner. Snacks stay yours.';
  final also = [if (meals.second) meals.mainAtLunch ? 'a dinner' : 'a lunch', if (meals.breakfasts) 'a breakfast'];
  if (also.isEmpty) return 'Nouri plans the main meal ($main); breakfasts and snacks stay yours, never shown as gaps.';
  final rest = meals.breakfasts ? 'snacks stay yours' : 'breakfasts and snacks stay yours';
  return 'Nouri plans the main meal ($main) and ${also.join(' and ')} each day; $rest.';
}

/// Plan settings' own words besides What to plan (the plan length sheet),
/// in the app's language, so a Romanian sheet is not half English.
typedef PlanSettingsCopy = ({
  String howManyDays,
  String starting,
  String today,
  String days,
  String apply,
  String Function(int length) lengthLabel,
  String Function(DateTime date) startLabel,
  String Function(int length, DateTime start, DateTime end) dates,
  String Function(int length) split,
  String Function(int length, DateTime start) applied,
});

const _roWeekdaysShort = ['lun.', 'mar.', 'mie.', 'joi', 'vin.', 'sâm.', 'dum.'];

/// [PlanSettingsCopy] in English or Romanian.
PlanSettingsCopy planSettingsCopy({bool romanian = false}) => romanian
    ? (
        howManyDays: 'Câte zile',
        starting: 'Începe',
        today: 'Azi',
        days: 'zile',
        apply: 'Actualizează planul',
        lengthLabel: (length) => romanianCount(length, 'zile'),
        startLabel: (date) => '${_roWeekdaysShort[date.weekday - 1]} ${date.day}',
        dates: (length, start, end) =>
            '${romanianCount(length, 'zile')}, ${formatDayMonthRo(start)} – ${formatDayMonthRo(end)}.',
        split: (length) => length > fixedDays
            ? 'Zilele 1–$fixedDays sunt fixe; zilele ${fixedDays + 1}–$length rămân ciorne pe care le poți schimba.'
            : 'Toate cele ${romanianCount(length, 'zile')} sunt fixe.',
        applied: (length, start) =>
            'Planul are acum ${romanianCount(length, 'zile')}, de la ${formatDayMonthRo(start)}.',
      )
    : (
        howManyDays: 'How many days',
        starting: 'Starting',
        today: 'Today',
        days: 'days',
        apply: 'Apply to plan',
        lengthLabel: (length) => '$length days',
        startLabel: dayAndDate,
        dates: (length, start, end) => '$length days, ${formatShortDate(start)} to ${formatShortDate(end)}.',
        split: (length) => length > fixedDays
            ? 'Days 1 to $fixedDays are fixed; days ${fixedDays + 1} to $length stay drafts you can change.'
            : 'All $length days are fixed.',
        applied: (length, start) => 'Plan set to $length days from ${formatShortDate(start)}',
      );
