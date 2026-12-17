// The spine on Today and in Me (phase 10), behind NOURI_SPINE:
// - the observe-first card for the first two weeks (SG-9; 01 S11, B/C);
// - "What Nouri has noticed" at day 7, day 14, then monthly (SG-6; 01 S1,
//   A for behaviour, B for retention);
// - "Pick one step": 2–3 rungs of the ladder once observing is done (SG-12;
//   03 S3, B; 05 S1, 2–3 options), and the active step with this week's
//   goal (SG-10, SG-11; 03 S9, A);
// - "Your path" in Me: where you are now, your step, steps climbed (SG-28;
//   03 S10, S12; 01 S1 mirror, A).
// Every decision is the engine's (packages/engine/lib/src/pathway/); these
// widgets only word it. Offers, never commands; nothing is started without
// a tap (0012 §5).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../onboarding/setup_flow.dart';
import 'spine_copy.dart';
import 'spine_state.dart';

/// Whether the spine screens show: the compile-time flag, which tests
/// override.
final spineScreensProvider = Provider<bool>((ref) => spineDefine);

/// The spine cards on Today, in order; nothing when the flag is off.
class SpineTodayCards extends ConsumerWidget {
  const SpineTodayCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(spineScreensProvider)) return const SizedBox.shrink();
    final path = ref.watch(pathwayProvider);
    final gates = ref.watch(pathGatesProvider);
    final today = ref.watch(currentDateProvider);
    final stage = path.stage(today, gates);
    final mirror = ref.watch(mirrorProvider);
    final cards = <Widget>[
      if (mirror != null) MirrorCard(mirror: mirror),
      if (stage == PathStage.observing && path.observingSince != null) const ObserveCard(),
      if (stage == PathStage.choosing && !ref.watch(changeElsewhereProvider)) const PickStepCard(),
      if (stage == PathStage.stepping) const ActiveStepCard(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards)
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: card,
          ),
      ],
    );
  }
}

/// "First, Nouri learns how you eat."
class ObserveCard extends ConsumerWidget {
  const ObserveCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quiet = ref.watch(pathGatesProvider.select((g) => g.noRestriction));
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('First, getting to know you'),
          Text(observeLine(quiet: quiet), style: NouriText.body),
        ],
      ),
    );
  }
}

/// "What Nouri has noticed": a few plain lines, then "Looks right" or
/// "Change my answers". Nothing changes until the person answers.
class MirrorCard extends ConsumerWidget {
  const MirrorCard({super.key, required this.mirror});

  final Mirror mirror;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void seen() => ref.read(mirrorSeenProvider.notifier).seen(mirror.observedDay);
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('What Nouri has noticed'),
          for (final line in mirror.lines) Text(noticingLine(line, wordsOnly: mirror.wordsOnly), style: NouriText.body),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              NouriButton(
                label: 'Looks right',
                variant: NouriButtonVariant.secondary,
                size: NouriButtonSize.small,
                onPressed: seen,
              ),
              NouriButton(
                label: 'Change my answers',
                variant: NouriButtonVariant.secondary,
                size: NouriButtonSize.small,
                onPressed: () {
                  seen();
                  context.push(Routes.setup(SetupStep.whereNow, editing: true));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Pick one step": the first 2–3 rungs; the person picks, or not now.
class PickStepCard extends ConsumerWidget {
  const PickStepCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gates = ref.watch(pathGatesProvider);
    final choices = offers(ref.watch(ladderProvider), gates);
    if (choices.isEmpty) return const SizedBox.shrink();
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('One small step'),
          Text('Want to pick one thing to work on? Any of these is a good start.', style: NouriText.body),
          for (final step in choices)
            NouriButton(
              label: stepTitle(step),
              variant: NouriButtonVariant.secondary,
              size: NouriButtonSize.small,
              onPressed: () => startStep(ref, step),
            ),
        ],
      ),
    );
  }
}

/// Starts [step] from a tap. Another active step asks "replace or queue"
/// first (SG-16); a hold or a gate leaves everything as it was.
void startStep(WidgetRef ref, StepCandidate step, {StartMode mode = StartMode.ask}) {
  final outcome = ref
      .read(pathwayProvider)
      .start(step, gates: ref.read(pathGatesProvider), today: ref.read(currentDateProvider), mode: mode);
  if (outcome case Started(:final pathway)) ref.read(pathwayProvider.notifier).set(pathway);
}

/// The active step and this week's goal.
class ActiveStepCard extends ConsumerWidget {
  const ActiveStepCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(pathwayProvider.select((p) => p.active));
    if (active == null) return const SizedBox.shrink();
    final wordsOnly = ref.watch(pathGatesProvider.select((g) => g.wordsOnly));
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('Your step'),
          Text(stepTitle(active.step), style: NouriText.bodyStrong),
          Text(
            goalLine(active.goal, wordsOnly: wordsOnly),
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// "Your path" in Me: where you are now in one line, the current step, the
/// steps climbed, and a way to change the answers.
class YourPathCard extends ConsumerWidget {
  const YourPathCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(spineScreensProvider)) return const SizedBox.shrink();
    final path = ref.watch(pathwayProvider);
    final gates = ref.watch(pathGatesProvider);
    final climbed = path.history.where((r) => r.end == StepEnd.climbed).length;
    final answered = ref.watch(baselineAnswersProvider) != null;
    final card = NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('Your path'),
          Text(switch (path.stage(ref.watch(currentDateProvider), gates)) {
            PathStage.observing => 'Nouri is still getting to know how you eat.',
            PathStage.choosing when ref.watch(changeElsewhereProvider) =>
              'Your cutting-down goal is your one step for now.',
            PathStage.choosing => 'Ready when you are to pick one small step.',
            PathStage.stepping => 'Now: ${stepTitle(path.active!.step)}.',
            PathStage.held => 'New steps wait for now. Nothing to do.',
          }, style: NouriText.body),
          if (climbed > 0)
            Text(
              gates.wordsOnly ? 'Steps you have made your own are kept here.' : 'Steps made your own: $climbed.',
              style: NouriText.caption.copyWith(color: NouriColors.textMuted),
            ),
          NouriButton(
            label: answered ? 'Change where you are now' : 'Tell Nouri where you are now',
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.small,
            onPressed: () => context.push(Routes.setup(SetupStep.whereNow, editing: true)),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
      child: card,
    );
  }
}
