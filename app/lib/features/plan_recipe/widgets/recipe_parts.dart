import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../design/design.dart';
import '../../../router.dart';
import '../../chat_me/household_state.dart';
import '../../onboarding/profile_state.dart';
import '../plan_copy.dart';
import '../plan_portions.dart';
import '../plan_state.dart';
import '../recipe_format.dart';

/// Time, level and the per-portion energy range in three ruled columns.
/// The range stays hidden until asked for (0011 point 5).
class RecipeFacts extends ConsumerStatefulWidget {
  const RecipeFacts({super.key, required this.dish});

  final Dish dish;

  @override
  ConsumerState<RecipeFacts> createState() => _RecipeFactsState();
}

class _RecipeFactsState extends ConsumerState<RecipeFacts> {
  bool _showRange = false;

  @override
  Widget build(BuildContext context) {
    const rule = BorderSide(color: NouriColors.lineRule);
    // A Container adds its border to the box, as CSS does.
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: rule, bottom: rule),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _Fact(label: 'Time', value: Text(dishTime(widget.dish.minutes)), first: true),
            ),
            Expanded(
              child: _Fact(label: 'Level', value: Text(levelLabel(widget.dish.level))),
            ),
            Expanded(child: _perPortion()),
          ],
        ),
      ),
    );
  }

  /// The range one tap down; a plain statement when numbers are off or the
  /// dish's numbers have no source yet (example dishes), never a button
  /// that shows nothing.
  Widget _perPortion() {
    final muted = NouriText.bodyStrong.copyWith(color: NouriColors.textSecondary);
    if (!ref.watch(numbersShownProvider)) {
      return _Fact(
        label: 'Per portion',
        value: Text('Numbers off', style: muted),
      );
    }
    if (widget.dish.isExample) {
      return _Fact(
        label: 'Per portion',
        value: Text('Not sourced yet', style: muted),
      );
    }
    // A checked recipe with an ingredient the food table has no value for:
    // the sum would be a floor, so no range is shown.
    if (widget.dish.nutrientSource == null) {
      return _Fact(
        label: 'Per portion',
        value: Text(ref.watch(romanianProvider) ? 'Necunoscut încă' : 'Not known yet', style: muted),
      );
    }
    return NouriTap(
      onTap: () => setState(() => _showRange = !_showRange),
      selected: _showRange,
      child: _Fact(
        label: 'Per portion',
        value: Text(
          _showRange ? kcalRange(widget.dish.perPortion.kcal) : 'Show range',
          style: NouriText.bodyStrong.inButton.copyWith(color: _showRange ? NouriColors.ink : NouriColors.paprikaText),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.first = false});

  final String label;
  final Widget value;

  /// The first column has no rule on its left and no inner padding.
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(first ? 0 : NouriSpace.x16, NouriSpace.x12, 0, NouriSpace.x12),
      decoration: first
          ? null
          : const BoxDecoration(
              border: Border(left: BorderSide(color: NouriColors.lineRule)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x2,
        children: [
          Eyebrow(label),
          DefaultTextStyle(style: NouriText.bodyStrong, maxLines: 1, child: value),
        ],
      ),
    );
  }
}

/// "Household pot: you 1,5 · Ana 1 · Mihai 0,5" (or "Cooking for you: 1
/// portion" for a household of one), opening the household. For a dish the
/// plan raised to a larger portion ([dishId] on the plan), the person's own
/// portion is said instead ("1¼ portions for you"), and a household pot
/// the plan moved says each eater's planned portion.
class HouseholdPotButton extends ConsumerWidget {
  const HouseholdPotButton({super.key, this.dishId});

  /// The recipe's dish; null shows the household's shares only.
  final String? dishId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(householdProvider);
    final shares = [
      for (final m in members) '${m.role == MemberRole.owner ? 'you' : m.name} ${formatDecimal(m.portions)}',
    ];
    final own = dishId == null ? null : ref.watch(ownPortionTextProvider(dishId!));
    final meal = dishId == null ? null : ref.watch(plannedMealProvider(dishId!));
    // A pot the plan moved says each eater's planned portion: what the
    // servings and the shopping list are made of.
    final planned = meal == null ? null : plannedPotText(meal, ref.watch(planEatersProvider), members);
    final label = cooksForOthers(members)
        ? planned != null
              ? 'Household pot, as planned: $planned'
              : 'Household pot: ${shares.join(' · ')}'
        : own ?? 'Cooking for you: ${potText(members)}';
    return NouriTap(
      onTap: () => context.push(Routes.household),
      color: NouriColors.oliveTint,
      borderRadius: BorderRadius.circular(NouriRadius.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12, horizontal: NouriSpace.x16),
        child: Row(
          spacing: NouriSpace.x12,
          children: [
            const NouriIcon(NouriIcons.people, size: 22, strokeWidth: 1.7, color: NouriColors.oliveDeep),
            Expanded(
              child: Text(label, style: NouriText.label.copyWith(color: NouriColors.oliveDeep)),
            ),
            const NouriIcon(NouriIcons.chevronRight, size: 16, color: NouriColors.oliveDeep),
          ],
        ),
      ),
    );
  }
}

/// One ingredient: name, English gloss, an "At home" tag and the amount.
class IngredientRow extends StatelessWidget {
  const IngredientRow({super.key, required this.ingredient, this.onOpenFood, this.romanian = false});

  final Ingredient ingredient;

  /// The app's language is Romanian: the English gloss is left out.
  final bool romanian;

  /// Opens the food's detail view (0006); null when Nouri has no food data
  /// for the line (example recipes).
  final VoidCallback? onOpenFood;

  @override
  Widget build(BuildContext context) {
    final row = _row();
    final open = onOpenFood;
    if (open == null) return row;
    return NouriTap(
      onTap: open,
      semanticLabel: romanian ? '${ingredient.name}: nutrienți și surse' : '${ingredient.name}: nutrients and sources',
      child: row,
    );
  }

  Widget _row() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
      decoration: _ruleBelow,
      child: Row(
        spacing: NouriSpace.x12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ingredient.name, style: NouriText.bodyStrong),
                if (ingredient.nameEn.isNotEmpty && !romanian)
                  Text(ingredient.nameEn, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
              ],
            ),
          ),
          if (ingredient.atHome) const NouriTag('At home', style: TagStyle.small),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64),
            child: Text(
              kitchenQuantity(kitchenAmount(ingredient.amount)),
              textAlign: TextAlign.right,
              style: NouriText.bodyStrong.copyWith(fontFeatures: tabularFigures),
            ),
          ),
        ],
      ),
    );
  }
}

/// One numbered method step, with its timer when it has one.
class MethodStep extends StatelessWidget {
  const MethodStep({super.key, required this.number, required this.step});

  final int number;
  final RecipeStep step;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
      decoration: _ruleBelow,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x16,
        children: [
          SizedBox(
            width: 24,
            child: Text('$number', style: NouriText.stepNumber.copyWith(color: NouriColors.paprika)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NouriSpace.x4,
              children: [
                Text(step.text, style: NouriText.body),
                if (step.hasTimer)
                  Text(
                    'Timer: ${step.timerMinutes} min',
                    style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A 1 px rule under a row; the Container adds it to the row's height.
const _ruleBelow = BoxDecoration(
  border: Border(bottom: BorderSide(color: NouriColors.lineRule)),
);
