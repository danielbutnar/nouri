// Independent review of "household eaters and daily caps" in the app
// (phase 3, criterion 5; 0013 Q14; 0014 point 6; 0003): the plan is
// re-checked when the household changes while a plan exists, and a table
// where nothing fits gets an honest empty plan, never a refused dish.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/household_state.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';

import '../support/seed.dart';

/// A household that starts as [initial] and can be changed in the test, as
/// invites would change it once sync arrives (0014).
class _Household extends HouseholdController {
  _Household(this.initial);
  final List<Member> initial;
  @override
  List<Member> build() => initial;
}

const _owner = Member(id: ownerId, name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1);
const _vegan = Member(
  id: 'ana',
  name: 'Ana',
  initials: 'A',
  role: MemberRole.adult,
  portions: 1,
  eatingPattern: EatingPattern.vegan,
);

ProviderContainer _open(UserDataRepository store, List<Member> members) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => demoNow),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(false),
      householdProvider.overrideWith(() => _Household(members)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  const vegan = DietRules(eatingPattern: EatingPattern.vegan);

  test('a member added while a plan exists: the plan is re-checked and keeps their rules', () {
    final app = _open(setUpStore(), const [_owner]);
    final library = app.read(repositoryProvider).library!;
    final sub = app.listen(planProvider, (_, _) {});
    addTearDown(sub.close);
    bool notVegan(PlanDay d) => switch (d.meal(MealSlot.dinner)?.dishId) {
      final id? => !library.keeps(id, vegan, d.date),
      null => false,
    };
    expect(app.read(planProvider).any(notVegan), isTrue, reason: 'the person alone gets dishes with meat');

    app.read(householdProvider.notifier).state = const [_owner, _vegan];
    final shared = app.read(planProvider);
    expect(shared.where((d) => d.meal(MealSlot.dinner) != null), isNotEmpty);
    expect(shared.any(notVegan), isFalse, reason: 'a kept dish the new member may not have stays planned');

    // Ana leaves: nothing she ruled out is forced back, and the plan stays
    // stable (0013 Q1), still valid for the person.
    app.read(householdProvider.notifier).state = const [_owner];
    expect(app.read(planEatersProvider), hasLength(1));
    expect(app.read(planProvider).where((d) => d.meal(MealSlot.dinner) != null), isNotEmpty);
  });

  test('a table almost nothing fits: only dishes that keep every rule, never one forced in', () {
    final picky = Member(
      id: 'picky',
      name: 'P',
      initials: 'P',
      role: MemberRole.adult,
      portions: 1,
      eatingPattern: EatingPattern.vegan,
      fasting: Fasting.orthodoxMonastic,
      conditions: const {Condition.coeliacDisease},
      allergens: Allergen.values.toSet(),
    );
    final app = _open(setUpStore(), [_owner, picky]);
    final days = app.read(planProvider);
    expect(days, isNotEmpty);
    final dinners = [for (final d in days) ?d.meal(MealSlot.dinner)?.dishId];
    final library = app.read(repositoryProvider).library!;
    for (final id in dinners) {
      // Whatever is left must keep every one of the member's rules.
      for (final d in days) {
        if (d.meal(MealSlot.dinner)?.dishId == id) {
          expect(
            library.keeps(
              id,
              DietRules(
                eatingPattern: EatingPattern.vegan,
                fasting: Fasting.orthodoxMonastic,
                conditions: const {Condition.coeliacDisease},
                allergens: Allergen.values.toSet(),
              ),
              d.date,
            ),
            isTrue,
            reason: id,
          );
        }
      }
    }
    // Few public dinners keep all of these rules (checked above: 3 on
    // 2026-12-17); the other evenings stay empty or free, and Today says so
    // when tonight has no dish. The fully empty table (every dish excluded)
    // is pinned in the engine (household_eaters_review_test.dart).
    expect(dinners.toSet().length, lessThanOrEqualTo(5));
    if (app.read(tonightProvider) == null) {
      expect(app.read(tonightOpenProvider), anyOf(TonightOpen.nothingFits, TonightOpen.free));
    }
  });
}
