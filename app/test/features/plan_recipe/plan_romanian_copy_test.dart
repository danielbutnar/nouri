// The Plan words added in phase 3 switch with the app's language
// (docs/directions.md 2026-12-15: both languages from day one; phase 3
// completeness critic, 2026-12-17): the plan note, the breakfast limit note,
// the medicines note, the free and open slot cards and the length sheet's
// "Meals" chips.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart' show NouriSheet;
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/plan_copy.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart' show phone;
import '../../support/seed.dart';

Future<ProviderContainer> _pump(WidgetTester tester, String location, UserDataRepository store) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store, demo: false),
      child: NouriApp(initialLocation: location),
    ),
  );
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
}

UserDataRepository _store(Language language, {bool medicines = false, PlanMeals meals = const PlanMeals()}) =>
    storeWith((records) {
      unawaited(records.save(settingsRecord, demoSettings().copyWith(language: language)));
      unawaited(records.save(planMealsRecord, meals));
      if (medicines) {
        unawaited(
          records.save(
            profileRecord,
            demoProfile().copyWith(consent: const Consent(conditionsAndMedicines: true), medicines: const ['warfarin']),
          ),
        );
      }
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('copy', () {
    // 0013 Q3's stepper is not built (docs/phases/phase-3-food-data.md,
    // Planner): the app passes no session count, so the engine's default
    // applies, and the copy names that number. Changing one without the other
    // fails here.
    test('"three cooking evenings" is the engine\'s default number of sessions', () {
      expect(defaultCookingSessions, 3);
      for (final romanian in [false, true]) {
        for (final meals in const [PlanMeals(), PlanMeals(mainAtLunch: true)]) {
          expect(realPlanNote(meals, romanian: romanian).toLowerCase(), contains(romanian ? 'trei ' : 'three '));
        }
        for (final slot in [MealSlot.dinner, MealSlot.lunch]) {
          expect(freeSlotCopy(slot, today: true, romanian: romanian).text, contains(romanian ? 'trei ' : 'three '));
        }
      }
    });

    test('every phase-3 Plan sentence has a Romanian version that differs from the English', () {
      for (final meals in const [
        PlanMeals(),
        PlanMeals(breakfasts: true),
        PlanMeals(mainAtLunch: true),
        PlanMeals(breakfasts: true, mainAtLunch: true),
      ]) {
        expect(realPlanNote(meals, romanian: true), isNot(realPlanNote(meals)));
        expect(realPlanNote(meals, romanian: true), contains('Nimeni nu a gătit încă'));
        expect(plannedMealsSummary(meals, romanian: true), isNot(plannedMealsSummary(meals)));
      }
      for (final supply in const [
        SlotSupply(slot: MealSlot.breakfast, fitting: 0, days: 7, emptyDays: 7),
        SlotSupply(slot: MealSlot.breakfast, fitting: 1, days: 7),
        SlotSupply(slot: MealSlot.breakfast, fitting: 4, days: 7, emptyDays: 2),
        SlotSupply(slot: MealSlot.lunch, fitting: 3, days: 7),
        SlotSupply(slot: MealSlot.dinner, fitting: 0, days: 7, emptyDays: 7),
        SlotSupply(slot: MealSlot.lunch, fitting: 20, days: 7, emptyDays: 1),
      ]) {
        expect(slotSupplyNote(supply, romanian: true), isNot(slotSupplyNote(supply)), reason: '$supply');
      }
      expect(planMedicinesNoteRo, contains('medicamente'));
      for (final slot in const [MealSlot.dinner, MealSlot.lunch]) {
        for (final today in const [true, false]) {
          final en = freeSlotCopy(slot, today: today);
          final ro = freeSlotCopy(slot, today: today, romanian: true);
          expect(ro.eyebrow, isNot(en.eyebrow));
          expect(ro.text, isNot(en.text));
          expect(ro.title, 'Ceva simplu, resturi sau o masă în oraș');
        }
      }
      expect(freeSlotCopy(MealSlot.dinner, today: true).button, 'Pick a dinner');
      expect(freeSlotCopy(MealSlot.dinner, today: true, romanian: true).button, 'Alege o cină');
      expect(freeSlotCopy(MealSlot.lunch, today: false, romanian: true).button, 'Alege un prânz');
      expect(openSlotsCopy(const [MealSlot.dinner]).title, 'Dinner is still open');
      expect(openSlotsCopy(const [MealSlot.dinner], romanian: true).title, 'Cina e încă liberă');
      expect(openSlotsCopy(const [MealSlot.lunch], romanian: true).title, 'Prânzul e încă liber');
      expect(
        openSlotsCopy(const [MealSlot.lunch, MealSlot.dinner], romanian: true).title,
        'Prânzul și cina sunt încă libere',
      );
      expect(whatToPlanCopy(const PlanMeals(), romanian: true).breakfasts, 'Adaugă micul dejun');
    });
  });

  group('Plan in Romanian', () {
    testWidgets('the plan note, the medicines note and a free evening are in Romanian', (tester) async {
      final app = await _pump(tester, Routes.plan, _store(Language.romanian, medicines: true));
      expect(find.text(realPlanNote(const PlanMeals(), romanian: true)), findsOneWidget);
      expect(find.text(planMedicinesNoteRo), findsOneWidget);
      expect(find.text(planMedicinesNote), findsNothing);
      var free = 0;
      for (var d = 0; d < app.read(planProvider).length; d++) {
        app.read(planSettingsProvider.notifier).select(d);
        await tester.pump();
        expect(find.text('Something easy, leftovers or eating out'), findsNothing, reason: 'day $d');
        free += find.text('Ceva simplu, resturi sau o masă în oraș').evaluate().length;
      }
      expect(free, greaterThan(0), reason: 'a 7-day plan has free evenings');
    });

    testWidgets('in English the same screen keeps its English words', (tester) async {
      await _pump(tester, Routes.plan, _store(Language.english, medicines: true));
      expect(find.text(realPlanNote(const PlanMeals())), findsOneWidget);
      expect(find.text(planMedicinesNote), findsOneWidget);
      expect(find.text(planMedicinesNoteRo), findsNothing);
    });

    testWidgets('the breakfast limit note is in Romanian', (tester) async {
      final store = storeWith((records) {
        unawaited(records.save(settingsRecord, demoSettings().copyWith(language: Language.romanian)));
        unawaited(
          records.save(
            profileRecord,
            demoProfile().copyWith(
              eatingPattern: EatingPattern.vegan,
              consent: const Consent(conditionsAndMedicines: true),
              conditions: {Condition.coeliacDisease},
            ),
          ),
        );
        unawaited(records.save(planMealsRecord, const PlanMeals(breakfasts: true)));
      });
      await _pump(tester, Routes.plan, store);
      expect(
        find.text(
          'Încă niciun mic dejun nu se potrivește setărilor tale, așa că micul dejun rămâne al tău. Vin rețete noi.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('No breakfast fits'), findsNothing);
    });

    testWidgets('the length sheet\'s Meals chips and summary are in Romanian', (tester) async {
      await _pump(tester, Routes.planLength, _store(Language.romanian));
      Finder inSheet(Finder f) => find.descendant(of: find.byType(NouriSheet), matching: f);
      expect(inSheet(find.text('Setările planului')), findsOneWidget);
      expect(inSheet(find.text('Adaugă micul dejun')), findsOneWidget);
      expect(inSheet(find.text('Adaugă prânzul')), findsOneWidget);
      expect(inSheet(find.text('Planifică zile întregi')), findsOneWidget);
      expect(inSheet(find.text('Cina')), findsOneWidget);
      expect(inSheet(find.text('Prânzul')), findsOneWidget);
      expect(find.text('Add breakfasts'), findsNothing);
      expect(find.text('Add lunch'), findsNothing);
      expect(inSheet(find.textContaining(plannedMealsSummary(const PlanMeals(), romanian: true))), findsOneWidget);
    });

    // Review of the What-to-plan build (2026-12-17): the sheet's own words
    // (the length, the start, the summary, the button and its toast) stayed
    // English around the Romanian controls, so one note mixed two languages.
    testWidgets('Plan settings in Romanian: every word of the sheet, its summary and its toast', (tester) async {
      await _pump(tester, Routes.planLength, _store(Language.romanian));
      Finder inSheet(Finder f) => find.descendant(of: find.byType(NouriSheet), matching: f);
      // Eyebrows are upper case.
      expect(inSheet(find.text('CÂTE ZILE')), findsOneWidget);
      expect(inSheet(find.text('ÎNCEPE')), findsOneWidget);
      expect(inSheet(find.text('Azi')), findsOneWidget);
      expect(inSheet(find.text('zile')), findsNWidgets(planLengths.length));
      expect(inSheet(find.textContaining('Zilele 1–3 sunt fixe; zilele 4–7 rămân ciorne')), findsOneWidget);
      for (final english in ['HOW MANY DAYS', 'STARTING', 'Today', 'days', 'Apply to plan']) {
        expect(inSheet(find.text(english)), findsNothing, reason: english);
      }
      expect(inSheet(find.textContaining('Days 1 to')), findsNothing);
      final apply = inSheet(find.text('Actualizează planul'));
      await tester.ensureVisible(apply);
      await tester.tap(apply);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.textContaining('Planul are acum 7 zile, de la '), findsOneWidget);
      expect(find.textContaining('Plan set to'), findsNothing);
    });
  });
}
