// Me › Data › "Private data": the one row that shows which private packs
// are in use (source and date) and opens the sheet that loads a file. The
// sheet never sends anything anywhere: the file is read on this phone,
// checked by the engine and kept here (private_data.dart).
//
// Behaviour evidence: none of its own (a plain data-loading utility, a
// design choice). What it shows follows 0013 Q8: no price is ever invented,
// and a loaded pack always shows its source and date.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../features/chat_me/me_state.dart';
import '../../features/chat_me/widgets/settings_rows.dart';
import '../../features/chat_me/widgets/sheets.dart';
import 'file_picker.dart' as picker;
import 'private_data.dart';

/// Opens a file chooser and returns the chosen file's name and text, or
/// null when cancelled. Null itself where this build has no file chooser
/// (outside the browser, for now). Tests replace it.
final privateFilePickerProvider = Provider<Future<({String name, String text})?> Function()?>(
  (ref) => picker.canPickFiles ? () => picker.pickTextFile(accept: '.json,application/json') : null,
);

/// What the row says under its title.
String privateDataSummary(PrivateData data, {bool romanian = false}) {
  if (data.isEmpty) {
    return romanian
        ? 'Niciunul încărcat · fără un fișier nu se arată prețuri'
        : 'None loaded · no prices are shown without one';
  }
  return [
    for (final p in [data.prices, data.recipes])
      if (p != null) describePack(p, romanian: romanian),
  ].join('\n');
}

bool _romanian(WidgetRef ref) => ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;

/// The row in Me › Data.
class PrivateDataRow extends ConsumerWidget {
  const PrivateDataRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(privateDataProvider);
    final ro = _romanian(ref);
    return SettingsTapRow(
      title: ro ? 'Date private' : 'Private data',
      subtitle: privateDataSummary(data, romanian: ro),
      trailing: const RowChevron(),
      onTap: () => showNouriSheet(context, const PrivateDataSheet()),
    );
  }
}

/// "Private data": what is loaded, and "Load private data file".
class PrivateDataSheet extends ConsumerStatefulWidget {
  const PrivateDataSheet({super.key});

  @override
  ConsumerState<PrivateDataSheet> createState() => _PrivateDataSheetState();
}

class _PrivateDataSheetState extends ConsumerState<PrivateDataSheet> {
  String? _message;
  bool _error = false;
  bool _busy = false;

  Future<void> _load() async {
    final pick = ref.read(privateFilePickerProvider);
    if (pick == null) return;
    setState(() => _busy = true);
    try {
      final file = await pick();
      if (!mounted) return;
      if (file == null) {
        setState(() => _message = null);
        return;
      }
      final pack = await ref.read(privateDataProvider.notifier).loadFile(file.text);
      if (!mounted) return;
      final ro = ref.read(settingsProvider).language == Language.romanian;
      setState(() {
        _error = false;
        _message = ro
            ? 'Am încărcat ${file.name}: ${describePack(pack, romanian: true)}. Rămâne pe acest telefon.'
            : 'Loaded ${file.name}: ${describePack(pack)}. It stays on this phone.';
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      final ro = ref.read(settingsProvider).language == Language.romanian;
      setState(() {
        _error = true;
        _message = privateErrorText(e.message, romanian: ro);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(privateDataProvider);
    final canPick = ref.watch(privateFilePickerProvider) != null;
    final muted = NouriText.body.copyWith(color: NouriColors.textSecondary);
    final ro = _romanian(ref);
    return NouriSheet(
      title: ro ? 'Date private' : 'Private data',
      subtitle: ro
          ? 'Păstrate doar pe acest telefon; niciodată în aplicația publică'
          : 'Kept on this phone only; never in the public app',
      children: [
        Text(
          ro
              ? 'Fișiere pe care le păstrezi tu: prețurile săptămânale de la Monitorul Prețurilor (Consiliul '
                    'Concurenței) și rețete private. Fără un fișier de prețuri, Nouri nu arată prețuri.'
              : 'Files you keep yourself: the weekly prices from Monitorul Prețurilor (Consiliul Concurenței) '
                    'and private recipes. Without a price file, Nouri shows no prices.',
          style: muted,
        ),
        for (final pack in [data.prices, data.recipes])
          if (pack != null)
            Row(
              spacing: NouriSpace.x12,
              children: [
                Expanded(
                  child: Text(
                    '${describePack(pack, romanian: ro)}'
                    '${pack.origin == PackOrigin.bundled ? (ro ? ' · în această versiune' : ' · in this build') : ''}',
                    style: NouriText.bodyStrong,
                  ),
                ),
                if (pack.origin == PackOrigin.device)
                  NouriButton(
                    label: ro ? 'Elimină' : 'Remove',
                    variant: NouriButtonVariant.secondary,
                    onPressed: () => ref.read(privateDataProvider.notifier).remove(prices: pack.isPrices),
                  ),
              ],
            ),
        if (canPick)
          NouriButton(
            label: ro ? 'Încarcă un fișier de date private' : 'Load private data file',
            expand: true,
            onPressed: _busy ? null : _load,
          )
        else
          Text(
            ro
                ? 'Încărcarea unui fișier nu e încă disponibilă pe această platformă. Folosește aplicația web.'
                : 'Loading a file is not available on this platform yet. Use the web app.',
            style: muted,
          ),
        if (_message case final message?)
          Text(message, style: NouriText.body.copyWith(color: _error ? NouriColors.paprikaText : NouriColors.ink)),
      ],
    );
  }
}
