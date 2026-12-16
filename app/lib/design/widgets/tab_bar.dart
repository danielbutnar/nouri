import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'tap.dart';

/// One tab of the bottom bar.
class NouriTabItem {
  const NouriTabItem({required this.icon, required this.label});

  final NouriIconData icon;
  final String label;
}

/// The bottom tab bar: two tabs, the raised paprika Add button, two tabs.
///
/// The widget is [overhang] px taller than the bar so the Add button, which
/// rises above the bar's top edge, stays tappable all over. Place it at the
/// bottom of a [Stack]; the transparent overhang lets taps through.
class NouriTabBar extends StatelessWidget {
  const NouriTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
    required this.onAdd,
    this.addLabel = 'Add a meal',
  }) : assert(tabs.length == 4);

  /// How far the Add button rises above the bar (mockup: 60 px button,
  /// `margin-top: -24px`, centred in the 56 px row).
  static const double overhang = 14;

  /// Height of the bar itself, below the overhang.
  static double barHeight(BuildContext context) => NouriSize.tabRow + NouriInsets.bottom(context);

  final List<NouriTabItem> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final String addLabel;

  @override
  Widget build(BuildContext context) {
    Widget tab(int index) => _Tab(item: tabs[index], selected: index == currentIndex, onTap: () => onSelect(index));
    return SizedBox(
      height: overhang + barHeight(context),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            top: overhang,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: NouriColors.paperRaised,
                border: Border(top: BorderSide(color: NouriColors.lineRule)),
              ),
            ),
          ),
          Positioned(
            top: overhang,
            left: 0,
            right: 0,
            height: NouriSize.tabRow,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  tab(0),
                  tab(1),
                  const SizedBox(width: _AddButton.size),
                  tab(2),
                  tab(3),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: _AddButton(onTap: onAdd, label: addLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.selected, required this.onTap});

  final NouriTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? NouriColors.ink : NouriColors.textMuted;
    return SizedBox(
      width: 68,
      height: NouriSize.tabRow,
      child: NouriTap(
        onTap: onTap,
        selected: selected,
        borderRadius: BorderRadius.circular(NouriRadius.medium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: NouriSpace.x2,
          children: [
            NouriIcon(item.icon, size: 24, strokeWidth: 1.7, color: color, round: true),
            Text(item.label, style: (selected ? NouriText.tabSelected : NouriText.tab).copyWith(color: color)),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: selected ? NouriColors.paprika : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, required this.label});

  static const double size = 60;

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: NouriTap(
        onTap: onTap,
        semanticLabel: label,
        color: NouriColors.paprika,
        border: const BorderSide(color: NouriColors.paper, width: 4),
        borderRadius: BorderRadius.circular(size / 2),
        shadows: NouriShadows.addButton,
        child: const Center(
          child: NouriIcon(NouriIcons.plus, size: 24, strokeWidth: 2.2, color: NouriColors.surface, round: true),
        ),
      ),
    );
  }
}
