// The in-app reminder: a gentle card on Today when the app is open at or
// after a reminder's time (within 2 hours of it). Until Nouri has a server
// to send real notifications (0012 "Delivery"), this is the only way a
// reminder reaches an iPhone.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../today_log/today_log_state.dart';
import 'reminder_copy.dart';
import 'reminders_state.dart';

class ReminderBanner extends ConsumerStatefulWidget {
  const ReminderBanner({super.key});

  @override
  ConsumerState<ReminderBanner> createState() => _ReminderBannerState();
}

class _ReminderBannerState extends ConsumerState<ReminderBanner> {
  Timer? _timer;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    // An iPhone web app is suspended in the background: look again when it
    // comes back.
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  /// Rebuilds when the next reminder falls due or the shown one runs out.
  void _schedule(ReminderSchedule schedule, DateTime now, Reminder? active) {
    _timer?.cancel();
    final times = [if (active != null) active.at.add(responseWindow), if (schedule.next(now) case final next?) next.at]
      ..sort();
    if (times.isEmpty) return;
    final wait = times.first.difference(now);
    if (wait.isNegative || wait > const Duration(hours: 24)) return;
    _timer = Timer(wait + const Duration(seconds: 1), () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(reminderScheduleProvider);
    final now = ref.read(clockProvider)();
    final active = schedule.active(now);
    _schedule(schedule, now, active);
    final controller = ref.read(reminderRecordProvider.notifier);
    // Record it as shown (and settle old ones) after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.refresh(shown: active);
    });
    if (active == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
      child: _Banner(reminder: active),
    );
  }
}

class _Banner extends ConsumerWidget {
  const _Banner({required this.reminder});

  final Reminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(reminderRecordProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    void add() {
      controller.answer();
      context.go(Routes.add(Routes.today));
    }

    // The decided one-tap "Photo" (0012 §2 moment 2 and §5: "Same as usual /
    // Photo / Later / Not today"; audit pre-pass BC-9): it opens the photo
    // flow the Add sheet and the lunch card open (rung 4 of the capture
    // ladder, research/behaviour/02 S2, C). "Same as usual" waits for real
    // usuals: the Add sheet's usuals are still mockup A's examples
    // (LogDemo.usuals), so offering them as "usual" would be untrue.
    void photo() {
      controller.answer();
      ref.read(photoLogProvider.notifier).reset();
      context.push(Routes.camera).ignore();
    }

    final actions = <Widget>[
      ...switch (reminder.winBack) {
        // The person's own cue reminder (phase 8): it opens their plan.
        null when reminder.isCue => [
          _Action(
            'Open my plan',
            primary: true,
            onTap: () {
              controller.answer();
              context.push(Routes.habit()).ignore();
            },
          ),
          _Action('Later', onTap: controller.answer),
        ],
        null => [
          _Action('Add a meal', primary: true, onTap: add),
          _Action('Photo', onTap: photo),
          _Action('Later', onTap: controller.answer),
          _Action(
            'Not today',
            onTap: () {
              controller.notToday();
              toast.show('Logged as a rest day. No prompts until tomorrow.', bottom: ToastOffset.today);
            },
          ),
        ],
        WinBackStep.day3 => [
          _Action('Add a meal', primary: true, onTap: add),
          _Action('Later', onTap: controller.answer),
        ],
        WinBackStep.landmark => [
          _Action('Start today', primary: true, onTap: add),
          _Action(
            'Start ${landmarkName(reminder.date)}',
            onTap: () {
              controller.answer();
              toast.show('Fine. Nouri stays quiet until then.', bottom: ToastOffset.today);
            },
          ),
        ],
        WinBackStep.day14 => [
          if (steppedDown(ref.read(reminderSettingsProvider)) != null)
            _Action(
              'Ask less',
              primary: true,
              onTap: () {
                controller.askLess();
                toast.show('Fewer reminders from now on. Change it in Me.', bottom: ToastOffset.today);
              },
            ),
          _Action(
            'Pause 2 weeks',
            onTap: () {
              controller.pauseAll(14);
              toast.show('Reminders paused for 2 weeks.', bottom: ToastOffset.today);
            },
          ),
          _Action('Later', onTap: controller.answer),
        ],
        WinBackStep.day30 => [
          _Action('Add a meal', primary: true, onTap: add),
          _Action('OK', onTap: controller.answer),
        ],
      },
    ];
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(NouriSpace.x16),
        decoration: BoxDecoration(
          color: NouriColors.surface,
          border: Border.all(color: NouriColors.lineCard),
          borderRadius: BorderRadius.circular(NouriRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x12,
          children: [
            Row(
              spacing: NouriSpace.x8,
              children: [
                const NouriIcon(NouriIcons.clock, size: 18, strokeWidth: 1.8, color: NouriColors.oliveText),
                Expanded(child: Eyebrow('Reminder · ${clockText(reminder.minute)}')),
              ],
            ),
            Text(reminderMessage(reminder), style: NouriText.bodyStrong),
            Wrap(spacing: NouriSpace.x8, runSpacing: NouriSpace.x8, children: actions),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.label, {required this.onTap, this.primary = false});

  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) => NouriButton(
    label: label,
    onPressed: onTap,
    size: NouriButtonSize.small,
    variant: primary ? NouriButtonVariant.dark : NouriButtonVariant.secondary,
  );
}
