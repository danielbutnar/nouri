import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/storage/records.dart';
import '../../../design/design.dart';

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
          "Your setup answers, meals, water, chat messages, plans, shopping ticks, settings, reminders, food preferences, household choices, account notes and safety notes are removed from this phone. Nouri then starts setup again. This can't be undone.",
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
