import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';

/// A go_router page that shows its child as a Nouri bottom sheet over the
/// current screen: scrim, drag to dismiss, raised paper with 28 px corners.
class SheetPage<T> extends Page<T> {
  const SheetPage({required this.child, super.key, super.name, super.arguments, super.restorationId});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => ModalBottomSheetRoute<T>(
    settings: this,
    builder: (_) => child,
    isScrollControlled: true,
    useSafeArea: false,
    showDragHandle: false,
    backgroundColor: NouriColors.paperRaised,
    modalBarrierColor: NouriColors.scrim,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(NouriRadius.sheet))),
    constraints: const BoxConstraints(),
  );
}

/// The content scaffold of a bottom sheet: drag handle, title (with an
/// optional subtitle), close button, then [children] spaced by [gap].
/// Mockup: `padding: 8px 20px 34px; gap: 16px` (the swap sheet uses 12).
class NouriSheet extends StatelessWidget {
  const NouriSheet({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.gap = NouriSpace.x16,
    this.showClose = true,
    this.scrollable = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final double gap;

  /// The delete confirmation has no close button.
  final bool showClose;

  /// The sheet scrolls when it is taller than the screen (a small phone or
  /// large text), so its last button stays reachable. Off by default: a
  /// sheet with a flexible child sizes it to the screen instead.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: NouriText.title)),
        if (subtitle case final text?) Text(text, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
      ],
    );
    final sheet = Padding(
      padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, NouriInsets.bottom(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          const Center(child: _DragHandle()),
          if (showClose)
            Row(
              children: [
                Expanded(child: heading),
                Transform.translate(
                  offset: const Offset(10, 0),
                  child: NouriIconButton(
                    icon: NouriIcons.close,
                    semanticLabel: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ],
            )
          else
            heading,
          ...children,
        ],
      ),
    );
    return scrollable ? SingleChildScrollView(child: sheet) : sheet;
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 5,
    decoration: BoxDecoration(color: NouriColors.outline, borderRadius: BorderRadius.circular(3)),
  );
}
