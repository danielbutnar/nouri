// The preview of one approach: every change in plain words, each with its
// own switch, the approach's inside questions, then Start. Opened again
// from "How Nouri adapts to you" to change the answers or switches.
//
// Behaviour evidence:
// - Self-report only, no proof asked; one screen lists every change, each
//   with its own switch; the person keeps, changes or unticks each, then
//   starts (0015 decision 2; research/behaviour/conditions/README.md §7.2;
//   model conditions/other-and-model.md [O27], [O28]).
// - Inside questions asked once at the start, then only when relevant,
//   because the same label can need opposite help: 45% of people with
//   depression eat less, 16% eat more (README §7.3; mood-anxiety.md [M1],
//   grade C).
// - Choosing one's own adaptations: preferences accommodated, fewer
//   drop-outs and better outcomes (other-and-model.md [O20], grade A for
//   psychotherapy); each change says why it is there ([O24], grade C).
// - Every answer can stay unanswered. An unanswered "up to 3 reminders"
//   keeps the 0012 offer of 1 (engine approaches.dart; behaviour/05 S8,
//   design choice, grade C).
// - Nothing starts until the person presses Start (0015 decision 2).
//   Safety keys on symptoms, never on an approach (0003 part 2.3): the
//   eating-disorder gate takes trigger-food distance away whatever the
//   switch says (README §3.6 and §4 D10). The only number shown is 112.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/current_date.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/me_state.dart';
import '../chat_me/widgets/settings_rows.dart';
import 'adapts_entry.dart';
import 'adapts_screen.dart' show ruledBySafety, statusWords;
import 'approaches_state.dart';
import 'conditions_copy.dart';

/// Step for the time and date controls: half an hour, one day.
const _minuteStep = 30;

class ApproachPreviewScreen extends ConsumerStatefulWidget {
  const ApproachPreviewScreen({super.key, required this.condition});

  final Condition condition;

  @override
  ConsumerState<ApproachPreviewScreen> createState() => _ApproachPreviewScreenState();
}

class _ApproachPreviewScreenState extends ConsumerState<ApproachPreviewScreen> {
  late final ApproachChoice? _existing = ref.read(approachesProvider).choices[widget.condition];
  late ApproachChoice _draft = _existing ?? ApproachChoice(startedOn: ref.read(currentDateProvider));

  /// "No" to a low period is stored as no date; this shows the tap.
  late bool _saidNoLowPeriod = _existing != null;

  ConditionApproach get _approach => approachOf(widget.condition);

  void _setAnswers(InsideAnswers answers) => setState(() => _draft = _draft.copyWith(answers: answers));

  void _toggle(ApproachChange change, {required bool on}) {
    final off = {..._draft.offChanges}..remove(change.id);
    final onSet = {..._draft.onChanges}..remove(change.id);
    if (change.defaultOn && !on) off.add(change.id);
    if (!change.defaultOn && on) onSet.add(change.id);
    setState(() => _draft = _draft.copyWith(offChanges: off, onChanges: onSet));
  }

  void _leave() => context.canPop() ? context.pop() : context.go(Routes.adapts);

  void _start(Language language) {
    if (!ref.read(approachesProvider.notifier).start(widget.condition, _draft)) {
      // Nothing was stored, so no toast claims it was.
      context.go(Routes.me);
      return;
    }
    final approach = _approach;
    ref
        .read(toastProvider.notifier)
        .show(
          (_existing == null ? ConditionsCopy.started(approach.name, approach.nameRo) : ConditionsCopy.saved).of(
            language,
          ),
          bottom: ToastOffset.page,
        );
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final today = ref.watch(currentDateProvider);
    final edGate = ref.watch(adaptationProvider.select((a) => a.eatingDisorderGate));
    final merged = draftAdaptation(ref, widget.condition, _draft);
    final settled = ref.watch(safetySettledProvider);
    final zeroAlcohol = ref.watch(zeroAlcoholProvider);
    final approach = _approach;
    final name = language == Language.romanian ? approach.nameRo : approach.name;
    final emergency = shippableHelplines(today).firstWhere((l) => l.purpose == HelplinePurpose.emergency);
    return NouriBackPage(
      eyebrow: ConditionsCopy.title.of(language),
      title: headingName(name),
      onBack: _leave,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x12, NouriSpace.gutter, 0),
          child: Text(
            ConditionsCopy.previewIntro(approach.name, approach.nameRo).of(language),
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
        ),
        if (!mayShip(widget.condition))
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(text: ConditionsCopy.testBuild.of(language)),
          ),
        if (approach.insideQuestions.isNotEmpty) ...[
          GroupLabel(ConditionsCopy.questionsGroup.of(language)),
          SettingsCard(
            rows: [
              for (final question in approach.insideQuestions)
                _QuestionRow(
                  question: question,
                  answers: _draft.answers,
                  zeroAlcohol: zeroAlcohol,
                  language: language,
                  today: today,
                  saidNoLowPeriod: _saidNoLowPeriod,
                  onSaidNoLowPeriod: () => setState(() => _saidNoLowPeriod = true),
                  onChanged: _setAnswers,
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
            child: Text(
              ConditionsCopy.questionsNote.of(language),
              style: NouriText.caption.copyWith(color: NouriColors.textMuted),
            ),
          ),
        ],
        GroupLabel(ConditionsCopy.changesGroup.of(language)),
        SettingsCard(
          rows: [
            for (final change in approach.changes)
              _PreviewChangeRow(
                change: change,
                status: changeStatus(
                  change,
                  _draft,
                  today: today,
                  eatingDisorderGate: edGate,
                  reminderOfferUpTo: merged.reminderOfferUpTo,
                  merged: merged.dimensions,
                  settled: settled,
                ),
                language: language,
                onChanged: (on) => _toggle(change, on: on),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
          child: NouriNote(text: ConditionsCopy.safety(emergency.number!).of(language)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x12,
            children: [
              NouriButton(
                label: (_existing == null ? ConditionsCopy.start : ConditionsCopy.save).of(language),
                expand: true,
                onPressed: () => _start(language),
              ),
              NouriButton(
                label: ConditionsCopy.notNow.of(language),
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: _leave,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One change with its own switch, or a plain statement when it has none.
class _PreviewChangeRow extends StatelessWidget {
  const _PreviewChangeRow({
    required this.change,
    required this.status,
    required this.language,
    required this.onChanged,
  });

  final ApproachChange change;
  final ChangeStatus status;
  final Language language;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final summary = language == Language.romanian ? change.summaryRo : change.summary;
    final words = statusWords(status, fixed: !change.switchable, preview: true);
    if (!change.switchable || ruledBySafety(status)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x2,
          children: [
            Text(summary, style: NouriText.bodyStrong),
            Text(words.of(language), style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
          ],
        ),
      );
    }
    final on = status == ChangeStatus.inUse || status == ChangeStatus.onWhenFits || status == ChangeStatus.heldBack;
    return SettingsSwitchRow(title: summary, subtitle: words.of(language), value: on, onTap: () => onChanged(!on));
  }
}

/// One inside question and its answer controls. Each answer may stay
/// unanswered.
class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.question,
    required this.answers,
    required this.zeroAlcohol,
    required this.language,
    required this.today,
    required this.saidNoLowPeriod,
    required this.onSaidNoLowPeriod,
    required this.onChanged,
  });

  final InsideQuestion question;
  final bool saidNoLowPeriod;
  final VoidCallback onSaidNoLowPeriod;
  final InsideAnswers answers;

  /// Alcohol must be zero ([zeroAlcoholFor]: 0003 part 5 or area 01 rule
  /// 12): "Drink less" is not offered.
  final ZeroAlcohol? zeroAlcohol;
  final Language language;
  final DateTime today;
  final ValueChanged<InsideAnswers> onChanged;

  String _w(Words words) => words.of(language);

  List<(bool?, String)> get _yesNo => [(true, _w(ConditionsCopy.yes)), (false, _w(ConditionsCopy.no))];

  @override
  Widget build(BuildContext context) {
    final text = language == Language.romanian ? question.textRo : question.text;
    final controls = switch (question.id) {
      'adhd.medicine' => [
        NouriSegmented<bool?>(
          segments: _yesNo,
          selected: answers.takesStimulant,
          // Times are kept only with a yes: store the least (README §8).
          onChanged: (v) => onChanged(
            v == true
                ? answers.copyWith(takesStimulant: v)
                : answers.copyWith(takesStimulant: v, doseMinute: null, wearOffMinute: null),
          ),
        ),
        if (answers.takesStimulant == true) ...[
          _TimeRow(
            label: _w(ConditionsCopy.startsAt),
            minute: answers.doseMinute,
            start: 8 * 60,
            language: language,
            onChanged: (m) => onChanged(answers.copyWith(doseMinute: m)),
          ),
          _TimeRow(
            label: _w(ConditionsCopy.wearsOff),
            minute: answers.wearOffMinute,
            start: 14 * 60,
            language: language,
            onChanged: (m) => onChanged(answers.copyWith(wearOffMinute: m)),
          ),
        ],
      ],
      'adhd.reminders' => [
        NouriSegmented<bool?>(
          segments: _yesNo,
          selected: answers.wantsUpToThree,
          onChanged: (v) => onChanged(answers.copyWith(wantsUpToThree: v)),
        ),
      ],
      'depression.appetite' => [
        NouriSegmented<Appetite?>(
          segments: [for (final a in Appetite.values) (a, _w(ConditionsCopy.appetite[a]!))],
          selected: answers.appetite,
          onChanged: (v) => onChanged(answers.copyWith(appetite: v)),
        ),
      ],
      'depression.low-period' => [
        NouriSegmented<bool?>(
          segments: _yesNo,
          selected: answers.lowPeriodActive(today) ? true : (saidNoLowPeriod ? false : null),
          onChanged: (v) {
            if (v != true) onSaidNoLowPeriod();
            onChanged(
              v == true
                  ? answers.copyWith(lowPeriodSince: today, lowPeriodConfirmedOn: null)
                  : answers.copyWith(lowPeriodSince: null, lowPeriodConfirmedOn: null),
            );
          },
        ),
      ],
      'alcohol.goal' => [
        if (zeroAlcohol case final reason?)
          Text(_w(ConditionsCopy.zeroAlcohol(reason)), style: NouriText.body.copyWith(color: NouriColors.textSecondary))
        else
          NouriSegmented<AlcoholGoal?>(
            segments: [for (final g in AlcoholGoal.values) (g, _w(ConditionsCopy.alcoholGoal[g]!))],
            selected: answers.alcoholGoal,
            onChanged: (v) => onChanged(answers.copyWith(alcoholGoal: v)),
          ),
      ],
      'smoking.quit-date' => [
        _DateRow(
          label: _w(ConditionsCopy.quitDate),
          date: answers.quitDate,
          today: today,
          language: language,
          onChanged: (d) => onChanged(answers.copyWith(quitDate: d)),
        ),
      ],
      _ => const <Widget>[],
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          Text(text, style: NouriText.bodyStrong),
          ...controls,
        ],
      ),
    );
  }
}

/// A time of day in half-hour steps; unanswered until the first tap.
class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minute,
    required this.start,
    required this.language,
    required this.onChanged,
  });

  final String label;
  final int? minute;

  /// Where the first tap starts from.
  final int start;
  final Language language;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = minute;
    int moved(int by) => ((value ?? start) + (value == null ? 0 : by)) % (24 * 60);
    return Row(
      spacing: NouriSpace.x12,
      children: [
        Expanded(child: Text(label, style: NouriText.body)),
        NouriStepper(
          value: value == null ? ConditionsCopy.notSet.of(language) : clockTime(value),
          valueWidth: 76,
          decrementLabel: '$label: ${ConditionsCopy.earlier.of(language)}',
          incrementLabel: '$label: ${ConditionsCopy.later.of(language)}',
          onDecrement: () => onChanged(moved(-_minuteStep)),
          onIncrement: () => onChanged(moved(_minuteStep)),
        ),
      ],
    );
  }
}

/// A calendar date in one-day steps, starting from today, with "Not sure
/// yet" to leave it unanswered.
class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.label,
    required this.date,
    required this.today,
    required this.language,
    required this.onChanged,
  });

  final String label;
  final DateTime? date;
  final DateTime today;
  final Language language;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = date;
    DateTime moved(int by) => value == null ? today : addDays(value, by);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Row(
          spacing: NouriSpace.x12,
          children: [
            Expanded(child: Text(label, style: NouriText.body)),
            NouriStepper(
              value: value == null ? ConditionsCopy.notSet.of(language) : formatShortDate(value),
              valueWidth: 76,
              decrementLabel: '$label: ${ConditionsCopy.earlier.of(language)}',
              incrementLabel: '$label: ${ConditionsCopy.later.of(language)}',
              onDecrement: () => onChanged(moved(-1)),
              onIncrement: () => onChanged(moved(1)),
            ),
          ],
        ),
        if (value != null)
          Align(
            alignment: Alignment.centerLeft,
            child: NouriButton(
              label: ConditionsCopy.notSure.of(language),
              size: NouriButtonSize.small,
              variant: NouriButtonVariant.secondary,
              onPressed: () => onChanged(null),
            ),
          ),
      ],
    );
  }
}
