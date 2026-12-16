// The in-app withdrawal check-in for a caffeine goal, red flags first
// (research/behaviour/habits.md, "H" below: "Withdrawal-aware messages",
// "Caffeine withdrawal headache: what Nouri says", the pregnancy, lithium
// and MAO-inhibitor rows; 0003 parts 2.1 and 2.4; headache.dart).
//
// - Red flags are never explained as withdrawal: they are asked before any
//   other text when the answer is "very bad or unusual", and for lithium at
//   every check-in (SNNOOP10 [108], C; lithium [14, 15], C).
// - Level 3 holds the emergency screen (0003 part 2). Level 2 sees a doctor
//   soon (same day in pregnancy) and the step holds; level 1 talks to the
//   GP. Only at level 0 does the ordinary withdrawal wording follow.
// - In pregnancy and the 6 weeks after birth a headache is never explained
//   as withdrawal: the fixed text replaces the check-in, and "hold this
//   step" is not the default (H pregnancy row).
// - Nouri never names a pain reliever (0003 part 3).
// - In-app only, never a push (H "Reminders"). The cancer and birth answers
//   are asked and never stored; only the first answer is kept.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/safety_state.dart';
import '../onboarding/profile_state.dart';
import 'cut_down_copy.dart';
import 'cut_down_state.dart';

class HeadacheCheckIn extends ConsumerStatefulWidget {
  const HeadacheCheckIn({super.key});

  @override
  ConsumerState<HeadacheCheckIn> createState() => _HeadacheCheckInState();
}

enum _After { hold, back, keepGoing }

class _HeadacheCheckInState extends ConsumerState<HeadacheCheckIn> {
  HeadacheAnswer? _answer;
  final _flags = <RedFlag, bool>{};
  bool? _birth;
  bool? _painRelievers;
  int? _level;
  _After? _after;

  List<RedFlag> _questions(CutDownAccess access) {
    final profile = ref.read(profileProvider);
    return redFlagQuestions(answer: _answer!, lithium: access.lithium, pregnancyAsked: profile.asksPregnancy);
  }

  bool get _asksBirth => (_answer?.any ?? false) && asksAboutBirth(ref.read(profileProvider));

  bool _answered(CutDownAccess access) =>
      _questions(access).every(_flags.containsKey) &&
      (!_asksBirth || _birth != null) &&
      (!(_answer?.any ?? false) || _painRelievers != null);

  void _continue(CutDownAccess access) {
    final profile = ref.read(profileProvider);
    final goal = ref.read(cutDownProvider).goal;
    final today = ref.read(currentDateProvider);
    final yes = {
      for (final e in _flags.entries)
        if (e.value) e.key,
    };
    final level = headacheLevel(
      answer: _answer!,
      redFlags: yes,
      pregnantOrPostpartum: pregnantOrPostpartum(profile, gaveBirthRecently: _birth ?? false),
      maoi: access.maoi,
      lithium: access.lithium,
      age: ref.read(gatesProvider).age,
      daysSinceLastStep: goal?.stepOn == null ? 0 : daysBetween(goal!.stepOn!, today),
      painRelieversMostDays: _painRelievers ?? false,
    );
    final controller = ref.read(cutDownProvider.notifier);
    controller.recordCheckIn(_answer!);
    if (level == 3) {
      final lithiumStop =
          access.lithium && (yes.contains(RedFlag.lithiumConfusion) || yes.contains(RedFlag.lithiumUnsteady));
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      // The emergency screen pauses the rest; holding first keeps this rule.
      ref.read(safetyProvider.notifier).hold(lithiumStop ? lithiumCaffeineStop : headacheRedFlagStop);
      router.go(Routes.emergency);
      return;
    }
    if (level == 2) controller.hold();
    setState(() {
      _level = level;
      _after =
          holdPreselected(
            _answer!,
            noDefaultHold: access.has(CutDownFlag.noDefaultHold),
            gaveBirthRecently: _birth ?? false,
          )
          ? _After.hold
          : null;
    });
  }

  void _done() {
    final controller = ref.read(cutDownProvider.notifier);
    switch (_after) {
      case _After.hold:
        controller.hold();
      case _After.back:
        controller.goBackOneStep();
      case _After.keepGoing || null:
        break;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final access = ref.watch(cutDownAccessProvider(CutDownKind.caffeine));
    // The questions can be taller than the phone: the sheet scrolls.
    return SingleChildScrollView(
      child: NouriSheet(
        title: headacheTitle,
        subtitle: _level == null ? headacheSubtitle : null,
        children: _level == null ? _askPage(access) : _resultPage(access),
      ),
    );
  }

  List<Widget> _askPage(CutDownAccess access) {
    final answer = _answer;
    return [
      Wrap(
        spacing: NouriSpace.x8,
        runSpacing: NouriSpace.x8,
        children: [
          for (final a in HeadacheAnswer.values)
            NouriChoiceChip(
              label: headacheAnswerLabel(a),
              selected: answer == a,
              onTap: () => setState(() => _answer = a),
            ),
        ],
      ),
      if (answer != null) ...[
        if (_questions(access).isNotEmpty) const Eyebrow(redFlagsEyebrow),
        for (final flag in _questions(access))
          _YesNo(
            question: redFlagQuestion(flag),
            value: _flags[flag],
            onChanged: (v) => setState(() => _flags[flag] = v),
          ),
        if (_asksBirth) _YesNo(question: birthQuestion, value: _birth, onChanged: (v) => setState(() => _birth = v)),
        if (answer.any)
          _YesNo(
            question: painRelieversQuestion,
            value: _painRelievers,
            onChanged: (v) => setState(() => _painRelievers = v),
          ),
        NouriButton(label: continueLabel, expand: true, onPressed: _answered(access) ? () => _continue(access) : null),
      ],
    ];
  }

  List<Widget> _resultPage(CutDownAccess access) {
    final profile = ref.read(profileProvider);
    final pregnant = pregnantOrPostpartum(profile, gaveBirthRecently: _birth ?? false);
    final answer = _answer!;
    final done = NouriButton(label: doneLabel, expand: true, onPressed: _done);
    return switch (_level) {
      2 => [
        if (pregnant && answer.any) ...[
          NouriNote(text: pregnancyOrPostpartumHeadacheText(profile)),
          const NouriNote(text: pregnancyReliefText),
        ] else if (_flags[RedFlag.lithiumShaking] ?? false)
          const NouriNote(text: lithiumShakingText)
        else
          const NouriNote(text: levelTwoLine),
        Text(stepHeldLine, style: NouriText.body),
        done,
      ],
      1 => [const NouriNote(text: levelOneLine), const NouriNote(text: painRelieverLine), done],
      _ when answer == HeadacheAnswer.fine => [Text(fineLine, style: NouriText.body), done],
      _ => [
        Text(commonLine, style: NouriText.body),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final (after, label) in const [
              (_After.hold, holdLabel),
              (_After.back, backStepLabel),
              (_After.keepGoing, keepStepLabel),
            ])
              NouriChoiceChip(label: label, selected: _after == after, onTap: () => setState(() => _after = after)),
          ],
        ),
        const NouriNote(text: painRelieverLine),
        done,
      ],
    };
  }
}

class _YesNo extends StatelessWidget {
  const _YesNo({required this.question, required this.value, required this.onChanged});

  final String question;
  final bool? value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: NouriSpace.x8,
    children: [
      Text(question, style: NouriText.bodyStrong),
      Row(
        spacing: NouriSpace.x8,
        children: [
          NouriChoiceChip(label: yesLabel, selected: value == true, onTap: () => onChanged(true)),
          NouriChoiceChip(label: noLabel, selected: value == false, onTap: () => onChanged(false)),
        ],
      ),
    ],
  );
}
