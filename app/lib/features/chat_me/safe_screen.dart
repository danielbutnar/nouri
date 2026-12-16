import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import 'household_state.dart';
import 'safety_state.dart';

/// After "I'm safe now": a calm follow-up. No reminders today, an offer to
/// tell the household's other adult, and a record kept for the doctor.
class SafeScreen extends ConsumerWidget {
  const SafeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          NouriSpace.gutter,
          NouriInsets.top(context) + NouriSpace.x32,
          NouriSpace.gutter,
          NouriInsets.bottom(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NouriSpace.x16,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: NouriColors.oliveTint, shape: BoxShape.circle),
                child: const NouriIcon(NouriIcons.heart, size: 26, color: NouriColors.oliveDeep),
              ),
            ),
            Semantics(
              header: true,
              child: Text("Glad you're safe.", style: NouriText.display.copyWith(letterSpacing: 0)),
            ),
            Text(
              "If it comes back, call 112 straight away. It's worth telling your doctor this week, even if it has passed.",
              style: NouriText.body.copyWith(color: NouriColors.textSecondary),
            ),
            const _FollowUpCard(),
            const Spacer(),
            NouriButton(label: 'Back to Today', expand: true, onPressed: () => context.go(Routes.today)),
          ],
        ),
      ),
    );
  }
}

class _FollowUpCard extends ConsumerWidget {
  const _FollowUpCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adult = ref.watch(householdAdultProvider);
    final told = ref.watch(toldHouseholdProvider);
    return NouriCard(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FollowUpRow(
            icon: NouriIcons.clock,
            padding: NouriSpace.x16,
            child: Text('No reminders until tomorrow. Nothing to log today.'),
          ),
          if (adult != null) ...[
            const CardDivider(),
            _FollowUpRow(
              icon: NouriIcons.person,
              padding: NouriSpace.x12,
              child: told
                  ? ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: NouriSize.touch),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${adult.name} got a short note. Nothing more is shared.',
                          style: const TextStyle(color: NouriColors.oliveDeep),
                        ),
                      ),
                    )
                  : Row(
                      spacing: NouriSpace.x12,
                      children: [
                        Expanded(child: Text('Let ${adult.name} know?')),
                        NouriButton(
                          label: 'Tell ${adult.name}',
                          variant: NouriButtonVariant.dark,
                          size: NouriButtonSize.small,
                          onPressed: ref.read(safetyProvider.notifier).tellHousehold,
                        ),
                      ],
                    ),
            ),
          ],
          const CardDivider(),
          const _FollowUpRow(
            icon: NouriIcons.document,
            padding: NouriSpace.x16,
            child: Text('Your message and the time are kept on this phone, so you can show your doctor.'),
          ),
        ],
      ),
    );
  }
}

/// An olive icon beside 15 px text.
class _FollowUpRow extends StatelessWidget {
  const _FollowUpRow({required this.icon, required this.padding, required this.child});

  final NouriIconData icon;

  /// Top and bottom padding (16, or 12 around a 44 px button).
  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: padding),
      child: Row(
        spacing: NouriSpace.x12,
        children: [
          NouriIcon(icon, size: 22, strokeWidth: 1.8, color: NouriColors.olive),
          Expanded(
            child: DefaultTextStyle.merge(style: NouriText.body, child: child),
          ),
        ],
      ),
    );
  }
}
