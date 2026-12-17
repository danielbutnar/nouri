// The in-app withdrawal check-in for a caffeine goal, red flags first
// (research/behaviour/habits.md, "H" below: "Withdrawal-aware messages",
// "Caffeine withdrawal headache: what Nouri says", the pregnancy, lithium
// and MAO-inhibitor rows; 0003 parts 2.1 and 2.4; headache.dart).
//
// - Red flags are never explained as withdrawal: nothing about withdrawal
//   shows before the answer (the subtitle is neutral); the red-flag
//   questions follow any headache ("a bit" included, at every point of the
//   window: NICE CG150 1.1.1, headache-check.md G4), and lithium's come at
//   every check-in (SNNOOP10 [108], C; lithium [14, 15], C).
// - Level 3 holds the emergency screen (0003 part 2). Level 2 sees a doctor
//   soon (same day in pregnancy) and the step holds; level 1 talks to the
//   GP. Only at level 0 does the ordinary withdrawal wording follow, and
//   only inside the withdrawal window: after a step, and within 2 days of
//   it or already reported for it (ICHD-3 8.3.1 B and C1;
//   research/behaviour/headache-check.md L1, L2); a report first made
//   outside the window never carries a later one into it. Outside it the
//   answer is level 1.
// - With any headache: "most days for more than a week?" (C2b across
//   steps, L10) and "a pain reliever on 10 or more days in the last month?"
//   (ICHD-3 8.2, L11).
// - In pregnancy and the 6 weeks after birth a headache is never explained
//   as withdrawal: the fixed text replaces the check-in, and no step is
//   held or named (H pregnancy row: "hold this step" is not the answer).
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
import '../chat_me/me_state.dart';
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

/// The lithium questions, asked at every check-in whatever the answer.
const _lithiumQuestions = {
  RedFlag.lithiumConfusion,
  RedFlag.lithiumUnsteady,
  RedFlag.lithiumShaking,
  RedFlag.lithiumShakingMild,
  RedFlag.lithiumVomitingOrDiarrhoea,
};

class _HeadacheCheckInState extends ConsumerState<HeadacheCheckIn> {
  HeadacheAnswer? _answer;

  final _flags = <RedFlag, bool>{};
  var _held = false;
  bool? _birth;
  bool? _painRelievers;
  bool? _overAWeek;
  int? _level;

  /// The engine's finding for the answers, for the level-2 wording.
  SafetyFinding? _found;
  _After? _after;

  /// Inside the withdrawal window today (L1, L2). Read before this check-in
  /// is recorded, so it never counts itself as an earlier report. No goal
  /// counts as outside: the withdrawal wording needs a step.
  bool get _inWindow {
    final goal = ref.read(cutDownProvider).goal;
    if (goal == null) return false;
    return caffeineWithdrawalWindow(
      goal: goal,
      record: ref.read(cutDownProvider),
      today: ref.read(currentDateProvider),
    );
  }

  List<RedFlag> _questions(CutDownAccess access) {
    final profile = ref.read(profileProvider);
    return redFlagQuestions(
      answer: _answer!,
      lithium: access.lithium,
      pregnancyAsked: profile.asksPregnancy,
      maoi: access.maoi,
    );
  }

  bool get _asksBirth => (_answer?.any ?? false) && asksAboutBirth(ref.read(profileProvider));

  bool _answered(CutDownAccess access) =>
      _questions(access).every(_flags.containsKey) &&
      (!_asksBirth || _birth != null) &&
      (!(_answer?.any ?? false) || (_painRelievers != null && _overAWeek != null));

  /// The engine's level on phase 6's urgency scale (0003 part 2) for the
  /// answers given so far; a question not yet answered counts as no.
  Urgency _urgency(CutDownAccess access) {
    final goal = ref.read(cutDownProvider).goal;
    final today = ref.read(currentDateProvider);
    return headacheUrgency(
      answer: _answer!,
      redFlags: {
        for (final e in _flags.entries)
          if (e.value) e.key,
      },
      pregnantOrPostpartum: pregnantOrPostpartum(ref.read(profileProvider), gaveBirthRecently: _birth ?? false),
      maoi: access.maoi,
      lithium: access.lithium,
      age: ref.read(gatesProvider).age,
      // Before any step (or after stopping all at once) the days count from
      // the start, so a lasting headache still reaches level 1.
      daysSinceLastStep: goal == null
          ? 0
          : daysSinceCaffeineStep(stepOn: goal.stepOn, startedOn: goal.startedOn, today: today),
      inWindow: _inWindow,
      overAWeek: _overAWeek ?? false,
      painRelievers10Days: _painRelievers ?? false,
    );
  }

  /// Whether the answers so far already reach 112: a yes to a level-3
  /// question (a sudden, very bad headache, 0003 part 2.4) opens Continue at
  /// once, never behind the questions still to come (audit pre-pass round
  /// 2). More yeses can only raise the level, so nothing is missed.
  bool _levelThree(CutDownAccess access) => _answer != null && _urgency(access) == Urgency.emergency;

  void _continue(CutDownAccess access) {
    final profile = ref.read(profileProvider);
    final goal = ref.read(cutDownProvider).goal;
    final today = ref.read(currentDateProvider);
    final yes = {
      for (final e in _flags.entries)
        if (e.value) e.key,
    };
    final pregnant = pregnantOrPostpartum(profile, gaveBirthRecently: _birth ?? false);
    final inWindow = _inWindow;
    final urgency = _urgency(access);
    final level = urgency.index;
    final controller = ref.read(cutDownProvider.notifier);
    controller.recordCheckIn(_answer!);
    // A bit more shaky on lithium is a part 2.1 row: the same pause of
    // goals and reminders as the same words typed in chat
    // (`L2.lithiumShakingWorse`, [startsSafetyPause]); the stricter of the
    // two places wins (0003 part 2.1, phase 8 review 2026-12-17). At 112 the
    // lithium screen's own hold starts the pause instead.
    final shakingMild = access.lithium && yes.contains(RedFlag.lithiumShakingMild);
    // The emergency screen and the kept record follow the app's language:
    // a Romanian app never opens an English 112 screen (round 3, finding K).
    final lang = ref.read(settingsProvider).language == Language.romanian ? 'ro' : 'en';
    void pauseForShaking() => ref
        .read(safetyProvider.notifier)
        .startPause(lithiumShakingWorseRule, message: lithiumShakingWorseMessageIn(lang), lang: lang);
    if (urgency == Urgency.emergency) {
      // The lithium stop text for every lithium reason at 112: confusion,
      // unsteady walking, large, jerky shaking (with or without vomiting or
      // diarrhoea), or a bit more shaky after vomiting or diarrhoea (0003
      // part 2.1, raised 2026-12-17; phase 4's L3.lithium).
      final lithiumStop =
          access.lithium &&
          (yes.contains(RedFlag.lithiumConfusion) ||
              yes.contains(RedFlag.lithiumUnsteady) ||
              yes.contains(RedFlag.lithiumShaking) ||
              (yes.contains(RedFlag.lithiumShakingMild) && yes.contains(RedFlag.lithiumVomitingOrDiarrhoea)));
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      if (shakingMild && !lithiumStop) pauseForShaking();
      // The emergency screen pauses the rest; holding first keeps this rule.
      ref
          .read(safetyProvider.notifier)
          .hold(appStopIn(lithiumStop ? lithiumCaffeineStop.id : headacheRedFlagStop.id, lang));
      router.go(Routes.emergency);
      return;
    }
    // Level 2 holds the step, but never in pregnancy, after birth or under
    // the fixed limit: no step there, and the headache is not tied to one.
    final hold = level == 2 && !pregnant && access.form != CutDownForm.fixedLimit;
    if (hold) controller.hold();
    if (shakingMild) pauseForShaking();
    final found = headacheFinding(
      answer: _answer!,
      redFlags: yes,
      pregnantOrPostpartum: pregnant,
      maoi: access.maoi,
      lithium: access.lithium,
      age: ref.read(gatesProvider).age,
      daysSinceLastStep: goal == null
          ? 0
          : daysSinceCaffeineStep(stepOn: goal.stepOn, startedOn: goal.startedOn, today: today),
      inWindow: inWindow,
      overAWeek: _overAWeek ?? false,
      painRelievers10Days: _painRelievers ?? false,
    );
    setState(() {
      _level = level;
      _found = found;
      _held = hold;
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
    final settings = ref.watch(settingsProvider);
    return [
      // The check-in is in English for now (its Romanian waits for a native
      // speaker's review): in Romanian the person is told so, first.
      if (settings.language == Language.romanian)
        NouriNote(text: settings.address == Address.formal ? englishOnlyNoteRoFormal : englishOnlyNoteRoInformal),
      Wrap(
        spacing: NouriSpace.x8,
        runSpacing: NouriSpace.x8,
        children: [
          for (final a in HeadacheAnswer.values)
            NouriChoiceChip(
              label: headacheAnswerLabel(a),
              selected: answer == a,
              onTap: () => setState(() {
                _answer = a;
                // "Fine" hides the headache questions, so their answers go
                // too: a yes left from "a bit" never counts unseen. The
                // lithium questions are asked at every check-in and stay.
                if (a == HeadacheAnswer.fine) {
                  _flags.removeWhere((flag, _) => !_lithiumQuestions.contains(flag));
                  _painRelievers = null;
                  _overAWeek = null;
                  _birth = null;
                }
              }),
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
        if (answer.any) ...[
          _YesNo(question: overAWeekQuestion, value: _overAWeek, onChanged: (v) => setState(() => _overAWeek = v)),
          _YesNo(
            question: painRelieversQuestion,
            value: _painRelievers,
            onChanged: (v) => setState(() => _painRelievers = v),
          ),
        ],
        NouriButton(
          label: continueLabel,
          expand: true,
          onPressed: _answered(access) || _levelThree(access) ? () => _continue(access) : null,
        ),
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
          if (access.lithium && (_flags[RedFlag.lithiumShakingMild] ?? false))
            const NouriNote(text: lithiumShakingText),
        ] else ...[
          // "See a doctor soon" is dropped only when a bit more shaking on
          // lithium is the sole level-2 reason (the engine names a
          // non-lithium reason first).
          if (_found?.messageKey != CutDownSafetyMessages.lithiumShakingSeeSoon) const NouriNote(text: levelTwoLine),
          if (access.lithium && (_flags[RedFlag.lithiumShakingMild] ?? false))
            const NouriNote(text: lithiumShakingText),
        ],
        if (_held) Text(stepHeldLine, style: NouriText.body),
        done,
      ],
      1 => [
        // The line for the engine's first level-1 reason (headache.dart
        // _trigger): outside the window, a new medicine, or a long headache
        // or frequent pain relievers.
        // Before any step the outside-window line names no step.
        NouriNote(
          text: switch (_found?.messageKey) {
            CutDownSafetyMessages.headacheNotUsualPattern =>
              ref.read(cutDownProvider).goal?.stepOn == null ? notUsualNoStepLine : notUsualPatternLine,
            CutDownSafetyMessages.headacheNewMedicine => newMedicineLine,
            _ => levelOneLine,
          },
        ),
        // A frequent pain reliever or a new medicine is named too when it is
        // not the first reason, so that answer is never dropped (L8, L11).
        if ((_painRelievers ?? false) && _found?.messageKey != CutDownSafetyMessages.headacheAskGp)
          const NouriNote(text: levelOneLine),
        if ((_flags[RedFlag.newMedicine] ?? false) && _found?.messageKey != CutDownSafetyMessages.headacheNewMedicine)
          const NouriNote(text: newMedicineLine),
        const NouriNote(text: painRelieverLine),
        done,
      ],
      _ when answer == HeadacheAnswer.fine => [Text(fineLine, style: NouriText.body), done],
      _ => [
        // "Very bad or unusual" is never called "common", and hold is
        // pre-selected (holdPreselected); a Nouri choice, C (browser review,
        // 2026-12-17).
        if (answer == HeadacheAnswer.veryBad)
          const NouriNote(text: veryBadLine)
        else
          Text(commonLine, style: NouriText.body),
        Text(holdOfferLine, style: NouriText.bodyStrong),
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

  /// The two chips sit in a group named by the question, so a screen reader
  /// says which question "Yes" answers.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: NouriSpace.x8,
    children: [
      ExcludeSemantics(child: Text(question, style: NouriText.bodyStrong)),
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: question,
        child: Row(
          spacing: NouriSpace.x8,
          children: [
            NouriChoiceChip(label: yesLabel, selected: value == true, onTap: () => onChanged(true)),
            NouriChoiceChip(label: noLabel, selected: value == false, onTap: () => onChanged(false)),
          ],
        ),
      ),
    ],
  );
}
