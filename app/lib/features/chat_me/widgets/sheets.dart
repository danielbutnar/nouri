import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/clipboard.dart';
import '../../../common/format.dart';
import '../../../data/storage/records.dart';
import '../../../design/design.dart';
import '../../../platform/notifications/reminder_delivery.dart';
import '../../reminders/reminders_state.dart';
import '../export/data_export.dart';
import '../me_state.dart';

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

/// The words of [DeleteSheet], in English or Romanian (review finding 8:
/// the failure screen's Romanian buttons opened English sheets). Plain and
/// equal choices, no confirm-shaming (05 S8; 0012).
({String title, String body, String keep, String delete, String done}) deleteSheetWords({bool romanian = false}) =>
    romanian
    ? (
        title: 'Ștergi toate datele tale?',
        body:
            'Răspunsurile de la configurare, mesele, notițele zilnice, planul tău, apa, mesajele din chat, planurile, '
            'bifele de cumpărături, setările, mementourile, preferințele alimentare, alegerile pentru casă, notițele '
            'de cont și notițele de siguranță sunt șterse de pe acest telefon. Apoi Nouri începe configurarea din nou. '
            'Pasul acesta nu poate fi anulat.',
        keep: 'Păstrează-le',
        delete: 'Șterge',
        done: 'Am șters. Nu a rămas nimic de-al tău pe acest telefon.',
      )
    : (
        title: 'Delete all my data?',
        body:
            'Your setup answers, meals, day notes, your plan, water, chat messages, plans, shopping ticks, settings, '
            'reminders, food preferences, household choices, account notes and safety notes are removed from this '
            "phone. Nouri then starts setup again. This can't be undone.",
        keep: 'Keep my data',
        delete: 'Delete',
        done: 'Deleted. Nothing of yours is left on this phone.',
      );

/// Whether the app's language is Romanian (the sheets here are opened by
/// Me and by the data failure screen, shell/data_loading.dart).
bool _romanian(WidgetRef ref) => ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;

/// "Delete all my data on this phone?": keep or delete. Delete removes
/// every record Nouri stored on this device (GDPR-style control, 0014) and
/// starts again from the first-run state. Nothing is stored anywhere else
/// yet, so there is nothing more to delete.
class DeleteSheet extends ConsumerWidget {
  const DeleteSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigator = Navigator.of(context);
    final words = deleteSheetWords(romanian: _romanian(ref));
    return NouriSheet(
      title: words.title,
      showClose: false,
      children: [
        Text(words.body, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
        Row(
          spacing: NouriSpace.x12,
          children: [
            Expanded(
              child: NouriButton(
                label: words.keep,
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: navigator.pop,
              ),
            ),
            Expanded(
              child: NouriButton(
                label: words.delete,
                variant: NouriButtonVariant.destructive,
                expand: true,
                onPressed: () async {
                  // The words were chosen before the delete: the language goes with it.
                  navigator.pop();
                  await deleteAllUserData(ref);
                  ref.read(toastProvider.notifier).show(words.done);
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
  await ref.read(reminderDeliveryProvider.notifier).forgetAnswers();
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
    final words = exportSheetWords(count: count, kb: kb, name: name, romanian: _romanian(ref));
    return NouriSheet(
      title: words.title,
      subtitle: words.subtitle,
      children: [
        Text(words.body, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
        NouriButton(
          label: words.download,
          expand: true,
          onPressed: count == 0
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  final toast = ref.read(toastProvider.notifier);
                  final saved = await ref.read(fileSaverProvider)(name, text).catchError((Object _) => false);
                  if (!saved) {
                    toast.show(words.downloadFailed, failed: true);
                    return;
                  }
                  navigator.pop();
                  toast.show(words.downloaded);
                },
        ),
        NouriButton(
          label: words.copy,
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: count == 0
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  final toast = ref.read(toastProvider.notifier);
                  if (!await copyText(text)) {
                    toast.show(words.copyFailed, failed: true);
                    return;
                  }
                  navigator.pop();
                  toast.show(words.copied);
                },
        ),
      ],
    );
  }
}

/// The words of [ExportSheet], in English or Romanian: [count] records,
/// about [kb] KB, in the file [name].
({
  String title,
  String subtitle,
  String body,
  String download,
  String copy,
  String downloaded,
  String downloadFailed,
  String copied,
  String copyFailed,
})
exportSheetWords({required int count, required int kb, required String name, bool romanian = false}) => romanian
    ? (
        title: 'Exportă datele mele',
        subtitle: count == 0
            ? 'Încă nu e nimic salvat.'
            : '${count == 1 ? '1 înregistrare' : romanianCount(count, 'înregistrări')} pe acest telefon, '
                  'aproximativ $kb KB.',
        body:
            'Nouri salvează tot ce păstrează pe acest telefon într-un singur fișier ($name), pe care îl poți deschide '
            'și citi. Păstrează-l într-un loc sigur: e copia ta de rezervă. Nouri nu trimite nimic nicăieri.',
        download: 'Descarcă fișierul',
        copy: 'Copiază totul ca text',
        downloaded: 'Descărcarea a început: $name',
        downloadFailed: 'Telefonul acesta nu a putut salva fișierul. Copiază-l ca text.',
        copied: 'Copiat. Lipește-l într-o notiță sau într-un e-mail ca să-l păstrezi.',
        copyFailed: 'Telefonul acesta nu a permis copierea. Descarcă fișierul.',
      )
    : (
        title: 'Export my data',
        subtitle: count == 0 ? 'Nothing is stored yet.' : '$count records on this phone, about $kb KB.',
        body:
            'Nouri saves everything it keeps on this phone as one file ($name) that you can open and read. '
            'Keep it somewhere safe: it is your backup. Nouri sends nothing anywhere.',
        download: 'Download the file',
        copy: 'Copy all as text',
        downloaded: 'Download started: $name',
        downloadFailed: "This phone couldn't save the file. Copy it as text instead.",
        copied: 'Copied. Paste it into a note or an email to keep it.',
        copyFailed: "This phone didn't allow the copy. Download the file instead.",
      );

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
