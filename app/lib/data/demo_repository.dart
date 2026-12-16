// The demo repository: mockup A's content as engine models, so every
// screen shows the same household, plan, recipes and shopping list as the
// accepted design. This is seed content: it is never stored and never
// changed by the person. What the person enters lives in records
// (data/storage/records.dart), on top of this seed.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'demo_dishes.dart';
import 'demo_shopping.dart';

/// State: Riverpod. One choice for the whole app because providers are
/// compile-time safe, need no BuildContext (go_router redirects and tests
/// can read them), and tests swap any of them with `overrides`. No code
/// generation, so four feature agents can work in parallel without a
/// build_runner step.
final repositoryProvider = Provider<DemoRepository>((ref) => DemoRepository());

class DemoRepository {
  Map<String, Dish> get dishes => demoDishes;

  Map<String, Recipe> get recipes => demoRecipes;

  Dish dish(String id) => demoDishes[id] ?? (throw ArgumentError.value(id, 'id', 'No such dish'));

  /// The date the weekly rotation starts on (Wednesday 16 December 2026,
  /// the mockup's day), so every date keeps the same dishes from one day to
  /// the next.
  final DateTime rotationStart = DateTime.utc(2026, 12, 16);

  /// A new plan runs 7 days from today.
  final int planLength = 7;

  /// Default meal times.
  static const mealTimes = {MealSlot.breakfast: '08:00', MealSlot.lunch: '13:00', MealSlot.dinner: '19:00'};

  /// The weekly rotation the plan is filled from, one entry per day from the
  /// start (prototype `ROT`).
  final List<Map<MealSlot, String>> planRotation = const [
    {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'supa', MealSlot.dinner: 'fasole'},
    {MealSlot.breakfast: 'omleta', MealSlot.lunch: 'fasole', MealSlot.dinner: 'pastrav'},
    {MealSlot.breakfast: 'zacusca', MealSlot.lunch: 'vinete', MealSlot.dinner: 'pui'},
    {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'pui', MealSlot.dinner: 'ciorba'},
    {MealSlot.breakfast: 'papanasi', MealSlot.lunch: 'ciorba', MealSlot.dinner: 'sarmale'},
    {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'sarmale', MealSlot.dinner: 'supa'},
    {MealSlot.breakfast: 'omleta', MealSlot.lunch: 'supa', MealSlot.dinner: 'pastrav'},
  ];

  /// Bowl sizes for photo logging. Factors are provisional (portions.dart).
  final List<Portion> bowls = const [
    Portion(id: 'small', volumeMl: 250, factor: 0.7),
    Portion(id: 'usual', volumeMl: 400, factor: 1),
    Portion(id: 'large', volumeMl: 550, factor: 1.3),
  ];

  List<ShoppingLine> get shoppingLines => demoShoppingLines;

  /// The household (0014): the owner, an adult with an account, and a
  /// 12-year-old with an eater card.
  final List<Member> members = const [
    Member(id: 'you', name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1.5),
    Member(id: 'ana', name: 'Ana', initials: 'A', role: MemberRole.adult, portions: 1, seesPlan: true),
    Member(
      id: 'mihai',
      name: 'Mihai',
      initials: 'M',
      role: MemberRole.eaterCard,
      portions: 0.5,
      age: 12,
      seesPlan: true,
    ),
  ];
}
