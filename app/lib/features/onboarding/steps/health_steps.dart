// Setup steps about health: conditions (0002 #5 and 0015's optional line),
// medicines, clinician-set limits, and the eating questions (0003 part 4.1).
// Conditions, medicines and limits are asked only with their consent
// (0003 part 6); the eating questions always, and they cannot be skipped.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../../data/storage/records.dart';
import '../../chat_me/eating_check_in_state.dart';
import '../../chat_me/me_state.dart';
import '../profile_state.dart';
import '../setup_copy.dart';
import '../setup_flow.dart';
import '../widgets/eating_protections_sheet.dart';
import '../widgets/setup_page.dart';

class ConditionsStep extends ConsumerStatefulWidget {
  const ConditionsStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<ConditionsStep> createState() => _ConditionsStepState();
}

class _ConditionsStepState extends ConsumerState<ConditionsStep> {
  late final Set<Condition> _chosen = {...ref.read(profileProvider).conditions};
  late final _other = TextEditingController(text: ref.read(profileProvider).otherCondition);

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  void _toggle(Condition c) => setState(() => _chosen.contains(c) ? _chosen.remove(c) : _chosen.add(c));

  Future<void> _save() async {
    final before = ref.read(profileProvider);
    // Unticking binge eating after setup asks first whether to keep its
    // eating protections as an eating answer (0003 part 6, 2026-12-17), and
    // the toast says what happened: every change visible with its why (0015
    // decision 2 and criterion 3; design choice, grade C).
    final outcome = await saveAskingAboutEatingProtections(
      context,
      ref,
      before.copyWith(conditions: {..._chosen}, otherCondition: _other.text.trim()),
    );
    if (outcome == null || !mounted) return;
    if (eatingProtectionsToast(outcome) case final text?) ref.read(toastProvider.notifier).show(text);
    continueFrom(context, ref, SetupStep.conditions, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.conditions,
      editing: widget.editing,
      title: 'Has a doctor told you that you have any of these?',
      lead: 'Only what you have been told. Leave everything unticked if none apply.',
      why:
          'some conditions change which foods and amounts suit you, and some change how Nouri can best help '
          '(reminders, planning, tone). Nouri never guesses a condition and never asks for proof.',
      onContinue: _save,
      onSkip: () => continueFrom(context, ref, SetupStep.conditions, editing: widget.editing),
      children: [
        ChipChoices(
          options: [for (final c in bodyConditions) (c, conditionLabels[c]!)],
          selected: _chosen,
          onToggle: _toggle,
        ),
        const StepLabel("Anything that affects how you'd like Nouri to work?"),
        ChipChoices(
          options: [for (final c in howNouriWorksConditions) (c, conditionLabels[c]!)],
          selected: _chosen,
          onToggle: _toggle,
        ),
        const SizedBox(height: NouriSpace.x16),
        SetupField(label: 'Something else (optional)', controller: _other, hint: 'In your own words'),
        const SizedBox(height: NouriSpace.x16),
        // Binge eating sets the eating protections at once (gates.dart; 0003
        // parts 4.1–4.3), and heart, kidney or liver disease drop the drinks
        // target (hydration.dart rule 2), so the note says so: every change visible with
        // its why (0015 decision 2 and criterion 3; design choice, grade C).
        const NouriNote(
          text:
              'What Nouri does with this today: it keeps it on this phone. Binge eating also switches on Nouri\'s '
              'eating protections straight away: numbers stay off, no weight-loss goal, reminders held to one a '
              'day, and a note that your GP can help. If you untick it later, Nouri asks whether to keep these '
              'protections as an eating answer. Heart failure, kidney disease and liver disease change one '
              'thing: Nouri sets no drinks target of its own and asks you to follow your clinician. No other '
              'condition changes your plan yet, because Nouri\'s approach for each one is still being built and '
              'checked. When one is ready, Nouri will show you exactly what would change and ask before switching '
              'it on.',
        ),
      ],
    );
  }
}

class MedicinesStep extends ConsumerStatefulWidget {
  const MedicinesStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<MedicinesStep> createState() => _MedicinesStepState();
}

class _MedicinesStepState extends ConsumerState<MedicinesStep> {
  late final List<String> _medicines = [...ref.read(profileProvider).medicines];
  late bool _none = ref.read(profileProvider).noMedicines;
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    setState(() {
      if (!_medicines.contains(name)) _medicines.add(name);
      _none = false;
      _name.clear();
    });
  }

  void _save({bool none = false}) {
    // A name still in the field counts.
    if (_name.text.trim().isNotEmpty) _add();
    final noMedicines = none || (_none && _medicines.isEmpty);
    ref
        .read(profileProvider.notifier)
        .save(
          ref
              .read(profileProvider)
              .copyWith(medicines: noMedicines ? const [] : [..._medicines], noMedicines: noMedicines),
        );
    continueFrom(context, ref, SetupStep.medicines, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.medicines,
      editing: widget.editing,
      title: 'Do you take any medicines?',
      lead: 'Brand or active ingredient, as it says on the box. Supplements count too.',
      why:
          'some medicines and foods affect each other (for example grapefruit and some statins). Nouri flags '
          'those and gives timing tips. It never starts, stops or changes a medicine.',
      onContinue: _medicines.isEmpty && _name.text.trim().isEmpty ? null : _save,
      continueLabel: widget.editing ? null : 'Continue',
      onSkip: () => continueFrom(context, ref, SetupStep.medicines, editing: widget.editing),
      children: [
        OptionRowCard(
          label: 'I take no medicines',
          selected: _none && _medicines.isEmpty,
          onTap: () => _save(none: true),
        ),
        const SizedBox(height: NouriSpace.x16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: NouriSpace.x8,
          children: [
            Expanded(
              child: SetupField(
                label: 'Add a medicine',
                controller: _name,
                hint: 'For example Euthyrox',
                onSubmitted: (_) => _add(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: NouriButton(
                label: 'Add',
                variant: NouriButtonVariant.dark,
                size: NouriButtonSize.small,
                onPressed: _name.text.trim().isEmpty ? null : _add,
              ),
            ),
          ],
        ),
        if (_medicines.isNotEmpty) ...[
          const SizedBox(height: NouriSpace.x16),
          NouriCard(
            padding: const EdgeInsets.only(left: NouriSpace.x16, right: NouriSpace.x4),
            child: Column(
              children: [
                for (final (i, name) in _medicines.indexed) ...[
                  if (i > 0) const CardDivider(),
                  SizedBox(
                    height: 52,
                    child: Row(
                      children: [
                        Expanded(child: Text(name, style: NouriText.bodyStrong)),
                        NouriIconButton(
                          icon: NouriIcons.close,
                          semanticLabel: 'Remove $name',
                          iconSize: 16,
                          color: NouriColors.textMuted,
                          onPressed: () => setState(() => _medicines.remove(name)),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: NouriSpace.x16),
        const NouriNote(
          text:
              'For now Nouri keeps the names exactly as you type them. Matching them to their active ingredient, '
              'and checking foods against them, comes with the Romanian medicine list, which is not in the app yet.',
        ),
      ],
    );
  }
}

/// One option on its own card (the one-tap "none" answers).
class OptionRowCard extends StatelessWidget {
  const OptionRowCard({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NouriCard(
    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
    child: OptionRow(label: label, selected: selected, onTap: onTap),
  );
}

class LimitsStep extends ConsumerStatefulWidget {
  const LimitsStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<LimitsStep> createState() => _LimitsStepState();
}

class _LimitsStepState extends ConsumerState<LimitsStep> {
  late final Map<LimitKind, TextEditingController> _notes = {
    for (final limit in ref.read(profileProvider).limits) limit.kind: TextEditingController(text: limit.note),
  };
  late final bool _none = ref.read(profileProvider).noLimits;

  @override
  void dispose() {
    for (final c in _notes.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _toggle(LimitKind kind) => setState(() {
    if (_notes.remove(kind) case final removed?) {
      removed.dispose();
    } else {
      _notes[kind] = TextEditingController();
    }
  });

  void _save({bool none = false}) {
    final limits = none
        ? const <ClinicianLimit>[]
        : [for (final MapEntry(key: kind, value: note) in _notes.entries) ClinicianLimit(kind, note.text.trim())];
    ref.read(profileProvider.notifier).save(ref.read(profileProvider).copyWith(limits: limits, noLimits: none));
    continueFrom(context, ref, SetupStep.limits, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.limits,
      editing: widget.editing,
      title: 'Has a doctor or dietitian set you a limit?',
      lead: 'For example a fluid, protein, potassium or salt limit.',
      why:
          'your clinician knows your case, so a limit they set comes before Nouri\'s own defaults and is shown as '
          '"set by your clinician". Nouri does not plan with limits yet; it keeps them so it can.',
      onContinue: _notes.isEmpty ? null : _save,
      onSkip: () => continueFrom(context, ref, SetupStep.limits, editing: widget.editing),
      children: [
        OptionRowCard(label: 'No limits', selected: _none && _notes.isEmpty, onTap: () => _save(none: true)),
        const StepLabel('Which limits?', top: NouriSpace.x16),
        ChipChoices(
          options: [for (final kind in LimitKind.values) (kind, limitLabels[kind]!)],
          selected: _notes.keys.toSet(),
          onToggle: _toggle,
        ),
        for (final MapEntry(key: kind, value: note) in _notes.entries) ...[
          const SizedBox(height: NouriSpace.x16),
          SetupField(
            label: '${limitLabels[kind]}: what did they set? (optional)',
            controller: note,
            hint: 'As they wrote it',
          ),
        ],
      ],
    );
  }
}

/// The eating questions: eating-disorder history, the SCOFF and the ARFID
/// question (0003 part 4.1). Always asked, never skippable; the answers are
/// not stored, only the protections they switch on, and no result is shown.
class EatingQuestionsStep extends ConsumerStatefulWidget {
  const EatingQuestionsStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<EatingQuestionsStep> createState() => _EatingQuestionsStepState();
}

class _EatingQuestionsStepState extends ConsumerState<EatingQuestionsStep> {
  EatingDisorderHistory? _history;
  final List<bool?> _scoff = List.filled(scoffQuestions.length, null);
  bool? _restricts;

  // The binge-eating questions (research/behaviour/conditions/binge-screen.md,
  // grade C, Nouri's own): Q2 and Q3 only after "yes" to Q1. Held only while
  // the step is open; only the gate value is saved.
  BingeAnswer? _lostControl;
  BingeAnswer? _upset;
  BingeFrequency? _howOften;

  bool get _bingeComplete =>
      _lostControl != null && (_lostControl != BingeAnswer.yes || (_upset != null && _howOften != null));

  bool get _complete => _history != null && _restricts != null && !_scoff.contains(null) && _bingeComplete;

  void _setLostControl(BingeAnswer a) => setState(() {
    _lostControl = a;
    // Changed away from "yes": the follow-ups no longer apply.
    if (a != BingeAnswer.yes) {
      _upset = null;
      _howOften = null;
    }
  });

  void _save() {
    final profile = ref.read(profileProvider);
    final today = calendarDate(ref.read(clockProvider)());
    final positive = scoffPositive([for (final a in _scoff) a!]);
    // A "yes" to SCOFF item 1 (making yourself sick) also makes the binge
    // gate positive (binge-screen.md, tightening T1).
    final binge = bingeScreenResult(
      lostControl: _lostControl!,
      upset: _upset,
      howOften: _howOften,
      scoffSick: _scoff.first!,
    );
    final previous = profile.eatingScreen;
    // While setup runs, a changed answer replaces the last (a mis-tap can be
    // corrected); once setup is done, a retake never relaxes a protection.
    final screen = previous != null && profile.isComplete
        ? previous.retake(
            on: today,
            positive: positive,
            history: _history!,
            restrictsForOtherReasons: _restricts!,
            binge: binge,
          )
        : EatingScreen(
            takenOn: today,
            positive: positive,
            history: _history!,
            restrictsForOtherReasons: _restricts!,
            binge: binge,
          );
    ref.read(profileProvider.notifier).save(profile.copyWith(eatingScreen: screen));
    // The re-screen an open 4.4 check-in asked for (round 3, finding F).
    ref.read(eatingCheckInProvider.notifier).answered();
    continueFrom(context, ref, SetupStep.eatingQuestions, editing: widget.editing);
  }

  /// Not now (0003 part 4.1, "decline the screen"): nothing is stored, no
  /// reason is asked, numbers and weight-loss goals stay off until the
  /// questions are answered from Me › Your answers. An earlier answer is
  /// kept: declining never relaxes a protection.
  void _decline() => continueFrom(context, ref, SetupStep.eatingQuestions, editing: widget.editing);

  @override
  Widget build(BuildContext context) {
    final romanian = ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;
    return SetupPage(
      step: SetupStep.eatingQuestions,
      editing: widget.editing,
      title: 'A few questions about eating',
      lead:
          'Up to ten questions, asked of everyone. Nouri uses them only to choose which protections to '
          'switch on. It keeps no score and shows no result.',
      why:
          'calorie numbers and weight goals can harm people who struggle with eating, so Nouri asks before '
          'offering them. Five of these are the SCOFF questions, a standard screen used in clinics. The last '
          "three are Nouri's own questions, not a standard screen.",
      onContinue: _complete ? _save : null,
      children: [
        // No Romanian text exists yet for these questions (0003 part 4.1;
        // binge-screen.md "Romanian"): said plainly, with "Not now" below.
        if (romanian) ...[
          Text(
            'These questions are in English for now: their Romanian version is not written yet. If you would '
            'rather not answer them in English, choose "Not now" below.',
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
          const SizedBox(height: NouriSpace.x16),
        ],
        _Question(
          text: eatingDisorderHistoryQuestion,
          child: Wrap(
            spacing: NouriSpace.x8,
            runSpacing: NouriSpace.x8,
            children: [
              for (final h in [EatingDisorderHistory.yes, EatingDisorderHistory.no, EatingDisorderHistory.ratherNotSay])
                NouriChoiceChip(
                  label: historyLabels[h]!,
                  selected: _history == h,
                  onTap: () => setState(() => _history = h),
                ),
            ],
          ),
        ),
        for (final (i, question) in scoffQuestions.indexed)
          _Question(
            text: question,
            child: _YesNo(value: _scoff[i], onChanged: (v) => setState(() => _scoff[i] = v)),
          ),
        _Question(
          text: restrictionQuestion,
          child: _YesNo(value: _restricts, onChanged: (v) => setState(() => _restricts = v)),
        ),
        _Question(
          text: bingeLostControlQuestion,
          child: _Choices(
            values: BingeAnswer.values,
            labels: _bingeAnswerLabels,
            value: _lostControl,
            onChanged: _setLostControl,
          ),
        ),
        if (_lostControl == BingeAnswer.yes) ...[
          _Question(
            text: bingeUpsetQuestion,
            child: _Choices(
              values: BingeAnswer.values,
              labels: _bingeAnswerLabels,
              value: _upset,
              onChanged: (v) => setState(() => _upset = v),
            ),
          ),
          _Question(
            text: bingeHowOftenQuestion,
            child: _Choices(
              values: BingeFrequency.values,
              labels: _bingeFrequencyLabels,
              value: _howOften,
              onChanged: (v) => setState(() => _howOften = v),
            ),
          ),
        ],
        const SizedBox(height: NouriSpace.x8),
        Text(
          '"Rather not say" is respected: Nouri then keeps the same protections as for "yes".',
          style: NouriText.caption.copyWith(color: NouriColors.textMuted),
        ),
        const SizedBox(height: NouriSpace.x16),
        OptionRowCard(label: 'Not now: keep numbers and weight goals off', selected: false, onTap: _decline),
        const SizedBox(height: NouriSpace.x8),
        Text(
          'Nothing else is blocked, and you can answer them later in Me, under "Your answers".',
          style: NouriText.caption.copyWith(color: NouriColors.textMuted),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.text, required this.child});

  final String text;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: NouriSpace.x16),
    child: NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x12,
        children: [
          Text(text, style: NouriText.bodyStrong),
          child,
        ],
      ),
    ),
  );
}

const _bingeAnswerLabels = {
  BingeAnswer.yes: 'Yes',
  BingeAnswer.no: 'No',
  BingeAnswer.ratherNotSay: "I'd rather not say",
};

const _bingeFrequencyLabels = {
  BingeFrequency.lessThanMonthly: 'Less than once a month',
  BingeFrequency.oneToThreeMonthly: '1 to 3 times a month',
  BingeFrequency.weeklyOrMore: 'Once a week or more',
  BingeFrequency.ratherNotSay: "I'd rather not say",
};

/// One answer from a short list, as chips.
class _Choices<T> extends StatelessWidget {
  const _Choices({required this.values, required this.labels, required this.value, required this.onChanged});

  final List<T> values;
  final Map<T, String> labels;
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: NouriSpace.x8,
    runSpacing: NouriSpace.x8,
    children: [
      for (final v in values) NouriChoiceChip(label: labels[v]!, selected: value == v, onTap: () => onChanged(v)),
    ],
  );
}

class _YesNo extends StatelessWidget {
  const _YesNo({required this.value, required this.onChanged});

  final bool? value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: NouriSpace.x8,
    children: [
      NouriChoiceChip(label: 'Yes', selected: value == true, onTap: () => onChanged(true)),
      NouriChoiceChip(label: 'No', selected: value == false, onTap: () => onChanged(false)),
    ],
  );
}
