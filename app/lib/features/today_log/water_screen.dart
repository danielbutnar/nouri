// Today › Water: today's drinks with quick add and remove, the drink size
// one tap adds, the last seven days, why the range is what it is, and what
// counts as a drink. Built from research/areas/08-hydration.md; the range
// and its reasons come from the engine (hydration.dart). 0012: no streaks,
// no "missed" days, no praise for big numbers. 0003: no diagnosis; where
// fluid is medical, the doctor decides and Nouri only counts.
import 'dart:math' as math;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/widgets/settings_rows.dart';
import 'water_copy.dart';
import 'water_state.dart';

class WaterScreen extends ConsumerWidget {
  const WaterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = ref.watch(fluidTargetProvider);
    final ml = ref.watch(todayWaterProvider);
    final showsHeat = target.mayEncourage;
    final asksForAnswers =
        target.basis.contains(FluidBasis.askClinician) || target.basis.contains(FluidBasis.clinicianLimit);
    return NouriBackPage(
      eyebrow: 'Today · drinks',
      title: 'Water',
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.today),
      children: [
        const SizedBox(height: NouriSpace.x24),
        const _TodayCard(),
        if (showsOverdrinkingNote(ml))
          const Padding(
            padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x12, NouriSpace.gutter, 0),
            child: NouriNote(
              text: overdrinkingNote,
              leading: NouriIcon(NouriIcons.info, size: 20, strokeWidth: 1.8, color: NouriColors.textNote),
            ),
          ),
        const GroupLabel('One tap adds'),
        const _SizeCard(),
        const GroupLabel('This week'),
        const _WeekCard(),
        GroupLabel(target.hasRange ? 'Why this range' : 'Why there is no target'),
        _TextCard(
          paragraphs: [...basisText(target), if (target.hasRange) whyARange],
          action: asksForAnswers
              ? NouriButton(
                  label: 'Your answers',
                  variant: NouriButtonVariant.secondary,
                  size: NouriButtonSize.small,
                  onPressed: () => context.push(Routes.answers),
                )
              : null,
        ),
        if (showsHeat) ...[const GroupLabel('Hot days and exercise'), const _TextCard(paragraphs: heatAndExercise)],
        const GroupLabel('What counts'),
        const _TextCard(paragraphs: whatCounts),
        const GroupLabel('When to get help'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
          child: Column(
            spacing: NouriSpace.x8,
            children: [
              for (final text in whenToGetHelp)
                NouriNote(
                  text: text,
                  leading: const NouriIcon(NouriIcons.warning, size: 20, strokeWidth: 1.8, color: NouriColors.textNote),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
          child: Text(
            'Sources: EFSA reference values for water, ESPEN guidance for older adults, the international consensus '
            'on drinking in sport, and the other studies in Nouri\'s hydration research.',
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
        ),
      ],
    );
  }
}

/// Today's drinks: litres, drinks of the chosen size, the range, and − / +.
class _TodayCard extends ConsumerWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ml = ref.watch(todayWaterProvider);
    final size = ref.watch(waterLogProvider.select((log) => log.size));
    final target = ref.watch(fluidTargetProvider);
    final water = ref.read(waterLogProvider.notifier);
    final count = drinksOf(ml, size);
    final range = rangeLitres(target);
    final noun = drinkNoun(size, 1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NouriSpace.x12,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x4,
                children: [
                  const Eyebrow('So far today'),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: NouriSpace.x8,
                    children: [
                      Text(litresValue(ml), style: NouriText.display.copyWith(fontFeatures: tabularFigures)),
                      Flexible(
                        child: Text(
                          'litres · ${formatDecimal(count)} ${drinkNoun(size, count)}',
                          style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                  Text(switch (range) {
                    final text? => 'Your range: $text of drinks a day',
                    null =>
                      target.basis.contains(FluidBasis.clinicianLimit)
                          ? 'Counted against the limit your doctor set'
                          : 'Counted, with no target',
                  }, style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
                ],
              ),
            ),
            // Side by side on a 390 px phone; stacked when the labels would
            // not fit ("One more bottle" at 320 px).
            LayoutBuilder(
              builder: (context, constraints) {
                final less = NouriButton(
                  label: 'One $noun less',
                  variant: NouriButtonVariant.secondary,
                  size: NouriButtonSize.medium,
                  expand: true,
                  horizontalPadding: NouriSpace.x8,
                  onPressed: ml > 0 ? water.removeOne : null,
                );
                final more = NouriButton(
                  label: 'One more $noun',
                  variant: NouriButtonVariant.dark,
                  size: NouriButtonSize.medium,
                  expand: true,
                  horizontalPadding: NouriSpace.x8,
                  onPressed: ml < maxLoggedDayMl ? water.addOne : null,
                );
                if (constraints.maxWidth < 290) {
                  return Column(spacing: NouriSpace.x8, children: [more, less]);
                }
                return Row(
                  spacing: NouriSpace.x12,
                  children: [
                    Expanded(child: less),
                    Expanded(child: more),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Cup, glass or bottle: what one tap adds, here and on Today.
class _SizeCard extends ConsumerWidget {
  const _SizeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(waterLogProvider.select((log) => log.size));
    final controller = ref.read(waterLogProvider.notifier);
    return SettingsCard(
      rows: [
        SettingsBlockRow(
          title: drinkName(size),
          note: SettingsNote('${size.ml} ml a tap'),
          child: NouriSegmented<DrinkSize>(
            segments: [for (final s in DrinkSize.values) (s, '${drinkName(s)} ${s.ml}')],
            selected: size,
            onChanged: controller.setSize,
          ),
        ),
      ],
    );
  }
}

/// Seven days as bars, oldest first, today last. The range is a light band
/// when there is one; days with nothing added stay empty.
class _WeekCard extends ConsumerWidget {
  const _WeekCard();

  static const _barArea = 96.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(waterWeekProvider);
    final target = ref.watch(fluidTargetProvider);
    final top = [for (final day in week) day.ml, ?target.lowMl, ?target.highMl, 1000].reduce(math.max).toDouble();
    double height(int ml) => _barArea * ml / top;
    final band = target.hasRange ? (height(target.lowMl!), height(target.highMl ?? target.lowMl!)) : null;
    final caption = NouriText.caption.copyWith(color: NouriColors.textMuted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NouriSpace.x8,
          children: [
            SizedBox(
              height: _barArea,
              child: Stack(
                // Expand, so the bars stand on the bottom of the area (a
                // loose Row would sit at the top and every tallest bar
                // would look full).
                fit: StackFit.expand,
                children: [
                  if (band case (final low, final high))
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: low,
                      height: math.max(2, high - low),
                      child: const ColoredBox(color: NouriColors.skyTint),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: NouriSpace.x8,
                    children: [
                      for (final day in week)
                        Expanded(
                          child: Semantics(
                            label:
                                '${formatLongDate(day.date).split(' ').first}: '
                                '${day.ml == 0 ? 'nothing added' : litres(day.ml)}',
                            child: Container(
                              height: day.ml == 0 ? 0 : math.max(3, height(day.ml)),
                              decoration: BoxDecoration(
                                color: NouriColors.water,
                                borderRadius: BorderRadius.circular(NouriSpace.x4),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            ExcludeSemantics(
              child: Row(
                spacing: NouriSpace.x8,
                children: [
                  for (final (i, day) in week.indexed)
                    Expanded(
                      child: Column(
                        children: [
                          // Scaled down rather than cut ("Toda") on a 320 px phone.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              i == week.length - 1 ? 'Today' : formatShortDate(day.date).split(' ').first,
                              style: NouriText.weekday.copyWith(
                                color: i == week.length - 1 ? NouriColors.ink : NouriColors.textMuted,
                              ),
                              maxLines: 1,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              day.ml == 0 ? '' : litresValue(day.ml),
                              style: caption.copyWith(fontFeatures: tabularFigures),
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Text(
              band == null ? '$weekNote Litres a day.' : '$weekNote Litres a day; the band is your range.',
              style: caption,
            ),
          ],
        ),
      ),
    );
  }
}

/// Paragraphs in a card, with an optional action below.
class _TextCard extends StatelessWidget {
  const _TextCard({required this.paragraphs, this.action});

  final List<String> paragraphs;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x12,
          children: [
            for (final text in paragraphs) Text(text, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
            ?action,
          ],
        ),
      ),
    );
  }
}
