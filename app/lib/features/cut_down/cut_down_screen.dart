// Me › Cutting down: the goals this build shows, the current one first
// (docs/phases/phase-8-habits-design.md "Screens"; research/behaviour/
// habits.md, "H" below).
//
// - One active reduction goal at a time, at most one queued (H S1; C).
// - Goals are named as the person names them, never as diagnoses (H S7;
//   0015).
// - A gated form is explained kindly, with no reason asked (H "Who gets
//   what"; design "Screens"): the engine's CutDownAccess decides it.
// - The person can change or stop a goal at any time (H S2: Nouri never
//   changes a goal by itself).
// - A goal of a kind this build does not show (made in a flagged build) is
//   kept, not shown: here it counts as no goal, so a shown kind can start.
// - The cue reminder can be removed at any time (H "Reminders"): on the
//   goal's card, and on its kept maintenance.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../reminders/reminders_state.dart';
import 'cut_down_copy.dart';
import 'cut_down_flags.dart';
import 'cut_down_state.dart';

class CutDownScreen extends ConsumerWidget {
  const CutDownScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(shownCutDownGoalProvider)?.kind;
    final kinds = [...ref.watch(visibleCutDownKindsProvider)]
      ..sort((a, b) => (b == active ? 1 : 0) - (a == active ? 1 : 0));
    return NouriBackPage(
      eyebrow: pickerEyebrow,
      title: pickerTitle,
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.me),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
          child: Text(pickerIntro, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x12,
            children: [
              if (kinds.isEmpty) Text(notAvailableLine, style: NouriText.body),
              for (final kind in kinds) _KindCard(kind: kind),
            ],
          ),
        ),
      ],
    );
  }
}

class _KindCard extends ConsumerWidget {
  const _KindCard({required this.kind});

  final CutDownKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(cutDownProvider);
    final access = ref.watch(cutDownAccessProvider(kind));
    final controller = ref.read(cutDownProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    final active = ref.watch(shownCutDownGoalProvider)?.kind;
    final isGoal = active == kind;
    final isQueued = record.queued == kind;
    final kept = record.maintenance?.kind == kind && record.maintenance!.mode != MaintenanceMode.stopTracking;
    final tag = isGoal
        ? yourGoalTag
        : isQueued
        ? nextUpTag
        : kept
        ? maintenanceTag
        : null;
    // Unknown medicines: setup asks one question first, so no form line yet.
    final mgShown = ref.watch(cutDownNumbersProvider(kind));
    final form = access.asksMedicineQuestion ? null : formLine(access.form, mgShown: mgShown);
    final cue = ref.watch(reminderSettingsProvider.select((s) => s.cue));
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          if (tag != null) NouriTag(tag),
          Text(kindName(kind), style: NouriText.title),
          Text(kindBlurb(kind), style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
          if (form != null) Text(form, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
          // The cue reminder can be removed at any time (H "Reminders").
          if ((isGoal || kept) && cue != null) ...[
            Text(cueSetLine(cue.minute), style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
            NouriButton(
              label: removeCueLabel,
              variant: NouriButtonVariant.secondary,
              size: NouriButtonSize.small,
              onPressed: () => ref.read(reminderRecordProvider.notifier).setCue(null),
            ),
          ],
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              if (isGoal)
                NouriButton(
                  label: stopGoalLabel,
                  variant: NouriButtonVariant.secondary,
                  size: NouriButtonSize.small,
                  onPressed: () {
                    controller.stop();
                    toast.show(stoppedToast);
                  },
                )
              else if (active == null)
                NouriButton(
                  label: isQueued ? startNowLabel : startLabel,
                  variant: NouriButtonVariant.secondary,
                  size: NouriButtonSize.small,
                  onPressed: () => context.push(Routes.cutDownKind(kind)),
                )
              else if (!isQueued)
                NouriButton(
                  label: queueLabel,
                  variant: NouriButtonVariant.secondary,
                  size: NouriButtonSize.small,
                  onPressed: () {
                    controller.queue(kind);
                    toast.show(queuedToast);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
