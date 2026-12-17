import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/clipboard.dart';
import '../../../data/storage/records.dart';
import '../../../design/design.dart';
import '../../../platform/notifications/reminder_delivery.dart';
import '../../reminders/reminders_state.dart';
import '../export/data_export.dart';

/// Opens [child] as a Nouri bottom sheet over the current screen, like the
/// router's [SheetPage], for sheets that have no route of their own here
/// (Me opens the plan length sheet over Me, and the delete confirmation).
Future<void> showNouriSheet(BuildContext context, Widget child) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: false,
  backgroundColor: NouriColors.paperRaised,
  barrierColor: NouriColors.scrim,
  elevation: 0,
  clipBehavior: Clip.antiAlias,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(NouriRadius.sheet))),
  constraints: const BoxConstraints(),
  builder: (_) => child,
);

/// "Delete all my data on this phone?": keep or delete. Delete removes
/// every record Nouri stored on this device (GDPR-style control, 0014) and
/// starts again from the first-run state. Nothing is stored anywhere else
/// yet, so there is nothing more to delete.
class DeleteSheet extends ConsumerWidget {
  const DeleteSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigator = Navigator.of(context);
    return NouriSheet(
      title: 'Delete all my data?',
      showClose: false,
      children: [
        Text(
          "Your setup answers, meals, day notes, your plan, water, chat messages, plans, shopping ticks, settings, reminders, food preferences, household choices, account notes and safety notes are removed from this phone. Nouri then starts setup again. This can't be undone.",
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        Row(
          spacing: NouriSpace.x12,
          children: [
            Expanded(
              child: NouriButton(
                label: 'Keep my data',
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: navigator.pop,
              ),
            ),
            Expanded(
              child: NouriButton(
                label: 'Delete',
                variant: NouriButtonVariant.destructive,
                expand: true,
                onPressed: () async {
                  navigator.pop();
                  await deleteAllUserData(ref);
                  ref.read(toastProvider.notifier).show('Deleted. Nothing of yours is left on this phone.');
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Removes every record from the device, then rebuilds every slice from
/// the now empty store (first-run state). Answers given from notifications
/// and not yet read (kept outside the records) go too.
Future<void> deleteAllUserData(WidgetRef ref) async {
  try {
    await ref.read(reminderNotificationsProvider).takeBackgroundAnswers();
  } on Object catch (error) {
    debugPrint('Nouri: could not remove answers given from notifications ($error).');
  }
  await ref.read(userRecordsProvider).deleteAll();
  ref.invalidate(userRecordsProvider);
}

/// "Export my data" (0003 part 6: export is the person's backup while
/// nothing is synced). "Download the file" saves every `nouri.*` record as
/// readable JSON (export/data_export.dart) to the phone's downloads; "Copy
/// all as text" puts the same text on the clipboard. Nothing is sent
/// anywhere, and no success is claimed that did not happen.
class ExportSheet extends ConsumerWidget {
  const ExportSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(userRecordsProvider);
    final now = ref.read(clockProvider)();
    final text = exportText(records.repository, now);
    final name = exportFileName(now);
    final count = records.repository.keys.length;
    final kb = (utf8.encode(text).length / 1024).ceil();
    return NouriSheet(
      title: 'Export my data',
      subtitle: count == 0 ? 'Nothing is stored yet.' : '$count records on this phone, about $kb KB.',
      children: [
        Text(
          'Nouri saves everything it keeps on this phone as one file ($name) that you can open and read. '
          'Keep it somewhere safe: it is your backup. Nouri sends nothing anywhere.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        NouriButton(
          label: 'Download the file',
          expand: true,
          onPressed: count == 0
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  final toast = ref.read(toastProvider.notifier);
                  final saved = await ref.read(fileSaverProvider)(name, text).catchError((Object _) => false);
                  if (!saved) {
                    toast.show("This phone couldn't save the file. Copy it as text instead.", failed: true);
                    return;
                  }
                  navigator.pop();
                  toast.show('Download started: $name');
                },
        ),
        NouriButton(
          label: 'Copy all as text',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: count == 0
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  final toast = ref.read(toastProvider.notifier);
                  if (!await copyText(text)) {
                    toast.show("This phone didn't allow the copy. Download the file instead.", failed: true);
                    return;
                  }
                  navigator.pop();
                  toast.show('Copied. Paste it into a note or an email to keep it.');
                },
        ),
      ],
    );
  }
}

/// How long a break lasts.
const breakLengths = [(7, '1 week'), (30, '1 month'), (365, 'Until I come back')];

/// "Take a break" (research/behaviour/README P1; gaps P4 item 5; 0012 §3;
/// 05 S8 easy exit): every reminder pauses for the chosen time. "Tracking
/// isn't good for me right now" also stops welcome-back messages and shows
/// support, with no reason asked.
class BreakSheet extends ConsumerStatefulWidget {
  const BreakSheet({super.key});

  @override
  ConsumerState<BreakSheet> createState() => _BreakSheetState();
}

class _BreakSheetState extends ConsumerState<BreakSheet> {
  int _days = 7;
  bool _forHealth = false;

  @override
  Widget build(BuildContext context) {
    return NouriSheet(
      title: 'Take a break',
      subtitle: 'Nouri stays quiet: no reminders and no check-ins. Nothing is lost.',
      children: [
        const Eyebrow('For how long?'),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final (days, label) in breakLengths)
              NouriChoiceChip(label: label, selected: _days == days, onTap: () => setState(() => _days = days)),
          ],
        ),
        NouriCheckChip(
          label: "Tracking isn't good for me right now",
          checked: _forHealth,
          onTap: () => setState(() => _forHealth = !_forHealth),
        ),
        if (_forHealth)
          const NouriNote(
            text:
                'Thank you for saying so. Nouri will not send welcome-back messages. If eating or tracking feels '
                'hard, your GP can help. If you feel unsafe, call 112.',
          ),
        NouriButton(
          label: 'Start the break',
          expand: true,
          onPressed: () {
            final toast = ref.read(toastProvider.notifier);
            ref.read(reminderRecordProvider.notifier).takeBreak(days: _days, forHealth: _forHealth);
            Navigator.of(context).pop();
            toast.show(
              _days >= 365
                  ? 'Break started. Resume it in Me › Reminder times and pauses.'
                  : 'Break started. Nouri is quiet until then.',
            );
          },
        ),
      ],
    );
  }
}
