// TEMPORARY. Shared by the placeholder screens until every feature agent has
// replaced theirs; then delete this file. Owned by the lead.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/design.dart';

/// A tab screen that is not built yet: the real header, then a note.
class PlaceholderTabScreen extends StatelessWidget {
  const PlaceholderTabScreen({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.owner,
    this.trailing,
    this.trailingPlacement = HeaderTrailing.besideAll,
  });

  final String eyebrow;
  final String title;

  /// The feature agent that replaces the screen, for example `today_log`.
  final String owner;
  final Widget? trailing;
  final HeaderTrailing trailingPlacement;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ScreenHeader(eyebrow: eyebrow, title: title, trailing: trailing, trailingPlacement: trailingPlacement),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
          child: _PlaceholderNote(owner: owner),
        ),
      ],
    );
  }
}

/// A full-screen page that is not built yet: a back button, title and note,
/// under the dish picture when there is one.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.owner,
    required this.fallback,
    this.picture,
  });

  final String title;
  final String owner;

  /// Where Back goes when there is nothing to pop (the page was opened by URL).
  final String fallback;

  /// Illustration id for a 360 px header picture (Recipe).
  final String? picture;

  @override
  Widget build(BuildContext context) {
    final top = NouriInsets.top(context);
    final back = NouriIconButton(
      icon: NouriIcons.back,
      semanticLabel: 'Back',
      style: picture == null ? NouriIconButtonStyle.plain : NouriIconButtonStyle.floating,
      onPressed: () => context.canPop() ? context.pop() : context.go(fallback),
    );
    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.only(top: picture == null ? top + 56 : 0),
            children: [
              if (picture case final id?) SizedBox(height: 360, child: Illustration.id(id)),
              Padding(
                padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: NouriSpace.x24,
                  children: [
                    Text(title, style: NouriText.display),
                    _PlaceholderNote(owner: owner),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: picture == null ? top + 6 : top + 8,
            left: picture == null ? NouriSpace.x8 : NouriSpace.gutter,
            child: back,
          ),
        ],
      ),
    );
  }
}

/// A sheet that is not built yet.
class PlaceholderSheet extends StatelessWidget {
  const PlaceholderSheet({super.key, required this.title, required this.owner});

  final String title;
  final String owner;

  @override
  Widget build(BuildContext context) =>
      NouriSheet(title: title, children: [_PlaceholderNote(owner: owner)]);
}

class _PlaceholderNote extends StatelessWidget {
  const _PlaceholderNote({required this.owner});

  final String owner;

  @override
  Widget build(BuildContext context) => NouriDashedCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Text(
          'Placeholder. The $owner agent builds this screen.',
          style: NouriText.caption.copyWith(color: NouriColors.textMuted),
        ),
      );
}
