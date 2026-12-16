// The food preferences picker: likes and dislikes, and a separate avoid
// list (allergens, intolerances and single foods, each with a reason).
// Search across every level of the food list, browse by category, see a
// summary of choices. Me uses it in its own pages; onboarding can embed
// [FoodPicker] and [FoodGroupList] the same way, passing its own
// [FoodPicker.onOpenGroup].
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../food_copy.dart';
import '../food_prefs_state.dart';
import 'food_choice_sheet.dart';

enum FoodPickerMode {
  /// Likes and dislikes.
  preferences,

  /// The avoid list: allergens and foods avoided for a reason.
  avoid,
}

/// Search, summary and categories. Not scrollable itself: it sits in the
/// page's scroll view.
class FoodPicker extends ConsumerStatefulWidget {
  const FoodPicker({super.key, required this.onOpenGroup, this.initialMode = FoodPickerMode.preferences});

  /// Opens the list of foods of a top-level group.
  final ValueChanged<String> onOpenGroup;
  final FoodPickerMode initialMode;

  @override
  ConsumerState<FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends ConsumerState<FoodPicker> {
  late FoodPickerMode _mode = widget.initialMode;
  final _query = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avoidMode = _mode == FoodPickerMode.avoid;
    final query = _query.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x12,
            children: [
              NouriSegmented(
                segments: const [
                  (FoodPickerMode.preferences, 'Likes and dislikes'),
                  (FoodPickerMode.avoid, 'Avoid list'),
                ],
                selected: _mode,
                onChanged: (mode) => setState(() => _mode = mode),
              ),
              Text(
                avoidMode
                    ? 'For allergies, intolerances, medical advice, religion or ethics. Nouri never plans these foods.'
                    : "Pick what you enjoy and what you'd rather not eat. Nouri plans around it, and you can change it any time.",
                style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
              ),
              FoodSearchField(controller: _query, focusNode: _focus),
            ],
          ),
        ),
        if (query.isNotEmpty)
          _SearchResults(query: query, avoidMode: avoidMode, onOpenGroup: widget.onOpenGroup)
        else if (avoidMode) ...[
          const GroupLabel('Allergens and intolerances'),
          const _AllergenCard(),
          const GroupLabel('Other foods you avoid'),
          _AvoidedFoods(onAdd: _focus.requestFocus),
        ] else ...[
          const GroupLabel('Your choices'),
          const _ChoicesSummary(),
        ],
        if (query.isEmpty) ...[const GroupLabel('Browse by category'), _CategoryCard(onOpenGroup: widget.onOpenGroup)],
      ],
    );
  }
}

/// "Search foods" with a clear button; diacritics are optional.
class FoodSearchField extends StatelessWidget {
  const FoodSearchField({super.key, required this.controller, this.focusNode});

  final TextEditingController controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(NouriRadius.small),
      borderSide: const BorderSide(color: NouriColors.outline),
    );
    return SizedBox(
      height: NouriSize.touch + 2,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        style: NouriText.body,
        cursorColor: NouriColors.ink,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          filled: true,
          fillColor: NouriColors.paperRaised,
          isCollapsed: true,
          hintText: 'Search: ton, brânză, fish, gluten…',
          hintStyle: NouriText.body.copyWith(color: NouriColors.textMuted),
          contentPadding: const EdgeInsets.fromLTRB(0, 12, 9, 12),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 12, right: 8),
            child: NouriIcon(NouriIcons.search, size: 18, strokeWidth: 1.8, color: NouriColors.textMuted),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 18),
          suffixIcon: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : NouriIconButton(
                    icon: NouriIcons.close,
                    semanticLabel: 'Clear search',
                    iconSize: 16,
                    color: NouriColors.textMuted,
                    onPressed: controller.clear,
                  ),
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(borderSide: const BorderSide(color: NouriColors.ink)),
        ),
      ),
    );
  }
}

/// A white card of rows with dividers, 20 px in from the screen edges.
class FoodCard extends StatelessWidget {
  const FoodCard({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
    child: NouriCard(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[if (i > 0) const CardDivider(), row],
        ],
      ),
    ),
  );
}

/// One food or group as a row: names, where its choice comes from, and the
/// choice in force. Tapping opens its sheet.
class FoodRow extends ConsumerWidget {
  const FoodRow({
    super.key,
    required this.id,
    this.showPath = false,
    this.startWithAvoid = false,
    this.title,
    this.onBrowse,
  });

  final String id;

  /// Search results show where the food sits ("Pește › Pește de mare").
  final bool showPath;
  final bool startWithAvoid;

  /// Replaces the name ("All of Pește").
  final String? title;

  /// For groups: open their foods from the sheet.
  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final preferences = ref.watch(foodPreferencesProvider);
    final node = taxonomy[id];
    final resolved = taxonomy.resolve(id, preferences);
    final inherited = inheritedNote(taxonomy, id, resolved);
    final path = showPath ? taxonomy.path(id).map((n) => n.nameRo).join(' › ') : '';
    final details = [
      if (title == null) ?englishGloss(node),
      if (node.isGroup) '${taxonomy.items(id).length} foods',
      if (path.isNotEmpty) path,
    ].join(' · ');
    return NouriTap(
      onTap: () => showFoodChoiceSheet(context, id, startWithAvoid: startWithAvoid, onBrowse: onBrowse),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56, minWidth: double.infinity),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
          child: Row(
            spacing: NouriSpace.x12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x2,
                  children: [
                    Text(title ?? node.nameRo, style: NouriText.bodyStrong.inButton),
                    if (details.isNotEmpty)
                      Text(details, style: NouriText.caption.inButton.copyWith(color: NouriColors.textMuted)),
                    if (inherited != null)
                      Text(inherited, style: NouriText.caption.inButton.copyWith(color: NouriColors.textSecondary)),
                  ],
                ),
              ),
              if (resolved.choice case final choice?)
                ChoiceTag(choice, inherited: inherited != null)
              else
                const NouriIcon(NouriIcons.chevronRight, size: 18, strokeWidth: 1.8, color: NouriColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Like" (olive), "Dislike" (paprika tint) or "Avoid" (ink); outlined
/// when it comes from a group or an allergen.
class ChoiceTag extends StatelessWidget {
  const ChoiceTag(this.choice, {super.key, this.inherited = false});

  final FoodChoice choice;
  final bool inherited;

  @override
  Widget build(BuildContext context) {
    final (fill, line, text) = switch (choice) {
      FoodChoice.like => (NouriColors.oliveTint, NouriColors.oliveTintLine, NouriColors.oliveDeep),
      FoodChoice.dislike => (NouriColors.paprikaTint, NouriColors.paprikaTintLine, NouriColors.paprikaDeep),
      FoodChoice.avoid => (NouriColors.ink, NouriColors.ink, NouriColors.surface),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: inherited ? Colors.transparent : fill,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(NouriRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 11),
        child: Text(
          choiceLabels[choice]!,
          style: NouriText.captionStrong.copyWith(
            color: inherited ? (choice == FoodChoice.avoid ? NouriColors.ink : text) : text,
          ),
        ),
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.query, required this.avoidMode, required this.onOpenGroup});

  final String query;
  final bool avoidMode;
  final ValueChanged<String> onOpenGroup;

  static const _limit = 40;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final folded = foldForSearch(query);
    final allergens = [
      for (final allergen in Allergen.values)
        if ([
          allergen.shortName,
          allergen.nameEn,
          allergen.nameRo,
        ].any((name) => foldForSearch(name).startsWith(folded)))
          allergen,
    ];
    final found = taxonomy.search(query, limit: _limit);
    if (found.isEmpty && allergens.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
        child: Text(
          'Nothing found for “$query”. Try a shorter word, or the Romanian or English name.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (allergens.isNotEmpty) ...[
          const GroupLabel('Allergens'),
          FoodCard(rows: [for (final allergen in allergens) AllergenRow(allergen)]),
        ],
        if (found.isNotEmpty) ...[
          GroupLabel(
            found.length == _limit ? 'First $_limit foods' : '${found.length} ${found.length == 1 ? 'food' : 'foods'}',
          ),
          FoodCard(
            rows: [
              for (final node in found)
                FoodRow(
                  id: node.id,
                  showPath: true,
                  startWithAvoid: avoidMode,
                  onBrowse: node.isGroup ? () => onOpenGroup(taxonomy.topGroup(node.id).id) : null,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// One allergen on the avoid list, with its reason when avoided.
class AllergenRow extends ConsumerWidget {
  const AllergenRow(this.allergen, {super.key});

  final Allergen allergen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reason = ref.watch(foodPreferencesProvider.select((p) => p.allergens[allergen]));
    return NouriTap(
      onTap: () => showAllergenSheet(context, allergen),
      selected: reason != null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56, minWidth: double.infinity),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
          child: Row(
            spacing: NouriSpace.x12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x2,
                  children: [
                    Text(allergen.nameEn, style: NouriText.bodyStrong.inButton),
                    Text(
                      reason == null ? allergen.nameRo : '${allergen.nameRo} · ${reasonLabels[reason]}',
                      style: NouriText.caption.inButton.copyWith(color: NouriColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (reason != null)
                const ChoiceTag(FoodChoice.avoid)
              else
                const NouriIcon(NouriIcons.chevronRight, size: 18, strokeWidth: 1.8, color: NouriColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllergenCard extends StatelessWidget {
  const _AllergenCard();

  @override
  Widget build(BuildContext context) => FoodCard(rows: [for (final allergen in Allergen.values) AllergenRow(allergen)]);
}

class _AvoidedFoods extends ConsumerWidget {
  const _AvoidedFoods({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avoided = ref.watch(foodPreferencesProvider.select((p) => p.marked(FoodChoice.avoid)));
    return FoodCard(
      rows: [
        for (final id in avoided) FoodRow(id: id, showPath: true),
        SettingsLikeAction(label: 'Add a food to avoid', onTap: onAdd),
      ],
    );
  }
}

/// A row that starts something ("Add a food to avoid"): paprika label and a plus.
class SettingsLikeAction extends StatelessWidget {
  const SettingsLikeAction({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NouriTap(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56, minWidth: double.infinity),
      child: Row(
        spacing: NouriSpace.x8,
        children: [
          const NouriIcon(NouriIcons.plus, size: 18, strokeWidth: 2, color: NouriColors.paprika),
          Text(label, style: NouriText.label.copyWith(color: NouriColors.paprikaText)),
        ],
      ),
    ),
  );
}

class _ChoicesSummary extends ConsumerWidget {
  const _ChoicesSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final preferences = ref.watch(foodPreferencesProvider);
    final dislikes = preferences.marked(FoodChoice.dislike);
    final likes = preferences.marked(FoodChoice.like);
    final avoidCount = preferences.marked(FoodChoice.avoid).length + preferences.allergens.length;
    if (dislikes.isEmpty && likes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
        child: NouriDashedCard(
          padding: const EdgeInsets.all(NouriSpace.x16),
          child: Text(
            'Nothing picked yet. Search above, or browse a category below.'
            '${avoidCount > 0 ? ' Your avoid list has $avoidCount ${avoidCount == 1 ? 'entry' : 'entries'}.' : ''}',
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
        ),
      );
    }
    // Dislikes as paprika chips, likes as olive ones (as the tags on rows).
    Widget section(String title, List<String> ids, {required bool liked}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Text(title, style: NouriText.bodyStrong),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final id in ids)
              liked
                  ? NouriCheckChip(
                      label: foodLabel(taxonomy, id),
                      checked: true,
                      onTap: () => showFoodChoiceSheet(context, id),
                    )
                  : NouriChoiceChip(
                      label: foodLabel(taxonomy, id),
                      tone: ChipTone.paprika,
                      selected: true,
                      onTap: () => showFoodChoiceSheet(context, id),
                    ),
          ],
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NouriSpace.x16,
          children: [
            if (dislikes.isNotEmpty) section('Dislike', dislikes, liked: false),
            if (likes.isNotEmpty) section('Like', likes, liked: true),
            Text(
              'Tap one to change it.${avoidCount > 0 ? ' Your avoid list is on its own tab.' : ''}',
              style: NouriText.caption.copyWith(color: NouriColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends ConsumerWidget {
  const _CategoryCard({required this.onOpenGroup});

  final ValueChanged<String> onOpenGroup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final preferences = ref.watch(foodPreferencesProvider);
    return FoodCard(
      rows: [
        for (final group in taxonomy.groups)
          NouriTap(
            onTap: () => onOpenGroup(group.id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64, minWidth: double.infinity),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
                child: Row(
                  spacing: NouriSpace.x12,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: NouriSpace.x2,
                        children: [
                          Text(group.nameRo, style: NouriText.bodyStrong.inButton),
                          Text(
                            tallyLine(taxonomy, group, preferences),
                            style: NouriText.caption.inButton.copyWith(color: NouriColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const NouriIcon(NouriIcons.chevronRight, size: 18, strokeWidth: 1.8, color: NouriColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Fish and seafood · 41 foods" or "Fish and seafood · 12 disliked, 1 liked".
String tallyLine(FoodTaxonomy taxonomy, FoodNode group, FoodPreferences preferences) {
  final t = taxonomy.tally(group.id, preferences);
  final marks = [
    if (t.avoided > 0) '${t.avoided} avoided',
    if (t.disliked > 0) '${t.disliked} disliked',
    if (t.liked > 0) '${t.liked} liked',
  ];
  return '${group.nameEn} · ${marks.isEmpty ? '${t.total} foods' : marks.join(', ')}';
}

/// The foods of one top-level group: the whole group, each subgroup as a
/// whole, and every food. Not scrollable itself.
class FoodGroupList extends ConsumerWidget {
  const FoodGroupList({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final group = taxonomy[groupId];
    final children = taxonomy.children(groupId);
    final subgroups = children.where((n) => n.isGroup);
    final loose = children.where((n) => !n.isGroup).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FoodCard(
          rows: [FoodRow(id: groupId, title: 'All of ${group.nameRo}')],
        ),
        for (final subgroup in subgroups) ...[
          GroupLabel(subgroup.nameRo),
          FoodCard(
            rows: [
              FoodRow(id: subgroup.id, title: 'All ${subgroup.nameRo.toLowerCase()}'),
              for (final item in taxonomy.children(subgroup.id)) FoodRow(id: item.id),
            ],
          ),
        ],
        if (loose.isNotEmpty) ...[
          GroupLabel(subgroups.isEmpty ? 'Foods' : 'Also in ${group.nameRo}'),
          FoodCard(rows: [for (final item in loose) FoodRow(id: item.id)]),
        ],
      ],
    );
  }
}

/// The last change and an Undo button, above the bottom of the page.
class FoodUndoBar extends ConsumerWidget {
  const FoodUndoBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(foodHistoryProvider);
    if (history.isEmpty) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.only(left: NouriSpace.x16, right: NouriSpace.x4),
        decoration: BoxDecoration(
          color: NouriColors.ink,
          borderRadius: BorderRadius.circular(NouriRadius.thumb),
          boxShadow: NouriShadows.toast,
        ),
        child: Row(
          spacing: NouriSpace.x8,
          children: [
            Expanded(
              child: Text(
                history.last.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: NouriText.labelPlain.copyWith(color: NouriColors.surface),
              ),
            ),
            NouriTap(
              onTap: ref.read(foodPreferencesProvider.notifier).undo,
              borderRadius: BorderRadius.circular(NouriSize.touch / 2),
              child: SizedBox(
                height: NouriSize.touch,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: NouriSpace.x6,
                    children: [
                      const NouriIcon(NouriIcons.undo, size: 16, strokeWidth: 2, color: NouriColors.oliveOnInk),
                      Text('Undo', style: NouriText.label.copyWith(color: NouriColors.oliveOnInk)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
