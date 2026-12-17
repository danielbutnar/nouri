// Me › Reminders: how many a day, when, the quiet hours, welcome-back
// messages, pauses and offers, and an honest line on how reminders reach
// the person today (in-app only until Nouri has a server; 0012 "Delivery"),
// and the plan's cue reminder when one is set (phase 8: removable at any
// time, H "Reminders").
// Every rule comes from 0012 "Reminders, decided from the evidence"; the
// engine applies them (packages/engine/lib/src/reminders.dart).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../../platform/notifications/reminder_delivery.dart';
import '../../router.dart';
import '../chat_me/safety_state.dart';
import '../chat_me/widgets/settings_rows.dart';
import '../chat_me/widgets/sheets.dart';
import '../onboarding/profile_state.dart';
import '../onboarding/setup_copy.dart';
import 'reminder_copy.dart';
import 'reminders_state.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(reminderScheduleProvider);
    final settings = schedule.settings;
    final today = ref.watch(currentDateProvider);
    final paused = [
      for (final slot in schedule.activeSlots)
        if (schedule.state.slot(slot).pausedOn(today) || schedule.state.slot(slot).offerChange) slot,
    ];
    return NouriBackPage(
      eyebrow: 'Me',
      title: 'Reminders',
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.me),
      children: [
        const SizedBox(height: NouriSpace.x16),
        const _NextCard(),
        if (ref.watch(safetyProvider.select((s) => s.pause != null))) const _SafetyPauseCard(),
        if (schedule.offer(today) case final offer?) _OfferCard(offer: offer),
        for (final slot in paused) _SlotCard(slot: slot),
        if (ref.watch(reminderSettingsProvider.select((s) => s.cue)) != null) const _CueCard(),
        const GroupLabel('How many a day'),
        const _CountCard(),
        if (settings.perDay > 0) ...[
          const GroupLabel('When'),
          const _TimesCard(),
          const GroupLabel('After a quiet spell'),
          const _QuietSpellCard(),
        ],
        // Bell 2023 measured app opens in an app for drinking less, not
        // logging, and found no longer use (0012 premises; audit pre-pass
        // BC-6). Bell tested whether a daily prompt was sent, not one a day
        // against more, so the text says "a reminder"; nothing tunes the
        // numbers per person (round 2). The page names no condition word (0015 #7; the
        // conditions build test), so it says "a behaviour-change app".
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
          child: Text(
            'Why it works this way: a reminder makes opening the app in the next hour more likely '
            '(Bell 2023, a behaviour-change app, not a food one); it did not keep people using it longer. '
            'Schedules that ease off work better than fixed ones (Head 2013). A reminder to someone already '
            'logging can backfire, so Nouri skips it then. Every number here is a starting choice, to be tuned '
            'as Nouri learns what works (0012).',
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
        ),
      ],
    );
  }
}

/// "Next reminder": when, what for, and how it arrives.
class _NextCard extends ConsumerWidget {
  const _NextCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(reminderScheduleProvider);
    final now = ref.read(clockProvider)();
    final next = schedule.next(now);
    final line = nextReminderLine(schedule: schedule, now: now, perDay: schedule.settings.perDay);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x8,
          children: [
            const Eyebrow('Next reminder'),
            Text(
              next != null && line.startsWith('Next: ') ? _capitalised(reminderWhen(next, calendarDate(now))) : line,
              style: NouriText.title,
            ),
            if (next != null && line.startsWith('Next: '))
              Text(
                nextReminderNote(next, gated: schedule.context.gated),
                style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
              ),
            const ReminderDeliveryNote(),
          ],
        ),
      ),
    );
  }
}

/// How reminders arrive on this device (here and on the setup Reminders
/// step, audit prepass BC-4). When notifications are off for
/// Nouri, it says so and offers the system settings (an offer: reminders
/// still show on Today either way). Coming back from the settings is a
/// resume, which reads the permission again and updates this note.
class ReminderDeliveryNote extends ConsumerWidget {
  const ReminderDeliveryNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(reminderNotificationsProvider);
    final allowed = ref.watch(reminderDeliveryProvider.select((r) => r.allowed));
    final off = notifications.delivers && allowed == false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NouriSpace.x8,
      children: [
        NouriNote(text: deliveryNote(notifications, allowed: allowed)),
        if (off)
          NouriButton(
            label: 'Open notification settings',
            onPressed: () => notifications.openSettings().ignore(),
            size: NouriButtonSize.small,
            variant: NouriButtonVariant.secondary,
          ),
      ],
    );
  }
}

String _capitalised(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// A step-down, step-up or easier offer: Nouri asks, never decides.
class _OfferCard extends ConsumerWidget {
  const _OfferCard({required this.offer});

  final ReminderOffer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(reminderRecordProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    final schedule = ref.watch(reminderScheduleProvider);
    // Under the safety gate nothing mentions completeness or counted days
    // (0012 section 1).
    final gated = schedule.context.gated;
    // An easier offer with nothing easier left offers only the pause.
    final canAccept = offer.kind != ReminderOfferKind.easier || offer.settings != schedule.settings;
    final (text, yes, no) = switch (offer.kind) {
      ReminderOfferKind.stepDown => (
        gated
            ? 'Fewer reminders? You can change it back any time.'
            : "You've been logging on your own most days for three weeks. Fewer reminders?",
        'Fewer reminders',
        'Keep them',
      ),
      ReminderOfferKind.stepUp => ('Reminders back as they were before?', 'Yes, back', 'No, thanks'),
      ReminderOfferKind.easier => (
        canAccept
            ? 'Quite a few rest days lately. Want Nouri to ask less for a while, or pause for a week?'
            : 'Quite a few rest days lately. Want Nouri to pause reminders for a week?',
        'Ask less',
        'Keep as is',
      ),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
      child: _PromptCard(
        text: text,
        actions: [
          if (canAccept)
            (
              yes,
              true,
              () {
                controller.accept(offer);
                toast.show('Done. You can change it here any time.', bottom: ToastOffset.page);
              },
            ),
          if (offer.kind == ReminderOfferKind.easier)
            (
              'Pause a week',
              !canAccept,
              () {
                controller.pauseFromOffer(7);
                toast.show('Reminders paused for a week.', bottom: ToastOffset.page);
              },
            ),
          (no, false, controller.decline),
        ],
      ),
    );
  }
}

/// A slot that paused after being ignored, or the offer to change it after
/// the second pause.
class _SlotCard extends ConsumerWidget {
  const _SlotCard({required this.slot});

  final CaptureSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(reminderScheduleProvider.select((s) => s.state.slot(slot)));
    final controller = ref.read(reminderRecordProvider.notifier);
    final name = slotName(slot);
    final until = record.pausedUntil == null ? '' : ' until ${formatShortDate(record.pausedUntil!)}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
      child: _PromptCard(
        text: record.offerChange
            ? '$name reminders have gone unanswered for a while, so they rest$until. Move the time, switch them '
                  'off, or keep them?'
            : '$name reminders rest$until, after a few went unanswered.',
        actions: record.offerChange
            ? [
                ('Keep them', true, () => controller.keep(slot)),
                ('Switch off', false, () => controller.switchOff(slot)),
                (
                  'Move the time',
                  false,
                  () {
                    controller.keep(slot);
                    showNouriSheet(context, _MoveTimeSheet(slot: slot)).ignore();
                  },
                ),
              ]
            : [('Resume now', false, () => controller.resume(slot))],
      ),
    );
  }
}

/// The plan's cue reminder (phase 8; 0012): its time and a way to remove it
/// at any time (H "Reminders"), whatever happened to the goal. After
/// ignored prompts it rests; after the second rest, move it, switch it off
/// or keep it (0012 ignored-prompt rule). While a cutting-down goal's
/// counting is paused, it is not sent.
class _CueCard extends ConsumerWidget {
  const _CueCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cue = ref.watch(reminderSettingsProvider.select((s) => s.cue));
    final record = ref.watch(reminderScheduleProvider.select((s) => s.state.cue));
    final goalPaused = ref.watch(cutDownCuePausedProvider);
    final today = ref.watch(currentDateProvider);
    final controller = ref.read(reminderRecordProvider.notifier);
    if (cue == null) return const SizedBox.shrink();
    final until = record.pausedUntil == null ? '' : ' until ${formatShortDate(record.pausedUntil!)}';
    final resting = record.pausedOn(today) || record.offerChange;
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
      child: resting
          ? _PromptCard(
              text: record.offerChange
                  ? 'Your plan reminder at ${clockText(cue.minute)} has gone unanswered for a while, so it '
                        'rests$until. Move the time, switch it off, or keep it?'
                  : 'Your plan reminder at ${clockText(cue.minute)} rests$until, after a few went unanswered.',
              actions: record.offerChange
                  ? [
                      ('Keep it', true, controller.keepCue),
                      ('Switch off', false, () => controller.setCue(null)),
                      (
                        'Move the time',
                        false,
                        () {
                          controller.keepCue();
                          showNouriSheet(context, const _MoveCueSheet()).ignore();
                        },
                      ),
                    ]
                  : [('Resume now', false, controller.resumeCue), ('Switch off', false, () => controller.setCue(null))],
            )
          : NouriCard(
              padding: const EdgeInsets.all(NouriSpace.x16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x8,
                children: [
                  const Eyebrow('Plan reminder'),
                  Text('Before your moment: ${clockText(cue.minute)}', style: NouriText.title),
                  if (goalPaused)
                    Text(
                      'Not sent while counting is paused.',
                      style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
                    ),
                  Wrap(
                    spacing: NouriSpace.x8,
                    runSpacing: NouriSpace.x8,
                    children: [
                      NouriButton(
                        label: 'Move the time',
                        size: NouriButtonSize.small,
                        variant: NouriButtonVariant.secondary,
                        onPressed: () => showNouriSheet(context, const _MoveCueSheet()).ignore(),
                      ),
                      NouriButton(
                        label: 'Remove the reminder',
                        size: NouriButtonSize.small,
                        variant: NouriButtonVariant.secondary,
                        onPressed: () => controller.setCue(null),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

/// "Move the time" for the plan reminder, 15 minutes at a step.
class _MoveCueSheet extends ConsumerWidget {
  const _MoveCueSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cue = ref.watch(reminderSettingsProvider.select((s) => s.cue));
    final controller = ref.read(reminderRecordProvider.notifier);
    return NouriSheet(
      title: 'Plan reminder',
      subtitle: 'It says only "Your ${clockText(cue?.minute ?? 0)} plan"',
      children: [
        if (cue != null)
          _TimeRow(
            title: 'At ${clockText(cue.minute)}',
            subtitle: 'Before your moment',
            what: 'plan reminder',
            onEarlier: () => controller.moveCue(-15),
            onLater: () => controller.moveCue(15),
          ),
        NouriButton(
          label: 'Done',
          expand: true,
          onPressed: () {
            controller.resumeCue();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

/// "Move the time" for one reminder: its meal time, 15 minutes at a step.
class _MoveTimeSheet extends ConsumerWidget {
  const _MoveTimeSheet({required this.slot});

  final CaptureSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(reminderSettingsProvider);
    final controller = ref.read(reminderRecordProvider.notifier);
    return NouriSheet(
      title: '${slotName(slot)} reminder',
      subtitle: 'It comes 30 minutes after your usual ${slotName(slot).toLowerCase()} time',
      children: [
        _TimeRow(
          title: '${slotName(slot)} at ${clockText(settings.mealMinute(slot))}',
          subtitle: 'Reminder at ${clockText(settings.promptMinute(slot))}',
          what: '${slotName(slot).toLowerCase()} time',
          onEarlier: () => controller.moveMeal(slot, -15),
          onLater: () => controller.moveMeal(slot, 15),
        ),
        NouriButton(
          label: 'Done',
          expand: true,
          onPressed: () {
            controller.resume(slot);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

/// Text over a row of small buttons, on an olive tint.
class _PromptCard extends StatelessWidget {
  const _PromptCard({required this.text, required this.actions});

  final String text;

  /// Label, whether it is the main one, and what it does.
  final List<(String, bool, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(NouriSpace.x16),
    decoration: BoxDecoration(color: NouriColors.oliveTint, borderRadius: BorderRadius.circular(NouriRadius.medium)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NouriSpace.x12,
      children: [
        Text(text, style: NouriText.body.copyWith(color: NouriColors.oliveDeep)),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final (label, main, onTap) in actions)
              NouriButton(
                label: label,
                onPressed: onTap,
                size: NouriButtonSize.small,
                variant: main ? NouriButtonVariant.olive : NouriButtonVariant.secondary,
              ),
          ],
        ),
      ],
    ),
  );
}

class _CountCard extends ConsumerWidget {
  const _CountCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final max = ref.watch(gatesProvider).maxReminders;
    final chosen = ref.watch(remindersProvider);
    final settings = ref.watch(reminderSettingsProvider);
    final schedule = ref.watch(reminderScheduleProvider);
    final today = ref.watch(currentDateProvider);
    final label = settings.fewerDays && chosen == 1 ? '1 a day, 4 days a week' : reminderLabels[chosen];
    return SettingsCard(
      rows: [
        SettingsBlockRow(
          title: 'Reminders a day',
          note: SettingsNote(label),
          child: NouriSegmented(
            segments: [for (var n = 0; n <= max; n++) (n, n == 0 ? 'Off' : '$n')],
            selected: chosen,
            onChanged: ref.read(reminderRecordProvider.notifier).setPerDay,
          ),
        ),
        // 0012 taper: 1 a day in weeks 1–2, whatever was chosen.
        if (schedule.startWeeksCap(today))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
            child: Text(
              startWeeksNote(chosen, schedule.startWeeksEnd!),
              style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
            ),
          ),
        if (max < maxRemindersPerDay)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
            child: Text(
              reminderCapNote(ref.watch(gatesProvider).numbersLocks),
              style: NouriText.caption.copyWith(color: NouriColors.textMuted),
            ),
          ),
      ],
    );
  }
}

/// Meal times (each reminder comes 30 minutes after) and quiet hours.
class _TimesCard extends ConsumerWidget {
  const _TimesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(reminderScheduleProvider);
    final settings = schedule.settings;
    final controller = ref.read(reminderRecordProvider.notifier);
    final today = ref.watch(currentDateProvider);
    final todays = schedule.slotsOn(today);
    return SettingsCard(
      rows: [
        for (final slot in schedule.activeSlots)
          _TimeRow(
            title: '${slotName(slot)} at ${clockText(settings.mealMinute(slot))}',
            subtitle: settings.isQuiet(settings.promptMinute(slot) % (24 * 60))
                ? 'Its reminder falls in quiet hours, so it is not sent'
                // Plain time windows only (ReminderContext.extraQuiet): the
                // schedule drops a reminder inside one, so say so.
                : schedule.context.extraQuietCovers(settings.promptMinute(slot))
                ? 'Its reminder falls in a quiet time you chose, so it is not sent'
                : !todays.contains(slot)
                ? 'Starts ${formatShortDate(schedule.startWeeksEnd!)}, after your first two weeks'
                : 'Reminder at ${clockText(settings.promptMinute(slot))}, only if needed',
            what: '${slotName(slot).toLowerCase()} time',
            onEarlier: () => controller.moveMeal(slot, -15),
            onLater: () => controller.moveMeal(slot, 15),
          ),
        _TimeRow(
          title: 'Quiet from ${clockText(settings.quietStart)}',
          subtitle: 'Nothing is sent in quiet hours',
          what: 'quiet hours start',
          onEarlier: () => controller.moveQuiet(start: true, minutes: -30),
          onLater: () => controller.moveQuiet(start: true, minutes: 30),
        ),
        _TimeRow(
          title: 'Quiet until ${clockText(settings.quietEnd)}',
          subtitle: 'Move both to fit your sleep, for example on shifts',
          what: 'quiet hours end',
          onEarlier: () => controller.moveQuiet(start: false, minutes: -30),
          onLater: () => controller.moveQuiet(start: false, minutes: 30),
        ),
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.title,
    required this.subtitle,
    required this.what,
    required this.onEarlier,
    required this.onLater,
  });

  final String title;
  final String subtitle;

  /// For screen readers: "Earlier dinner time".
  final String what;
  final VoidCallback onEarlier;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
    child: Row(
      spacing: NouriSpace.x12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: NouriSpace.x2,
            children: [
              Text(title, style: NouriText.bodyStrong),
              Text(subtitle, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
            ],
          ),
        ),
        NouriIconButton(
          icon: NouriIcons.minus,
          semanticLabel: 'Earlier $what',
          style: NouriIconButtonStyle.outlined,
          onPressed: onEarlier,
        ),
        NouriIconButton(
          icon: NouriIcons.plus,
          semanticLabel: 'Later $what',
          style: NouriIconButtonStyle.outlined,
          onPressed: onLater,
        ),
      ],
    ),
  );
}

/// The pause a mental-health, high or alcohol flag started (0003 part 2.1:
/// "pause all goals, reminders and win-back messages"; behaviour evidence:
/// mood-anxiety.md "Safety", as cited there). It never ends by itself (0003
/// part 2.3, silence is not a signal); only the person ends it.
class _SafetyPauseCard extends ConsumerWidget {
  const _SafetyPauseCard();

  static const text =
      'Reminders, welcome-back messages and goals are paused after what you told Nouri. Talking to your GP '
      'or psychiatrist this week can help.';

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingsCard(
    rows: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
        child: Text(text, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
      ),
      SettingsTapRow(
        title: "I'm OK now",
        subtitle: 'Turn reminders and goals back on',
        trailing: const RowChevron(),
        onTap: ref.read(safetyProvider.notifier).endPause,
      ),
    ],
  );
}

/// Welcome-back messages and a chosen pause.
class _QuietSpellCard extends ConsumerWidget {
  const _QuietSpellCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(reminderSettingsProvider);
    final pausedUntil = ref.watch(reminderScheduleProvider.select((s) => s.state.pausedUntil));
    final today = ref.watch(currentDateProvider);
    final controller = ref.read(reminderRecordProvider.notifier);
    final paused = pausedUntil != null && today.isBefore(pausedUntil);
    return SettingsCard(
      rows: [
        SettingsSwitchRow(
          title: 'Welcome-back messages',
          subtitle: 'After 3 quiet days: day 3, 7, 14 and 30, then nothing',
          value: settings.winBack,
          onTap: controller.toggleWinBack,
        ),
        if (paused)
          SettingsTapRow(
            title: 'Paused until ${formatShortDate(pausedUntil)}',
            subtitle: 'Tap to resume reminders now',
            trailing: const RowChevron(),
            onTap: controller.unpause,
          )
        else
          SettingsTapRow(
            title: 'Pause all reminders for a week',
            subtitle: 'For a break, a trip or a hard week. Nothing is lost',
            trailing: const RowChevron(),
            onTap: () {
              controller.pauseAll(7);
              ref.read(toastProvider.notifier).show('Reminders paused for a week.', bottom: ToastOffset.page);
            },
          ),
      ],
    );
  }
}
