// "Per serving": the engine's computed tags of a catalogue recipe (0008
// point 3; research/recipes/computed-tags.md): the cost from a loaded price
// pack, dated and sourced (0013 Q8), the potassium and vitamin K1 bands and
// the aged, cured or fermented foods (tyramine). Facts about the dish, in
// neutral words with no warning colour (research/behaviour/02, ethical
// note: labels must not moralise food); no advice and no diagnosis (0003).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../design/design.dart';
import '../../chat_me/me_state.dart';
import '../../onboarding/profile_state.dart';
import '../../shop/shop_copy.dart';
import '../../shop/shop_state.dart';
import '../food_detail_state.dart';
import '../plan_copy.dart';

const _bandNames = {
  NutrientBand.low: 'low',
  NutrientBand.moderate: 'moderate',
  NutrientBand.high: 'high',
  NutrientBand.veryHigh: 'very high',
};

const _bandNamesRo = {
  NutrientBand.low: 'scăzut',
  NutrientBand.moderate: 'moderat',
  NutrientBand.high: 'ridicat',
  NutrientBand.veryHigh: 'foarte ridicat',
};

/// The engine's tyramine food kinds (`tyramineFoods`) in Romanian.
const tyramineKindsRo = {
  'aged cheese': 'brânză maturată',
  'cured or fermented meat': 'carne uscată sau fermentată',
  'fermented soy': 'soia fermentată',
  'fermented vegetable': 'legumă fermentată',
  'beer (may be tap beer)': 'bere (poate fi bere la halbă)',
};

/// The cost line: the engine's estimate, or why there is none.
String costLine(ServingCost? cost, {bool romanian = false}) {
  if (romanian) return _costLineRo(cost);
  if (cost == null) {
    return 'Cost: no price. There are no price data on this phone '
        '(a price pack can be loaded in Me › Private data).';
  }
  final where = cost.store == null ? 'the middle price of the chains' : storeName(cost.store!);
  final when = 'prices from ${formatFullDate(cost.collectedOn)} · ${cost.source}';
  final bani = cost.bani;
  if (bani == null) {
    final n = cost.missingFrom.length;
    return 'Cost: not known. $n ${n == 1 ? 'ingredient has' : 'ingredients have'} no price at $where ($when).';
  }
  return 'Cost: ≈ ${formatLei(bani)} a serving at $where, for the amounts the recipe uses, '
      'not whole packs ($when). An estimate, not what you pay.';
}

String _costLineRo(ServingCost? cost) {
  if (cost == null) {
    return 'Cost: fără preț. Pe acest telefon nu există date de preț '
        '(un fișier de prețuri se poate încărca în Eu › Date private).';
  }
  final where = cost.store == null ? 'prețul median al lanțurilor' : storeName(cost.store!);
  final when = 'prețuri din ${formatFullDate(cost.collectedOn, romanian: true)} · ${cost.source}';
  final bani = cost.bani;
  if (bani == null) {
    final n = cost.missingFrom.length;
    return 'Cost: necunoscut. ${n == 1 ? 'Un ingredient nu are' : '${romanianCount(n, 'ingrediente')} nu au'} preț la $where ($when).';
  }
  return 'Cost: ≈ ${formatLei(bani)} pe porție la $where, pentru cantitățile din rețetă, '
      'nu pentru pachete întregi ($when). O estimare, nu ce plătești.';
}

/// A band line: "Potassium: high (≈ 820 mg a serving)". With numbers off
/// (0003 part 4: forced off by a positive screen, under 18 or an
/// eating-disorder history) the band is in words only, never an amount. A
/// floor below the top band says "or more": the lines with no value could
/// carry it higher.
String bandLine(String name, BandTag tag, {bool numbers = true, bool romanian = false}) {
  final band = tag.band;
  final amount = tag.amount;
  if (romanian) {
    if (band == null) {
      return '$name: necunoscut. Unele ingrediente nu au valoare în tabelele de alimente'
          '${amount == null || !numbers ? '' : ', iar cele cunoscute adună ${formatNutrientAmount(amount, _unit(tag))}'}.';
    }
    final words = tag.isExact ? _bandNamesRo[band]! : '${_bandNamesRo[band]} sau mai mult';
    if (!numbers) return '$name: $words.';
    final floor = tag.isFloor ? 'cel puțin ' : '≈ ';
    return '$name: $words ($floor${formatNutrientAmount(amount!, _unit(tag))} pe porție).';
  }
  if (band == null) {
    return '$name: not known. Some ingredients have no value in the food tables'
        '${amount == null || !numbers ? '' : ', and the ones known add up to ${formatNutrientAmount(amount, _unit(tag))}'}.';
  }
  final words = tag.isExact ? _bandNames[band]! : '${_bandNames[band]} or more';
  if (!numbers) return '$name: $words.';
  final floor = tag.isFloor ? 'at least ' : '≈ ';
  return '$name: $words ($floor${formatNutrientAmount(amount!, _unit(tag))} a serving).';
}

String _unit(BandTag tag) => tag.limits.nutrient.endsWith('_mg') ? 'mg' : 'ug';

/// The tyramine line, naming each food.
String tyramineLine(RecipeTags tags, CatalogRecipe recipe, {bool romanian = false}) {
  if (romanian) {
    if (!tags.hasTyramine) return 'Alimente maturate, uscate sau fermentate: niciunul printre ingrediente.';
    final names = {
      for (final h in tags.tyramine)
        '${recipe.ingredients[h.line].name.ro.toLowerCase()} (${tyramineKindsRo[h.kind] ?? h.kind})',
    };
    return 'Alimente maturate, uscate sau fermentate: ${names.join(', ')}.';
  }
  if (!tags.hasTyramine) return 'Aged, cured or fermented foods: none found in the ingredients.';
  final names = {for (final h in tags.tyramine) '${recipe.ingredients[h.line].name.en.toLowerCase()} (${h.kind})'};
  return 'Aged, cured or fermented foods: ${names.join(', ')}.';
}

class RecipeTagsSection extends ConsumerWidget {
  const RecipeTagsSection({super.key, required this.library, required this.recipeId});

  final RecipeLibrary library;
  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipe = library.recipes[recipeId]!;
    final overrides = ref.watch(foodOverridesProvider);
    // The person's own food values win for them (0006 point 1).
    final tags = library.tags(recipeId, overrides: overrides);
    final numbers = ref.watch(numbersShownProvider);
    final store = ref.watch(settingsProvider.select((s) => s.store));
    final cost = library.costPerServing(recipeId, ref.watch(listPricePackProvider), store: store);
    final own = library.ownValuesFor(recipeId, overrides);
    final ro = ref.watch(romanianProvider);
    final withOwn = {
      for (final i in recipe.ingredients)
        if (own.containsKey(i.food)) (ro ? i.name.ro : i.name.en).toLowerCase(),
    };
    final body = NouriText.body;
    final muted = NouriText.caption.copyWith(color: NouriColors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Semantics(header: true, child: Text(ro ? 'Pe porție' : 'Per serving', style: NouriText.title)),
        Text(
          costLine(cost, romanian: ro),
          key: const ValueKey('recipe-cost'),
          style: body,
        ),
        Text(
          bandLine(ro ? 'Potasiu' : 'Potassium', tags.potassium, numbers: numbers, romanian: ro),
          key: const ValueKey('recipe-potassium'),
          style: body,
        ),
        Text(
          bandLine(ro ? 'Vitamina K1' : 'Vitamin K1', tags.vitaminK1, numbers: numbers, romanian: ro),
          style: body,
        ),
        Text(
          tyramineLine(tags, recipe, romanian: ro),
          key: const ValueKey('recipe-tyramine'),
          style: body,
        ),
        if (ro)
          Text(
            'Calculate de Nouri din tabelele de alimente și din lista de alimente. Fapte despre fel, nu sfaturi: '
            'contează doar cu unele medicamente, iar Nouri nu are încă reguli pentru medicamente. '
            'Vitamina K2 nu e socotită (tabelele o au pentru prea puține alimente). Niveluri: '
            '${numbers ? 'moderat de la 15 % și ridicat de la 30 % din valoarea zilnică de referință a UE; vitamina K1 foarte ridicată de la 150 mcg.' : 'după valorile zilnice de referință ale UE.'}',
            style: muted,
          )
        else
          Text(
            'Computed by Nouri from the food tables and the food list. Facts about the dish, not advice: '
            'they matter only with some medicines, and Nouri has no medicine rules yet. '
            'Vitamin K2 is not counted (the tables have it for too few foods). Bands: '
            '${numbers ? 'moderate from 15 % and high from 30 % of the EU daily reference; very high vitamin K1 from 150 mcg.' : 'from the EU daily reference values.'}',
            style: muted,
          ),
        if (withOwn.isNotEmpty)
          NouriNote(
            key: const ValueKey('recipe-own-values'),
            text: ro
                ? 'Valorile tale pentru ${withOwn.join(', ')} sunt folosite în cifrele acestei rețete, '
                      'doar pe acest telefon. Planul tău alege în continuare felurile după tabelele de alimente.'
                : 'Your own values for ${withOwn.join(', ')} are used in this recipe\'s numbers, '
                      'on this phone only. Your plan still picks dishes from the food tables.',
          ),
        Text(
          ro
              ? 'Atinge un ingredient ca să vezi nutrienții lui și sursele lor.'
              : 'Tap an ingredient to see its nutrients and their sources.',
          style: muted,
        ),
      ],
    );
  }
}
