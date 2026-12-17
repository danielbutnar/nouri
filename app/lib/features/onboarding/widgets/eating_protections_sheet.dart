// When a reported binge eating is unticked or the "conditions, medicines and
// limits" consent is withdrawn, the condition is deleted (0003 part 6; 0015
// decision 7; GDPR Art. 7(3) and 17(1)(b)). Its eating protections stay only
// if the person confirms them here as an eating answer, which is a safety
// answer, always kept and disclosed as such before consent (0003 part 4.1).
// Otherwise 0003 part 4.1's declined-screen route applies
// (Profile.resolvingBingeEatingRemoval). Rule added to 0003 part 6 on
// 2026-12-17.
//
// Behaviour evidence: a real choice with its rationale, nothing pre-chosen
// (autonomy support, research/behaviour/05 S1, grade A for motivation); the
// wording of each option is a design choice (grade C).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../profile_state.dart';

/// What happened to the eating protections when a step was saved.
enum EatingProtectionsOutcome {
  /// Binge eating was not removed, or removed during setup (a mis-tap).
  unchanged,

  /// Removed; a positive screen or an eating-disorder history keeps every
  /// protection, so nothing was asked.
  keptByAnswers,

  /// Removed; kept as "yes" to the eating-disorder question.
  keptAsAnswer,

  /// Removed and let go; "Rather not say" still keeps numbers and deficits off.
  letGo,

  /// Removed and let go; no eating answer is left, so numbers stay off until
  /// the eating questions are answered, and weight-loss goals stay off for now
  /// (0003 part 4.1; no binge-eating screen yet, audit prepass BC-1).
  letGoUntilAnswered,
}

/// The toast line for [outcome], or null when there is nothing to say.
String? eatingProtectionsToast(EatingProtectionsOutcome outcome) => switch (outcome) {
  EatingProtectionsOutcome.unchanged => null,
  EatingProtectionsOutcome.keptByAnswers => 'Your eating answers keep the eating protections on.',
  EatingProtectionsOutcome.keptAsAnswer => 'The eating protections stay on, kept as an eating answer.',
  EatingProtectionsOutcome.letGo => 'Binge eating is not kept. Your eating answers still keep numbers off.',
  EatingProtectionsOutcome.letGoUntilAnswered =>
    'Binge eating is not kept. Numbers stay off until you answer the eating questions, and weight-loss goals '
        'stay off for now.',
};

/// Saves [profile], first asking the person about the eating protections
/// when [Profile.asksAboutEatingProtections] says so. Null: the person
/// closed the sheet, and nothing was saved.
Future<EatingProtectionsOutcome?> saveAskingAboutEatingProtections(
  BuildContext context,
  WidgetRef ref,
  Profile profile,
) async {
  final controller = ref.read(profileProvider.notifier);
  final before = ref.read(profileProvider);
  if (!profile.asksAboutEatingProtections(before)) {
    controller.save(profile);
    final removed =
        before.conditions.contains(Condition.bingeEating) &&
        !ref.read(profileProvider).conditions.contains(Condition.bingeEating);
    return removed && (before.eatingScreen?.keepsAllEatingProtections ?? false)
        ? EatingProtectionsOutcome.keptByAnswers
        : EatingProtectionsOutcome.unchanged;
  }
  final choice = await showModalBottomSheet<BingeEatingRemoval>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: NouriColors.paperRaised,
    barrierColor: NouriColors.scrim,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(NouriRadius.sheet))),
    constraints: const BoxConstraints(),
    builder: (_) => EatingProtectionsSheet(screen: before.eatingScreen),
  );
  if (choice == null) return null;
  controller.save(profile, bingeEating: choice);
  return switch (choice) {
    BingeEatingRemoval.keepAsEatingAnswer => EatingProtectionsOutcome.keptAsAnswer,
    BingeEatingRemoval.letGo =>
      ref.read(profileProvider).eatingScreen == null
          ? EatingProtectionsOutcome.letGoUntilAnswered
          : EatingProtectionsOutcome.letGo,
  };
}

/// "Keep the eating protections?": keep them as an eating answer, or let
/// them go. Closing changes nothing.
class EatingProtectionsSheet extends StatelessWidget {
  const EatingProtectionsSheet({super.key, required this.screen});

  /// The eating answers as they are now.
  final EatingScreen? screen;

  String get _letGoText {
    final answers = screen;
    if (answers == null) {
      return 'Nothing about binge eating is kept. You have not answered the eating questions, so numbers stay off '
          'until you do, in Me, under "Your answers", and weight-loss goals stay off for now. The GP note goes, and '
          'reminders are no longer held to one a day.';
    }
    // Only what the gates read keeps numbers off. A positive or declined
    // binge-eating value does not, yet (gates.dart reads it for deficits
    // only), so on its own it is cleared with the other answers
    // (Profile.resolvingBingeEatingRemoval; phase 6b verify round 2, R2-1).
    if (answers.history == EatingDisorderHistory.ratherNotSay) {
      return 'Nothing about binge eating is kept. Your "Rather not say" answer still keeps numbers off and no '
          'weight-loss goal. The GP note goes.';
    }
    return 'Nothing about binge eating is kept. Your earlier eating answers are cleared too, because they no '
        'longer fit what you told Nouri, so numbers stay off until you answer the eating questions again, in Me, '
        'under "Your answers", and weight-loss goals stay off for now. The GP note goes, and reminders are no '
        'longer held to one a day.';
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    final muted = NouriText.caption.copyWith(color: NouriColors.textMuted);
    return NouriSheet(
      title: 'Keep the eating protections?',
      subtitle: 'Nothing changes until you choose.',
      children: [
        Text(
          "Binge eating will be deleted from this phone. It switched on Nouri's eating protections: numbers off, no "
          'weight-loss goal, reminders held to one a day, and a note that your GP can help.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        NouriButton(
          label: 'Keep them as an eating answer',
          expand: true,
          onPressed: () => navigator.pop(BingeEatingRemoval.keepAsEatingAnswer),
        ),
        Text(
          'Nouri records "Yes" to "Have you ever had an eating disorder?", one of the eating questions. Like your '
          'other eating answers, it is always kept, and only "Delete all my data" removes it. Binge eating itself '
          'is not kept.',
          style: muted,
        ),
        NouriButton(
          label: 'Let them go',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () => navigator.pop(BingeEatingRemoval.letGo),
        ),
        Text(_letGoText, style: muted),
      ],
    );
  }
}
