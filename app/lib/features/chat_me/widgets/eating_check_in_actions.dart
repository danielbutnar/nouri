// The 4.4 kind check-in's way back (0003 part 4.4; round 3, finding F).
// Shown on the check-in's card in the chat and on Me under Numbers, so the
// way back never depends on today's chat: the chat starts empty each day,
// and a check-in opened with an emergency (level 3) has no card at all.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../../router.dart';
import '../../onboarding/profile_state.dart';
import '../../onboarding/setup_flow.dart';
import '../eating_check_in_state.dart';

/// While the check-in is open: numbers are hidden, the eating questions
/// (the SCOFF re-screen) are one tap away, and once they were answered again
/// and no protection keeps numbers off, one tap brings numbers back. Nothing
/// shows once it is closed.
class EatingCheckInActions extends ConsumerWidget {
  const EatingCheckInActions({super.key, required this.lang});

  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkIn = ref.watch(eatingCheckInProvider);
    if (!checkIn.open) return const SizedBox.shrink();
    final gates = ref.watch(gatesProvider);
    final answered = checkIn.rescreened;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Text(
          answered && !gates.numbersAllowed ? EatingCheckInCopy.answered(lang) : EatingCheckInCopy.rescreen(lang),
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        if (!answered)
          NouriButton(
            label: EatingCheckInCopy.answer(lang),
            expand: true,
            onPressed: () => context.push(Routes.setup(SetupStep.eatingQuestions, editing: true)),
          ),
        if (mayClose(checkIn, gates: gates))
          NouriButton(
            label: EatingCheckInCopy.showNumbers(lang),
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => ref.read(eatingCheckInProvider.notifier).close(gates: gates),
          ),
      ],
    );
  }
}
