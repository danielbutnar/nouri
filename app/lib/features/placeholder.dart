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
  });

  final String eyebrow;
  final String title;

  /// The feature agent that replaces the screen, for example `today_log`.
  final String owner;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ScreenHeader(eyebrow: eyebrow, title: title, trailing: trailing),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
          child: _PlaceholderNote(owner: owner),
        ),
      ],
    );
  }
}

/// A full-screen page that is not built yet: a back button, title and note.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title, required this.owner, required this.fallback});

  final String title;
  final String owner;

  /// Where Back goes when there is nothing to pop (the page was opened by URL).
  final String fallback;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(top: NouriInsets.top(context)),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                height: 56,
                child: NouriIconButton(
                  icon: NouriIcons.back,
                  semanticLabel: 'Back',
                  onPressed: () => context.canPop() ? context.pop() : context.go(fallback),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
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
