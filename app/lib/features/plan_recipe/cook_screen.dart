// PLACEHOLDER. OWNER: plan_recipe agent, who replaces this file (mockup: Cooking mode).
import 'package:flutter/widgets.dart';

import '../../router.dart';
import '../placeholder.dart';

class CookScreen extends StatelessWidget {
  const CookScreen({super.key, required this.dishId});

  final String dishId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderPage(title: 'Cooking mode', owner: 'plan_recipe', fallback: Routes.recipe(dishId));
}
