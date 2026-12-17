import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nouri_sync/nouri_sync.dart' show SyncOutcome, SyncReport;

import '../../../common/clipboard.dart';
import '../../../data/storage/records.dart';
import '../../../data/sync/sync_controller.dart';
import '../../../design/design.dart';
import '../../../platform/push/push_controller.dart';
import '../../account/account_state.dart';
import '../../household/household_sync.dart';
import '../../reminders/reminders_state.dart';
import '../export/data_export.dart';

/// Opens [child] as a Nouri bottom sheet over the current screen, like the
/// router's [SheetPage], for sheets that have no route of their own here
/// (Me opens the plan length sheet over Me, and the delete confirmation).
Future<T?> showNouriSheet<T>(BuildContext context, Widget child) => showModalBottomSheet<T>(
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

/// A sheet with text fields: scrolls when it is taller than the screen and
/// stays above the on-screen keyboard.
class SheetScroll extends StatelessWidget {
  const SheetScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(child: child),
  );
}

/// "Delete all my data on this phone?": keep or delete. Delete removes
/// every record Nouri stored on this device (GDPR-style control, 0014) and
/// starts again from the first-run state. While this phone syncs, it also
/// deletes the copy in the account and, on their next sync, on the person's
/// other devices (0003 part 6; phase 5 spec, "Deletes"), and the person
/// leaves their household, which takes the eater cards they shared and their
/// invites with them (review round 1: those stayed on the server); that
/// needs a connection, and without one nothing is deleted. On this phone
/// only, the sheet says what stays elsewhere (the account, the household)
/// and where to remove it (review round 1).
class DeleteSheet extends ConsumerWidget {
  const DeleteSheet({super.key});

  static const _what =
      'Your setup answers, meals, day notes, your plan, water, chat messages, plans, shopping ticks, settings, '
      'reminders, food preferences, household choices, eater cards, account notes and safety notes';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigator = Navigator.of(context);
    final syncing = ref.watch(syncingHereProvider);
    final stays = dataElsewhereText(dataElsewhere(ref));
    return NouriSheet(
      title: 'Delete all my data?',
      showClose: false,
      children: [
        Text(
          syncing
              ? "$_what are removed from this phone, from your account and from your other devices when they next sync. If you are in a household, you leave it, and the eater cards you shared and your invites go too. Nouri then starts setup again. This can't be undone."
              : "$_what are removed from this phone. Nouri then starts setup again. This can't be undone.${stays == null ? '' : ' $stays'}",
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
                  final toast = ref.read(toastProvider.notifier);
                  navigator.pop();
                  final push = ref.read(pushBeforeDeleteProvider) != null;
                  if (syncing) {
                    // Everywhere: reminders by web push first (docs/design/push-worker.md section 5), on every
                    // device, while the sign-in still works; when the Worker can't be reached, nothing is deleted.
                    if (push && !await ref.read(pushControllerProvider.notifier).beforeDeleteAll()) {
                      toast.show("Couldn't reach Nouri's reminder server, so nothing was deleted. Try again.");
                      return;
                    }
                    if (!await leaveHouseholdForDelete(ref)) {
                      toast.show("Couldn't leave the household, so nothing was deleted. Try again when you're online.");
                      return;
                    }
                    final result = await ref.read(syncControllerProvider.notifier).deleteEverywhere();
                    toast.show(
                      result == SyncActionResult.done
                          ? 'Deleted here and in your account. Your other devices delete it when they next sync.'
                          : result == SyncActionResult.offline
                          ? "No connection, so nothing more was deleted. Try again when you're online."
                          : "Couldn't delete it everywhere, so nothing more was deleted. Try again.",
                    );
                    return;
                  }
                  // On this phone only: only this phone's reminders leave the Worker, and a Worker that can't be
                  // reached never stops a local delete (0003 part 6: one-tap deletion on the device; review round 2).
                  final told = !push || await ref.read(pushControllerProvider.notifier).beforeDeleteHere();
                  await deleteAllUserData(ref);
                  toast.show(
                    told
                        ? 'Deleted. Nothing of yours is left on this phone.'
                        : "Deleted. Nothing of yours is left on this phone. Reminders here are off; Nouri's reminder "
                              'server forgets this phone the next time it tries to send.',
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// What a delete on this phone only leaves elsewhere (review round 1: "Kept only here" was shown while signed in,
/// even in a household).
enum DataElsewhere { none, account, accountAndHousehold, syncedCopy }

DataElsewhere dataElsewhere(WidgetRef ref) {
  final signedIn = ref.watch(accountStatusProvider) is SignedIn;
  final sync = ref.watch(syncControllerProvider);
  final household = ref.watch(householdSyncProvider.select((v) => v.id != null));
  if (signedIn) return household ? DataElsewhere.accountAndHousehold : DataElsewhere.account;
  if (sync.deviceOn || sync.lastSynced != null) return DataElsewhere.syncedCopy;
  return DataElsewhere.none;
}

/// The sheet's sentence about [where], or null when nothing is stored elsewhere.
String? dataElsewhereText(DataElsewhere where) => switch (where) {
  DataElsewhere.none => null,
  DataElsewhere.account => 'Your account stays, with anything synced to it before: Delete my account removes it.',
  DataElsewhere.accountAndHousehold =>
    'Your account and your household membership stay: Delete my account and Leave the household remove them.',
  DataElsewhere.syncedCopy => 'What was synced stays in your account: sign in and use Delete my account to remove it.',
};

/// The Me row's subtitle for a delete on this phone only.
String dataElsewhereSubtitle(DataElsewhere where) => switch (where) {
  DataElsewhere.none => 'Kept only here; nothing is stored anywhere else',
  DataElsewhere.account => 'On this phone only; your account stays',
  DataElsewhere.accountAndHousehold => 'On this phone only; your account and household stay',
  DataElsewhere.syncedCopy => 'On this phone only; what was synced stays in your account',
};

/// Before "Delete all my data" everywhere: leaves the household the person is in, which deletes the eater cards they
/// shared and their invites (HouseholdService.leave). True when there is none, or it is done.
Future<bool> leaveHouseholdForDelete(WidgetRef ref) async {
  final service = ref.read(householdServiceProvider);
  if (service == null) return true;
  try {
    final hid = await service.currentHouseholdId();
    if (hid != null) await service.leave(hid);
  } on Object {
    return false;
  }
  ref.invalidate(householdSyncProvider);
  return true;
}

/// Removes every record from the device, then rebuilds every slice from
/// the now empty store (first-run state). Signed in without sync, the sync
/// bases go too, so nothing deleted here comes back from them.
Future<void> deleteAllUserData(WidgetRef ref) async {
  await ref.read(userRecordsProvider).deleteAll();
  await ref.read(syncControllerProvider.notifier).forgetBases();
  ref.invalidate(userRecordsProvider);
}

/// "Export my data" (0003 part 6: export is the person's backup). "Download
/// the file" saves every `nouri.*` record as readable JSON
/// (export/data_export.dart) to the phone's downloads; "Copy all as text"
/// puts the same text on the clipboard. While sync is on, it first gets the
/// latest from the account, so the file covers every device (phase 5 spec,
/// "Export"). Signed in to a build with a backend, it also reads the
/// household's shared documents fresh for the file's `household` section.
/// Nothing else is sent anywhere, and no success is claimed that did not
/// happen.
class ExportSheet extends ConsumerStatefulWidget {
  const ExportSheet({super.key});

  @override
  ConsumerState<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<ExportSheet> {
  /// Getting the latest from the account first.
  bool _pulling = false;

  /// The pull before the export did not finish (offline or an error).
  bool _pullFailed = false;

  /// The file's `household` section (data_export.dart), read fresh; null without a household service.
  Map<String, Object?>? _household;

  @override
  void initState() {
    super.initState();
    if (ref.read(syncingHereProvider) || ref.read(householdServiceProvider) != null) {
      _pulling = true;
      // After this frame: the pull changes sync's state, which may not change while the tree builds.
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_pull()));
    }
  }

  Future<void> _pull() async {
    final households = ref.read(householdServiceProvider);
    final now = ref.read(clockProvider);
    final (report, household) = await (
      ref.read(syncingHereProvider) ? ref.read(syncControllerProvider.notifier).syncNow() : Future<SyncReport?>.value(),
      households == null ? Future<Map<String, Object?>?>.value() : householdExport(households, now()),
    ).wait;
    if (!mounted) return;
    setState(() {
      _pulling = false;
      _pullFailed = ref.read(syncingHereProvider) && (report == null || report.outcome != SyncOutcome.ok);
      _household = household;
    });
  }

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(userRecordsProvider);
    final syncing = ref.watch(syncingHereProvider);
    final now = ref.read(clockProvider)();
    final text = exportText(records.repository, now, household: _household);
    final name = exportFileName(now);
    final count = records.repository.keys.length;
    final kb = (utf8.encode(text).length / 1024).ceil();
    final ready = !_pulling && count > 0;
    return NouriSheet(
      title: 'Export my data',
      subtitle: _pulling
          ? 'Getting the latest from your account…'
          : count == 0
          ? 'Nothing is stored yet.'
          : '$count records on this phone, about $kb KB.',
      children: [
        Text(
          syncing
              ? 'Nouri saves everything it keeps on this phone, with the latest from your other devices, as one '
                    'file ($name) that you can open and read. Keep it somewhere safe: it is your backup.'
              : 'Nouri saves everything it keeps on this phone as one file ($name) that you can open and read. '
                    'Keep it somewhere safe: it is your backup. Nouri sends nothing anywhere.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        // S5a: a health kind that does not sync stays on the device where it was given; this file has this phone's
        // copy of it, so the person exports there too for that device's answers (0003 part 6: export of all data).
        if (syncing && !ref.watch(syncControllerProvider.select((s) => s.consent.allHealth)))
          const NouriNote(
            text:
                'Health answers of a kind that does not sync are not brought from your other devices: this file has '
                "this phone's. Export on each device to keep theirs.",
          ),
        if (_pullFailed)
          const NouriNote(
            text:
                "Couldn't reach your account, so the file has what this phone has. Changes made on your other "
                'devices since the last sync may be missing.',
          ),
        if (_household?['readFailed'] == true)
          const NouriNote(
            text: "Couldn't read your household, so the file has no copy of what it shares. Try again when you're online.",
          ),
        NouriButton(
          label: 'Download the file',
          expand: true,
          onPressed: !ready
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
          onPressed: !ready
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
