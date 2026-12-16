// The rows of Me's setting cards. A card stacks rows with a 1 px divider
// between them (mockup: `border-top: 1px solid #ECE4D7`).
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// A white card holding setting rows, 16 px in from its edges.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
    child: NouriCard(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[if (i > 0) const CardDivider(), row],
        ],
      ),
    ),
  );
}

/// Title with an optional muted line below, as text inside a button.
class _RowText extends StatelessWidget {
  const _RowText({required this.title, this.subtitle, this.titleColor = NouriColors.ink});

  final String title;
  final String? subtitle;
  final Color titleColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: NouriSpace.x2,
    children: [
      Text(title, style: NouriText.bodyStrong.inButton.copyWith(color: titleColor)),
      if (subtitle case final text?)
        Text(text, style: NouriText.caption.inButton.copyWith(color: NouriColors.textMuted)),
    ],
  );
}

/// A whole row that is one button: text on the left, [trailing] on the
/// right. 64 px tall with a subtitle, 56 px without.
class SettingsTapRow extends StatelessWidget {
  const SettingsTapRow({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.titleColor = NouriColors.ink,
    this.gap = NouriSpace.x12,
    this.toggled,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;
  final Color titleColor;

  /// Space between the text and [trailing] (16 beside a switch).
  final double gap;

  /// For switch rows: announced as on or off.
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final row = NouriTap(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: subtitle == null ? 56 : 64, minWidth: double.infinity),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
          child: Row(
            spacing: gap,
            children: [
              Expanded(
                child: _RowText(title: title, subtitle: subtitle, titleColor: titleColor),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
    return toggled == null ? row : Semantics(toggled: toggled, child: row);
  }
}

/// A row that is a switch ("Numbers", "Garmin").
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SettingsTapRow(
    title: title,
    subtitle: subtitle,
    onTap: onTap,
    gap: NouriSpace.x16,
    toggled: value,
    trailing: NouriSwitch(value: value),
  );
}

/// A row with a title and a note on one baseline, and a control below
/// ("Language" over a segmented control).
class SettingsBlockRow extends StatelessWidget {
  const SettingsBlockRow({super.key, required this.title, required this.note, required this.child});

  final String title;

  /// Right-aligned: a muted caption or a quote.
  final Widget note;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: NouriText.bodyStrong),
            note,
          ],
        ),
        child,
      ],
    ),
  );
}

/// The muted note on the right of a [SettingsBlockRow].
class SettingsNote extends StatelessWidget {
  const SettingsNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: NouriText.caption.copyWith(color: NouriColors.textMuted));
}

/// The 18 px chevron at the end of a row; [turns] rotates it (0.25 = open).
class RowChevron extends StatelessWidget {
  const RowChevron({super.key, this.color = NouriColors.textMuted, this.turns = 0});

  final Color color;
  final double turns;

  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: (turns * 4).round(),
    child: NouriIcon(NouriIcons.chevronRight, size: 18, strokeWidth: 1.8, color: color),
  );
}
