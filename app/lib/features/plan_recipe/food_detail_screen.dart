// The food detail view (0006 point 1): from a recipe ingredient, each
// nutrient per 100 g edible part with its source (CIQUAL, a reviewed USDA
// pair, traces, missing) and CIQUAL's confidence code, the tables'
// citations, and "your value": the person's own number (for example from a
// pack label), stored on this phone, which wins for them only and is marked
// wherever it is in use.
//
// Behaviour evidence: none of its own. The screen is a data view required
// by 0006 (the source of each nutrient, "your value"); its words stay
// neutral, with no colours or verdicts on foods, following the ethical note
// in research/behaviour/02-low-burden-capture.md (labelling foods "red" can
// moralise food). Everything else is a plain design choice.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../onboarding/profile_state.dart';
import 'food_detail_state.dart';
import 'plan_copy.dart';

class FoodDetailScreen extends ConsumerWidget {
  const FoodDetailScreen({super.key, required this.dishId, required this.code});

  final String dishId;
  final int code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void back() => context.canPop() ? context.pop() : context.go(Routes.recipe(dishId));
    // Every word of this view follows the app's language (directions
    // 2026-12-15: both languages from day one).
    final ro = ref.watch(romanianProvider);
    final table = ref.watch(repositoryProvider).library?.foods;
    final food = table?.food(code);
    if (table == null || food == null) {
      return NouriBackPage(
        eyebrow: ro ? 'Aliment' : 'Food',
        title: ro ? 'Nouri nu are date pentru acest aliment' : 'Nouri has no data for this food',
        onBack: back,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x12, NouriSpace.gutter, 0),
            child: Text(
              ro
                  ? 'Nu e în tabelul de alimente cu care a fost construită aplicația.'
                  : 'It is not in the food table this app was built with.',
              style: NouriText.body.copyWith(color: NouriColors.textSecondary),
            ),
          ),
        ],
      );
    }
    final stored = ref.watch(foodOverridesProvider.select((o) => o[code] ?? const <String, double>{}));
    // A stored value for a nutrient the table no longer has is left out
    // (the engine refuses unknown nutrients), never a crash.
    final own = {
      for (final MapEntry(:key, :value) in stored.entries)
        if (food.cells.containsKey(key)) key: value,
    };
    // Numbers off (0003 part 4, 0002 Q3): sources in words, no amounts.
    final numbers = ref.watch(numbersShownProvider);
    final values = table.nutrientsFor(code, 100, overrides: own);
    final tableValues = table.nutrientsFor(code, 100);
    final usesUsda = food.cells.values.any((c) => c.source?.startsWith('usda:') ?? false);
    final muted = NouriText.caption.copyWith(color: NouriColors.textSecondary);
    // The title is the recipe line's own name, as the row the person
    // tapped shows it: Romanian, with the English gloss under it (the design's
    // ingredient rows); the food tables' names follow.
    final line = ref
        .watch(repositoryProvider)
        .library
        ?.recipes[dishId]
        ?.ingredients
        .where((i) => i.food == code)
        .firstOrNull;
    return NouriBackPage(
      eyebrow: ro ? 'Aliment · la 100 g parte comestibilă' : 'Food · per 100 g edible part',
      title: line?.name.ro ?? food.nameEn ?? food.nameFr,
      onBack: back,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x8,
            children: [
              // The English gloss under the Romanian name is for English
              // readers only.
              if (line != null && !ro) Text(line.name.en, style: NouriText.body.copyWith(color: NouriColors.textMuted)),
              Text(
                ro
                    ? 'În CIQUAL: ${[?food.nameEn, food.nameFr].join(' · ')} (cod ${food.code})'
                    : 'In CIQUAL: ${[?food.nameEn, food.nameFr].join(' · ')} (code ${food.code})',
                style: muted,
              ),
              NouriNote(
                text: ro
                    ? _noteRo(numbers: numbers, own: own.length)
                    : !numbers
                    ? 'Numbers are off, so no amounts are shown. Each nutrient says where its value comes from.'
                    : own.isEmpty
                    ? 'Each value shows where it comes from. "Not known" is never counted as 0. '
                          'If a pack label gives another number, tap the nutrient to use your own value: '
                          'it is yours only, kept on this phone.'
                    : 'Your values are in use for ${own.length} '
                          '${own.length == 1 ? 'nutrient' : 'nutrients'} of this food, on this phone only. '
                          "Every dish's numbers use them too. The plan's salt limit uses the stricter of the food tables "
                          'and your value; its energy and protein goals use the food tables.',
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
          child: Column(
            children: [
              for (final n in table.nutrients)
                NutrientRow(
                  key: ValueKey('nutrient-${n.id}'),
                  code: code,
                  value: values[n.id]!,
                  table: tableValues[n.id]!,
                  overridden: own.containsKey(n.id),
                  alternative: food.alternatives[n.id],
                  numbers: numbers,
                  romanian: ro,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, NouriSpace.x32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x8,
            children: [
              Semantics(header: true, child: Text(ro ? 'Surse' : 'Sources', style: NouriText.title)),
              Text(table.sources['ciqual']!, style: muted),
              if (usesUsda && table.sources['usda'] != null) Text(table.sources['usda']!, style: muted),
              Text(
                ro
                    ? 'Valorile USDA completează un gol doar printr-o potrivire verificată a aceluiași aliment. '
                          'Codurile de încredere sunt cele ale CIQUAL (A: cel mai sigur, D: cel mai puțin sigur).'
                    : 'USDA values fill a gap only through a reviewed match of the same food. '
                          'Confidence codes are CIQUAL\'s own (A best, D least).',
                style: muted,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The note at the top of the view in Romanian.
String _noteRo({required bool numbers, required int own}) {
  if (!numbers) {
    return 'Numerele sunt oprite, așa că nu se arată cantități. '
        'Fiecare nutrient spune de unde vine valoarea lui.';
  }
  if (own == 0) {
    return 'Fiecare valoare arată de unde vine. „Necunoscut” nu e socotit niciodată 0. '
        'Dacă eticheta unui ambalaj dă alt număr, atinge nutrientul ca să folosești valoarea ta: '
        'e doar a ta și rămâne pe acest telefon.';
  }
  return 'Valorile tale sunt folosite pentru ${own == 1 ? 'un nutrient al' : '${romanianCount(own, 'nutrienți')} ai'} acestui aliment, '
      'doar pe acest telefon. Le folosesc și cifrele fiecărui fel de mâncare. Limita de sare a planului ia '
      'valoarea mai strictă dintre tabelele de alimente și valoarea ta; țintele de energie și proteine '
      'folosesc tabelele de alimente.';
}

/// One nutrient: its value per 100 g, where it comes from, and "Your value"
/// to enter or remove the person's own.
class NutrientRow extends ConsumerStatefulWidget {
  const NutrientRow({
    super.key,
    required this.code,
    required this.value,
    required this.table,
    required this.overridden,
    this.alternative,
    this.numbers = true,
    this.romanian = false,
  });

  final int code;

  /// The app's language is Romanian.
  final bool romanian;

  /// The other available source's value per 100 g (a reviewed USDA pair
  /// beside CIQUAL's), which the person may pick (0006 point 1).
  final FoodCell? alternative;

  /// The value in use (the person's when [overridden]).
  final NutrientValue value;

  /// The food table's value, shown under the person's own.
  final NutrientValue table;
  final bool overridden;

  /// False when numbers are off: no amount and no entry, the source only.
  final bool numbers;

  @override
  ConsumerState<NutrientRow> createState() => _NutrientRowState();
}

class _NutrientRowState extends ConsumerState<NutrientRow> {
  TextEditingController? _editing;
  String? _error;

  @override
  void dispose() {
    _editing?.dispose();
    super.dispose();
  }

  bool get _ro => widget.romanian;

  String get _name => nutrientName(widget.value.nutrient, romanian: _ro);

  void _save() {
    final unit = widget.value.unit;
    final value = parseOwnValue(_editing!.text, unit);
    if (value == null) {
      final max = maxPer100g(unit);
      setState(
        () => _error = _ro
            ? (max == null
                  ? 'Scrie un număr de ${unitLabel(unit)} la 100 g, 0 sau mai mult.'
                  : 'Scrie un număr de la 0 la ${max.round()} ${unitLabel(unit)} la 100 g.')
            : max == null
            ? 'Type a number of ${unitLabel(unit)} per 100 g, 0 or more.'
            : 'Type a number from 0 to ${max.round()} ${unitLabel(unit)} per 100 g.',
      );
      return;
    }
    ref.read(foodOverridesProvider.notifier).set(widget.code, widget.value.nutrient, value);
    _close();
  }

  void _edit() => setState(() {
    final own = widget.overridden ? widget.value.amount : null;
    _editing = TextEditingController(text: own == null ? '' : formatDecimal(own));
  });

  void _close() => setState(() {
    _editing?.dispose();
    _editing = null;
    _error = null;
  });

  /// The other source's value as a nutrient value, or null when there is
  /// none.
  NutrientValue? get _other => switch (widget.alternative) {
    final c? => NutrientValue(
      nutrient: widget.value.nutrient,
      unit: widget.value.unit,
      kind: NutrientValueKind.value,
      amount: c.per100g,
      source: c.source,
    ),
    null => null,
  };

  void _pickOther() =>
      ref.read(foodOverridesProvider.notifier).set(widget.code, widget.value.nutrient, widget.alternative!.per100g!);

  @override
  Widget build(BuildContext context) {
    final v = widget.value;
    final muted = NouriText.caption.copyWith(color: NouriColors.textMuted);
    final editing = _editing;
    final other = _other;
    // The person's value is the other source's, picked on this view.
    final picked = widget.overridden && other != null && v.amount == other.amount;
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: NouriColors.lineRule)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x4,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: NouriSpace.x12,
            children: [
              Expanded(child: Text(_name, style: NouriText.bodyStrong)),
              if (widget.overridden)
                NouriTag(
                  _ro ? (picked ? 'Alegerea ta' : 'Valoarea ta') : (picked ? 'Your pick' : 'Your value'),
                  style: TagStyle.small,
                ),
              if (widget.numbers)
                Text(
                  valueLabel(v, romanian: _ro),
                  style: NouriText.bodyStrong.copyWith(fontFeatures: tabularFigures),
                ),
            ],
          ),
          Text(
            picked
                ? pickedSourceLabel(other, romanian: _ro)
                : sourceLabel(v, overridden: widget.overridden, romanian: _ro),
            style: muted,
          ),
          if (widget.overridden && widget.numbers)
            Text(
              '${_ro ? 'Tabelul de alimente' : 'Food table'}: ${valueLabel(widget.table, romanian: _ro)} '
              '(${sourceLabel(widget.table, overridden: false, romanian: _ro)})',
              style: muted,
            ),
          if (!widget.overridden && widget.numbers && other != null && editing == null) ...[
            Text(
              '${_ro ? 'Și' : 'Also'}: ${valueLabel(other, romanian: _ro)} '
              '(${sourceLabel(other, overridden: false, romanian: _ro)})',
              style: muted,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: NouriPill(
                key: ValueKey('pick-${v.nutrient}'),
                label: Text(_ro ? 'Folosește această sursă' : 'Use this source'),
                onPressed: _pickOther,
              ),
            ),
          ],
          if (editing == null && widget.overridden)
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: NouriSpace.x8,
                children: [
                  if (widget.numbers)
                    NouriPill(label: Text(_ro ? 'Schimbă valoarea ta' : 'Change your value'), onPressed: _edit),
                  NouriPill(
                    label: Text(_ro ? 'Folosește tabelul de alimente' : 'Use the food table'),
                    onPressed: () => ref.read(foodOverridesProvider.notifier).clear(widget.code, v.nutrient),
                  ),
                ],
              ),
            )
          else if (editing != null) ...[
            TextField(
              key: ValueKey('own-${v.nutrient}'),
              controller: editing,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: NouriText.body,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: '$_name, ${unitLabel(v.unit)} ${_ro ? 'la' : 'per'} 100 g',
                hintText: _ro ? 'De pe eticheta ambalajului, de exemplu' : 'From the pack label, for example',
                errorText: _error,
                filled: true,
                fillColor: NouriColors.paperRaised,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NouriRadius.small),
                  borderSide: const BorderSide(color: NouriColors.outline),
                ),
              ),
            ),
            Row(
              spacing: NouriSpace.x8,
              children: [
                NouriPill(label: Text(_ro ? 'Salvează valoarea mea' : 'Save my value'), onPressed: _save),
                NouriPill(label: Text(_ro ? 'Renunță' : 'Cancel'), onPressed: _close),
              ],
            ),
          ],
        ],
      ),
    );
    if (editing != null || widget.overridden || !widget.numbers) return row;
    return NouriTap(
      onTap: _edit,
      semanticLabel: _ro
          ? '$_name, ${valueLabel(v, romanian: true)}, ${sourceLabel(v, overridden: false, romanian: true)}. '
                'Scrie valoarea ta'
          : '$_name, ${valueLabel(v)}, ${sourceLabel(v, overridden: false)}. Enter your own value',
      child: row,
    );
  }
}
