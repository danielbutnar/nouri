// PLACEHOLDER. OWNER: plan_recipe agent, who replaces this file (mockup: Plan).
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../placeholder.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderTabScreen(
      eyebrow: 'Wed 16 Dec – Tue 22 Dec',
      title: 'Your plan',
      owner: 'plan_recipe',
      trailingPlacement: HeaderTrailing.besideTitle,
      trailing: NouriPill(
        style: NouriPillStyle.surface,
        padding: const EdgeInsets.only(left: 16, right: 12),
        trailingIcon: NouriIcons.chevronDown,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: NouriSpace.x6,
          children: [
            const Text('7 days'),
            Text('· Change', style: NouriText.label.copyWith(color: NouriColors.paprika)),
          ],
        ),
        onPressed: () => context.go(Routes.planLength),
      ),
    );
  }
}
