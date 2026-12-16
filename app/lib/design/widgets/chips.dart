import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'dashed_border.dart';
import 'tap.dart';

enum ChipTone {
  /// Selected is ink, unselected is surface with an outline ("Or was it", start day).
  ink,

  /// Selected is a paprika tint, unselected is transparent (dislikes in Me).
  paprika,
}

/// A 44 px single-choice chip.
class NouriChoiceChip extends StatelessWidget {
  const NouriChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tone = ChipTone.ink,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, line) = switch ((tone, selected)) {
      (ChipTone.ink, true) => (NouriColors.ink, NouriColors.surface, NouriColors.ink),
      (ChipTone.ink, false) => (NouriColors.surface, NouriColors.ink, NouriColors.outline),
      (ChipTone.paprika, true) => (NouriColors.paprikaTint, NouriColors.paprikaDeep, NouriColors.paprikaTintLine),
      (ChipTone.paprika, false) => (Colors.transparent, NouriColors.textMuted, NouriColors.outline),
    };
    return SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: onTap,
        selected: selected,
        color: background,
        border: BorderSide(color: line),
        borderRadius: BorderRadius.circular(NouriSize.touch / 2),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tone == ChipTone.ink ? 16 : 14),
          child: Center(
            widthFactor: 1,
            child: Text(label, maxLines: 1, style: NouriText.label.copyWith(color: foreground)),
          ),
        ),
      ),
    );
  }
}

/// A 44 px chip with a tick, for things that can be added or left out
/// ("Also on the tray": bread slice, hot pepper).
class NouriCheckChip extends StatelessWidget {
  const NouriCheckChip({super.key, required this.label, required this.checked, required this.onTap});

  final String label;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = checked ? NouriColors.oliveDeep : NouriColors.textSecondary;
    return SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: onTap,
        selected: checked,
        color: checked ? NouriColors.oliveTint : Colors.transparent,
        border: BorderSide(color: checked ? NouriColors.oliveTintLine : NouriColors.outline),
        borderRadius: BorderRadius.circular(NouriSize.touch / 2),
        child: Padding(
          padding: const EdgeInsets.only(left: 10, right: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: NouriSpace.x6,
            children: [
              Opacity(
                opacity: checked ? 1 : 0,
                child: NouriIcon(NouriIcons.check, size: 16, strokeWidth: 2.4, color: foreground),
              ),
              Text(label, maxLines: 1, style: NouriText.label.copyWith(color: foreground)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A 44 px quick reply in chat: paprika outline, 15/600.
class NouriReplyChip extends StatelessWidget {
  const NouriReplyChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: onTap,
        border: const BorderSide(color: NouriColors.paprika, width: 1.5),
        borderRadius: BorderRadius.circular(NouriSize.touch / 2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Center(
            widthFactor: 1,
            child: Text(label, maxLines: 1, style: NouriText.bodyStrong.copyWith(color: NouriColors.paprikaText)),
          ),
        ),
      ),
    );
  }
}

enum TagStyle {
  /// "Fixed": olive tint, 13/600, 4 x 12 padding, 12 px corners.
  status,

  /// "Draft": dashed outline, 13/600.
  draft,

  /// A value such as "380–450 kcal": paper fill, 13/600.
  value,

  /// "At home": olive tint, 12/600, 2 x 8 padding, 8 px corners.
  small,

  /// "Just added": like [small] without vertical padding, sits in a text line.
  inline,
}

/// A static label. Not tappable.
class NouriTag extends StatelessWidget {
  const NouriTag(this.label, {super.key, this.style = TagStyle.status});

  final String label;
  final TagStyle style;

  @override
  Widget build(BuildContext context) {
    switch (style) {
      case TagStyle.draft:
        return DashedBorder(
          color: NouriColors.outlineDraftStrong,
          borderRadius: BorderRadius.circular(NouriRadius.small),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 11),
            child: Text(label, style: NouriText.captionStrong.copyWith(color: NouriColors.textSecondary)),
          ),
        );
      case TagStyle.status || TagStyle.value:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: style == TagStyle.status ? NouriColors.oliveTint : NouriColors.paper,
            borderRadius: BorderRadius.circular(NouriRadius.small),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            child: Text(
              label,
              style: NouriText.captionStrong.copyWith(
                color: style == TagStyle.status ? NouriColors.oliveDeep : NouriColors.ink,
              ),
            ),
          ),
        );
      case TagStyle.small || TagStyle.inline:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: NouriColors.oliveTint,
            borderRadius: BorderRadius.circular(NouriRadius.tag),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: style == TagStyle.small ? 2 : 0, horizontal: 8),
            child: Text(label, style: NouriText.tag.copyWith(color: NouriColors.oliveDeep)),
          ),
        );
    }
  }
}
