import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/storage/records.dart';
import '../../../design/design.dart';
import '../../reminders/reminders_state.dart';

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
/// the now empty store (first-run state).
Future<void> deleteAllUserData(WidgetRef ref) async {
  await ref.read(userRecordsProvider).deleteAll();
  ref.invalidate(userRecordsProvider);
}

/// Everything Nouri stored on this phone as one JSON text: `{"nouri":
/// "export", "records": {"today": {...}, ...}}`. Records that cannot be
/// read as JSON are kept as text, so nothing is silently left out.
String exportUserData(UserRecords records) {
  final repository = records.repository;
  final keys = repository.keys.toList()..sort();
  final out = <String, Object?>{};
  for (final key in keys) {
    final text = repository.read(key);
    if (text == null) continue;
    try {
      out[key] = jsonDecode(text);
    } on FormatException {
      out[key] = text;
    }
  }
  return const JsonEncoder.withIndent('  ').convert({'nouri': 'export', 'records': out});
}

/// "Export my data" (0003 part 6: export is the person's backup while
/// nothing is synced). An iPhone web app cannot save a file by itself, so
/// the data is copied as text, to paste into a note or an email the person
/// sends themselves. Nothing leaves the phone otherwise.
class ExportSheet extends ConsumerWidget {
  const ExportSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(userRecordsProvider);
    final text = exportUserData(records);
    final count = records.repository.keys.length;
    final kb = (utf8.encode(text).length / 1024).ceil();
    return NouriSheet(
      title: 'Export my data',
      subtitle: count == 0 ? 'Nothing is stored yet.' : '$count records on this phone, about $kb KB as text.',
      children: [
        Text(
          'Nouri copies your data as text. Paste it into a note or an email to yourself to keep a copy. '
          'Nouri sends nothing anywhere.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        NouriButton(
          label: 'Copy all as text',
          expand: true,
          onPressed: count == 0
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  final toast = ref.read(toastProvider.notifier);
                  await Clipboard.setData(ClipboardData(text: text));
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
            ref.read(reminderRecordProvider.notifier).takeBreak(days: _days, forHealth: _forHealth);
            Navigator.of(context).pop();
            ref
                .read(toastProvider.notifier)
                .show(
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
