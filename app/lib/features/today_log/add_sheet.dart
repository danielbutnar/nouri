import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_mode.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../voice/dictation.dart';
import 'log_feedback.dart';
import 'log_demo.dart';
import 'today_log_state.dart';
import 'widgets/add_parts.dart';

/// The Add sheet: take a photo, say it, scan a barcode, type it, or add a
/// usual with one tap (mockup A, Add sheet).
///
/// Behaviour evidence: the capture ladder, many low-effort ways to log
/// (research/behaviour/02 S2, grade C–B; README Problem 3); "here's what I
/// understood", editable before saving (02 S5, C; v2 audit A1); propose,
/// confirm, learn (0011 #6). Saying, scanning and reading text are not built:
/// in the family build these modes say so and add nothing (audit pre-pass
/// FSD-3); only the demo build shows mockup A's examples.
class AddSheet extends ConsumerStatefulWidget {
  const AddSheet({super.key});

  @override
  ConsumerState<AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<AddSheet> {
  AddMode? _mode;

  /// The demo build shows mockup A's example results; the family build
  /// matches nothing, because nothing reads text, speech or barcodes yet.
  late final bool _demo;

  /// "Type it". In the demo it starts with the demo's words, so the field
  /// and the match agree; in the family build it starts empty.
  late final TextEditingController _typed;

  /// "Say it": the keyboard's microphone types into this field. In the demo
  /// it starts with what the demo heard; in the family build it is empty.
  late final TextEditingController _said;

  @override
  void initState() {
    super.initState();
    _demo = ref.read(demoContentProvider);
    _typed = TextEditingController(text: _demo ? LogDemo.typedExample : '');
    _said = TextEditingController(text: _demo ? LogDemo.results[AddMode.say]!.label : '');
  }

  @override
  void dispose() {
    _typed.dispose();
    _said.dispose();
    _field.dispose();
    super.dispose();
  }

  /// Items the person took out of a result with ×, by mode (audit A1:
  /// "here's what I understood", editable before anything is saved).
  final _removed = <AddMode, Set<int>>{};

  /// The text field to send "Change" to.
  final _field = FocusNode();

  void _toggle(AddMode mode) => setState(() => _mode = _mode == mode ? null : mode);

  /// Adds [items] to today at the clock's time (audit pre-pass FSD-4: a
  /// usual at 08:30 and one at 19:15 are two eating occasions), closes the
  /// sheet on Today and names the last item, with Nouri's one line back
  /// (log_feedback.dart).
  void _add(List<LoggedItem> items) {
    if (items.isEmpty) return;
    final today = ref.read(todayProvider.notifier);
    final time = today.now();
    ref
        .read(logFeedbackProvider)
        .log(log: () => today.addItems([for (final item in items) item.at(time)]), added: 'Added: ${items.last.name}');
    context.go(Routes.today);
  }

  List<LoggedItem> _kept(AddMode mode) => [
    for (final (i, item) in LogDemo.results[mode]!.items.indexed)
      if (!(_removed[mode]?.contains(i) ?? false)) item,
  ];

  /// Whether [text] is the demo's [phrase] or a start of it of at least 3
  /// letters ("o" alone matched an omelette before: audit pre-pass FSD-3).
  static bool _demoWords(String text, String phrase) {
    final words = text.trim().toLowerCase();
    return words.length >= 3 && phrase.toLowerCase().startsWith(words);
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
        if (mode == null) ...[
          UsualsGrid(usuals: LogDemo.usuals, onAdd: (item) => _add([item])),
          // Yesterday's meals, remembered roughly (audit A3).
          NouriButton(
            label: 'Add yesterday, roughly',
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.medium,
            expand: true,
            onPressed: () => context.pushReplacement(Routes.recall),
          ),
        ] else
          ListenableBuilder(
            listenable: Listenable.merge([_typed, _said]),
            builder: (context, _) => ModeResult(
              result: LogDemo.results[mode]!,
              // Only the demo build matches, and only the demo's own words or
              // a start of them: nothing parses text, speech or barcodes yet.
              matched:
                  _demo &&
                  switch (mode) {
                    AddMode.type => _demoWords(_typed.text, LogDemo.typedExample),
                    AddMode.say => _demoWords(_said.text, LogDemo.results[AddMode.say]!.label),
                    AddMode.scan => true,
                  },
              unmatchedNote: mode == AddMode.scan
                  ? "Nouri can't scan barcodes yet, so nothing is added."
                  : "Nouri can't read your own words yet, so nothing is matched or added.",
              input: switch (mode) {
                AddMode.type => TypedInput(controller: _typed, focusNode: _field),
                AddMode.say => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: NouriSpace.x12,
                  children: [
                    const DictationHint(),
                    TypedInput(controller: _said, label: 'Say what you ate', focusNode: _field),
                  ],
                ),
                AddMode.scan => null,
              },
              items: _kept(mode),
              onRemove: (item) =>
                  setState(() => (_removed[mode] ??= {}).add(LogDemo.results[mode]!.items.indexOf(item))),
              changeLabel: mode == AddMode.scan ? 'Not this? Type it' : 'Change',
              onChange: () => mode == AddMode.scan ? setState(() => _mode = AddMode.type) : _field.requestFocus(),
              onAdd: () => _add(_kept(mode)),
            ),
          ),
      ],
    );
  }
}
