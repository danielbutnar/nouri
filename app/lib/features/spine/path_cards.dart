// The spine on Today and in Me (phase 10), behind NOURI_SPINE:
// - the observe-first card for the first two weeks (SG-9; 01 S11, B/C);
// - "What Nouri has noticed" at day 7, day 14, then monthly (SG-6; 01 S1,
//   A for behaviour, B for retention);
// - "Pick one step": 2–3 rungs of the ladder once observing is done (SG-12;
//   03 S3, B; 05 S1, 2–3 options), and the active step with this week's
//   goal (SG-10, SG-11; 03 S9, A);
// - "Your path" in Me: where you are now, your step, steps climbed (SG-28;
//   03 S10, S12; 01 S1 mirror, A).
// Every decision is the engine's (packages/engine/lib/src/pathway/); these
// widgets only word it. Offers, never commands; nothing is started without
// a tap (0012 §5).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../onboarding/setup_flow.dart';
import '../chat_me/me_state.dart';
import '../chat_me/widgets/sheets.dart' show showNouriSheet;
import '../reminders/reminders_state.dart';
import '../today_log/day_notes_state.dart';
import '../today_log/widgets/day_parts.dart' show HabitCard;
import '../chat_me/safety_state.dart';
import 'spine_copy.dart';
import 'spine_state.dart';

/// Whether the spine screens show: the compile-time flag, which tests
/// override.
final spineScreensProvider = Provider<bool>((ref) => spineDefine);

/// The spine cards on Today, in order; nothing when the flag is off.
class SpineTodayCards extends ConsumerWidget {
  const SpineTodayCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(spineScreensProvider)) return const SizedBox.shrink();
    final path = ref.watch(pathwayProvider);
    final gates = ref.watch(pathGatesProvider);
    final today = ref.watch(currentDateProvider);
    final stage = path.stage(today, gates);
    final mirror = ref.watch(mirrorProvider);
    final cards = <Widget>[
      if (mirror != null) MirrorCard(mirror: mirror),
      if (stage == PathStage.observing && path.observingSince != null) const ObserveCard(),
      if (stage == PathStage.choosing && !ref.watch(changeElsewhereProvider)) const PickStepCard(),
      if (stage == PathStage.stepping) const ActiveStepCard(),
      if (stage != PathStage.stepping && path.pausedStep != null) const PausedStepCard(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards)
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: card,
          ),
      ],
    );
  }
}

/// "First, Nouri learns how you eat."
class ObserveCard extends ConsumerWidget {
  const ObserveCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quiet = ref.watch(pathGatesProvider.select((g) => g.noRestriction));
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('First, getting to know you'),
          Text(observeLine(quiet: quiet), style: NouriText.body),
        ],
      ),
    );
  }
}

/// "What Nouri has noticed": a few plain lines, then "Looks right" or
/// "Change my answers". Nothing changes until the person answers.
class MirrorCard extends ConsumerWidget {
  const MirrorCard({super.key, required this.mirror});

  final Mirror mirror;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void seen() => ref.read(mirrorSeenProvider.notifier).seen(mirror.observedDay);
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('What Nouri has noticed'),
          for (final line in mirror.lines) Text(noticingLine(line, wordsOnly: mirror.wordsOnly), style: NouriText.body),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              NouriButton(
                label: 'Looks right',
                variant: NouriButtonVariant.secondary,
                size: NouriButtonSize.small,
                onPressed: seen,
              ),
              NouriButton(
                label: 'Change my answers',
                variant: NouriButtonVariant.secondary,
                size: NouriButtonSize.small,
                onPressed: () {
                  seen();
                  context.push(Routes.setup(SetupStep.whereNow, editing: true));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Pick one step": the first 2–3 rungs; the person picks, or not now.
class PickStepCard extends ConsumerWidget {
  const PickStepCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gates = ref.watch(pathGatesProvider);
    final choices = offers(ref.watch(ladderProvider), gates);
    if (choices.isEmpty) return const SizedBox.shrink();
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('One small step'),
          Text('Want to pick one thing to work on? Any of these is a good start.', style: NouriText.body),
          for (final step in choices)
            NouriButton(
              label: stepTitle(step),
              variant: NouriButtonVariant.secondary,
              size: NouriButtonSize.small,
              onPressed: () => startStep(ref, step),
            ),
        ],
      ),
    );
  }
}

/// Starts [step] from a tap. Another active step asks "replace or queue"
/// first (SG-16); a hold or a gate leaves everything as it was.
void startStep(WidgetRef ref, StepCandidate step, {StartMode mode = StartMode.ask}) {
  final outcome = ref
      .read(pathwayProvider)
      .start(step, gates: ref.read(pathGatesProvider), today: ref.read(currentDateProvider), mode: mode);
  if (outcome case Started(:final pathway)) ref.read(pathwayProvider.notifier).set(pathway);
}

/// The active step: its name, this week's goal, its if-then plan, the
/// day's tick, and "Make it easier" (SG-10, SG-14, SG-15). With the spine
/// screens on it takes the habit card's place on Today.
class ActiveStepCard extends ConsumerWidget {
  const ActiveStepCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(pathwayProvider.select((p) => p.active));
    if (active == null) return const SizedBox.shrink();
    // A safety pause (0003 part 2.1) pauses every goal: nothing to tick.
    if (ref.watch(safetyPauseProvider)) {
      return NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x8,
          children: [
            const Eyebrow('Your step'),
            Text(HabitCard.pausedText, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
          ],
        ),
      );
    }
    final gates = ref.watch(pathGatesProvider);
    final today = ref.watch(currentDateProvider);
    final notes = ref.watch(dayNotesProvider);
    final tick = notes.on(today).habit;
    // "Make it easier" is offered after a hard patch (0012 §3: 4 "Not
    // today" in 14 days; 03 Measures: under 40% over 2 weeks), not from
    // day one.
    final ticks = {for (var d = active.startedOn; !d.isAfter(today); d = addDays(d, 1)) d: ?notes.on(d).habit};
    final hardPatch = offersFromTicks(
      ticks: ticks,
      checks: const [],
      startedOn: active.startedOn,
      today: today,
      mayStretch: false,
      mayStart: false,
    ).makeEasier;
    final cue = active.cue;
    final action = active.action;
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('Your step'),
          Text(stepTitle(active.step), style: NouriText.bodyStrong),
          Text(
            goalLine(active.goal, wordsOnly: gates.wordsOnly),
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
          if (cue != null && action != null) Text('When I $cue, I will $action.', style: NouriText.body),
          NouriButton(
            label: cue == null ? 'Make a plan for it' : 'Change the plan',
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.small,
            onPressed: () => context.push(Routes.habit()),
          ),
          Text('Did it happen today?', style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final t in HabitTick.values)
                NouriChoiceChip(
                  label: tickLabels[t]!,
                  selected: tick == t,
                  onTap: () => ref.read(dayNotesProvider.notifier).tickHabit(t),
                ),
            ],
          ),
          if (hardPatch && makeEasierActions(ref.watch(pathwayProvider), gates).length > 1)
            NouriButton(
              label: 'Make it easier',
              variant: NouriButtonVariant.secondary,
              size: NouriButtonSize.small,
              onPressed: () => showNouriSheet(context, const StepEaseSheet()),
            ),
          Text(
            "Habits usually take about two months, sometimes more. A day off doesn't reset anything.",
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// How a day went with the step (the habit card's words).
const tickLabels = {HabitTick.yes: 'Yes', HabitTick.partly: 'Partly', HabitTick.notToday: 'Not today'};

const _easeLabels = {
  EaseAction.keep: 'Keep it as it is',
  EaseAction.smaller: 'Make it a bit smaller',
  EaseAction.pause: 'Put it aside for now',
};

/// "Make it easier": what the merged lapse script allows for the step
/// (0015 D7; 04 S3, S4). Nothing is marked against the person; never
/// "make up for it" with food.
class StepEaseSheet extends ConsumerWidget {
  const StepEaseSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gates = ref.watch(pathGatesProvider);
    final path = ref.watch(pathwayProvider);
    final actions = makeEasierActions(path, gates);
    return NouriSheet(
      title: 'Make it easier?',
      subtitle: gates.lapseScript == LapseScript.nextRegularMeal
          ? 'Whatever happened, the next step is your next regular meal.'
          : 'A hard patch is part of every change. Pick what fits this week.',
      children: [
        for (final a in actions)
          NouriButton(
            label: _easeLabels[a]!,
            variant: a == EaseAction.keep ? NouriButtonVariant.secondary : NouriButtonVariant.primary,
            size: NouriButtonSize.medium,
            expand: true,
            onPressed: () {
              ref.read(pathwayProvider.notifier).set(applyEase(path, a, ref.read(currentDateProvider), gates: gates));
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }
}

/// A step put aside: it can be picked up again when nothing holds it.
class PausedStepCard extends ConsumerWidget {
  const PausedStepCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(pathwayProvider);
    final paused = path.pausedStep;
    if (paused == null || path.active != null) return const SizedBox.shrink();
    final gates = ref.watch(pathGatesProvider);
    final resumed = path.resume(gates, ref.watch(currentDateProvider));
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('Put aside for now'),
          Text(stepTitle(paused.step), style: NouriText.bodyStrong),
          if (resumed.active != null)
            NouriButton(
              label: 'Pick it up again',
              variant: NouriButtonVariant.secondary,
              size: NouriButtonSize.small,
              onPressed: () => ref.read(pathwayProvider.notifier).set(resumed),
            ),
        ],
      ),
    );
  }
}

/// The weekly review on the path (SG-13): how the step went against the
/// person's own start, positive only, then lighter / same / stretch moving
/// the step (or, with no step, the cooking sessions). Reminders are their
/// own choice here, not tied to "lighter".
class SpineReviewCard extends ConsumerStatefulWidget {
  const SpineReviewCard({super.key, required this.review});

  final WeeklyReview review;

  @override
  ConsumerState<SpineReviewCard> createState() => _SpineReviewCardState();
}

class _SpineReviewCardState extends ConsumerState<SpineReviewCard> {
  NextWeek? _next;
  bool _fewerReminders = false;

  @override
  Widget build(BuildContext context) {
    final path = ref.watch(pathwayProvider);
    final gates = ref.watch(pathGatesProvider);
    final today = ref.watch(currentDateProvider);
    final notes = ref.watch(dayNotesProvider);
    final cooking = ref.watch(planHintsProvider).cookingSessionsPerWeek;
    final active = path.active;
    WeekOutcome? week;
    if (active != null) {
      final from = addDays(today, -6).isBefore(active.startedOn) ? active.startedOn : addDays(today, -6);
      final ticks = {for (var d = from; !d.isAfter(today); d = addDays(d, 1)) d: ?notes.on(d).habit};
      week = WeekOutcome(start: from, done: ticks.values.fold(0.0, (sum, t) => sum + tickValue(t)));
    }
    final review = spineReview(review: widget.review, pathway: path, gates: gates, week: week, cookingNow: cooking)!;
    final progress = review.step;
    final reminders = ref.watch(settingsProvider).reminders;
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('Your week · about a minute'),
          if (active != null) Text(stepTitle(active.step), style: NouriText.title),
          // The ticks answer "did it happen?", which a ceiling step does not
          // ask, so a reduction gets no progress line here (phase 8 words its
          // own); and a step needs a full week before "more than before".
          if (progress != null &&
              !progress.goal.atMost &&
              !active!.startedOn.isAfter(addDays(today, -6)) &&
              progress.betterThanBaseline)
            Text('More often than before you started. That is the step working.', style: NouriText.body),
          if (progress != null && !progress.wordsOnly && !progress.goal.atMost)
            Text(
              '${_days(progress.done)} this week.',
              style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
            ),
          Text(
            review.movesCooking ? 'Cooking evenings next week:' : 'Next week:',
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final n in review.options)
                NouriChoiceChip(
                  label: _nextLabels[n]!,
                  selected: _next == n,
                  onTap: () => setState(() => _next = _next == n ? null : n),
                ),
            ],
          ),
          if (reminders > 1)
            NouriCheckChip(
              label: 'Also one reminder fewer',
              checked: _fewerReminders,
              onTap: () => setState(() => _fewerReminders = !_fewerReminders),
            ),
          Row(
            spacing: NouriSpace.x8,
            children: [
              Expanded(
                child: NouriButton(
                  label: 'Not now',
                  variant: NouriButtonVariant.secondary,
                  size: NouriButtonSize.medium,
                  expand: true,
                  onPressed: () => ref.read(dayNotesProvider.notifier).review(),
                ),
              ),
              Expanded(
                child: NouriButton(
                  label: 'Done',
                  size: NouriButtonSize.medium,
                  expand: true,
                  onPressed: () {
                    final next = _next;
                    if (next != null) {
                      ref
                          .read(pathwayProvider.notifier)
                          .set(applyNextWeek(path, next, gates, cookingNow: active == null ? cooking : null));
                    }
                    if (_fewerReminders && reminders > 1) {
                      ref.read(reminderRecordProvider.notifier).setPerDay(reminders - 1);
                    }
                    ref.read(dayNotesProvider.notifier).review(nextWeek: next);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _days(double done) {
    final whole = done == done.roundToDouble();
    final n = whole ? done.round().toString() : done.toStringAsFixed(1);
    return done == 1 ? '1 day' : '$n days';
  }
}

const _nextLabels = {NextWeek.lighter: 'Lighter', NextWeek.same: 'Same', NextWeek.stretch: 'One step more'};

/// "Your path" in Me: where you are now in one line, the current step, the
/// steps climbed, and a way to change the answers.
class YourPathCard extends ConsumerWidget {
  const YourPathCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(spineScreensProvider)) return const SizedBox.shrink();
    final path = ref.watch(pathwayProvider);
    final gates = ref.watch(pathGatesProvider);
    final climbed = path.history.where((r) => r.end == StepEnd.climbed).length;
    final answered = ref.watch(baselineAnswersProvider) != null;
    final card = NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('Your path'),
          Text(switch (path.stage(ref.watch(currentDateProvider), gates)) {
            PathStage.observing => 'Nouri is still getting to know how you eat.',
            PathStage.choosing when ref.watch(changeElsewhereProvider) =>
              'Your cutting-down goal is your one step for now.',
            PathStage.choosing => 'Ready when you are to pick one small step.',
            PathStage.stepping => 'Now: ${stepTitle(path.active!.step)}.',
            PathStage.held => 'New steps wait for now. Nothing to do.',
          }, style: NouriText.body),
          if (climbed > 0)
            Text(
              gates.wordsOnly ? 'Steps you have made your own are kept here.' : 'Steps made your own: $climbed.',
              style: NouriText.caption.copyWith(color: NouriColors.textMuted),
            ),
          NouriButton(
            label: answered ? 'Change where you are now' : 'Tell Nouri where you are now',
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.small,
            onPressed: () => context.push(Routes.setup(SetupStep.whereNow, editing: true)),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
      child: card,
    );
  }
}
