// PLACEHOLDER. OWNER: plan_recipe agent, who replaces this file (mockup: Recipe).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import '../../data/demo_repository.dart';
import '../../router.dart';
import '../placeholder.dart';

class RecipeScreen extends ConsumerWidget {
  const RecipeScreen({super.key, required this.dishId});

  final String dishId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dish = ref.watch(repositoryProvider).dish(dishId);
    return PlaceholderPage(title: dish.name, picture: dish.picture, owner: 'plan_recipe', fallback: Routes.plan);
  }
}
