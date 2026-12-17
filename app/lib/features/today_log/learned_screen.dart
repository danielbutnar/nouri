import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../plan_recipe/plan_copy.dart';
import 'log_demo.dart';
import 'today_log_state.dart';

/// Got it: Nouri says what it learned about the bowl and shows the lunch as
/// it will sit on today's card (mockup A, Learned).
///
/// Behaviour evidence: propose, confirm, learn (0011 #6); a photo as a first
/// draft the person corrects (research/behaviour/02 S4: accuracy B− with
/// customised prompts, adherence C); rung 4 of the capture ladder, free
/// capture with one confirmation (02 S2, C). Recognition itself is not
/// built: the photo and the guess are labelled examples.
/// That saying what was learned, once, makes the next log lighter is a
/// design inference (C; 02 S2 has no trial of it); the line back on Today is
/// the personal feedback of 01 S1 (log_feedback.dart).
class LearnedScreen extends ConsumerWidget {
  const LearnedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(photoLogProvider);
    final dish = ref.watch(repositoryProvider).dish(LogDemo.photoDishId);
    final bowl = bowlName(log.portion).toLowerCase();
    final sides = log.sideNames;

    // The lunch was saved on the Portion screen; this only leaves
    // (audit pre-pass FSD-2).
    void finish() {
      ref.read(photoLogProvider.notifier).announcePending();
      context.go(Routes.today);
    }

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          NouriSpace.gutter,
          NouriInsets.top(context) + 48,
          NouriSpace.gutter,
          NouriInsets.bottom(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Center(child: _PhotoWithTick(picture: dish.picture)),
                  const SizedBox(height: NouriSpace.x32),
                  Semantics(
                    header: true,
                    child: Text(
                      'Got it.',
                      textAlign: TextAlign.center,
                      style: NouriText.display.copyWith(letterSpacing: 0),
                    ),
                  ),
                  const SizedBox(height: NouriSpace.x8),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(
                        "I'll remember your bowl. Next time I see it, I'll know a $bowl is about "
                        "${log.portion.volumeMl.round()} ml, so you won't have to tell me.",
                        textAlign: TextAlign.center,
                        style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(height: NouriSpace.x24),
                  NouriCard(
                    padding: const EdgeInsets.all(NouriSpace.x16),
                    borderRadius: NouriRadius.medium,
                    child: Row(
                      spacing: NouriSpace.x12,
                      children: [
                        const NouriIcon(NouriIcons.bowl, size: 22, strokeWidth: 1.8, color: NouriColors.olive),
                        Expanded(
                          child: Text(
                            'Saved: your bowl holds about ${log.portion.volumeMl.round()} ml ($bowl). '
                            'You can change it in Me.',
                            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: NouriSpace.x12),
                  _TodayCardPreview(
                    picture: dish.picture,
                    name: log.name,
                    // Where the photo went: the clock's slot, or its own
                    // entry when that slot already held a meal (audit
                    // pre-pass BC-3).
                    where: switch (log.placed ?? _wouldGo(ref)) {
                      MealSlot.snack => ref.watch(romanianProvider) ? 'masă separată' : 'its own entry',
                      final slot => slotName(slot, romanian: ref.watch(romanianProvider)).toLowerCase(),
                    },
                    line: [bowlName(log.portion), if (sides.isNotEmpty) sides.join(', ')].join(' · '),
                  ),
                  const SizedBox(height: NouriSpace.x4),
                  Center(
                    child: SizedBox(
                      height: NouriSize.touch,
                      child: NouriTap(
                        onTap: () => context.canPop() ? context.pop() : context.go(Routes.portion),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              'Not right? Change the size',
                              style: NouriText.label.copyWith(color: NouriColors.paprikaText),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            NouriButton(label: 'Back to Today', expand: true, onPressed: finish),
          ],
        ),
      ),
    );
  }
}

/// Where a photo confirmed now would go (the page opened by link, before a
/// confirm): the clock's slot, or its own entry when that slot is taken.
MealSlot _wouldGo(WidgetRef ref) {
  final slot = slotAt(ref.read(clockProvider)());
  return ref.watch(todayProvider).meal(slot) == null ? slot : MealSlot.snack;
}

/// The meal photo in a circle with an olive tick badge.
class _PhotoWithTick extends StatelessWidget {
  const _PhotoWithTick({required this.picture});

  final String picture;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 200,
      child: Stack(
        children: [
          Positioned.fill(child: Illustration.id(picture, borderRadius: BorderRadius.circular(100))),
          Positioned(
            right: 4,
            bottom: 8,
            // CSS: a 56 px span plus a 4 px border each side, 28 px corners.
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: NouriColors.olive,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: NouriColors.paper, width: 4),
              ),
              alignment: Alignment.center,
              child: const NouriIcon(NouriIcons.check, size: 26, strokeWidth: 2.6, color: NouriColors.surface),
            ),
          ),
        ],
      ),
    );
  }
}

/// The lunch as it will show on today's card.
class _TodayCardPreview extends StatelessWidget {
  const _TodayCardPreview({required this.picture, required this.name, required this.line, required this.where});

  final String picture;
  final String name;

  /// "lunch", or "its own entry".
  final String where;

  /// "Large bowl · bread, hot pepper".
  final String line;

  @override
  Widget build(BuildContext context) {
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x12),
      borderRadius: NouriRadius.medium,
      child: Row(
        spacing: NouriSpace.x12,
        children: [
          SizedBox.square(
            dimension: 64,
            child: Illustration.id(picture, borderRadius: BorderRadius.circular(NouriRadius.small)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NouriSpace.x2,
              children: [
                Eyebrow("On today's card · $where"),
                Text(name, style: NouriText.bodyStrong),
                Text(line, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
