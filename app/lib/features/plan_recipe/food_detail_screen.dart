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

class FoodDetailScreen extends ConsumerWidget {
  const FoodDetailScreen({super.key, required this.dishId, required this.code});

  final String dishId;
  final int code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void back() => context.canPop() ? context.pop() : context.go(Routes.recipe(dishId));
    final table = ref.watch(repositoryProvider).library?.foods;
    final food = table?.food(code);
    if (table == null || food == null) {
      return NouriBackPage(
        eyebrow: 'Food',
        title: 'Nouri has no data for this food',
        onBack: back,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x12, NouriSpace.gutter, 0),
            child: Text(
              'It is not in the food table this app was built with.',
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
      eyebrow: 'Food · per 100 g edible part',
      title: line?.name.ro ?? food.nameEn ?? food.nameFr,
      onBack: back,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x8,
            children: [
              if (line != null) Text(line.name.en, style: NouriText.body.copyWith(color: NouriColors.textMuted)),
              Text('In CIQUAL: ${[?food.nameEn, food.nameFr].join(' · ')} (code ${food.code})', style: muted),
              NouriNote(
                text: !numbers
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
              Semantics(header: true, child: Text('Sources', style: NouriText.title)),
              Text(table.sources['ciqual']!, style: muted),
              if (usesUsda && table.sources['usda'] != null) Text(table.sources['usda']!, style: muted),
              Text(
                'USDA values fill a gap only through a reviewed match of the same food. '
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
  });

  final int code;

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

  String get _name => nutrientNames[widget.value.nutrient] ?? widget.value.nutrient;

  void _save() {
    final unit = widget.value.unit;
    final value = parseOwnValue(_editing!.text, unit);
    if (value == null) {
      final max = maxPer100g(unit);
      setState(
        () => _error = max == null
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
              if (widget.overridden) NouriTag(picked ? 'Your pick' : 'Your value', style: TagStyle.small),
              if (widget.numbers)
                Text(valueLabel(v), style: NouriText.bodyStrong.copyWith(fontFeatures: tabularFigures)),
            ],
          ),
          Text(picked ? pickedSourceLabel(other) : sourceLabel(v, overridden: widget.overridden), style: muted),
          if (widget.overridden && widget.numbers)
            Text(
              'Food table: ${valueLabel(widget.table)} (${sourceLabel(widget.table, overridden: false)})',
              style: muted,
            ),
          if (!widget.overridden && widget.numbers && other != null && editing == null) ...[
            Text('Also: ${valueLabel(other)} (${sourceLabel(other, overridden: false)})', style: muted),
            Align(
              alignment: Alignment.centerLeft,
              child: NouriPill(
                key: ValueKey('pick-${v.nutrient}'),
                label: const Text('Use this source'),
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
                  if (widget.numbers) NouriPill(label: const Text('Change your value'), onPressed: _edit),
                  NouriPill(
                    label: const Text('Use the food table'),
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
                labelText: '$_name, ${unitLabel(v.unit)} per 100 g',
                hintText: 'From the pack label, for example',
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
                NouriPill(label: const Text('Save my value'), onPressed: _save),
                NouriPill(label: const Text('Cancel'), onPressed: _close),
              ],
            ),
          ],
        ],
      ),
    );
    if (editing != null || widget.overridden || !widget.numbers) return row;
    return NouriTap(
      onTap: _edit,
      semanticLabel: '$_name, ${valueLabel(v)}, ${sourceLabel(v, overridden: false)}. Enter your own value',
      child: row,
    );
  }
}
