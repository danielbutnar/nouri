// Me › Food preferences, and one category of it. Both are full pages with a
// back button and the undo bar.
//
// Behaviour evidence: the person's own choices shape the plan
// (research/behaviour/conditions/other-and-model.md finding 8; see
// food_prefs_state.dart). The list, search and undo bar are layout choices
// with no behaviour evidence of their own.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import 'food_prefs_state.dart';
import 'widgets/food_picker.dart';

/// Food preferences: likes and dislikes, and the avoid list.
class FoodPreferencesScreen extends StatelessWidget {
  const FoodPreferencesScreen({super.key, this.initialMode = FoodPickerMode.preferences});

  final FoodPickerMode initialMode;

  @override
  Widget build(BuildContext context) => _FoodPage(
    eyebrow: 'Likes, dislikes and foods you avoid',
    title: 'Food preferences',
    back: () => context.canPop() ? context.pop() : context.go(Routes.me),
    child: FoodPicker(initialMode: initialMode, onOpenGroup: (id) => context.push(Routes.foodGroup(id))),
  );
}

/// One top-level group of the food list, with every subgroup and food.
class FoodGroupScreen extends ConsumerWidget {
  const FoodGroupScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taxonomy = ref.watch(foodTaxonomyProvider);
    void back() => context.canPop() ? context.pop() : context.go(Routes.food);
    final group = taxonomy.lookup(groupId);
    if (group == null || group.parentId != null) {
      return _FoodPage(
        eyebrow: 'Food preferences',
        title: 'Not found',
        back: back,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
          child: Text(
            "This category isn't in Nouri's food list. Go back to see them all.",
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
        ),
      );
    }
    return _FoodPage(
      eyebrow: '${group.nameEn} · ${taxonomy.items(groupId).length} foods',
      title: group.nameRo,
      back: back,
      child: FoodGroupList(groupId: groupId),
    );
  }
}

class _FoodPage extends StatelessWidget {
  const _FoodPage({required this.eyebrow, required this.title, required this.back, required this.child});

  final String eyebrow;
  final String title;
  final VoidCallback back;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: Stack(
        children: [
          SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                      child: NouriIconButton(icon: NouriIcons.back, semanticLabel: 'Back', onPressed: back),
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
                const SizedBox(height: NouriSpace.x24),
                child,
                // Room for the undo bar.
                const SizedBox(height: 112),
              ],
            ),
          ),
          Positioned(
            left: NouriSpace.gutter,
            right: NouriSpace.gutter,
            bottom: NouriInsets.bottom(context) + NouriSpace.x12,
            child: const FoodUndoBar(),
          ),
        ],
      ),
    );
  }
}
