import 'package:flutter/widgets.dart';

import '../tokens.dart';
import '../typography.dart';

/// The small upper-case line above titles ("WEDNESDAY 16 DECEMBER").
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = NouriColors.textMuted});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: NouriText.eyebrow.copyWith(color: color));
}

/// How a tab screen header places its trailing control.
enum HeaderTrailing {
  /// Beside the eyebrow and title, bottom-aligned (Today: "Not today").
  besideAll,

  /// Beside the title only, centred on it (Plan: "7 days · Change").
  besideTitle,
}

/// The header of a tab screen: eyebrow, 34 px title and an optional control,
/// below the status bar (CSS `padding: 56px 20px 0`).
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.trailing,
    this.trailingPlacement = HeaderTrailing.besideAll,
  });

  final String eyebrow;
  final String title;
  final Widget? trailing;
  final HeaderTrailing trailingPlacement;

  @override
  Widget build(BuildContext context) {
    final titleText = Text(title, style: NouriText.display);
    // The heading is the eyebrow and the title only. The trailing control
    // stays outside it: a button inside the header node turned the heading
    // into a plain group on the web, so Today, Plan and Cook had no heading
    // (audit pre-pass A11Y-7).
    Widget heading(Widget child) => Semantics(container: true, header: true, child: child);
    final eyebrowAndTitle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NouriSpace.x4,
      children: [Eyebrow(eyebrow), titleText],
    );
    final Widget content = switch ((trailing, trailingPlacement)) {
      (null, _) => heading(eyebrowAndTitle),
      (final Widget control, HeaderTrailing.besideAll) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: NouriSpace.x16,
        children: [
          Expanded(child: heading(eyebrowAndTitle)),
          control,
        ],
      ),
      // The eyebrow sits above the title and control row, so the heading
      // node carries both texts and the eyebrow itself is not read twice.
      (final Widget control, HeaderTrailing.besideTitle) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x4,
        children: [
          ExcludeSemantics(child: Eyebrow(eyebrow)),
          Row(
            spacing: NouriSpace.x12,
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  header: true,
                  label: '${eyebrow.toUpperCase()}\n$title',
                  excludeSemantics: true,
                  child: titleText,
                ),
              ),
              control,
            ],
          ),
        ],
      ),
    };
    return Padding(
      padding: EdgeInsets.only(
        top: NouriInsets.top(context) + NouriSize.headerTop - NouriSize.statusBar,
        left: NouriSpace.gutter,
        right: NouriSpace.gutter,
      ),
      child: content,
    );
  }
}

/// A section title (22 px serif) with an optional note on the right,
/// sharing a baseline ("Earlier today · Tap a meal for details").
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.note, this.trailing});

  final String title;

  /// A 13 px muted note on the right.
  final String? note;

  /// A control on the right instead of a note.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Semantics(header: true, child: Text(title, style: NouriText.title)),
        ),
        if (note case final text?) Text(text, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
        ?trailing,
      ],
    );
  }
}

/// The eyebrow above a group of settings rows (CSS `padding: 32px 20px 8px`).
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, NouriSpace.x8),
    child: Semantics(header: true, child: Eyebrow(text)),
  );
}
