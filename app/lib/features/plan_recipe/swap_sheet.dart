// PLACEHOLDER. OWNER: plan_recipe agent, who replaces this file (mockup: Swap a meal).
import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';

import '../placeholder.dart';

class SwapSheet extends StatelessWidget {
  const SwapSheet({super.key, required this.day, required this.slot});

  /// Day offset from the plan start (0 = first day).
  final int day;
  final MealSlot slot;

  @override
  Widget build(BuildContext context) =>
      PlaceholderSheet(title: 'Swap ${slot.name}, day ${day + 1}', owner: 'plan_recipe');
}
