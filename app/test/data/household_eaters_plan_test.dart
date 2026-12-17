// Household eaters and daily caps in the app (phase 3, criterion 5; 0013
// Q14 "for households, every eater's hard rules"; 0014 point 6; 0003 part
// 5): the plan on real data gets every household member's rules
// (planEatersProvider), a dish passes all of them, in the plan and in the
// swap ideas, and the person's 0003 daily limits reach the planner (salt;
// caffeine in pregnancy and while breastfeeding). No medicine rule is made
// from a typed medicine name.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/household_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/plan_recipe/swap_ideas.dart';

import '../support/seed.dart';

/// A household whose members are [members] (the real build has the person
/// alone until sync can invite others; the members' food facts are what an
/// eater card or an invited adult's account would hold, 0014).
class _Household extends HouseholdController {
  _Household(this.members);
  final List<Member> members;
  @override
  List<Member> build() => members;
}

const _owner = Member(id: ownerId, name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1);
const _coeliacChild = Member(
  id: 'child',
  name: 'Child',
  initials: 'C',
  role: MemberRole.eaterCard,
  portions: 0.5,
  age: 8,
  conditions: {Condition.coeliacDisease},
);
const _veganAdult = Member(
  id: 'ana',
  name: 'Ana',
  initials: 'A',
  role: MemberRole.adult,
  portions: 1,
  eatingPattern: EatingPattern.vegan,
);

ProviderContainer _open(UserDataRepository store, {List<Member>? members}) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => demoNow),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(false),
      if (members != null) householdProvider.overrideWith(() => _Household(members)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

MemoryUserDataRepository _storeWith(Profile profile) =>
    storeWith((records) => unawaited(records.save(profileRecord, profile)));

void main() {
  const vegan = DietRules(eatingPattern: EatingPattern.vegan);
  const coeliac = DietRules(conditions: {Condition.coeliacDisease});

  test('a real household of one: the person is the only eater, with salt as the only limit', () {
    final app = _open(setUpStore());
    final eaters = app.read(planEatersProvider);
    expect([for (final e in eaters) e.id], ['eater']);
    expect(eaters.single.dailyLimits, {saltNutrient: dailySaltMaxMg});
    expect(eaters.single.shareQuarters, 4);
    expect(eaters.single.rules.medicine, isNull, reason: 'no medicine name is turned into a rule (0007)');
  });

  test('a coeliac child and a vegan adult: every planned dinner and swap idea keeps both', () {
    final app = _open(setUpStore(), members: const [_owner, _veganAdult, _coeliacChild]);
    final library = app.read(repositoryProvider).library!;
    final eaters = app.read(planEatersProvider);
    expect([for (final e in eaters) e.id], ['eater', 'ana', 'child']);
    expect(eaters[2].shareQuarters, 2);
    final days = app.read(planProvider);
    final dinners = [
      for (final d in days)
        if (d.meal(MealSlot.dinner) case final m?) (d.date, m.dishId),
    ];
    expect(dinners, isNotEmpty);
    for (final (date, id) in dinners) {
      expect(library.keeps(id, vegan, date), isTrue, reason: '$id is not vegan');
      expect(library.keeps(id, coeliac, date), isTrue, reason: '$id has gluten');
    }
    final ideas = catalogSwapPool(library, MealSlot.dinner, days.first.date, eaters: eaters);
    expect(ideas, isNotEmpty);
    for (final id in ideas) {
      expect(library.keeps(id, vegan, days.first.date), isTrue, reason: id);
      expect(library.keeps(id, coeliac, days.first.date), isTrue, reason: id);
    }
    // The person alone, same day: dishes the others may not have are planned.
    final alone = _open(setUpStore()).read(planProvider);
    expect(
      alone.any((d) {
        final id = d.meal(MealSlot.dinner)?.dishId;
        return id != null && (!library.keeps(id, vegan, d.date) || !library.keeps(id, coeliac, d.date));
      }),
      isTrue,
    );
  });

  test('a swap the vegan member may not have is not kept', () {
    final app = _open(setUpStore(), members: const [_owner, _veganAdult]);
    final library = app.read(repositoryProvider).library!;
    final date = app.read(planProvider).first.date;
    final meat = library.recipes.keys.firstWhere(
      (id) =>
          library.plannerRecipe(id).meals.contains(MealSlot.dinner) &&
          library.saltAllows(id) &&
          !library.keeps(id, vegan, date),
    );
    app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: meat);
    expect(app.read(planProvider).first.meal(MealSlot.dinner)?.dishId, isNot(meat));
  });

  for (final pregnancy in [Pregnancy.pregnant, Pregnancy.breastfeeding]) {
    test('${pregnancy.name}: the 200 mg caffeine limit reaches the planner; every dinner has a known amount', () {
      final app = _open(_storeWith(demoProfile().copyWith(pregnancy: pregnancy)));
      final library = app.read(repositoryProvider).library!;
      final person = app.read(planEatersProvider).first;
      expect(person.dailyLimits, {saltNutrient: dailySaltMaxMg, caffeineNutrient: pregnancyCaffeineMaxMg});
      final dinners = [for (final d in app.read(planProvider)) ?d.meal(MealSlot.dinner)?.dishId];
      expect(dinners, isNotEmpty);
      for (final id in dinners) {
        final caffeine = library.plannerRecipe(id).nutrients[caffeineNutrient];
        expect(caffeine, isNotNull, reason: '$id: an unknown amount is never under the limit');
        expect(caffeine!, lessThanOrEqualTo(pregnancyCaffeineMaxMg));
        if (pregnancy == Pregnancy.pregnant) expect(library.pregnancySafe(id), isTrue, reason: id);
      }
      // A dish whose caffeine is not known (cocoa, chocolate) is never a
      // swap idea for them, whatever the meal.
      for (final slot in MealSlot.values) {
        for (final id in catalogSwapPool(library, slot, demoNow, eaters: app.read(planEatersProvider))) {
          expect(library.plannerRecipe(id).nutrients[caffeineNutrient], isNotNull, reason: id);
        }
      }
      expect(
        library.recipes.keys.where((id) => library.plannerRecipe(id).nutrients[caffeineNutrient] == null),
        isNotEmpty,
        reason: 'the catalogue has dishes with an unknown caffeine amount (snacks with cocoa)',
      );
    });
  }

  test('a pregnant household member: the cap and pregnancy-safe dishes for the whole table', () {
    const pregnantMember = Member(
      id: 'ana',
      name: 'Ana',
      initials: 'A',
      role: MemberRole.adult,
      portions: 1.5,
      pregnancy: Pregnancy.pregnant,
    );
    final app = _open(setUpStore(), members: const [_owner, pregnantMember]);
    final library = app.read(repositoryProvider).library!;
    final ana = app.read(planEatersProvider)[1];
    expect(ana.plannerDailyMax, {saltNutrient: 3333, caffeineNutrient: 133});
    for (final d in app.read(planProvider)) {
      final id = d.meal(MealSlot.dinner)?.dishId;
      if (id == null) continue;
      expect(library.pregnancySafe(id), isTrue, reason: id);
      expect(library.plannerRecipe(id).nutrients[saltNutrient]!, lessThanOrEqualTo(3333), reason: id);
    }
  });
}
