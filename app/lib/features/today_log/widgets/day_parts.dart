// Today's behaviour parts (docs/audits/behaviour-v2.md): the rest-day
// notice with "How did today go?", the current habit, the weekly review
// and the "More than planned?" sheet. Copy follows 0012 §5: offers, not
// commands; no "should", "missed" or "failed"; never kcal or "make up for
// it".
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../data/current_date.dart';
import '../../../design/design.dart';
import '../../../router.dart';
import '../../chat_me/me_state.dart';
import '../../chat_me/safety_state.dart';
import '../../habits/habit_state.dart';
import '../../reminders/reminders_state.dart';
import '../day_notes_state.dart';

const _ratingLabels = {DayRating.good: 'Good', DayRating.ok: 'OK', DayRating.hard: 'Hard'};

/// "Not today" chosen: the day is a rest day (01 S8), with Undo and an
/// optional one-tap rating, then optional reasons (02 S10). A hard day
/// gets no food advice, only kindness.
class RestDayNotice extends ConsumerWidget {
  const RestDayNotice({super.key, required this.onUndo});

  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final today = ref.watch(dayNotesProvider.select((n) => n.on(date)));
    final notes = ref.read(dayNotesProvider.notifier);
    final style = NouriText.caption.copyWith(height: 1.4, color: NouriColors.oliveDeep);
    return Container(
      padding: const EdgeInsets.fromLTRB(NouriSpace.x16, NouriSpace.x8, NouriSpace.x8, NouriSpace.x12),
      decoration: BoxDecoration(color: NouriColors.oliveTint, borderRadius: BorderRadius.circular(NouriRadius.medium)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          Row(
            spacing: NouriSpace.x12,
            children: [
              Expanded(
                child: Text('A rest day. It counts as a complete day; no prompts until tomorrow.', style: style),
              ),
              _UndoButton(onUndo: onUndo),
            ],
          ),
          Text('How did today go? Only if you like.', style: style),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final rating in DayRating.values)
                NouriChoiceChip(
                  label: _ratingLabels[rating]!,
                  selected: today.rating == rating,
                  onTap: () => notes.rate(rating),
                ),
            ],
          ),
          if (today.rating != null) ...[
            if (today.rating == DayRating.hard)
              Text('Thanks for telling Nouri. Hard days happen; there is nothing to do today.', style: style),
            Text('Anything behind it?', style: style),
            Wrap(
              spacing: NouriSpace.x8,
              runSpacing: NouriSpace.x8,
              children: [
                for (final reason in dayReasons)
                  NouriCheckChip(
                    label: reason,
                    checked: today.reasons.contains(reason),
                    onTap: () => notes.toggleReason(reason),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _UndoButton extends StatelessWidget {
  const _UndoButton({required this.onUndo});

  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: NouriSize.touch,
    child: NouriTap(
      onTap: onUndo,
      color: NouriColors.surface,
      borderRadius: BorderRadius.circular(NouriRadius.small),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
        child: Center(
          widthFactor: 1,
          child: Text('Undo', style: NouriText.label.copyWith(color: NouriColors.oliveDeep)),
        ),
      ),
    ),
  );
}

/// The date today's notes belong to.
final todayDateProvider = Provider<DateTime>((ref) => ref.watch(currentDateProvider));

const _tickLabels = {HabitTick.yes: 'Yes', HabitTick.partly: 'Partly', HabitTick.notToday: 'Not today'};

/// The current habit on Today: the plan in the person's words and a tick
/// with no reason asked. With no plan, an offer to make one. While a safety
/// pause is on, goals are paused like reminders (0003 part 2.1: "pause all
/// goals"), so the card asks nothing and offers nothing.
class HabitCard extends ConsumerWidget {
  const HabitCard({super.key});

  /// What the card says while a safety pause is on.
  static const pausedText = 'Your plan is paused for now, after what you told Nouri. Nothing to tick today.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(safetyPauseProvider)) {
      return NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x8,
          children: [
            const Eyebrow('Your plan'),
            Text(pausedText, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
          ],
        ),
      );
    }
    final habit = ref.watch(habitProvider);
    if (habit == null) {
      return NouriDashedCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x8,
          children: [
            const Eyebrow('One small step'),
            Text('Pick one thing to do at a moment that already happens every day.', style: NouriText.bodyStrong),
            NouriButton(
              label: 'Make a plan',
              variant: NouriButtonVariant.secondary,
              size: NouriButtonSize.small,
              onPressed: () => context.push(Routes.habit()),
            ),
          ],
        ),
      );
    }
    final date = ref.watch(todayDateProvider);
    final tick = ref.watch(dayNotesProvider.select((n) => n.on(date).habit));
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          Row(
            children: [
              const Expanded(child: Eyebrow('Your plan')),
              SizedBox(
                height: NouriSize.touch,
                child: NouriTap(
                  onTap: () => context.push(Routes.habit()),
                  child: Center(
                    widthFactor: 1,
                    child: Text('Change', style: NouriText.label.copyWith(color: NouriColors.paprikaText)),
                  ),
                ),
              ),
            ],
          ),
          Text(habit.sentence, style: NouriText.bodyStrong),
          Text('Did it happen today?', style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final t in HabitTick.values)
                NouriChoiceChip(
                  label: _tickLabels[t]!,
                  selected: tick == t,
                  onTap: () => ref.read(dayNotesProvider.notifier).tickHabit(t),
                ),
            ],
          ),
          Text(
            "Habits usually take about two months, sometimes more. Missing a day doesn't reset anything.",
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
        ],
      ),
    );
  }
}

const _nextWeekLabels = {NextWeek.lighter: 'Lighter', NextWeek.same: 'Same', NextWeek.stretch: 'Stretch'};

/// The weekly review (0012 §4), about a minute: the week in one line, one
/// question about the easiest day, and how next week should feel.
class WeeklyReviewCard extends ConsumerStatefulWidget {
  const WeeklyReviewCard({super.key, required this.review});

  final WeeklyReview review;

  @override
  ConsumerState<WeeklyReviewCard> createState() => _WeeklyReviewCardState();
}

class _WeeklyReviewCardState extends ConsumerState<WeeklyReviewCard> {
  final _easier = TextEditingController();
  NextWeek? _next;

  @override
  void dispose() {
    _easier.dispose();
    super.dispose();
  }

  void _done() {
    final next = _next;
    ref.read(dayNotesProvider.notifier).review(nextWeek: next, easier: _easier.text);
    final toast = ref.read(toastProvider.notifier);
    switch (next) {
      // Lighter never goes below one a day: contact gets lighter, never
      // stops (research/behaviour/README "big picture" point 10: extended
      // care, 05 [30], A for human-delivered, C for an app; gradual
      // reduction, 05 [25]). The change stays
      // until the person changes it, and the toast says so (audit
      // pre-pass BC-5: it said "a lighter week" but never came back).
      case NextWeek.lighter:
        final reminders = ref.read(settingsProvider).reminders;
        if (reminders > 1) ref.read(reminderRecordProvider.notifier).setPerDay(reminders - 1);
        toast.show(switch (reminders) {
          > 1 => 'Lighter: one reminder fewer from now on. Change it in Me.',
          1 => 'Already the lightest: one reminder a day. Change it in Me.',
          _ => 'Lighter. Nothing more to do.',
        }, bottom: ToastOffset.today);
      case NextWeek.stretch:
        context.push(Routes.habit());
      case NextWeek.same:
      case null:
        toast.show('Saved. Same again next week.', bottom: ToastOffset.today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final review = widget.review;
    final best = review.bestDay;
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('Your week · about a minute'),
          Text(
            [
              '${review.counted} of 7 days counted',
              if (review.rest > 0) '${review.rest} rest ${review.rest == 1 ? 'day' : 'days'}',
            ].join(', '),
            style: NouriText.title,
          ),
          if (best != null) ...[
            Text(
              'What made ${weekdayName(best)} easier?',
              style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
            ),
            TextField(
              controller: _easier,
              style: NouriText.body,
              decoration: InputDecoration(
                hintText: 'In your words, if you like',
                filled: true,
                fillColor: NouriColors.paperRaised,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NouriRadius.small),
                  borderSide: const BorderSide(color: NouriColors.outline),
                ),
              ),
            ),
          ],
          Text('Next week:', style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final n in NextWeek.values)
                NouriChoiceChip(
                  label: _nextWeekLabels[n]!,
                  selected: _next == n,
                  onTap: () => setState(() => _next = _next == n ? null : n),
                ),
            ],
          ),
          Text(switch (_next) {
            NextWeek.lighter => 'Lighter: one reminder fewer from now on, never below one a day.',
            NextWeek.stretch => 'Stretch: one small step more, in your plan.',
            _ => 'Same: nothing changes.',
          }, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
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
                child: NouriButton(label: 'Done', size: NouriButtonSize.medium, expand: true, onPressed: _done),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "More than planned?" (research/behaviour/04 S3): normalise, a
/// situation instead of blame, one next step, never compensation. Nothing
/// here is stored; the person starts it, never Nouri (gaps S2).
class LapseSheet extends ConsumerStatefulWidget {
  const LapseSheet({super.key});

  @override
  ConsumerState<LapseSheet> createState() => _LapseSheetState();
}

/// A situation as the start of an if-then plan ("When I feel tired, ...").
const _situationCues = {
  'tired': 'feel tired',
  'stressed': 'feel stressed',
  'with friends': 'am out with friends',
  'celebration': 'am at a celebration',
  'bored': 'feel bored',
};

class _LapseSheetState extends ConsumerState<LapseSheet> {
  String? _situation;

  void _close(String message) {
    final toast = ref.read(toastProvider.notifier);
    Navigator.of(context).pop();
    toast.show(message, bottom: ToastOffset.today);
  }

  @override
  Widget build(BuildContext context) {
    return NouriSheet(
      title: 'More than planned?',
      subtitle: 'Thanks for logging it. Slips are part of every change; what matters is the next meal.',
      children: [
        const Eyebrow('What was going on? Only if you like'),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final s in lapseSituations)
              NouriChoiceChip(
                label: s,
                selected: _situation == s,
                onTap: () => setState(() => _situation = _situation == s ? null : s),
              ),
          ],
        ),
        const Eyebrow('One next step'),
        NouriButton(
          label: 'Log my next meal as usual',
          expand: true,
          onPressed: () => _close('Fine. The next meal is a fresh start.'),
        ),
        NouriButton(
          label: 'Add this moment to my plan',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () {
            final router = GoRouter.of(context);
            final situation = _situation;
            Navigator.of(context).pop();
            router.push(Routes.habit(cue: _situationCues[situation])).ignore();
          },
        ),
        NouriButton(
          label: 'Nothing now',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () => _close('OK. Nothing else to do.'),
        ),
      ],
    );
  }
}

/// Today after a few quiet days: a warm welcome and an easier week on
/// offer, never the empty days (0012 §3; research/behaviour/01 S5).
class WelcomeBackCard extends ConsumerWidget {
  const WelcomeBackCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.read(dayNotesProvider.notifier);
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          Text('Welcome back.', style: NouriText.title),
          Text(
            'Want to keep it really light for now? Just dinners: at most one check-in, at dinner, until '
            'you change it in Me.',
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
          Row(
            spacing: NouriSpace.x8,
            children: [
              Expanded(
                child: NouriButton(
                  label: 'Just dinners',
                  size: NouriButtonSize.medium,
                  expand: true,
                  onPressed: () {
                    final reminders = ref.read(settingsProvider).reminders;
                    if (reminders > 1) ref.read(reminderRecordProvider.notifier).setPerDay(1);
                    notes.welcomed();
                    ref
                        .read(toastProvider.notifier)
                        .show('Kept light: just dinners, until you change it in Me.', bottom: ToastOffset.today);
                  },
                ),
              ),
              Expanded(
                child: NouriButton(
                  label: 'As before',
                  variant: NouriButtonVariant.secondary,
                  size: NouriButtonSize.medium,
                  expand: true,
                  onPressed: notes.welcomed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
