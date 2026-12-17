// Me › How Nouri adapts to you: the approaches the person chose and every
// change each makes, with why it is there, and a one-tap off for each
// change and for the whole approach.
//
// Behaviour evidence:
// - Self-report only; every change visible and changeable; one tap off
//   (0015 decision 2 and criterion 3; research/behaviour/conditions/README.md §7.4
//   and §7.5).
// - The whole approach off stays one tap, with Undo on the toast for a few
//   seconds that brings back the exact choice (audit BPS-13). The length
//   (ApproachesController.undoWindow) is a design choice, grade C; after
//   it the choice is gone (README §8 "Store the least").
// - Letting people choose their adaptations: fewer drop-outs (OR 1.79) and
//   better outcomes (d = 0.28) when preferences are accommodated
//   (conditions/other-and-model.md [O20], grade A for psychotherapy, not
//   apps).
// - "Because you told Nouri about …" on every change: explanations gave
//   users a sense of control (other-and-model.md [O24], grade C, one design
//   study).
// - "Still useful?" every 3 months and the low period's "still?" after 7
//   days, ending after 7 more: README §7.5, design choices, grade C.
// - Wave 2 (docs/phases/phase-6b-conditions-design.md, "App"): chronic
//   pain or ME/CFS calls the low period "Low energy today", marked only by
//   the person, with "Still low on energy?" and "Feeling steadier"; no
//   prompt ever suggests going back to an earlier activity level
//   (pain-fatigue.md [P1] 1.11.15–16, a guideline, C beneath; the state's
//   length is a design choice, grade C). The person's own activity level
//   shows in their words, "set by your clinician" when they said so ([P1]
//   1.11.2, 1.11.13; 0003 part 7). The anxiety card names talking therapy
//   (wave2-evidence.md [Q22], grade A), never in a notification.
// - Safety keys on symptoms, answers, medicines and age, never on an
//   approach (0003 part 2.3), so this screen changes no safety rule. The
//   numbers shown are 112, first and always, then the lines verified from
//   official sources for the approaches in use (0003 part 2.2;
//   helplines.dart; research/behaviour/conditions/helplines-ro.md), each
//   with its hours and "check hours". This is the person's own Me screen,
//   never a household one.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/me_state.dart';
import '../chat_me/widgets/settings_rows.dart';
import 'adapts_entry.dart';
import 'approaches_state.dart';
import 'conditions_copy.dart';
import 'conditions_flags.dart';

class AdaptsScreen extends ConsumerWidget {
  const AdaptsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final available = ref.watch(availableConditionsProvider);
    final chosen = ref.watch(approachesProvider).choices;
    final active = [
      for (final c in available)
        if (chosen.containsKey(c)) c,
    ];
    final others = [
      for (final c in available)
        if (!chosen.containsKey(c)) c,
    ];
    final today = ref.watch(currentDateProvider);
    // 112 first, then the verified lines for the approaches in use.
    final lines = helplinesFor({for (final c in active) ...helplinePurposesFor(c)}, today);
    return NouriBackPage(
      eyebrow: ConditionsCopy.eyebrow.of(language),
      title: ConditionsCopy.title.of(language),
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.me),
      children: [
        _Padded(
          top: NouriSpace.x12,
          child: Text(
            ConditionsCopy.intro.of(language),
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
        ),
        if (available.any((c) => !mayShip(c)))
          _Padded(
            top: NouriSpace.x16,
            child: NouriNote(text: ConditionsCopy.testBuild.of(language)),
          ),
        if (active.isNotEmpty) GroupLabel(ConditionsCopy.activeGroup.of(language)),
        for (final condition in active) _ApproachCard(condition: condition),
        if (others.isNotEmpty) GroupLabel(ConditionsCopy.availableGroup.of(language)),
        for (final condition in others) _AvailableCard(condition: condition),
        _Padded(
          top: NouriSpace.x24,
          child: NouriNote(text: ConditionsCopy.safety(lines.first.number).of(language)),
        ),
        for (final line in lines.skip(1))
          _Padded(
            top: NouriSpace.x12,
            child: NouriNote(text: helplineWords(line).of(language)),
          ),
      ],
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child, this.top = 0});

  final Widget child;
  final double top;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: EdgeInsets.fromLTRB(NouriSpace.gutter, top, NouriSpace.gutter, 0), child: child);
}

/// One active approach: its switch, its prompts and each change.
class _ApproachCard extends ConsumerWidget {
  const _ApproachCard({required this.condition});

  final Condition condition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final choice = ref.watch(approachesProvider.select((s) => s.choices[condition]));
    if (choice == null) return const SizedBox.shrink();
    final controller = ref.read(approachesProvider.notifier);
    final today = ref.watch(currentDateProvider);
    final edGate = ref.watch(adaptationProvider.select((a) => a.eatingDisorderGate));
    final offerUpTo = ref.watch(adaptationProvider.select((a) => a.reminderOfferUpTo));
    final merged = ref.watch(adaptationProvider.select((a) => a.dimensions));
    final settled = ref.watch(safetySettledProvider);
    final approach = approachOf(condition);
    final name = (en: approach.name, ro: approach.nameRo);
    final heading = headingName(name.of(language));
    final because = ConditionsCopy.because(name.en, name.ro).of(language);
    final answers = choice.answers;
    // Chronic pain or ME/CFS calls the low-period state "Low energy today".
    final lowEnergy = condition == Condition.chronicPainOrMeCfs;
    final rows = <Widget>[
      // The whole approach off, in one tap (README §7.5).
      SettingsTapRow(
        title: heading,
        subtitle: because,
        gap: NouriSpace.x16,
        toggled: true,
        trailing: const NouriSwitch(value: true),
        onTap: () => switchOffApproach(context, ref, condition),
      ),
      if (choice.stillUsefulDue(today))
        _Prompt(
          text: ConditionsCopy.stillUseful.of(language),
          actions: [
            (ConditionsCopy.keep.of(language), true, () => controller.keepStillUseful(condition)),
            (ConditionsCopy.switchOff.of(language), false, () => switchOffApproach(context, ref, condition)),
          ],
        ),
      if (answers.lowPeriodStillDue(today))
        _Prompt(
          text: (lowEnergy ? ConditionsCopy.lowEnergyStill : ConditionsCopy.lowPeriodStill).of(language),
          actions: [
            (ConditionsCopy.yesStill.of(language), true, () => controller.answerLowPeriod(condition, still: true)),
            (
              (lowEnergy ? ConditionsCopy.feelingSteadier : ConditionsCopy.hasPassed).of(language),
              false,
              () => controller.answerLowPeriod(condition, still: false),
            ),
          ],
        )
      else if (answers.lowPeriodSince != null && answers.lowPeriodLapsed(today))
        _Prompt(
          text: (lowEnergy ? ConditionsCopy.lowEnergyEnded : ConditionsCopy.lowPeriodEnded).of(language),
          actions: [(ConditionsCopy.ok.of(language), true, () => controller.answerLowPeriod(condition, still: false))],
        )
      else if (lowEnergy && answers.lowPeriodActive(today))
        _Prompt(
          text: ConditionsCopy.lowEnergyOn.of(language),
          actions: [
            (
              ConditionsCopy.feelingSteadier.of(language),
              false,
              () => controller.answerLowPeriod(condition, still: false),
            ),
          ],
        )
      else if (lowEnergy)
        // Only the person marks it; nothing infers it (0003 part 2.3).
        SettingsTapRow(
          title: ConditionsCopy.lowEnergyToday.of(language),
          subtitle: ConditionsCopy.lowEnergyWhy.of(language),
          trailing: Text(
            ConditionsCopy.mark.of(language),
            style: NouriText.label.inButton.copyWith(color: NouriColors.paprika),
          ),
          onTap: () => controller.markLowPeriod(condition),
        ),
      // A content line, never in a notification ([Q22], grade A).
      if (condition == Condition.anxiety) _Line(ConditionsCopy.anxietyTherapy.of(language)),
      if (condition == Condition.chronicPainOrMeCfs &&
          answers.ownActivityLevel != null &&
          !choice.offChanges.contains('pacing.own-level'))
        _Line(
          [
            ConditionsCopy.ownLevel(answers.ownActivityLevel!).of(language),
            if (answers.activityLevelByClinician == true) ConditionsCopy.setByClinician.of(language),
          ].join(' · '),
        ),
      for (final change in approach.changes)
        _ChangeRow(
          condition: condition,
          change: change,
          status: changeStatus(
            change,
            choice,
            today: today,
            eatingDisorderGate: edGate,
            reminderOfferUpTo: offerUpTo,
            merged: merged,
            settled: settled,
          ),
        ),
      SettingsTapRow(
        title: ConditionsCopy.changeAnswers.of(language),
        trailing: const RowChevron(),
        onTap: () => context.push(Routes.adaptsPreview(condition)),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: NouriSpace.x16),
      child: SettingsCard(rows: rows),
    );
  }
}

/// Switches [condition]'s whole approach off in one tap and shows the
/// toast with Undo for [ApproachesController.undoWindow] (audit BPS-13).
/// Undo brings back the exact choice; when the toast ends, by time, a
/// later toast or a navigation, the choice is let go. The toast's actions
/// read the container, not [ref]: this card is gone once the approach is
/// off.
void switchOffApproach(BuildContext context, WidgetRef ref, Condition condition) {
  final language = ref.read(settingsProvider.select((s) => s.language));
  final approach = approachOf(condition);
  final container = ProviderScope.containerOf(context, listen: false);
  final token = ref.read(approachesProvider.notifier).stop(condition);
  if (token == null) return;
  final toast = ref.read(toastProvider.notifier);
  toast.show(
    ConditionsCopy.switchedOff(approach.name, approach.nameRo).of(language),
    bottom: ToastOffset.page,
    duration: ApproachesController.undoWindow,
    action: ToastAction(ConditionsCopy.undo.of(language), () {
      final back = container.read(approachesProvider.notifier).undoStop(token);
      container
          .read(toastProvider.notifier)
          .show(
            (back ? ConditionsCopy.backOn : ConditionsCopy.notBack).of(language),
            bottom: ToastOffset.page,
            failed: !back,
          );
    }),
    onEnd: () => container.read(approachesProvider.notifier).forgetStopped(token),
  );
}

/// One change: its words, why it is there and where it stands, with its
/// own switch when it has one.
class _ChangeRow extends ConsumerWidget {
  const _ChangeRow({required this.condition, required this.change, required this.status});

  final Condition condition;
  final ApproachChange change;
  final ChangeStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final approach = approachOf(condition);
    final summary = language == Language.romanian ? change.summaryRo : change.summary;
    final because = ConditionsCopy.because(approach.name, approach.nameRo).of(language);
    final subtitle = '$because · ${statusWords(status, fixed: !change.switchable).of(language)}';
    if (!change.switchable || ruledBySafety(status)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x2,
          children: [
            Text(summary, style: NouriText.bodyStrong),
            Text(subtitle, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
          ],
        ),
      );
    }
    final on = changeIsOn(status);
    return SettingsSwitchRow(
      title: summary,
      subtitle: subtitle,
      value: on,
      onTap: () {
        ref.read(approachesProvider.notifier).setChange(condition, change.id, on: !on);
        ref
            .read(toastProvider.notifier)
            .show((on ? ConditionsCopy.changeOff : ConditionsCopy.changeOn).of(language), bottom: ToastOffset.page);
      },
    );
  }
}

/// Where a change stands, in words. A fixed change says so. In the
/// preview ([preview]), "on when it fits" (built or not) reads "not used
/// with your answers above", since the answers are on the same screen.
Words statusWords(ChangeStatus status, {required bool fixed, bool preview = false}) {
  final words = switch (status) {
    ChangeStatus.inUse => ConditionsCopy.inUse,
    ChangeStatus.partlyInUse => ConditionsCopy.partlyInUse,
    ChangeStatus.notBuilt => ConditionsCopy.notBuilt,
    ChangeStatus.onWhenFits => preview ? ConditionsCopy.notWithAnswers : ConditionsCopy.onWhenFits,
    ChangeStatus.notBuiltNotFits => preview ? ConditionsCopy.notWithAnswers : ConditionsCopy.notBuiltNotFits,
    ChangeStatus.heldBack => ConditionsCopy.heldBack,
    ChangeStatus.off => ConditionsCopy.off,
    ChangeStatus.offByDefault => ConditionsCopy.offByDefault,
    ChangeStatus.edGate => ConditionsCopy.edGate,
    ChangeStatus.safetyOn => ConditionsCopy.safetyOn,
    ChangeStatus.safetyOnNotBuilt => ConditionsCopy.safetyOnNotBuilt,
    ChangeStatus.safetyOff => ConditionsCopy.safetyOff,
  };
  if (!fixed || ruledBySafety(status)) return words;
  return (en: '${words.en}. ${ConditionsCopy.fixed.en}', ro: '${words.ro}. ${ConditionsCopy.fixed.ro}');
}

/// The eating-disorder gate or another 0003 rule decides this change: no
/// switch, and its own words.
bool ruledBySafety(ChangeStatus status) =>
    status == ChangeStatus.edGate ||
    status == ChangeStatus.safetyOn ||
    status == ChangeStatus.safetyOnNotBuilt ||
    status == ChangeStatus.safetyOff;

/// A condition the person reported but has not chosen an approach for.
class _AvailableCard extends ConsumerWidget {
  const _AvailableCard({required this.condition});

  final Condition condition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final approach = approachOf(condition);
    return Padding(
      padding: const EdgeInsets.only(bottom: NouriSpace.x16),
      child: SettingsCard(
        rows: [
          SettingsTapRow(
            title: headingName(language == Language.romanian ? approach.nameRo : approach.name),
            subtitle: ConditionsCopy.available(approach.name, approach.nameRo).of(language),
            trailing: Text(
              ConditionsCopy.seeChanges.of(language),
              style: NouriText.label.inButton.copyWith(color: NouriColors.paprika),
            ),
            onTap: () => context.push(Routes.adaptsPreview(condition)),
          ),
        ],
      ),
    );
  }
}

/// A plain line of content inside a card.
class _Line extends StatelessWidget {
  const _Line(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
    child: Text(text, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
  );
}

/// A question Nouri asks inside a card, with its answers.
class _Prompt extends StatelessWidget {
  const _Prompt({required this.text, required this.actions});

  final String text;

  /// Label, whether it is the main one, and what it does.
  final List<(String, bool, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
    child: Container(
      padding: const EdgeInsets.all(NouriSpace.x16),
      decoration: BoxDecoration(color: NouriColors.oliveTint, borderRadius: BorderRadius.circular(NouriRadius.medium)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x12,
        children: [
          Text(text, style: NouriText.body.copyWith(color: NouriColors.oliveDeep)),
          Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final (label, main, onTap) in actions)
                NouriButton(
                  label: label,
                  onPressed: onTap,
                  size: NouriButtonSize.small,
                  variant: main ? NouriButtonVariant.olive : NouriButtonVariant.secondary,
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
