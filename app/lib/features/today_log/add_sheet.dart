import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import 'log_demo.dart';
import 'today_log_state.dart';
import 'widgets/add_parts.dart';

/// The Add sheet: take a photo, say it, scan a barcode, type it, or add a
/// usual with one tap (mockup A, Add sheet).
class AddSheet extends ConsumerStatefulWidget {
  const AddSheet({super.key});

  @override
  ConsumerState<AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<AddSheet> {
  AddMode? _mode;
  final _typed = TextEditingController(text: LogDemo.typedExample);

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _toggle(AddMode mode) => setState(() => _mode = _mode == mode ? null : mode);

  /// Adds [items] to today, closes the sheet on Today and names the last item.
  void _add(List<LoggedItem> items) {
    ref.read(todayProvider.notifier).addItems(items);
    context.go(Routes.today);
    ref.read(toastProvider.notifier).show('Added: ${items.last.name}', bottom: ToastOffset.today);
  }

  void _takePhoto() {
    ref.read(photoLogProvider.notifier).reset();
    context.pushReplacement(Routes.camera);
  }

  @override
  Widget build(BuildContext context) {
    final mode = _mode;
    return NouriSheet(
      title: 'Add a meal',
      children: [
        PhotoCard(onTap: _takePhoto),
        Row(
          spacing: NouriSpace.x8,
          children: [
            for (final (m, icon, label) in const [
              (AddMode.say, NouriIcons.mic, 'Say it'),
              (AddMode.scan, NouriIcons.barcode, 'Barcode'),
              (AddMode.type, NouriIcons.pencil, 'Type it'),
            ])
              Expanded(
                child: ModeButton(icon: icon, label: label, selected: mode == m, onTap: () => _toggle(m)),
              ),
          ],
        ),
        if (mode == null)
          UsualsGrid(usuals: LogDemo.usuals, onAdd: (item) => _add([item]))
        else
          ModeResult(
            result: LogDemo.results[mode]!,
            input: mode == AddMode.type ? TypedInput(controller: _typed) : null,
            onAdd: () => _add(LogDemo.results[mode]!.items),
          ),
      ],
    );
  }
}
