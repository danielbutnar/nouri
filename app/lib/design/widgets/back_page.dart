import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';
import 'section_header.dart';

/// A full page above the tabs with the visible way back of mockup A's
/// inner pages (Household, Food preferences): a 56 px bar with the back
/// button, the eyebrow and the serif title, then [children], scrolling.
class NouriBackPage extends StatelessWidget {
  const NouriBackPage({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.onBack,
    required this.children,
  });

  final String eyebrow;
  final String title;
  final VoidCallback onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: NouriInsets.top(context)),
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: NouriIconButton(icon: NouriIcons.back, semanticLabel: 'Back', onPressed: onBack),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x4,
                  children: [
                    Eyebrow(eyebrow),
                    Text(title, style: NouriText.display),
                  ],
                ),
              ),
            ),
            ...children,
            SizedBox(height: NouriInsets.bottom(context) + NouriSpace.x32),
          ],
        ),
      ),
    );
  }
}
