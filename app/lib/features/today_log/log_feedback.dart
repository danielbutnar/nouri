// The one personal line after a log (0012 research line 3: every log gives
// something back; research/behaviour/01 S1, tailored feedback, grade A for
// behaviour). The engine picks the observation (behaviour.dart); this file
// words it and shows it with the "Added" toast. Positive or neutral, never
// a deficit or kcal; nothing extra when no rule fires.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../food_prefs/food_prefs_state.dart';
import '../reminders/reminders_state.dart';
import 'day_notes_state.dart';
import 'today_log_state.dart';

/// The words for [observation], or null.
String? observationLine(LogObservation? observation) => switch (observation) {
  null => null,
  WelcomeBack() => 'Welcome back. One log is all it takes.',
  DayCounted(countedThisWeek: 1) => 'Second meal today, so today counts.',
  DayCounted(:final countedThisWeek) => 'Second meal today, so today counts: $countedThisWeek days this week.',
  GroupDays(:final group, :final days) => 'That makes $days days with ${groupWord(group)} this week.',
};

/// "pulses", "fish".
String groupWord(String group) => switch (group) {
  'legumes' => 'pulses',
  'fish-seafood' => 'fish',
  _ => group,
};

/// Logs with feedback. Widgets and notifiers reach it through
/// [logFeedbackProvider].
class LogFeedback {
  LogFeedback(this._ref);

  final Ref _ref;

  /// The [observedGroups] in [dishId]'s recipe, if it has one.
  Set<String> dishGroups(String dishId) {
    final recipe = _ref.read(repositoryProvider).recipes[dishId];
    return recipe == null ? const {} : observedGroupsIn(recipe.foods, _ref.read(foodTaxonomyProvider));
  }

  /// Runs [log] (a change to today's log), then shows [added] with the
  /// observation the engine picks for it. [groups]: the observed food
  /// groups in what was logged. With [show] false nothing is shown: the
  /// caller shows the returned observation line itself, later.
  String? log({
    required void Function() log,
    required String added,
    Set<String> groups = const {},
    double bottom = ToastOffset.today,
    bool show = true,
  }) {
    final ref = _ref;
    final before = eatingOccasions(ref.read(todayProvider));
    final history = ref.read(reminderRecordProvider).state.occasions;
    final groupsByDay = ref.read(dayNotesProvider).groups;
    log();
    final after = eatingOccasions(ref.read(todayProvider));
    ref.read(dayNotesProvider.notifier).noteGroups(groups);
    final line = observationLine(
      logObservation(
        today: ref.read(currentDateProvider),
        occasionsBefore: before,
        occasionsAfter: after,
        occasions: history,
        groupsByDay: groupsByDay,
        loggedGroups: groups,
        gated: ref.read(completenessGateProvider),
      ),
    );
    if (show) ref.read(toastProvider.notifier).show(line == null ? added : '$added. $line', bottom: bottom);
    return line;
  }
}

final logFeedbackProvider = Provider<LogFeedback>(LogFeedback.new);
