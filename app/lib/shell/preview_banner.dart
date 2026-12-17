// The preview build's mark (data/preview_build.dart): a thin dark band
// across the top of every screen, in the person's language, so the preview
// at /nouri/preview/ is never taken for the family app. It wraps the whole
// app (app.dart), so it is above everything the app shows: setup, the
// loading and failure screens and the emergency screen included. It takes
// the status bar's space, and the app below is told the size that is left,
// so every screen lays out as it does without the banner, only shorter.
import 'package:material_ui/material_ui.dart';

import '../design/design.dart';

/// The banner's words.
String previewBannerText({required bool romanian}) =>
    romanian ? 'Previzualizare: funcții încă în verificare' : 'Preview: features still being checked';

class PreviewBanner extends StatelessWidget {
  const PreviewBanner({required this.romanian, required this.child, super.key});

  final bool romanian;

  /// The app (it reads the [MediaQuery] given here).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context) ?? MediaQueryData.fromView(View.of(context));
    return MediaQuery(
      data: media,
      child: ColoredBox(
        color: NouriColors.ink,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.only(top: media.padding.top),
              child: Semantics(
                container: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(
                    previewBannerText(romanian: romanian),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: NouriText.tag.copyWith(color: NouriColors.surface, decoration: TextDecoration.none),
                  ),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => MediaQuery(
                  data: media
                      .removePadding(removeTop: true)
                      .removeViewPadding(removeTop: true)
                      .copyWith(size: constraints.biggest),
                  // A semantics boundary of its own: the app's routes block
                  // the semantics of what is painted before them up to the
                  // nearest boundary, which would hide the banner from
                  // screen readers.
                  child: Semantics(container: true, child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
