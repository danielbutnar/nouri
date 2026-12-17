// What the family build shows while its data files load at start (the food
// table, the recipes and the shopping classes, data/catalog.dart): the
// paper background, the name and one quiet line, so no screen ever shows
// demo content first. If a file cannot be read, one plain sentence.
import 'package:material_ui/material_ui.dart';

import '../design/design.dart';

class DataLoadingScreen extends StatelessWidget {
  const DataLoadingScreen({super.key, this.failed = false});

  /// The data could not be read: say so instead of a spinner.
  final bool failed;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: NouriColors.paper,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: NouriSpace.x16,
            children: [
              Text('Nouri', style: NouriText.display),
              if (!failed)
                const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: NouriColors.olive),
                ),
              Semantics(
                liveRegion: true,
                child: Text(
                  failed
                      ? 'Nouri could not read its recipes and food data. Close the app and open it again; '
                            'nothing of yours is lost.'
                      : 'Getting your recipes ready',
                  textAlign: TextAlign.center,
                  style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
