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
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/widgets/sheets.dart';
import '../onboarding/setup_flow.dart';
import '../today_log/today_log_state.dart';
import 'cut_down_copy.dart';
import 'cut_down_state.dart';
import 'headache_check_in.dart';
import 'lapse_sheet.dart';

class CutDownCard extends ConsumerWidget {
  const CutDownCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(cutDownProvider);
    final goal = record.goal;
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
          if (goal.environment case final idea?) _Caption(environmentLine(idea)),
          const _CelebrationChip(),
        ],
      ),
    );
  }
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
    if (access.form == CutDownForm.paused) return const NouriNote(text: lostControlPauseLine);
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
          _Reached(line: reachedLine(kind, p.weeklyGoal))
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
        else if (p.advance)
          _Offer(
            line: kind == CutDownKind.fastFood || next == null ? advanceFastFoodLine : advanceLine(next),
            yes: nextStepLabel,
            no: notYetLabel,
            onYes: () {
              controller.nextStep();
              toast.show(nextToast, bottom: ToastOffset.today);
            },
            onNo: controller.hold,
          )
        else if (p.ease)
          _Offer(
            line: easeLine,
            yes: easeLabel,
            no: keepLabel,
            onYes: () {
              controller.goBackOneStep();
              toast.show(backToast, bottom: ToastOffset.today);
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
    final adult = limit?.reason == CaffeineLimitReason.adult;
    final atOnce = adult && mgShown ? energyDrinksAtOnceMg(p.todayDrinks) : null;
    final minorEnergy = !adult && p.todayDrinks.any((d) => d.drink == CaffeineDrink.energyDrink);
    final tappable = <DrinkAt>[];
    for (final d in [...p.plan, ...goal.baseline]) {
      if (!tappable.any((t) => t.drink == d.drink && t.brew == d.brew && t.size == d.size)) tappable.add(d);
    }
    final minute = minuteOfDay(ref.read(clockProvider)());
    void checkIn() => showNouriSheet(context, const HeadacheCheckIn());
    if (access.form == CutDownForm.waitsForDoctor) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const NouriNote(text: doctorLine),
          _Link(doctorKnowsLabel, onTap: controller.setDoctorKnows),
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
              NouriPill(
                label: Text(tapLabel(d)),
                style: NouriPillStyle.surface,
                leadingIcon: NouriIcons.plus,
                onPressed: () => controller.tapDrink(
                  DrinkAt(d.drink, minute: minute, size: d.size, brew: d.brew, volumeMl: d.volumeMl),
                ),
              ),
          ],
        ),
        if (p.todayDrinks.isNotEmpty) _Link(takeOneBackLabel, onTap: controller.untapDrink),
        if (atOnce case final mg? when mg >= singleDoseLimitMg) NouriNote(text: atOnceLine(mg)),
        if (minorEnergy) const NouriNote(text: minorEnergyDrinkLine),
        if (limit != null && !adult) ...[
          _Caption(
            limitLine(
              limit,
              mgShown: mgShown,
              cupMg: usualCupMg(goal.baseline),
              cupName: goal.baseline.isEmpty ? null : drinkName(goal.baseline.first.drink),
            ),
          ),
          if (day.mg > limit.mgPerDay + 1e-9) const _Caption(overLimitLine),
        ],
        if (p.rise) NouriNote(text: access.maoi ? riseMaoiLine : riseCypLine),
        if (goal.stopAll)
          const _Caption(stopAllCardLine)
        else if (access.form != CutDownForm.fixedLimit && p.plan.isNotEmpty) ...[
          const Eyebrow(planThisWeekEyebrow),
          for (final d in p.plan) _Caption(drinkAtLine(d)),
        ],
        if (p.checkInDue != null) ...[const NouriNote(text: checkInDueLine), _Link(checkInLabel, onTap: checkIn)],
        if (p.reached)
          const _Reached(line: caffeineReachedLine)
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
  const _Reached({required this.line});

  final String line;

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
          for (final mode in [
            MaintenanceMode.weeklyEstimate,
            MaintenanceMode.keepCounting,
            MaintenanceMode.stopTracking,
          ])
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
    final now = ref.watch(clockProvider)();
    final today = ref.watch(currentDateProvider);
    final minute = minuteOfDay(now);
    final controller = ref.read(cutDownProvider.notifier);
    final inWindow = today.weekday == reviewWeekday && minute >= reviewFromMinute && minute < reviewUntilMinute;
    final asked = m.mode == MaintenanceMode.weeklyEstimate && inWindow && !m.estimates.containsKey(today);
    final estimates = [for (final k in m.estimates.keys.toList()..sort()) m.estimates[k]!];
    final drift = m.end != null && driftOffered(weeklyEstimates: estimates, end: m.end!);
    final estimate = _estimate ?? m.end?.weekly ?? 0;
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          _Header(title: kindName(m.kind)),
          const NouriTag(maintenanceTag),
          if (asked) ...[
            const _Caption(estimateQuestion),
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

/// "Today is a celebration": left out of the week (H "Lapses").
class _CelebrationChip extends ConsumerWidget {
  const _CelebrationChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(currentDateProvider);
    final on = ref.watch(cutDownProvider.select((r) => r.celebrations.contains(today)));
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
  Widget build(BuildContext context) => SizedBox(
    height: NouriSize.touch,
    child: NouriTap(
      onTap: onTap,
      child: Center(
        widthFactor: 1,
        child: Text(label, style: NouriText.label.copyWith(color: NouriColors.paprikaText)),
      ),
    ),
  );
}
