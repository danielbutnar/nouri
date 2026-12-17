import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../voice/dictation.dart';
import '../log_demo.dart';

/// The big dark "Take a photo" card with a bowl peeking in from the right.
class PhotoCard extends StatelessWidget {
  const PhotoCard({super.key, required this.onTap});

  final VoidCallback onTap;

  /// Ink at 45 %, fading out by 80 % (CSS `linear-gradient(90deg, ...)`).
  static const _shade = LinearGradient(stops: [0.45, 0.8], colors: [NouriColors.ink, Color.fromRGBO(37, 29, 23, 0)]);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 128,
      child: NouriTap(
        onTap: onTap,
        color: NouriColors.ink,
        borderRadius: BorderRadius.circular(NouriRadius.card),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -40,
              top: -36,
              width: 200,
              height: 200,
              child: Illustration(Picture.ciorbaBurta, borderRadius: BorderRadius.circular(100)),
            ),
            const Positioned.fill(
              child: DecoratedBox(decoration: BoxDecoration(gradient: _shade)),
            ),
            Positioned(
              left: NouriSpace.x20,
              top: 0,
              bottom: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x4,
                children: [
                  Row(
                    spacing: NouriSpace.x8,
                    children: [
                      const NouriIcon(NouriIcons.camera, size: 22, strokeWidth: 1.8, color: NouriColors.surface),
                      Text('Take a photo', style: NouriText.title.copyWith(color: NouriColors.surface)),
                    ],
                  ),
                  Text(
                    'Nouri guesses, you confirm',
                    style: NouriText.caption.inButton.copyWith(color: NouriColors.onInkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of the three quick ways to log: icon over a label, ink when chosen.
class ModeButton extends StatelessWidget {
  const ModeButton({super.key, required this.icon, required this.label, required this.selected, required this.onTap});

  final NouriIconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? NouriColors.surface : NouriColors.ink;
    return SizedBox(
      height: 72,
      child: NouriTap(
        onTap: onTap,
        selected: selected,
        color: selected ? NouriColors.ink : NouriColors.surface,
        border: const BorderSide(color: NouriColors.lineRule),
        borderRadius: BorderRadius.circular(NouriRadius.medium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: NouriSpace.x4,
          children: [
            NouriIcon(icon, size: 22, strokeWidth: 1.8, color: foreground),
            Text(label, style: NouriText.label.inButton.copyWith(color: foreground)),
          ],
        ),
      ),
    );
  }
}

/// "Quick add · example meals": three tiles that add straight to today
/// (mockup A's examples until Nouri learns the person's own usuals).
class UsualsGrid extends StatelessWidget {
  const UsualsGrid({super.key, required this.usuals, required this.onAdd});

  final List<LoggedItem> usuals;
  final ValueChanged<LoggedItem> onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        const Eyebrow('Quick add · example meals'),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x8,
            children: [
              for (final item in usuals)
                Expanded(
                  child: _UsualTile(item: item, onTap: () => onAdd(item)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UsualTile extends StatelessWidget {
  const _UsualTile({required this.item, required this.onTap});

  final LoggedItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NouriTap(
      onTap: onTap,
      color: NouriColors.surface,
      border: const BorderSide(color: NouriColors.lineRule),
      borderRadius: BorderRadius.circular(NouriRadius.medium),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(NouriSpace.x8, NouriSpace.x8, NouriSpace.x8, NouriSpace.x12),
        child: Column(
          spacing: NouriSpace.x8,
          children: [
            SizedBox(
              height: 72,
              child: Illustration.id(
                item.picture,
                background: NouriColors.fillThumb,
                borderRadius: BorderRadius.circular(NouriRadius.image),
              ),
            ),
            Text(item.name, textAlign: TextAlign.center, style: NouriText.captionStrong.inButton),
          ],
        ),
      ),
    );
  }
}

/// What Nouri heard, scanned or matched, with "Add to today". Each item it
/// understood is a chip with × , and "Change" goes back to the words, so a
/// parse is confirmed before anything is saved (research/behaviour/02 S5;
/// 0011 point 6: propose, confirm).
class ModeResult extends StatelessWidget {
  const ModeResult({
    super.key,
    required this.result,
    required this.onAdd,
    required this.items,
    required this.onRemove,
    required this.changeLabel,
    required this.onChange,
    this.input,
    this.matched = true,
    this.unmatchedNote = "Nouri can't read your own words yet, so nothing is matched or added.",
  });

  final LogSuggestion result;
  final VoidCallback onAdd;

  /// The items still in the result (the person can take some out).
  final List<LoggedItem> items;
  final ValueChanged<LoggedItem> onRemove;
  final String changeLabel;
  final VoidCallback onChange;

  /// The text field for "Type it" and "Say it".
  final Widget? input;

  /// False once the person's own words replace the demo's: nothing reads
  /// them yet, so no match and no "Add to today" is shown rather than a
  /// match for words they did not say.
  final bool matched;

  /// What the card says when nothing is matched. It names no other place to
  /// log: the usuals are hidden while a mode is open (audit pre-pass BC-7).
  final String unmatchedNote;

  @override
  Widget build(BuildContext context) {
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x12,
        children: [
          ?input,
          if (!matched)
            NouriNote(text: unmatchedNote)
          else ...[
            Row(
              spacing: NouriSpace.x12,
              children: [
                SizedBox.square(
                  dimension: 56,
                  child: Illustration.id(
                    result.picture,
                    background: NouriColors.fillThumb,
                    borderRadius: BorderRadius.circular(NouriRadius.small),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: NouriSpace.x2,
                    children: [
                      // Recognition is not built: every result is mockup A's example.
                      Eyebrow('Example · ${result.title}'),
                      Text(result.label, style: NouriText.bodyStrong),
                      Text(result.note, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
            if (result.items.length > 1)
              Wrap(
                spacing: NouriSpace.x8,
                runSpacing: NouriSpace.x8,
                children: [for (final item in items) _ItemChip(name: item.name, onRemove: () => onRemove(item))],
              ),
            Row(
              spacing: NouriSpace.x8,
              children: [
                Expanded(
                  child: NouriButton(
                    label: 'Add to today',
                    onPressed: items.isEmpty ? null : onAdd,
                    size: NouriButtonSize.medium,
                    expand: true,
                  ),
                ),
                NouriButton(
                  label: changeLabel,
                  variant: NouriButtonVariant.secondary,
                  onPressed: onChange,
                  size: NouriButtonSize.medium,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One understood item with a × to take it out.
class _ItemChip extends StatelessWidget {
  const _ItemChip({required this.name, required this.onRemove});

  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
    height: NouriSize.touch,
    padding: const EdgeInsets.only(left: NouriSpace.x12),
    decoration: BoxDecoration(color: NouriColors.oliveTint, borderRadius: BorderRadius.circular(NouriSize.touch / 2)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: NouriText.label.copyWith(color: NouriColors.oliveDeep)),
        NouriIconButton(
          icon: NouriIcons.close,
          semanticLabel: 'Take out $name',
          iconSize: 14,
          color: NouriColors.oliveDeep,
          onPressed: onRemove,
        ),
      ],
    ),
  );
}

/// "What did you eat?" with a 44 px text field. It takes keyboard
/// dictation like typing ("Say it" uses it with the keyboard's microphone).
class TypedInput extends StatelessWidget {
  const TypedInput({super.key, required this.controller, this.label = 'What did you eat?', this.focusNode});

  final TextEditingController controller;
  final String label;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(NouriRadius.small),
      borderSide: const BorderSide(color: NouriColors.outline),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x4,
      children: [
        Eyebrow(label),
        // CSS: a 44 px content box plus its 1 px border.
        SizedBox(
          height: NouriSize.touch + 2,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            style: NouriText.body,
            cursorColor: NouriColors.ink,
            keyboardType: DictationInput.keyboardType,
            textCapitalization: DictationInput.textCapitalization,
            autocorrect: DictationInput.autocorrect,
            enableSuggestions: DictationInput.enableSuggestions,
            inputFormatters: DictationInput.inputFormatters,
            decoration: InputDecoration(
              filled: true,
              fillColor: NouriColors.paperRaised,
              isCollapsed: true,
              // The outline already insets the text by 4 px; with 9 more the text
              // starts 13 px in, like the mockup's 1 px border plus 12 px padding.
              contentPadding: const EdgeInsets.fromLTRB(9, 12, 9, 12),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(borderSide: const BorderSide(color: NouriColors.ink)),
            ),
          ),
        ),
      ],
    );
  }
}
