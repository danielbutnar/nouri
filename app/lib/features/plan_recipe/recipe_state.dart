// Servings and cooking progress for an open recipe. Both reset when the
// recipe is closed (autoDispose), as in the mockup.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../chat_me/household_state.dart';
import '../chat_me/me_state.dart';
import 'plan_portions.dart';
import 'plan_state.dart';

/// The recipe as written, by dish id. A catalogue recipe's steps are in the
/// app's language (Romanian or English).
final recipeProvider = Provider.family<Recipe, String>((ref, dishId) {
  final repository = ref.watch(repositoryProvider);
  final library = repository.library;
  if (library != null && library.recipes.containsKey(dishId)) {
    final romanian = ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;
    return library.recipe(dishId, romanian: romanian);
  }
  return repository.recipes[dishId] ?? (throw ArgumentError.value(dishId, 'dishId', 'No such recipe'));
});

/// Whether Nouri has a recipe for [dishId] (a link or a stored id can name
/// one that has left the catalogue).
final hasRecipeProvider = Provider.family<bool, String>(
  (ref, dishId) => ref.watch(repositoryProvider).recipes.containsKey(dishId),
);

/// Servings chosen for a recipe; starts at the household pot, or, for a
/// dish on the plan, at the pot of the portions the plan chose for each
/// eater (engine `mealPotQuarters`, rounded up to whole servings).
final servingsProvider = NotifierProvider.autoDispose.family<ServingsController, int, String>(ServingsController.new);

class ServingsController extends Notifier<int> {
  ServingsController(this.dishId);

  final String dishId;

  @override
  int build() {
    final meal = ref.read(plannedMealProvider(dishId));
    if (meal == null) return servingsForPot(ref.read(householdProvider));
    return servingsForQuarters(mealPotQuarters(meal, ref.read(planEatersProvider)));
  }

  void less() => state = stepServings(state, -1);

  void more() => state = stepServings(state, 1);
}

/// The recipe scaled to the chosen servings.
final scaledRecipeProvider = Provider.autoDispose.family<Recipe, String>(
  (ref, dishId) => scaleRecipe(ref.watch(recipeProvider(dishId)), ref.watch(servingsProvider(dishId)).toDouble()),
);

@immutable
class CookState {
  const CookState({this.step = 0, this.timerLeft});

  /// The current step, from 0.
  final int step;

  /// Time left on the running step timer; null when it is not running.
  final Duration? timerLeft;
}

/// Cooking mode for a recipe: the current step and its timer.
final cookProvider = NotifierProvider.autoDispose.family<CookController, CookState, String>(CookController.new);

class CookController extends Notifier<CookState> {
  CookController(this.dishId);

  final String dishId;
  Timer? _ticker;

  List<RecipeStep> get _steps => ref.read(recipeProvider(dishId)).steps;

  @override
  CookState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const CookState();
  }

  void next() => _goTo(state.step + 1);

  void back() => _goTo(state.step - 1);

  void _goTo(int step) {
    _ticker?.cancel();
    state = CookState(step: step.clamp(0, _steps.length - 1));
  }

  /// Starts the step's timer, or stops it when it is running.
  void toggleTimer() {
    _ticker?.cancel();
    if (state.timerLeft != null) {
      state = CookState(step: state.step);
      return;
    }
    final minutes = _steps[state.step].timerMinutes;
    if (minutes <= 0) return;
    state = CookState(
      step: state.step,
      timerLeft: Duration(minutes: minutes),
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final left = state.timerLeft! - const Duration(seconds: 1);
    if (left > Duration.zero) {
      state = CookState(step: state.step, timerLeft: left);
      return;
    }
    _ticker?.cancel();
    state = CookState(step: state.step);
    ref.read(toastProvider.notifier).show('Step ${state.step + 1} timer is done.', bottom: ToastOffset.page);
  }
}
