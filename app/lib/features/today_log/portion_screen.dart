import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import 'log_demo.dart';
import 'today_log_state.dart';
import 'widgets/bowl_choice.dart';

/// Step 2 of 2: how big was the bowl? Small, usual or large, preset to what
/// the photo showed (mockup A, Portion).
///
/// Behaviour evidence: propose, confirm, learn (0011 #6); a photo as a first
/// draft the person corrects (research/behaviour/02 S4: accuracy B− with
/// customised prompts, adherence C); rung 4 of the capture ladder, free
/// capture with one confirmation (02 S2, C). Recognition itself is not
/// built: the photo and the guess are labelled examples.
/// The bowl is remembered so the next photo of it is one tap (v2 audit P1;
/// 02 S2: default to the lowest rung).
class PortionScreen extends ConsumerWidget {
  const PortionScreen({super.key});

  /// Width of each bowl drawing, by portion id.
  static const _drawingWidths = {'small': 64.0, 'usual': 84.0, 'large': 104.0};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bowls = ref.watch(repositoryProvider).bowls;
    final log = ref.watch(photoLogProvider);
    final dish = ref.watch(repositoryProvider).dish(LogDemo.photoDishId);

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: NouriInsets.top(context), bottom: NouriInsets.bottom(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x8),
                child: Row(
                  spacing: NouriSpace.x4,
                  children: [
                    NouriIconButton(
                      icon: NouriIcons.back,
                      semanticLabel: 'Back',
                      onPressed: () => context.canPop() ? context.pop() : context.go(Routes.guess),
                    ),
                    Eyebrow(log.knownBowl ? 'Size this time' : 'Step 2 of 2'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
                children: [
                  Semantics(header: true, child: Text('How big was the bowl?', style: NouriText.display)),
                  const SizedBox(height: NouriSpace.x8),
                  Text(
                    log.knownBowl
                        ? 'Your bowl is ${log.photoPortion.id}. Pick the size for this meal.'
                        : 'From the photo it looks ${log.photoPortion.id}. Tap to correct it.',
                    style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                  ),
                  const SizedBox(height: NouriSpace.x24),
                  _DishRow(picture: dish.picture, name: log.name),
                  const SizedBox(height: NouriSpace.x16),
                  Row(
                    spacing: NouriSpace.x8,
                    children: [
                      for (final bowl in bowls)
                        Expanded(
                          child: BowlChoice(
                            label: bowlName(bowl),
                            volume: '${bowl.volumeMl.round()} ml',
                            drawingWidth: _drawingWidths[bowl.id] ?? 84,
                            selected: bowl == log.portion,
                            onTap: () => ref.read(photoLogProvider.notifier).pickPortion(bowl),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: NouriSpace.x16),
                  const NouriNote(
                    leading: NouriIcon(NouriIcons.info, strokeWidth: 1.8, color: NouriColors.textSecondary),
                    text: 'Nouri remembers the bowl, not a number. Next time this bowl shows up, it already knows the size.',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
              child: NouriButton(
                label: 'Confirm: ${bowlName(log.portion).toLowerCase()}',
                expand: true,
                // The meal is saved here, before the Learned screen says
                // "Saved" (audit pre-pass FSD-2). The Learned screen is for
                // the first bowl only (audit P1).
                onPressed: () {
                  ref.read(photoLogProvider.notifier).confirm(announce: log.knownBowl);
                  if (!log.knownBowl) {
                    context.push(Routes.learned);
                    return;
                  }
                  context.go(Routes.today);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The dish being logged, as a small card.
class _DishRow extends StatelessWidget {
  const _DishRow({required this.picture, required this.name});

  final String picture;
  final String name;

  @override
  Widget build(BuildContext context) {
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x8),
      borderRadius: NouriRadius.medium,
      child: Row(
        spacing: NouriSpace.x12,
        children: [
          SizedBox.square(
            dimension: 56,
            child: Illustration.id(picture, borderRadius: BorderRadius.circular(NouriRadius.small)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: NouriText.bodyStrong),
              Text('Lunch · ${LogDemo.lunchTime}', style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}
