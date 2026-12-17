import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import 'log_demo.dart';
import 'today_log_state.dart';
import 'widgets/confidence.dart';

/// Nouri's guess, step 1 of 2: the dish it sees, alternatives, sides on the
/// tray, and how sure it is (mockup A, Nouri's guess).
///
/// Behaviour evidence: propose, confirm, learn (0011 #6); a photo as a first
/// draft the person corrects (research/behaviour/02 S4: accuracy B− with
/// customised prompts, adherence C); rung 4 of the capture ladder, free
/// capture with one confirmation (02 S2, C). Recognition itself is not
/// built: the photo and the guess are labelled examples.
/// Saying how sure Nouri is, and offering alternatives, is the "here's what
/// I understood" check before anything is saved (02 S5, C).
class GuessScreen extends ConsumerWidget {
  const GuessScreen({super.key});

  /// Height of the photo; the panel overlaps its last 28 px.
  static const _photoHeight = 330.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(photoLogProvider);
    final controller = ref.read(photoLogProvider.notifier);
    final bottom = NouriInsets.bottom(context);
    void retake() => context.canPop() ? context.pop() : context.go(Routes.camera);
    final sides = log.sideNames;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, height: _photoHeight, child: Illustration(Picture.ciorbaBurta)),
          Positioned(
            top: NouriInsets.top(context) + NouriSpace.x8,
            left: NouriSpace.gutter,
            child: SizedBox.square(
              dimension: NouriSize.touch,
              child: NouriTap(
                onTap: retake,
                semanticLabel: 'Retake photo',
                color: NouriColors.floatingSurface,
                borderRadius: BorderRadius.circular(NouriSize.touch / 2),
                child: const Center(child: NouriIcon(NouriIcons.back)),
              ),
            ),
          ),
          Positioned.fill(
            top: _photoHeight - NouriRadius.sheet,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: NouriColors.paper,
                borderRadius: BorderRadius.vertical(top: Radius.circular(NouriRadius.sheet)),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  NouriSpace.gutter,
                  NouriSpace.x24,
                  NouriSpace.gutter,
                  bottom + NouriSize.buttonLarge + NouriSpace.x24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: NouriSpace.x8,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Eyebrow(log.oneTap ? "Nouri's guess" : "Nouri's guess · step 1 of 2"),
                        Confidence(sure: log.isNourisGuess),
                      ],
                    ),
                    Semantics(header: true, child: Text(log.name, style: NouriText.display)),
                    Text(
                      '1 ${bowlName(log.photoPortion).toLowerCase()}${log.knownBowl ? ' (your bowl)' : ''}'
                      '${sides.isEmpty ? '' : ', with ${sides.join(' and ')}'}',
                      style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                    ),
                    Text(
                      'An example: photo recognition comes later, so Nouri shows how a photo is logged.',
                      style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                    ),
                    if (log.oneTap)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          height: NouriSize.touch,
                          child: NouriTap(
                            onTap: () => context.push(Routes.portion),
                            child: Center(
                              widthFactor: 1,
                              child: Text(
                                'A different size this time?',
                                style: NouriText.label.copyWith(color: NouriColors.paprikaText),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const _GroupLabel('Or was it'),
                    Wrap(
                      spacing: NouriSpace.x8,
                      runSpacing: NouriSpace.x8,
                      children: [
                        for (final (i, name) in LogDemo.guesses.indexed)
                          NouriChoiceChip(label: name, selected: log.guess == i, onTap: () => controller.pickGuess(i)),
                      ],
                    ),
                    const _GroupLabel('Also on the tray'),
                    Wrap(
                      spacing: NouriSpace.x8,
                      runSpacing: NouriSpace.x8,
                      children: [
                        for (final side in LogDemo.sides)
                          NouriCheckChip(
                            label: side.label,
                            checked: log.sides.contains(side.id),
                            onTap: () => controller.toggleSide(side.id),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // The action row sits on paper with a fade above it, as the other
          // bottom bars do, so the chips never draw under the see-through
          // Retake button on short screens (audit pre-pass A11Y-10).
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: NouriSpace.x24,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [NouriColors.paper.withValues(alpha: 0), NouriColors.paper],
                      ),
                    ),
                  ),
                ),
                ColoredBox(
                  color: NouriColors.paper,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(NouriSpace.gutter, 0, NouriSpace.gutter, bottom),
                    child: Row(
                      spacing: NouriSpace.x12,
                      children: [
                        SizedBox(
                          width: 120,
                          child: NouriButton(
                            label: 'Retake',
                            variant: NouriButtonVariant.secondary,
                            expand: true,
                            onPressed: retake,
                          ),
                        ),
                        Expanded(
                          child: NouriButton(
                            label: "That's right",
                            expand: true,
                            // A known bowl and Nouri's own guess: one confirm, then
                            // Today with the line back (audit P1).
                            onPressed: () {
                              if (!log.oneTap) {
                                context.push(Routes.portion);
                                return;
                              }
                              controller.confirm();
                              context.go(Routes.today);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// An eyebrow that starts a group, 16 px below the one before.
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: NouriSpace.x16),
    child: Semantics(header: true, child: Eyebrow(text)),
  );
}
