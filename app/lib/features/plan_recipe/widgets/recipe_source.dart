import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../design/design.dart';

/// Opens a source link outside the app. Tests replace it.
final openLinkProvider = Provider<Future<bool> Function(Uri url)>(
  (ref) =>
      (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);

/// Readable licence names for the SPDX ids recipes carry.
const licenceNames = {
  'public-domain': 'public domain',
  'CC0-1.0': 'CC0 1.0',
  'Unlicense': 'the Unlicense (public domain)',
  'MIT': 'the MIT licence',
  'CC-BY-3.0': 'CC BY 3.0',
  'CC-BY-4.0': 'CC BY 4.0',
  'CC-BY-SA-3.0': 'CC BY-SA 3.0',
  'CC-BY-SA-4.0': 'CC BY-SA 4.0',
  'LicenseRef-none-private-use': 'no licence: kept for private use only',
};

/// "Checked, not yet cooked" or "Cook-tested" (knowledge/recipes/README.md,
/// the quality ladder).
String qualityLabel(RecipeQuality quality) =>
    quality.ladder == 'cook-tested' ? 'Cook-tested by a person' : 'Checked, not yet cooked';

/// Where a catalogue recipe comes from and how sure Nouri is of it: the
/// quality ladder, the source's own evidence of taste (0008), the credit,
/// licence and link, what Nouri changed (CC BY and CC BY-SA ask for credit
/// and a note of changes), whether it is a private recipe kept on this
/// device only, and the food tables the numbers are computed from (CIQUAL's
/// licence asks for its citation wherever its values are shown).
class RecipeSourceSection extends ConsumerWidget {
  const RecipeSourceSection({super.key, required this.library, required this.recipeId});

  final RecipeLibrary library;
  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipe = library.recipes[recipeId]!;
    final source = recipe.source;
    final muted = NouriText.caption.copyWith(color: NouriColors.textSecondary);
    final private = library.isPrivate(recipeId);
    final tables = {
      ...?library.perServing(recipeId)['energy_kcal']?.sources,
      ...?library.perServing(recipeId)['protein_g']?.sources,
    };
    final citations = [
      library.foods.sources['ciqual']!,
      if (tables.any((s) => s.startsWith('usda:')) && library.foods.sources['usda'] != null)
        library.foods.sources['usda']!,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Semantics(header: true, child: Text('Source and quality', style: NouriText.title)),
        NouriNote(
          text: recipe.quality.ladder == 'cook-tested'
              ? '${qualityLabel(recipe.quality)}. Why this recipe: ${recipe.quality.note}'
              : '${qualityLabel(recipe.quality)}: Nouri checked the amounts, steps and tags against the source; '
                    'nobody has cooked it for Nouri yet. Why this recipe: ${recipe.quality.note}',
        ),
        Text('From ${source.credit}.', style: NouriText.body),
        Text(
          'Licence: ${licenceNames[source.licence] ?? source.licence}.'
          '${private ? ' A private recipe: it stays on this phone and is never in the public app.' : ''}',
          style: muted,
        ),
        if (source.changed) Text('Changed by Nouri: ${source.changes.join(' ')}', style: muted),
        Align(
          alignment: Alignment.centerLeft,
          child: NouriPill(
            label: const Text('Open the source'),
            style: NouriPillStyle.outline,
            onPressed: () => ref.read(openLinkProvider)(Uri.parse(source.url)),
          ),
        ),
        Text(
          // No range is shown when an ingredient has no value (recipe_parts):
          // then the note says so instead of claiming a computed number.
          library.nutrientSource(recipeId) == null
              ? 'Energy and protein per portion are not shown yet: at least one ingredient has no value in '
                    'the food table (${citations.join('; ')}).'
              : 'Energy and protein per portion are computed by Nouri from the ingredients, using '
                    '${citations.join('; ')}.',
          style: NouriText.caption.copyWith(color: NouriColors.textMuted),
        ),
      ],
    );
  }
}
