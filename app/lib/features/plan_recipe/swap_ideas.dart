// Swap ideas from mockup A (DCLogic `pool` and `notes`): the dishes offered
// for each kind of meal, and the one-line reason shown under each idea.
// Demo content until the planner ranks real recipes (0013 Q14).
import 'package:engine/engine.dart';

const _breakfasts = ['ovaz', 'omleta', 'zacusca', 'papanasi'];
const _mains = ['pastrav', 'pui', 'supa', 'vinete', 'fasole', 'ciorba', 'sarmale'];

/// The dishes that can take a [slot].
List<String> swapPool(MealSlot slot) => slot == MealSlot.breakfast ? _breakfasts : _mains;

/// Why a dish fits the week, by dish id.
const swapReasons = {
  'ovaz': 'Uses the yogurt you have',
  'omleta': 'Eggs already on the list',
  'zacusca': 'Jar at home, no cooking',
  'papanasi': 'A treat, Sunday is fine',
  'pastrav': 'Fish counter, 30 min',
  'pui': 'Rice at home',
  'supa': 'Cheapest this week',
  'vinete': 'Light, keeps 3 days',
  'fasole': 'Beans at home',
  'ciorba': 'Pot for 3 days',
  'sarmale': 'Weekend cook',
};
