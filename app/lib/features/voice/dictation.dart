// Voice through the phone keyboard's own microphone (research/logging/
// l5-romanian-voice.md, route 1). The iPhone keyboard's dictation covers
// Romanian and types into any text field, so Nouri has no mic button of its
// own and never touches audio: a Web Speech mic is probably unusable in a
// Home Screen web app (WebKit bug 225298). Nouri shows a one-time hint and
// text fields that take dictated text like typed text.
//
// Still open (l5 section 5): Daniel's phrase test of Romanian dictation in
// Nouri's own field on his iPhone (9 phrases). Until it passes, the hint
// names no language: it promises nothing about Romanian. If the test fails,
// the hint says "speak in English" instead (Daniel's rule).
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/storage/records.dart';
import '../../design/design.dart';

/// Whether the dictation hint was dismissed, version 1: `{"seen": true}`.
final dictationHintRecord = RecordType<bool>(
  key: 'dictationHint',
  version: 1,
  encode: (seen) => {'seen': seen},
  decode: (data) => data['seen'] as bool,
);

final dictationHintSeenProvider = NotifierProvider<DictationHintController, bool>(DictationHintController.new);

class DictationHintController extends Notifier<bool> with PersistedNotifier<bool> {
  @override
  RecordType<bool> get record => dictationHintRecord;

  @override
  bool build() => loadStored() ?? false;

  /// The hint has done its job: "Got it", or the person sent words.
  void seen() {
    if (!state) state = true;
  }
}

/// The hint's text: neutral about language until Daniel's Romanian phrase
/// test passes (research/logging/l5-romanian-voice.md section 5).
const dictationHintText = 'Tap the microphone on your keyboard and say what you ate.';

/// The one-time hint: tap the keyboard's microphone. Gone for good after
/// "Got it" (on Tell Nouri and on the Add sheet alike).
class DictationHint extends ConsumerWidget {
  const DictationHint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(dictationHintSeenProvider)) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(NouriSpace.x12, NouriSpace.x8, NouriSpace.x8, NouriSpace.x8),
      decoration: BoxDecoration(color: NouriColors.fillMuted, borderRadius: BorderRadius.circular(NouriRadius.medium)),
      child: Row(
        spacing: NouriSpace.x8,
        children: [
          const NouriIcon(NouriIcons.mic, size: 18, strokeWidth: 1.8, color: NouriColors.textNote),
          Expanded(
            child: Text(dictationHintText, style: NouriText.caption.copyWith(color: NouriColors.textNote)),
          ),
          SizedBox(
            height: NouriSize.touch,
            child: NouriTap(
              onTap: ref.read(dictationHintSeenProvider.notifier).seen,
              color: NouriColors.surface,
              borderRadius: BorderRadius.circular(NouriRadius.small),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
                child: Center(widthFactor: 1, child: Text('Got it', style: NouriText.label)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Text field settings that let keyboard dictation through: the system
/// keyboard with suggestions and autocorrect on (dictation runs through the
/// same input path), sentence capitals, and no input formatters that could
/// cut a dictated phrase while it is still being composed.
abstract final class DictationInput {
  static const keyboardType = TextInputType.text;
  static const textCapitalization = TextCapitalization.sentences;
  static const autocorrect = true;
  static const enableSuggestions = true;
  static const List<TextInputFormatter> inputFormatters = [];
}

/// A rounded multi-line field for words to Nouri, typed or dictated.
class DictationField extends StatelessWidget {
  const DictationField({super.key, required this.controller, required this.hint, this.onSubmitted});

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(NouriSize.touch / 2),
      borderSide: const BorderSide(color: NouriColors.outline),
    );
    return TextField(
      controller: controller,
      style: NouriText.body,
      cursorColor: NouriColors.ink,
      minLines: 1,
      maxLines: 4,
      keyboardType: DictationInput.keyboardType,
      textCapitalization: DictationInput.textCapitalization,
      autocorrect: DictationInput.autocorrect,
      enableSuggestions: DictationInput.enableSuggestions,
      inputFormatters: DictationInput.inputFormatters,
      textInputAction: TextInputAction.send,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: NouriText.body.copyWith(color: NouriColors.textMuted),
        filled: true,
        fillColor: NouriColors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16, vertical: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: NouriColors.ink)),
      ),
    );
  }
}
