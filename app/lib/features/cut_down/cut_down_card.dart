// The cutting-down goal on Today, only while a goal (or a kept maintenance)
// exists (research/behaviour/habits.md, "H" below; docs/phases/phase-8-
// habits-design.md "Screens").
//
// - A counter and a weekly comparison against the person's own goal (H S1;
//   B, adjacent). Occasion counts show in numbers-off mode too; mg, grams,
//   kcal, money and percentages do not (H "Progress feedback"). Under the
//   add-and-swap form no count is shown or kept (H "Who gets what").
// - "Days at or under your goal this month" never resets; no streaks, no
//   red marks (H S1; 0012 row 6).
// - Offers come from the engine and the person decides: the next step, an
//   easier step, reached and maintenance (H S2, S9). Nouri never changes a
//   goal by itself.
// - "Had more than planned" opens only on a tap (gaps S2).
// - Caffeine: this week's plan, hold or go back one step, the withdrawal
//   check-in on days 1–2 after a step and from "Something feels wrong"
//   (H "Withdrawal-aware messages"; red flags first, headache_check_in.dart).
// - A logged low on insulin or a sulfonylurea holds the step and repeats
//   the diabetes-team line (H "Cutting sweet drinks on insulin").
// - Celebration days only where a week is compared: not without counts and
//   not under the pregnancy fixed limit (H "Lapses"; 04 S4).
// - Maintenance follows the gate as it is now: where counts are not allowed
//   any more, nothing is counted, asked or restarted (H "Who gets what",
//   S9). Every number and window comes from the engine.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/widgets/sheets.dart';
import '../onboarding/profile_state.dart';
import '../onboarding/setup_flow.dart';
import '../today_log/today_log_state.dart';
import 'cut_down_copy.dart';
import 'cut_down_state.dart';
import 'headache_check_in.dart';
import 'lapse_sheet.dart';
import 'medicine_question.dart';

class CutDownCard extends ConsumerWidget {
  const CutDownCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(cutDownProvider);
    final goal = record.goal;
    // A kind this build does not show is kept, not shown.
    if (!ref.watch(hasCutDownGoalProvider)) return const SizedBox.shrink();
    if (goal == null) {
      final kept = record.maintenance;
      if (kept == null || kept.mode == MaintenanceMode.stopTracking) return const SizedBox.shrink();
      return _MaintenanceCard(maintenance: kept);
    }
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          _Header(title: kindName(goal.kind)),
          if (goal.kind == CutDownKind.caffeine) _CaffeineBody(goal: goal) else _CountBody(goal: goal),
          if (goal.swap case final swap?) _Caption(swapLine(swap)),
          // A food-distance idea chosen before the gate ruled distance out
          // is no longer shown (H "Who gets what"; 0003 part 4).
          if (goal.environment case final idea? when idea != sweetsDistanceIdea || _distanceAllowed(ref, goal.kind))
            _Caption(environmentLine(idea)),
          _CelebrationChip(kind: goal.kind),
        ],
      ),
    );
  }
}

/// Whether a food-distance step fits [kind] now (the engine's `noDistance`,
/// and never in the add-and-swap form).
bool _distanceAllowed(WidgetRef ref, CutDownKind kind) {
  final access = ref.watch(cutDownAccessProvider(kind));
  return !access.has(CutDownFlag.noDistance) && access.form != CutDownForm.addAndSwap;
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Expanded(child: Eyebrow(cardEyebrow)),
          _Link(changeLabel, onTap: () => context.push(Routes.cutDown)),
        ],
      ),
      Text(title, style: NouriText.bodyStrong),
    ],
  );
}

/// Sweets, sweet drinks and fast food.
class _CountBody extends ConsumerStatefulWidget {
  const _CountBody({required this.goal});

  final CutDownGoal goal;

  @override
  ConsumerState<_CountBody> createState() => _CountBodyState();
}

class _CountBodyState extends ConsumerState<_CountBody> {
  /// The cue chips show after a tap on "Add one", for that tap.
  var _tagging = false;

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final kind = goal.kind;
    final record = ref.watch(cutDownProvider);
    final access = ref.watch(cutDownAccessProvider(kind));
    final today = ref.watch(currentDateProvider);
    final controller = ref.read(cutDownProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    final lapse = _Link(moreThanPlannedLabel, onTap: () => showNouriSheet(context, CutDownLapseSheet(kind: kind)));
    if (access.form == CutDownForm.paused) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [for (final line in pauseLines(access.pauseReasons)) NouriNote(text: line)],
      );
    }
    if (!access.counts) return Align(alignment: Alignment.centerLeft, child: lapse);
    final p = countProgress(goal: goal, record: record, access: access, today: today);
    final latest = record.events.lastWhere(
      (e) => e.date == today,
      orElse: () => CountedEvent(date: today, minute: 0, count: 0),
    );
    final anchor =
        kind.isSugar &&
        regularEatingAnchorFirst(
          sweetMoments: [
            for (final e in record.events)
              if (e.date == today && !e.treatingLow) DateTime(today.year, today.month, today.day, 0, e.minute),
          ],
          eatingTimes: _eatingTimes(ref.watch(todayProvider), today),
        );
    final next = p.weeklyGoal == null || goal.end == null
        ? null
        : nextWeeklyTarget(current: p.weeklyGoal!, usualPerWeek: goal.usualPerWeek ?? p.weeklyGoal!, end: goal.end!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Row(
          children: [
            Expanded(child: Text(countToday(p.today), style: NouriText.title)),
            NouriStepper(
              value: '${p.today}',
              decrementLabel: takeOneBackLabel,
              incrementLabel: addOneLabel,
              onDecrement: p.today > 0 ? () => controller.count(-1) : null,
              onIncrement: () {
                controller.count(1);
                setState(() => _tagging = true);
              },
            ),
          ],
        ),
        if (_tagging && latest.count > 0) ...[
          const Eyebrow(cueChipsEyebrow),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final chip in CueChip.values)
                NouriChoiceChip(
                  label: cueChipLabel(chip),
                  selected: latest.cues.contains(chip),
                  onTap: () {
                    final cues = {...latest.cues};
                    cues.contains(chip) ? cues.remove(chip) : cues.add(chip);
                    controller.tagLatest(cues: cues);
                  },
                ),
              NouriCheckChip(
                label: lostControlChip,
                checked: latest.lostControl,
                onTap: () => controller.tagLatest(lostControl: !latest.lostControl),
              ),
              if (access.notes.contains(CutDownNote.treatLowNeverCounts))
                NouriCheckChip(
                  label: treatingLowChip,
                  checked: latest.treatingLow,
                  onTap: () => controller.tagLatest(treatingLow: !latest.treatingLow),
                ),
            ],
          ),
        ],
        _Caption(p.special ? specialWeekLine : countWeek(p.thisWeek, p.weeklyGoal, kind)),
        if (p.daysAtOrUnder case final days?) _Caption(daysAtOrUnderLine(days)),
        if (goal.fastFoodStep case final step?) _Caption(fastFoodStepLine(step)),
        if (p.insight case final insight?) _Caption(insightLine(insight, kind)),
        if (anchor) ...[
          const NouriNote(text: anchorLine),
          _Link(anchorPlanLabel, onTap: () => context.push(Routes.habit(cue: anchorCue))),
        ],
        if (p.lowSinceStep) ...[const NouriNote(text: tellTeamLine), const _Caption(holdForNowLine)],
        if (p.overPrecision) ...[
          const NouriNote(text: overPrecisionLine),
          _Link(rescreenLabel, onTap: () => context.push(Routes.setup(SetupStep.eatingQuestions, editing: true))),
        ],
        if (p.reached)
          _Reached(line: reachedLine(kind, p.weeklyGoal), kind: kind)
        else if (p.betterOrder)
          _Offer(
            line: betterOrderLine,
            yes: tryItLabel,
            no: keepGoingLabel,
            onYes: () {
              controller.betterOrder();
              toast.show(nextToast, bottom: ToastOffset.today);
            },
            onNo: controller.hold,
          )
        else if (p.advance) ...[
          // On insulin or a sulfonylurea the diabetes-team line comes before
          // any cut of a sweet drink a day or more from the usual, at every
          // step, not only the first (H "Cutting sweet drinks on insulin").
          if (next != null &&
              kind != CutDownKind.fastFood &&
              access.notes.contains(CutDownNote.tellTeamBeforeCut) &&
              tellTeamBeforeCut(usualPerWeek: goal.usualPerWeek ?? p.weeklyGoal!, toWeekly: next))
            const NouriNote(text: tellTeamLine),
          _Offer(
            line: kind == CutDownKind.fastFood || next == null ? advanceFastFoodLine : advanceLine(next),
            yes: nextStepLabel,
            no: notYetLabel,
            onYes: () {
              controller.nextStep();
              toast.show(nextToast, bottom: ToastOffset.today);
            },
            onNo: controller.hold,
          ),
        ] else if (p.ease)
          _Offer(
            line: easeLine,
            yes: easeLabel,
            no: keepLabel,
            onYes: () {
              final eased = controller.goBackOneStep();
              toast.show(eased ? backToast : heldToast, bottom: ToastOffset.today);
            },
            onNo: controller.hold,
          ),
        Align(alignment: Alignment.centerLeft, child: lapse),
      ],
    );
  }
}

/// Today's eating times from the log ("08:10"), for the anchor.
List<DateTime> _eatingTimes(TodayState day, DateTime date) => [
  for (final time in [?day.breakfast?.time, ?day.lunch?.time, ?day.dinner?.time, for (final i in day.extras) i.time])
    if (_minuteOf(time) case final minute?) DateTime(date.year, date.month, date.day, 0, minute),
];

int? _minuteOf(String time) {
  final parts = time.split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  return h == null || m == null ? null : h * 60 + m;
}

/// Caffeine.
class _CaffeineBody extends ConsumerWidget {
  const _CaffeineBody({required this.goal});

  final CutDownGoal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(cutDownProvider);
    final access = ref.watch(cutDownAccessProvider(CutDownKind.caffeine));
    final today = ref.watch(currentDateProvider);
    final mgShown = ref.watch(cutDownNumbersProvider(CutDownKind.caffeine));
    final controller = ref.read(cutDownProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    final p = caffeineProgress(goal: goal, record: record, access: access, today: today);
    final day = dayCaffeine(p.todayDrinks);
    final cups = p.todayDrinks.where((d) => d.caffeinated).length;
    final limit = p.limit;
    // Adult by age, never by the limit's reason: a pregnant adult's limit
    // is the pregnancy one, and she gets the adult energy-drink lines.
    final age = ref.watch(gatesProvider).age;
    final adult = age != null && age >= adultAge;
    final atOnce = adult && mgShown ? energyDrinksAtOnceMg(p.todayDrinks) : null;
    final minorEnergy = !adult && p.todayDrinks.any((d) => d.drink == CaffeineDrink.energyDrink);
    final tappable = <DrinkAt>[];
    for (final d in [...p.plan, ...goal.baseline]) {
      if (!tappable.any((t) => t.drink == d.drink && t.brew == d.brew && t.size == d.size)) tappable.add(d);
    }
    final minute = minuteOfDay(ref.read(clockProvider)());
    void checkIn() => showNouriSheet(context, const HeadacheCheckIn());
    if (access.form == CutDownForm.waitsForDoctor) {
      // A goal restarted from maintenance asks the medicine question again
      // here (answers are forgotten when a caffeine goal ends).
      if (access.asksMedicineQuestion) return const CaffeineMedicineQuestion();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const NouriNote(text: doctorLine),
          _Link(doctorKnowsLabel, onTap: controller.setDoctorKnows),
        ],
      );
    }
    // Phase 6's safety pause (or any caffeine pause): the step holds, no
    // advice to reverse it, and the check-in stays open: red flags are never
    // paused.
    if (access.form == CutDownForm.paused) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          for (final line in pauseLines(access.pauseReasons)) NouriNote(text: line),
          if (p.checkInDue != null) ...[const NouriNote(text: checkInDueLine), _Link(checkInLabel, onTap: checkIn)],
          Align(
            alignment: Alignment.centerLeft,
            child: _Link(somethingWrongLabel, onTap: checkIn),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        if (p.todayDrinks.isEmpty)
          const _Caption(tapHintLine)
        else
          Text(
            caffeineToday(mg: day.mg, atLeast: day.atLeast, cups: cups, mgShown: mgShown),
            style: NouriText.title,
          ),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final d in tappable)
              _DrinkPill(
                drink: d,
                onTap: () => controller.tapDrink(
                  DrinkAt(d.drink, minute: minute, size: d.size, brew: d.brew, volumeMl: d.volumeMl),
                ),
              ),
          ],
        ),
        if (p.todayDrinks.isNotEmpty) _Link(takeOneBackLabel, onTap: controller.untapDrink),
        if (atOnce case final mg? when overSingleDose(mg)) NouriNote(text: atOnceLine(mg)),
        if (minorEnergy) const NouriNote(text: minorEnergyDrinkLine),
        if (limit != null && limit.reason != CaffeineLimitReason.adult) ...[
          _Caption(
            limitLine(
              limit,
              mgShown: mgShown,
              cup: limitUnitCup(goal.baseline, minor: limit.reason == CaffeineLimitReason.underEighteen),
            ),
          ),
          if (overDailyLimit(day.mg, limit.mgPerDay)) const _Caption(overLimitLine),
        ],
        if (p.rise) NouriNote(text: access.maoi ? riseMaoiLine : (access.lithium ? riseLithiumLine : riseCypLine)),
        // On lithium a sudden rise asks the lithium questions (0003 part
        // 2.1: any caffeine change, a sudden rise included).
        if (p.rise && access.lithium) _Link(checkInLabel, onTap: checkIn),
        if (goal.stopAll)
          const _Caption(stopAllCardLine)
        else if (access.form != CutDownForm.fixedLimit && p.plan.isNotEmpty) ...[
          const Eyebrow(planThisWeekEyebrow),
          for (final d in p.plan) _Caption(drinkAtLine(d)),
        ],
        if (p.checkInDue != null) ...[const NouriNote(text: checkInDueLine), _Link(checkInLabel, onTap: checkIn)],
        if (p.reached)
          const _Reached(line: caffeineReachedLine, kind: CutDownKind.caffeine)
        else if (p.nextOffered)
          _Offer(
            line: p.nextOverStep
                ? '${nextChangeLine(p.schedule[goal.week])} $biggerChangeNote'
                : nextChangeLine(p.schedule[goal.week]),
            yes: nextStepLabel,
            no: holdLabel,
            onYes: () {
              controller.nextStep();
              toast.show(nextToast, bottom: ToastOffset.today);
            },
            onNo: () {
              controller.hold();
              toast.show(heldToast, bottom: ToastOffset.today);
            },
          ),
        Wrap(
          spacing: NouriSpace.x16,
          children: [
            if (!goal.stopAll && access.form != CutDownForm.fixedLimit) ...[
              if (!p.nextOffered)
                _Link(
                  holdLabel,
                  onTap: () {
                    controller.hold();
                    toast.show(heldToast, bottom: ToastOffset.today);
                  },
                ),
              if (goal.week > 0)
                _Link(
                  backStepLabel,
                  onTap: () {
                    controller.goBackOneStep();
                    toast.show(backToast, bottom: ToastOffset.today);
                  },
                ),
            ],
            _Link(somethingWrongLabel, onTap: checkIn),
          ],
        ),
      ],
    );
  }
}

/// After the end goal is reached: the person picks how to keep it (H S9).
class _Reached extends ConsumerWidget {
  const _Reached({required this.line, required this.kind});

  final String line;
  final CutDownKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: NouriSpace.x8,
    children: [
      Text(line, style: NouriText.bodyStrong),
      const _Caption(maintenanceQuestion),
      Wrap(
        spacing: NouriSpace.x8,
        runSpacing: NouriSpace.x8,
        children: [
          for (final mode in maintenanceModes(kind))
            NouriChoiceChip(
              label: maintenanceLabel(mode),
              selected: false,
              onTap: () => ref.read(cutDownProvider.notifier).reach(mode),
            ),
        ],
      ),
    ],
  );
}

/// Maintenance on Today: the weekly estimate inside the review window, and
/// "restart at your last step" on drift (H S9).
class _MaintenanceCard extends ConsumerStatefulWidget {
  const _MaintenanceCard({required this.maintenance});

  final CutDownMaintenance maintenance;

  @override
  ConsumerState<_MaintenanceCard> createState() => _MaintenanceCardState();
}

class _MaintenanceCardState extends ConsumerState<_MaintenanceCard> {
  int? _estimate;

  @override
  Widget build(BuildContext context) {
    final m = widget.maintenance;
    final record = ref.watch(cutDownProvider);
    final access = ref.watch(cutDownAccessProvider(m.kind));
    // Read when the card builds (on open and on every change to Today);
    // there is no minute tick, so the window shows from the next rebuild.
    final now = ref.read(clockProvider)();
    final today = ref.watch(currentDateProvider);
    final minute = minuteOfDay(now);
    final controller = ref.read(cutDownProvider.notifier);
    // The eating-disorder gate can change after a goal is reached: where a
    // counted goal is not allowed now, nothing is counted or asked (H "Who
    // gets what").
    final counts = access.counts;
    final inWindow = today.weekday == reviewWeekday && minute >= reviewFromMinute && minute < reviewUntilMinute;
    final asked =
        counts &&
        m.kind != CutDownKind.caffeine &&
        m.mode == MaintenanceMode.weeklyEstimate &&
        inWindow &&
        !m.estimates.containsKey(today);
    final drift = maintenanceDrift(maintenance: m, record: record, counts: counts, today: today);
    final estimate = _estimate ?? m.end?.weekly ?? 0;
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          _Header(title: kindName(m.kind)),
          const NouriTag(maintenanceTag),
          if (counts && m.mode == MaintenanceMode.keepCounting) _KeptCounter(maintenance: m),
          if (asked) ...[
            _Caption(estimateQuestion(m.kind)),
            Row(
              spacing: NouriSpace.x16,
              children: [
                NouriStepper(
                  value: '$estimate',
                  decrementLabel: lessLabel,
                  incrementLabel: moreLabel,
                  onDecrement: estimate > 0 ? () => setState(() => _estimate = estimate - 1) : null,
                  onIncrement: () => setState(() => _estimate = estimate + 1),
                ),
                NouriButton(
                  label: saveLabel,
                  size: NouriButtonSize.small,
                  onPressed: () {
                    controller.estimate(estimate);
                    ref.read(toastProvider.notifier).show(estimateSavedToast, bottom: ToastOffset.today);
                  },
                ),
              ],
            ),
          ],
          if (drift) ...[const _Caption(driftLine), _Link(restartLabel, onTap: controller.restartAtLastStep)],
        ],
      ),
    );
  }
}

/// "Keep counting" after the goal is reached: today's count, or the
/// drinks, and nothing more; no goal and no offers (H S9: light contact).
class _KeptCounter extends ConsumerWidget {
  const _KeptCounter({required this.maintenance});

  final CutDownMaintenance maintenance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(cutDownProvider);
    final today = ref.watch(currentDateProvider);
    final controller = ref.read(cutDownProvider.notifier);
    if (maintenance.kind != CutDownKind.caffeine) {
      final n = dailyCounts(record.events)[today] ?? 0;
      return Row(
        children: [
          Expanded(child: Text(countToday(n), style: NouriText.title)),
          NouriStepper(
            value: '$n',
            decrementLabel: takeOneBackLabel,
            incrementLabel: addOneLabel,
            onDecrement: n > 0 ? () => controller.count(-1) : null,
            onIncrement: () => controller.count(1),
          ),
        ],
      );
    }
    final drinks = drinksOn(record.taps, today);
    final mgShown = ref.watch(cutDownNumbersProvider(CutDownKind.caffeine));
    final day = dayCaffeine(drinks);
    final minute = minuteOfDay(ref.read(clockProvider)());
    final tappable = <DrinkAt>[];
    for (final d in maintenance.baseline) {
      if (!tappable.any((t) => t.drink == d.drink && t.brew == d.brew && t.size == d.size)) tappable.add(d);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        if (drinks.isEmpty)
          const _Caption(tapHintLine)
        else
          Text(
            caffeineToday(
              mg: day.mg,
              atLeast: day.atLeast,
              cups: drinks.where((d) => d.caffeinated).length,
              mgShown: mgShown,
            ),
            style: NouriText.title,
          ),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final d in tappable)
              _DrinkPill(
                drink: d,
                onTap: () => controller.tapDrink(
                  DrinkAt(d.drink, minute: minute, size: d.size, brew: d.brew, volumeMl: d.volumeMl),
                ),
              ),
          ],
        ),
        if (drinks.isNotEmpty) _Link(takeOneBackLabel, onTap: controller.untapDrink),
      ],
    );
  }
}

class _Offer extends StatelessWidget {
  const _Offer({required this.line, required this.yes, required this.no, required this.onYes, required this.onNo});

  final String line;
  final String yes;
  final String no;
  final VoidCallback onYes;
  final VoidCallback onNo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: NouriSpace.x8,
    children: [
      Text(line, style: NouriText.bodyStrong),
      Wrap(
        spacing: NouriSpace.x8,
        runSpacing: NouriSpace.x8,
        children: [
          NouriButton(label: yes, size: NouriButtonSize.small, variant: NouriButtonVariant.dark, onPressed: onYes),
          NouriButton(label: no, size: NouriButtonSize.small, variant: NouriButtonVariant.secondary, onPressed: onNo),
        ],
      ),
    ],
  );
}

/// "Today is a celebration": left out of the week (H "Lapses"). Only where
/// a week is compared: not when nothing is counted, and not under the
/// pregnancy fixed limit, where a day left out would hide a day over 200 mg.
class _CelebrationChip extends ConsumerWidget {
  const _CelebrationChip({required this.kind});

  final CutDownKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(cutDownAccessProvider(kind));
    if (!access.counts || access.form == CutDownForm.fixedLimit) return const SizedBox.shrink();
    final today = ref.watch(currentDateProvider);
    final on = ref.watch(cutDownProvider.select((r) => r.celebrations.contains(today)));
    // Marked in advance only: today before its first tap (H "Lapses"; the
    // engine's celebrationMarkable). Once on, it can always be taken off.
    final tapped = ref.watch(cutDownProvider.select((r) => r.tappedOn(today)));
    if (!on && !celebrationMarkable(date: today, today: today, tappedOn: tapped)) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: NouriCheckChip(
        label: celebrationLabel,
        checked: on,
        onTap: () => ref.read(cutDownProvider.notifier).toggleCelebration(),
      ),
    );
  }
}

/// A drink to tap: a screen reader hears "Add one: Filter coffee", and the
/// tap works from there too.
class _DrinkPill extends StatelessWidget {
  const _DrinkPill({required this.drink, required this.onTap});

  final DrinkAt drink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: tapSemanticsLabel(drink),
    button: true,
    container: true,
    excludeSemantics: true,
    onTap: onTap,
    child: NouriPill(
      label: Text(tapLabel(drink)),
      style: NouriPillStyle.surface,
      leadingIcon: NouriIcons.plus,
      onPressed: onTap,
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: NouriText.caption.copyWith(color: NouriColors.textSecondary));
}

class _Link extends StatelessWidget {
  const _Link(this.label, {required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    // Start-aligned like the card's other links, also in a stretched column.
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    child: SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: onTap,
        child: Center(
          widthFactor: 1,
          child: Text(label, style: NouriText.label.copyWith(color: NouriColors.paprikaText)),
        ),
      ),
    ),
  );
}
