import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../design/design.dart';
import '../plan_copy.dart';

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
  'LicenseRef-nouri-own': "Nouri's own text of a classic dish (the dish and method are traditional)",
};

/// [licenceNames] in Romanian.
const licenceNamesRo = {
  'public-domain': 'domeniu public',
  'CC0-1.0': 'CC0 1.0',
  'Unlicense': 'Unlicense (domeniu public)',
  'MIT': 'licența MIT',
  'CC-BY-3.0': 'CC BY 3.0',
  'CC-BY-4.0': 'CC BY 4.0',
  'CC-BY-SA-3.0': 'CC BY-SA 3.0',
  'CC-BY-SA-4.0': 'CC BY-SA 4.0',
  'LicenseRef-none-private-use': 'fără licență: păstrată doar pentru uz privat',
  'LicenseRef-nouri-own': 'textul propriu al lui Nouri pentru un fel clasic (felul și metoda sunt tradiționale)',
};

/// "Checked, not yet cooked" or "Cook-tested" (knowledge/recipes/README.md,
/// the quality ladder).
String qualityLabel(RecipeQuality quality, {bool romanian = false}) => romanian
    ? (quality.ladder == 'cook-tested' ? 'Gătită și testată de o persoană' : 'Verificată, încă negătită')
    : quality.ladder == 'cook-tested'
    ? 'Cook-tested by a person'
    : 'Checked, not yet cooked';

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
    final ro = ref.watch(romanianProvider);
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
        Semantics(header: true, child: Text(ro ? 'Sursă și calitate' : 'Source and quality', style: NouriText.title)),
        // The source's own words (the credit, Nouri's note on why the
        // recipe was chosen, what was changed) are kept as written in the
        // recipe file, in English; the Romanian frame says so.
        NouriNote(
          text: ro
              ? (recipe.quality.ladder == 'cook-tested'
                    ? '${qualityLabel(recipe.quality, romanian: true)}. De ce această rețetă (în engleză): '
                          '${recipe.quality.note}'
                    : '${qualityLabel(recipe.quality, romanian: true)}: Nouri a verificat cantitățile, pașii și '
                          'etichetele față de sursă; nimeni nu a gătit-o încă pentru Nouri. De ce această rețetă '
                          '(în engleză): ${recipe.quality.note}')
              : recipe.quality.ladder == 'cook-tested'
              ? '${qualityLabel(recipe.quality)}. Why this recipe: ${recipe.quality.note}'
              : '${qualityLabel(recipe.quality)}: Nouri checked the amounts, steps and tags against the source; '
                    'nobody has cooked it for Nouri yet. Why this recipe: ${recipe.quality.note}',
        ),
        Text(ro ? 'Din ${source.credit}.' : 'From ${source.credit}.', style: NouriText.body),
        Text(
          ro
              ? 'Licență: ${licenceNamesRo[source.licence] ?? source.licence}.'
                    '${private ? ' O rețetă privată: rămâne pe acest telefon și nu e niciodată în aplicația publică.' : ''}'
              : 'Licence: ${licenceNames[source.licence] ?? source.licence}.'
                    '${private ? ' A private recipe: it stays on this phone and is never in the public app.' : ''}',
          style: muted,
        ),
        if (source.changed)
          Text(
            ro
                ? 'Schimbat de Nouri (în engleză): ${source.changes.join(' ')}'
                : 'Changed by Nouri: ${source.changes.join(' ')}',
            style: muted,
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: NouriPill(
            label: Text(ro ? 'Deschide sursa' : 'Open the source'),
            style: NouriPillStyle.outline,
            onPressed: () => ref.read(openLinkProvider)(Uri.parse(source.url)),
          ),
        ),
        Text(
          // No range is shown when an ingredient has no value (recipe_parts):
          // then the note says so instead of claiming a computed number.
          ro
              ? (library.nutrientSource(recipeId) == null
                    ? 'Energia și proteinele pe porție nu se arată încă: cel puțin un ingredient nu are valoare în '
                          'tabelul de alimente (${citations.join('; ')}).'
                    : 'Energia și proteinele pe porție sunt calculate de Nouri din ingrediente, folosind '
                          '${citations.join('; ')}.')
              : library.nutrientSource(recipeId) == null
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
