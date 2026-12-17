// Setting up one cutting-down goal, one question a page
// (docs/phases/phase-8-habits-design.md "Screens"; research/behaviour/
// habits.md, "H" below). The order follows H's goal structure:
//
// 1. In your words, then one reflection before any suggestion (H S7; MI
//    spirit, 03 S7). Loss-of-control words are routed, not only reflected;
//    insulin-omission and skip-meal words open the interim 0003 part 4.4
//    check-in with the eating questions offered again (H "Wording rules",
//    "More fixed rules"; design rules 2 and 9).
// 2. Safety first, from the profile; only the one-tap medicine question is
//    asked when medicines are not known (H "Goal structure" step 1). The
//    plan waits for "My doctor knows" on clozapine, lithium or theophylline
//    (H rows; B/C).
// 3. Baseline (under a minute; H "Sweets" step 2, caffeine step 2, fast
//    food step 2), the goal and the end point the person chooses (H S2,
//    step 8: Nouri never pushes to zero), the taper preview (caffeine step
//    4), one swap (S3), one environment idea (S5).
// 4. The if-then plan only if the person asks (H S4: it is offered after 1–2
//    weeks of cue chips) and the optional cue reminder inside the shared
//    budget (H "Reminders"; 0012).
// The engine's CutDownAccess decides every gated form; this screen only
// words it.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../habits/habit_state.dart';
import '../onboarding/profile_state.dart';
import '../onboarding/setup_flow.dart';
import '../reminders/reminders_state.dart';
import '../today_log/widgets/add_parts.dart';
import 'cut_down_copy.dart';
import 'cut_down_flags.dart';
import 'cut_down_state.dart';
import 'medicine_question.dart';

enum _Step { words, reflection, medicine, doctor, why, notes, baseline, goal, taper, swap, environment, plan, cue }

class CutDownSetupScreen extends ConsumerStatefulWidget {
  const CutDownSetupScreen({super.key, required this.kind});

  final CutDownKind kind;

  @override
  ConsumerState<CutDownSetupScreen> createState() => _CutDownSetupScreenState();
}

class _CutDownSetupScreenState extends ConsumerState<CutDownSetupScreen> {
  final _words = TextEditingController();
  final _item = TextEditingController();
  final _cue = TextEditingController();
  final _action = TextEditingController();
  var _step = _Step.words;

  // Caffeine.
  final _baseline = <DrinkAt>[];
  var _drink = CaffeineDrink.filterCoffee;
  var _slot = DaySlot.morning;
  var _size = CupSize.usual;
  CaffeineGoal? _caffeineGoal;
  int? _cups;
  double? _mg;
  var _stopAll = false;
  var _quarter = false;

  // Counted goals.
  var _usualPerDay = 2;
  FastFoodBucket? _bucket;
  int? _weekly;
  EndPoint? _end;
  var _timesOut = defaultTimesOutPerWeek;
  var _mode = CutDownMode.reduce;

  String? _swap;
  String? _environment;
  var _makePlan = false;
  bool? _replacePlan;
  var _cueOn = false;
  var _cueMinute = 15 * 60;
  var _cueDays = {for (var d = DateTime.monday; d <= DateTime.friday; d++) d};

  CutDownKind get kind => widget.kind;

  bool get _caffeine => kind == CutDownKind.caffeine;

  @override
  void initState() {
    super.initState();
    // Each new caffeine goal asks the medicine question and "My doctor
    // knows" again: an old answer may not cover a medicine added since
    // (safety review, phase 8 merge). Not while a goal is active: setup
    // then only says one goal at a time.
    if (_caffeine) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(cutDownProvider).goal == null) {
          ref.read(cutDownProvider.notifier).forgetMedicineAnswers();
        }
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_words, _item, _cue, _action]) {
      c.dispose();
    }
    super.dispose();
  }

  void _back() {
    final steps = _steps(ref.read(cutDownAccessProvider(kind)));
    final i = steps.indexOf(_step);
    if (i > 0) {
      setState(() => _step = steps[i - 1]);
    } else {
      context.canPop() ? context.pop() : context.go(Routes.cutDown);
    }
  }

  void _next(List<_Step> steps) {
    final i = steps.indexOf(_step);
    if (i >= 0 && i < steps.length - 1) setState(() => _step = steps[i + 1]);
  }

  /// The pages for this person, in order.
  List<_Step> _steps(CutDownAccess access) {
    final profile = ref.read(profileProvider);
    final counted = !access.has(CutDownFlag.noCounts);
    return [
      _Step.words,
      _Step.reflection,
      if (_caffeine && !(medicinesKnown(profile) && allMedicinesRecognised(profile))) _Step.medicine,
      if (_caffeine && access.notes.contains(CutDownNote.doctorFirst)) _Step.doctor,
      if (_caffeine && access.has(CutDownFlag.askWhy)) _Step.why,
      if (_notes(access).isNotEmpty) _Step.notes,
      if (counted || _caffeine) _Step.baseline,
      if (counted || _caffeine) _Step.goal,
      if (_caffeine && access.form != CutDownForm.fixedLimit) _Step.taper,
      _Step.swap,
      _Step.environment,
      _Step.plan,
      if (_makePlan || ref.read(habitProvider) != null) _Step.cue,
    ];
  }

  /// The "Before you start" lines: the form, the notes and the flags the
  /// person would notice (the doctor line has its own page).
  List<String> _notes(CutDownAccess access) => [
    if (formLine(access.form, mgShown: _mgShown(access)) case final line?
        when access.form != CutDownForm.waitsForDoctor && access.form != CutDownForm.paused)
      line,
    if (access.form == CutDownForm.paused) ...pauseLines(access.pauseReasons),
    for (final note in access.notes)
      if (note != CutDownNote.doctorFirst && note != CutDownNote.tellTeamBeforeCut)
        noteLine(note, mgShown: _mgShown(access)),
    for (final flag in access.flags) ?flagLine(flag),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = ref.watch(visibleCutDownKindsProvider);
    final record = ref.watch(cutDownProvider);
    if (!visible.contains(kind)) {
      return NouriBackPage(
        eyebrow: setupEyebrow,
        title: pickerTitle,
        onBack: () => context.go(Routes.cutDown),
        children: [
          const _Body(children: [_Line(notAvailableLine)]),
        ],
      );
    }
    if (record.goal case final goal?) return _OneAtATime(kind: kind, active: goal.kind);
    final access = ref.watch(cutDownAccessProvider(kind));
    // An approach's low period (phase 6 D1 noNewGoals): no new goal starts.
    if (access.has(CutDownFlag.approachHoldsSteps)) {
      return NouriBackPage(
        eyebrow: setupEyebrow,
        title: pickerTitle,
        onBack: () => context.go(Routes.cutDown),
        children: [
          const _Body(children: [_Line(approachNoNewGoalLine)]),
        ],
      );
    }
    final steps = _steps(access);
    if (!steps.contains(_step)) _step = steps.first;
    final last = _step == steps.last;
    final (title, body, ready) = _page(access);
    return NouriBackPage(
      eyebrow: setupProgress(kind, steps.indexOf(_step) + 1, steps.length),
      title: title,
      onBack: _back,
      children: [
        _Body(
          children: [
            ...body,
            const SizedBox(height: NouriSpace.x8),
            NouriButton(
              label: last ? startGoalLabel : nextLabel,
              expand: true,
              onPressed: ready ? () => last ? _start(access) : _next(steps) : null,
            ),
          ],
        ),
      ],
    );
  }

  (String, List<Widget>, bool) _page(CutDownAccess access) => switch (_step) {
    _Step.words => (wordsTitle, _wordsPage(), true),
    _Step.reflection => (wordsTitle, _reflectionPage(access), true),
    _Step.medicine => (medicineTitle, _medicinePage(), ref.watch(cutDownProvider).medicineAnswer != null),
    _Step.doctor => (doctorTitle, _doctorPage(access), access.form != CutDownForm.waitsForDoctor),
    _Step.why => (whyTitle, _whyPage(), ref.watch(cutDownProvider).why != null),
    _Step.notes => (notesTitle, [for (final line in _notes(access)) NouriNote(text: line)], true),
    // Fast food needs a usual week first: the goal page is built from it.
    _Step.baseline => (
      kind == CutDownKind.fastFood ? fastFoodBaselineTitle : baselineTitle,
      _baselinePage(access),
      _caffeine ? _baseline.isNotEmpty : kind != CutDownKind.fastFood || _bucket != null,
    ),
    _Step.goal => (goalTitle, _goalPage(access), _goalReady(access)),
    _Step.taper => (taperTitle, _taperPage(access), true),
    _Step.swap => (swapTitle, _swapPage(access), true),
    _Step.environment => (environmentTitle, _environmentPage(access), true),
    _Step.plan => (planTitle, _planPage(access), _planReady),
    _Step.cue => (cueTitle, _cuePage(), true),
  };

  // 1. In your words.

  List<Widget> _wordsPage() {
    final fastFood = kind == CutDownKind.fastFood;
    return [
      _Line(fastFood ? fastFoodWordsPrompt : wordsPrompt),
      TypedInput(controller: _words, label: fastFood ? fastFoodWordsLabel : wordsLabel),
      if (fastFood)
        _Chips(labels: fastFoodWordIdeas, selected: _words.text, onTap: (idea) => setState(() => _words.text = idea)),
    ];
  }

  /// The reflection reflects what the person said: with nothing typed, a
  /// neutral line instead (MI spirit, 03 S7). The per-kind line states an
  /// experience, so it shows only when the words carry its theme (the
  /// engine's reflectionFits; for sweets, the loss-of-control words);
  /// otherwise their words are quoted back. The loss-of-control line is
  /// about eating, so not for caffeine; "starts with swaps" only where the
  /// form is swap-first.
  List<Widget> _reflectionPage(CutDownAccess access) {
    final text = _words.text;
    final insulin = insulinOmissionIn(text).isNotEmpty;
    final skipMeals = skipMealsWithCaffeineIn(text).isNotEmpty;
    // One decision with phase 6's 0003 part 4.4 triggers (d) and (e), so it
    // carries the SCOFF re-screen.
    final checkIn = checkInTriggers(CheckInInputs(insulinOmission: insulin, caffeineForAppetite: skipMeals));
    final lostControl = !_caffeine && lostControlIn(text).isNotEmpty;
    final swapsFirst = access.form == CutDownForm.swapFirst;
    final fits = reflectionFits(kind, text);
    // Their words are never quoted back when they hold a red-flag or crisis
    // sign (phase 4's checkRedFlags, any level or a follow-up question):
    // repeating distress words as "the plan fits around that" is not a
    // reflection (fix round 2026-12-17, safety review nit on item 8).
    final flagged = !fits && text.trim().isNotEmpty && _flagged(text);
    return [
      if (text.trim().isEmpty || flagged)
        const _Line(reflectionSkippedLine)
      else
        Text(
          fits ? reflection(kind) : neutralReflection(text),
          style: NouriText.quote.copyWith(color: NouriColors.textSecondary),
        ),
      if (quotableWordIn(text) case final word?) _Line(quotedWord(kind, word)),
      if (lostControl)
        NouriNote(
          text: swapsFirst ? '$lostControlLine ${formLine(CutDownForm.swapFirst, mgShown: false)}' : lostControlLine,
        ),
      if (checkIn.opens) ...[
        const Eyebrow(checkInTitle),
        NouriNote(text: insulin ? insulinCheckInLine : appetiteCheckInLine),
        if (checkIn.scoffRescreen) const _RescreenButton(),
      ],
    ];
  }

  static bool _flagged(String text) {
    final flags = checkRedFlags(text);
    return flags.level != RedFlagLevel.none || flags.followUp != null;
  }

  // 2. Safety first.

  /// The one-tap question, behind the conditions-and-medicines consent
  /// (medicine_question.dart; 0003 part 6).
  List<Widget> _medicinePage() => const [CaffeineMedicineQuestion()];

  List<Widget> _doctorPage(CutDownAccess access) => [
    const NouriNote(
      leading: NouriIcon(NouriIcons.info, strokeWidth: 1.8, color: NouriColors.textSecondary),
      text: doctorLine,
    ),
    if (access.notes.contains(CutDownNote.smokingRuleFirst))
      NouriNote(text: noteLine(CutDownNote.smokingRuleFirst, mgShown: _mgShown(access))),
    if (access.form == CutDownForm.waitsForDoctor) ...[
      NouriButton(
        label: doctorKnowsLabel,
        variant: NouriButtonVariant.secondary,
        expand: true,
        onPressed: ref.read(cutDownProvider.notifier).setDoctorKnows,
      ),
      NouriButton(
        label: notNowLabel,
        variant: NouriButtonVariant.secondary,
        expand: true,
        onPressed: () => context.go(Routes.cutDown),
      ),
    ],
  ];

  List<Widget> _whyPage() {
    final why = ref.watch(cutDownProvider).why;
    return [
      const _Line(whyNote),
      _Chips(
        labels: [for (final w in CaffeineWhy.values) whyLabel(w)],
        selected: why == null ? null : whyLabel(why),
        onTap: (label) =>
            ref.read(cutDownProvider.notifier).setWhy(CaffeineWhy.values.firstWhere((w) => whyLabel(w) == label)),
      ),
      if (why == CaffeineWhy.appetiteOrWeight) ...[
        const Eyebrow(checkInTitle),
        const NouriNote(text: appetiteCheckInLine),
        const _RescreenButton(),
      ],
    ];
  }

  // 3. Baseline, goal, taper.

  bool _mgShown(CutDownAccess access) => access.mgShown(numbersShown: ref.watch(numbersShownProvider));

  List<Widget> _baselinePage(CutDownAccess access) {
    if (!_caffeine) return _countBaseline();
    final day = dayCaffeine(_baseline);
    final drinks = [
      for (final d in CaffeineDrink.values)
        if (!d.isChocolate && d != CaffeineDrink.caffeineTablet) d,
    ];
    return [
      const _Line(caffeineBaselinePrompt),
      const Eyebrow(drinkEyebrow),
      _Chips(
        labels: [for (final d in drinks) drinkName(d)],
        selected: drinkName(_drink),
        onTap: (label) => setState(() => _drink = drinks.firstWhere((d) => drinkName(d) == label)),
      ),
      const Eyebrow(timeEyebrow),
      _Chips(
        labels: [for (final s in DaySlot.values) slotName(s)],
        selected: slotName(_slot),
        onTap: (label) => setState(() => _slot = DaySlot.values.firstWhere((s) => slotName(s) == label)),
      ),
      if (_drink.isCoffee || _drink == CaffeineDrink.blackTea || _drink == CaffeineDrink.greenTea) ...[
        const Eyebrow(sizeEyebrow),
        _Chips(
          labels: [for (final s in CupSize.values) sizeName(s)],
          selected: sizeName(_size),
          onTap: (label) => setState(() => _size = CupSize.values.firstWhere((s) => sizeName(s) == label)),
        ),
      ],
      NouriButton(
        label: addDrinkLabel,
        variant: NouriButtonVariant.secondary,
        expand: true,
        onPressed: () => setState(() {
          final sized = _drink.isCoffee || _drink == CaffeineDrink.blackTea || _drink == CaffeineDrink.greenTea;
          _baseline.add(DrinkAt.atSlot(_drink, _slot, size: sized ? _size : CupSize.usual));
          _baseline.sort((a, b) => a.minute.compareTo(b.minute));
        }),
      ),
      for (final (i, d) in _baseline.indexed)
        Row(
          children: [
            Expanded(child: Text(drinkAtLine(d), style: NouriText.body)),
            NouriIconButton(
              icon: NouriIcons.close,
              semanticLabel: '$removeLabel ${drinkAtLine(d)}',
              onPressed: () => setState(() => _baseline.removeAt(i)),
            ),
          ],
        ),
      if (_baseline.isNotEmpty)
        Text(
          dayAmount(
            mg: day.mg,
            atLeast: day.atLeast,
            cups: _baseline.where((d) => d.caffeinated).length,
            mgShown: _mgShown(access),
          ),
          style: NouriText.title,
        ),
    ];
  }

  List<Widget> _countBaseline() {
    if (kind == CutDownKind.fastFood) {
      return [
        _Line(countBaselinePrompt(kind)),
        _Chips(
          labels: [for (final b in FastFoodBucket.values) bucketLabel(b)],
          selected: _bucket == null ? null : bucketLabel(_bucket!),
          onTap: (label) => setState(() {
            _bucket = FastFoodBucket.values.firstWhere((b) => bucketLabel(b) == label);
            _weekly = null;
          }),
        ),
        _Line(countBaselineNote(kind)),
      ];
    }
    return [
      _Line(countBaselinePrompt(kind)),
      _NumberRow(
        value: perDay(_usualPerDay),
        onLess: _usualPerDay > 1 ? () => setState(() => _setUsual(_usualPerDay - 1)) : null,
        onMore: _usualPerDay < 20 ? () => setState(() => _setUsual(_usualPerDay + 1)) : null,
      ),
      _Line(countBaselineNote(kind)),
    ];
  }

  void _setUsual(int perDay) {
    _usualPerDay = perDay;
    _weekly = null;
  }

  int get _usualPerWeek => kind == CutDownKind.fastFood ? (_bucket ?? FastFoodBucket.two).perWeek : _usualPerDay * 7;

  int? get _suggestedWeekly =>
      kind == CutDownKind.fastFood ? firstFastFoodTarget(_usualPerWeek).weeklyGoal : firstWeeklyTarget(_usualPerWeek);

  bool _goalReady(CutDownAccess access) {
    if (_caffeine) return access.form == CutDownForm.fixedLimit || _caffeineGoal != null;
    if (kind == CutDownKind.fastFood && _bucket == null) return false;
    if (_mode == CutDownMode.stopOne && _item.text.trim().isEmpty) return false;
    return true;
  }

  List<Widget> _goalPage(CutDownAccess access) => _caffeine ? _caffeineGoalPage(access) : _countGoalPage(access);

  List<Widget> _countGoalPage(CutDownAccess access) {
    final weekly = _weekly ?? _suggestedWeekly;
    final usual = _usualPerWeek;
    final fastFood = kind == CutDownKind.fastFood;
    final stopOneAllowed = !access.has(CutDownFlag.noStopOne);
    final noneAllowed = noneEndPointAllowed(
      gateNegative: access.gateNegative,
      singleNamedItem: _mode == CutDownMode.stopOne && _item.text.trim().isNotEmpty,
      flaggedNoNone: access.has(CutDownFlag.noNone),
    );
    final ends = [
      if (!fastFood) EndPoint.oneADay,
      EndPoint.aFewAWeek,
      EndPoint.onlyWhenOut,
      if (noneAllowed) EndPoint.none,
    ];
    final end = ends.contains(_end) ? _end! : ends.first;
    final tellTeam =
        access.notes.contains(CutDownNote.tellTeamBeforeCut) &&
        weekly != null &&
        tellTeamBeforeCut(usualPerWeek: usual, toWeekly: weekly);
    final withWeight = access.gateNegative && !access.has(CutDownFlag.noWeightFraming);
    return [
      if (stopOneAllowed) ...[
        const _Line(modeQuestion),
        _Chips(
          labels: const [reduceLabel, stopOneLabel],
          selected: _mode == CutDownMode.reduce ? reduceLabel : stopOneLabel,
          onTap: (label) => setState(() => _mode = label == reduceLabel ? CutDownMode.reduce : CutDownMode.stopOne),
        ),
        if (_mode == CutDownMode.stopOne) TypedInput(controller: _item, label: stopOneItemLabel),
      ],
      if (fastFood) ...[
        _Line(fastFoodTargetLine(weekly)),
        _Line(fastFoodEvidence(withWeight: withWeight)),
      ] else ...[
        const _Line(firstGoalLine),
        _NumberRow(
          value: perWeek(weekly!),
          onLess: weekly > 1 ? () => setState(() => _weekly = weekly - 1) : null,
          onMore: weekly < usual ? () => setState(() => _weekly = weekly + 1) : null,
        ),
      ],
      if (tellTeam) const NouriNote(text: tellTeamLine),
      const Eyebrow(endQuestion),
      _Chips(
        labels: [for (final e in ends) endLabel(e)],
        selected: endLabel(end),
        onTap: (label) => setState(() => _end = ends.firstWhere((e) => endLabel(e) == label)),
      ),
      if (end == EndPoint.onlyWhenOut) ...[
        const Eyebrow(timesOutLabel),
        _NumberRow(
          value: '$_timesOut',
          onLess: _timesOut > 1 ? () => setState(() => _timesOut--) : null,
          onMore: _timesOut < 7 ? () => setState(() => _timesOut++) : null,
        ),
      ],
      if (kind == CutDownKind.sweetDrinks) const NouriNote(text: waterIsBestLine),
      if (kind.isSugar) const NouriNote(text: tasteMessage),
    ];
  }

  EndGoal _endGoal(CutDownAccess access) {
    final fastFood = kind == CutDownKind.fastFood;
    final point = _end ?? (fastFood ? EndPoint.aFewAWeek : EndPoint.oneADay);
    return switch (point) {
      EndPoint.oneADay => const EndGoal.oneADay(),
      EndPoint.aFewAWeek => const EndGoal.aFewAWeek(),
      EndPoint.onlyWhenOut => EndGoal.onlyWhenOut(_timesOut),
      EndPoint.none => const EndGoal.none(),
    };
  }

  double get _startMg => dayCaffeine(_baseline).mg;

  List<Widget> _caffeineGoalPage(CutDownAccess access) {
    final mgShown = _mgShown(access);
    final limit = access.limit;
    final cup = limit == null
        ? null
        : limitUnitCup(_baseline, minor: limit.reason == CaffeineLimitReason.underEighteen);
    if (access.form == CutDownForm.fixedLimit && limit != null) {
      return [
        Text(
          limitLine(limit, mgShown: mgShown, cup: cup),
          style: NouriText.title,
        ),
        _Line(formLine(CutDownForm.fixedLimit, mgShown: mgShown)!),
        const NouriNote(text: pregnancyReliefText),
      ];
    }
    final goals = [
      for (final g in caffeineGoalsOffered(noNone: !access.noneAllowed))
        if (g != CaffeineGoal.lessCaffeine || mgShown) g,
    ];
    final cupsTarget = _cupsTarget;
    final maxMg = limit?.mgPerDay ?? adultDailyLimitMg;
    final mg = _mgTarget(access);
    final bedtime = ref.watch(cutDownProvider).bedtime;
    return [
      if (limit != null && limit.reason != CaffeineLimitReason.adult)
        _Line(limitLine(limit, mgShown: mgShown, cup: cup)),
      _Chips(
        labels: [for (final g in goals) caffeineGoalLabel(g)],
        selected: _caffeineGoal == null ? null : caffeineGoalLabel(_caffeineGoal!),
        onTap: (label) => setState(() => _caffeineGoal = goals.firstWhere((g) => caffeineGoalLabel(g) == label)),
      ),
      if (_caffeineGoal == CaffeineGoal.lessCoffee) ...[
        const Eyebrow(coffeeCupsLabel),
        _NumberRow(
          value: '$cupsTarget',
          onLess: cupsTarget > 1 ? () => setState(() => _cups = cupsTarget - 1) : null,
          onMore: cupsTarget < maxCupsTarget ? () => setState(() => _cups = cupsTarget + 1) : null,
        ),
      ],
      if (_caffeineGoal == CaffeineGoal.lessCaffeine) ...[
        const Eyebrow(mgTargetLabel),
        _NumberRow(
          value: '${aboutMg(mg)}',
          onLess: mg > caffeineTargetStepMg
              ? () => setState(() => _mg = caffeineTargetWithin(mg - caffeineTargetStepMg, maxMg))
              : null,
          onMore: mg < maxMg
              ? () => setState(() => _mg = caffeineTargetWithin(mg + caffeineTargetStepMg, maxMg))
              : null,
        ),
      ],
      if (_caffeineGoal == CaffeineGoal.noneAfterLunch) ...[
        const Eyebrow(bedtimeLabel),
        _NumberRow(
          value: clockText(bedtime),
          decrementLabel: earlierLabel,
          incrementLabel: laterLabel,
          onLess: () => ref.read(cutDownProvider.notifier).setBedtime(bedtime - 15),
          onMore: () => ref.read(cutDownProvider.notifier).setBedtime(bedtime + 15),
        ),
        _Line(cutOffLine(bedtime)),
      ],
      for (final note in const [CutDownNote.tryingToConceive, CutDownNote.smokingStopped])
        if (access.notes.contains(note)) NouriNote(text: noteLine(note, mgShown: mgShown)),
    ];
  }

  /// The person's cups target, or the engine's suggestion.
  int get _cupsTarget => _cups ?? suggestedCupsTarget(coffeeCups(_baseline));

  /// The person's mg target, or the engine's suggestion, within the limit.
  double _mgTarget(CutDownAccess access) {
    final limit = access.limit?.mgPerDay ?? adultDailyLimitMg;
    return caffeineTargetWithin(
      _mg ??
          suggestedCaffeineEndMg(
            _startMg,
            limitMg: limit,
            tryingToConceive: access.notes.contains(CutDownNote.tryingToConceive),
          ),
      limit,
    );
  }

  CaffeineEndGoal _caffeineEnd(CutDownAccess access) {
    final limit = access.limit?.mgPerDay ?? adultDailyLimitMg;
    if (access.form == CutDownForm.fixedLimit) return CaffeineEndGoal.lessCaffeine(limit);
    return switch (_caffeineGoal ?? CaffeineGoal.lessCoffee) {
      CaffeineGoal.lessCoffee => CaffeineEndGoal.lessCoffee(_cupsTarget),
      CaffeineGoal.lessCaffeine => CaffeineEndGoal.lessCaffeine(endTargetWithin(_mgTarget(access), limit)),
      CaffeineGoal.noneAfterLunch => const CaffeineEndGoal.noneAfterLunch(),
      CaffeineGoal.coffeeFree => const CaffeineEndGoal.coffeeFree(),
    };
  }

  List<Widget> _taperPage(CutDownAccess access) {
    final mgShown = _mgShown(access);
    final schedule = taperFor(
      _baseline,
      _caffeineEnd(access),
      limitMg: access.limit?.mgPerDay ?? adultDailyLimitMg,
      bedtimeMinute: ref.watch(cutDownProvider).bedtime,
      quarterSteps: _quarter,
      energyDrinksFirst: access.has(CutDownFlag.energyDrinksFirst),
    );
    return [
      if (!access.has(CutDownFlag.noStopAll))
        _Chips(
          labels: const [stepByStepLabel, stopAllLabel],
          selected: _stopAll ? stopAllLabel : stepByStepLabel,
          onTap: (label) => setState(() => _stopAll = label == stopAllLabel),
        ),
      if (_stopAll)
        const NouriNote(text: stopAllText)
      else ...[
        const _Line(taperIntro),
        if (quarterStepsOffered(_startMg))
          _Option(label: quarterStepsLabel, selected: _quarter, onTap: () => setState(() => _quarter = !_quarter)),
        if (schedule.isEmpty)
          const _Line(alreadyThereLine)
        else
          for (final (i, week) in schedule.indexed)
            Text(taperWeekLine(i, week, mgShown: mgShown), style: NouriText.body),
      ],
      const NouriNote(text: painRelieverLine),
    ];
  }

  // Swap, environment.

  List<String> _swaps(CutDownAccess access) {
    final adult = (ref.read(gatesProvider).age ?? 0) >= adultAge;
    final dietDrinks = adult && !access.has(CutDownFlag.noDietDrinks);
    final conditionLimits = access.has(CutDownFlag.conditionLimitSwaps);
    final tyramine = access.has(CutDownFlag.maoiTyramineSwaps);
    return switch (kind) {
      CutDownKind.sweetDrinks => sweetDrinkSwaps(
        dietDrinks: dietDrinks,
        sparkling: !access.has(CutDownFlag.plainWaterOnly),
        coffee: adult,
      ),
      CutDownKind.sweets => sweetsSwaps(conditionLimits: conditionLimits, tyramine: tyramine),
      CutDownKind.fastFood => fastFoodSwaps(
        dietDrinks: dietDrinks,
        conditionLimits: conditionLimits,
        tyramine: tyramine,
      ),
      CutDownKind.caffeine => _caffeineSwaps(access),
    };
  }

  /// How much the picked swap changes the day's caffeine, in mg (null when
  /// it does not or is not known): a caffeine swap replaces the latest
  /// caffeinated drink; coffee instead of a sweet drink adds a cup.
  double? _swapCaffeineChange() {
    final swap = _swap;
    if (swap == null) return null;
    if (kind == CutDownKind.sweetDrinks && swap == coffeeSwap) {
      return const DrinkAt(CaffeineDrink.filterCoffee, minute: 0).mg;
    }
    if (!_caffeine) return null;
    final caffeinated = _baseline.where((d) => d.caffeinated).toList();
    if (caffeinated.isEmpty) return null;
    final from = caffeinated.last;
    final fromMg = from.mg;
    final picked = CaffeineSwap.values.where((s) => caffeineSwapLabel(s) == swap).firstOrNull;
    if (picked == null || fromMg == null) return null;
    return swapMg(from, picked) - fromMg;
  }

  List<String> _caffeineSwaps(CutDownAccess access) {
    final caffeinated = _baseline.where((d) => d.caffeinated).toList();
    if (caffeinated.isEmpty) return [caffeineSwapLabel(CaffeineSwap.water)];
    // The latest drink first: afternoon and evening caffeine goes first (H
    // step 5).
    final from = caffeinated.last;
    final limit = access.limit;
    return [
      for (final swap in caffeineSwapsFor(
        from,
        dayMg: _startMg,
        limitMg: limit == null || limit.reason == CaffeineLimitReason.adult ? null : limit.mgPerDay,
      ))
        caffeineSwapLabel(swap),
    ];
  }

  List<Widget> _swapPage(CutDownAccess access) => [
    const _Line(swapNote),
    for (final swap in _swaps(access))
      _Option(label: swap, selected: _swap == swap, onTap: () => setState(() => _swap = _swap == swap ? null : swap)),
    if (_swap == dietDrinkSwap) const NouriNote(text: dietDrinkNote),
    if (access.has(CutDownFlag.swapCaffeineNamed))
      if (_swapCaffeineChange() case final change?
          when swapEffectNamed(dayMgBefore: _caffeine ? _startMg : 0, dayMgAfter: (_caffeine ? _startMg : 0) + change))
        NouriNote(text: swapCaffeineLine(change, mgShown: ref.watch(cutDownNumbersProvider(kind)))),
    if (_caffeine) const NouriNote(text: decafNote),
    for (final flag in const [CutDownFlag.fluidLimit, CutDownFlag.replaceVolume, CutDownFlag.plainWaterOnly])
      if (access.has(flag)) NouriNote(text: flagLine(flag)!),
  ];

  List<Widget> _environmentPage(CutDownAccess access) {
    // No food-distance idea where the gate rules distance out (H "Who gets
    // what": swap-first and add-and-swap forms; 0003 part 4).
    final ideas = environmentIdeas(
      kind,
      energyDrinks: _baseline.any((d) => d.drink == CaffeineDrink.energyDrink),
      distance: !access.has(CutDownFlag.noDistance) && access.form != CutDownForm.addAndSwap,
    );
    return [
      const _Line(swapNote),
      for (final idea in ideas)
        _Option(
          label: idea,
          selected: _environment == idea,
          onTap: () => setState(() => _environment = _environment == idea ? null : idea),
        ),
    ];
  }

  // The plan and the cue.

  bool get _planReady {
    if (!_makePlan) return true;
    final ready = _cue.text.trim().isNotEmpty && _action.text.trim().isNotEmpty;
    return ready && (ref.read(habitProvider) == null || _replacePlan != null);
  }

  List<Widget> _planPage(CutDownAccess access) {
    final habit = ref.watch(habitProvider);
    final fluidLimit = access.has(CutDownFlag.fluidLimit);
    final ideas = [
      for (final idea in planIdeas(kind))
        if (!(fluidLimit && idea.$2.contains('glass of water'))) idea,
    ];
    return [
      const _Line(planLine),
      NouriCheckChip(label: makePlanLabel, checked: _makePlan, onTap: () => setState(() => _makePlan = !_makePlan)),
      if (_makePlan)
        ListenableBuilder(
          listenable: Listenable.merge([_cue, _action]),
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x12,
            children: [
              TypedInput(controller: _cue, label: planCueLabel),
              TypedInput(controller: _action, label: planActionLabel),
              for (final (cue, action) in ideas)
                _Option(
                  label: planSentence(cue, action),
                  selected: _cue.text == cue && _action.text == action,
                  onTap: () => setState(() {
                    _cue.text = cue;
                    _action.text = action;
                  }),
                ),
              if (avoidanceIn('${_cue.text} ${_action.text}').isNotEmpty) const NouriNote(text: planAvoidLine),
              if (_cue.text.trim().isNotEmpty && _action.text.trim().isNotEmpty)
                Text(
                  planSentence(_cue.text.trim(), _action.text.trim()),
                  style: NouriText.quote.copyWith(color: NouriColors.textSecondary),
                ),
              if (habit != null) ...[
                _Line(existingPlanLine(habit.sentence)),
                _Chips(
                  labels: const [replacePlanLabel, queuePlanLabel],
                  selected: switch (_replacePlan) {
                    true => replacePlanLabel,
                    false => queuePlanLabel,
                    null => null,
                  },
                  onTap: (label) => setState(() => _replacePlan = label == replacePlanLabel),
                ),
              ],
            ],
          ),
        ),
    ];
  }

  List<Widget> _cuePage() {
    final settings = ref.watch(reminderSettingsProvider);
    final perDay = settings.perDay;
    return [
      const _Line(cueLine),
      NouriCheckChip(label: remindMeLabel, checked: _cueOn, onTap: () => setState(() => _cueOn = !_cueOn)),
      if (_cueOn) ...[
        const Eyebrow(cueTimeLabel),
        _NumberRow(
          value: clockText(_cueMinute),
          decrementLabel: earlierLabel,
          incrementLabel: laterLabel,
          onLess: () => setState(() => _cueMinute = (_cueMinute - 15) % (24 * 60)),
          onMore: () => setState(() => _cueMinute = (_cueMinute + 15) % (24 * 60)),
        ),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (var d = DateTime.monday; d <= DateTime.sunday; d++)
              NouriChoiceChip(
                label: weekdayLetters[d - 1],
                selected: _cueDays.contains(d),
                onTap: () => setState(() {
                  final days = {..._cueDays};
                  days.contains(d) ? days.remove(d) : days.add(d);
                  if (days.isNotEmpty) _cueDays = days;
                }),
              ),
          ],
        ),
        NouriNote(text: '$cueBudgetNote ${cueGenericLine(_cueMinute)}'),
        if (perDay == 0) const _Line(cueOffLine) else if (settings.isQuiet(_cueMinute)) const _Line(cueQuietLine),
      ],
    ];
  }

  // Start.

  void _start(CutDownAccess access) {
    final today = ref.read(currentDateProvider);
    final controller = ref.read(cutDownProvider.notifier);
    final counted = !access.has(CutDownFlag.noCounts);
    final fastFood = kind == CutDownKind.fastFood;
    final words = _mode == CutDownMode.stopOne && _item.text.trim().isNotEmpty ? _item.text.trim() : _words.text.trim();
    CutDownGoal goal;
    if (_caffeine) {
      goal = CutDownGoal(
        kind: kind,
        startedOn: today,
        words: words,
        baseline: List.unmodifiable(_baseline),
        caffeineEnd: _caffeineEnd(access),
        stopAll: _stopAll,
        // Stopping all at once is the step: the check-ins on days 1–2 and
        // the follow-up count from today (H step 7).
        stepOn: _stopAll ? today : null,
        quarterSteps: _quarter,
        swap: _swap,
        environment: _environment,
      );
    } else {
      final usual = _usualPerWeek;
      final first = fastFood ? firstFastFoodTarget(usual) : null;
      final weekly = fastFood ? first!.weeklyGoal : (_weekly ?? _suggestedWeekly);
      goal = CutDownGoal(
        kind: kind,
        startedOn: today,
        words: words,
        mode: _mode,
        usualPerWeek: counted ? usual : null,
        steps: [if (counted && weekly != null) GoalStep(from: today, weekly: weekly)],
        end: counted ? _endGoal(access) : null,
        fastFoodStep: fastFood ? first!.step : null,
        swap: _swap,
        environment: _environment,
      );
    }
    var planIsGoal = false;
    if (_makePlan && _cue.text.trim().isNotEmpty && _action.text.trim().isNotEmpty) {
      if (ref.read(habitProvider) != null && _replacePlan == false) {
        controller.setQueuedPlan(QueuedPlan(cue: _cue.text.trim(), action: _action.text.trim()));
      } else {
        ref.read(habitProvider.notifier).save(cue: _cue.text, action: _action.text);
        planIsGoal = true;
      }
    }
    controller.start(goal.copyWith(planIsGoal: planIsGoal));
    if (_cueOn) {
      ref.read(reminderRecordProvider.notifier).setCue(CueReminder(minute: _cueMinute, weekdays: _cueDays));
    }
    context.go(Routes.today);
    ref.read(toastProvider.notifier).show(startedToast, bottom: ToastOffset.today);
  }
}

/// A goal is already running: one at a time (H S1). Another kind can wait
/// in line.
class _OneAtATime extends ConsumerWidget {
  const _OneAtATime({required this.kind, required this.active});

  final CutDownKind kind;
  final CutDownKind active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queued = ref.watch(cutDownProvider.select((r) => r.queued));
    return NouriBackPage(
      eyebrow: setupEyebrow,
      title: kindName(kind),
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.cutDown),
      children: [
        _Body(
          children: [
            _Line(kind == active ? activeGoalLine(active) : oneAtATimeLine),
            if (kind != active && queued != kind)
              NouriButton(
                label: queueLabel,
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: () {
                  ref.read(cutDownProvider.notifier).queue(kind);
                  context.go(Routes.cutDown);
                  ref.read(toastProvider.notifier).show(queuedToast);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// "Answer the eating questions again": the SCOFF re-screen offer (0003
/// part 4.4; design rule 9).
class _RescreenButton extends StatelessWidget {
  const _RescreenButton();

  @override
  Widget build(BuildContext context) => NouriButton(
    label: rescreenLabel,
    variant: NouriButtonVariant.secondary,
    expand: true,
    onPressed: () => context.push(Routes.setup(SetupStep.eatingQuestions, editing: true)),
  );
}

class _Body extends StatelessWidget {
  const _Body({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: NouriSpace.x12, children: children),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: NouriText.body.copyWith(color: NouriColors.textSecondary));
}

class _Chips extends StatelessWidget {
  const _Chips({required this.labels, required this.selected, required this.onTap});

  final List<String> labels;
  final String? selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: NouriSpace.x8,
    runSpacing: NouriSpace.x8,
    children: [
      for (final label in labels) NouriChoiceChip(label: label, selected: selected == label, onTap: () => onTap(label)),
    ],
  );
}

/// A choice that may run to two lines: a full-width row with a tick, in
/// the check chip's colours.
class _Option extends StatelessWidget {
  const _Option({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? NouriColors.oliveDeep : NouriColors.textSecondary;
    return NouriTap(
      onTap: onTap,
      selected: selected,
      color: selected ? NouriColors.oliveTint : Colors.transparent,
      border: BorderSide(color: selected ? NouriColors.oliveTintLine : NouriColors.outline),
      borderRadius: BorderRadius.circular(NouriRadius.medium),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: NouriSize.touch),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: NouriSpace.x12),
          child: Row(
            spacing: NouriSpace.x8,
            children: [
              Opacity(
                opacity: selected ? 1 : 0,
                child: NouriIcon(NouriIcons.check, size: 16, strokeWidth: 2.4, color: foreground),
              ),
              Expanded(
                child: Text(label, style: NouriText.label.copyWith(color: foreground)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberRow extends StatelessWidget {
  const _NumberRow({
    required this.value,
    required this.onLess,
    required this.onMore,
    this.decrementLabel = lessLabel,
    this.incrementLabel = moreLabel,
  });

  final String value;

  /// What a screen reader says for the two buttons ("Earlier", "Later" for
  /// a time).
  final String decrementLabel;
  final String incrementLabel;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      NouriStepper(
        value: value,
        valueWidth: 112,
        decrementLabel: decrementLabel,
        incrementLabel: incrementLabel,
        onDecrement: onLess,
        onIncrement: onMore,
      ),
    ],
  );
}
