// "Yesterday, roughly" (audit A3; research/behaviour/02 S3: a 60–90
// second recall, B for multi-pass recall, C for the short form). Three
// meals, four answers each; "don't remember" is a valid answer and counts
// nothing against anyone. The meals remembered count for yesterday like
// logs do (stored as recalled, so a later screen can tell them apart).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/current_date.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../reminders/reminder_copy.dart';
import 'day_notes_state.dart';

const recallLabels = {
  RecallAnswer.usual: 'The usual',
  RecallAnswer.somethingElse: 'Something else',
  RecallAnswer.skipped: 'Skipped it',
  RecallAnswer.dontRemember: "Don't remember",
};

class RecallScreen extends ConsumerStatefulWidget {
  const RecallScreen({super.key});

  @override
  ConsumerState<RecallScreen> createState() => _RecallScreenState();
}

class _RecallScreenState extends ConsumerState<RecallScreen> {
  late final Map<CaptureSlot, RecallAnswer> _answers;

  @override
  void initState() {
    super.initState();
    final yesterday = addDays(ref.read(currentDateProvider), -1);
    _answers = {...ref.read(dayNotesProvider).on(yesterday).recall};
  }

  void _back() => context.canPop() ? context.pop() : context.go(Routes.today);

  @override
  Widget build(BuildContext context) {
    final yesterday = addDays(ref.watch(currentDateProvider), -1);
    return NouriBackPage(
      eyebrow: 'Yesterday · ${formatLongDate(yesterday)}',
      title: 'Yesterday, roughly',
      onBack: _back,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
          child: Text(
            "A minute, no details needed. \"Don't remember\" is a fine answer.",
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
        ),
        for (final slot in CaptureSlot.values)
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NouriSpace.x8,
              children: [
                Semantics(header: true, child: Eyebrow(slotName(slot))),
                Wrap(
                  spacing: NouriSpace.x8,
                  runSpacing: NouriSpace.x8,
                  children: [
                    for (final answer in RecallAnswer.values)
                      NouriChoiceChip(
                        label: recallLabels[answer]!,
                        selected: _answers[slot] == answer,
                        onTap: () =>
                            setState(() => _answers[slot] == answer ? _answers.remove(slot) : _answers[slot] = answer),
                      ),
                  ],
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, 0),
          child: NouriButton(
            label: 'Save yesterday',
            expand: true,
            onPressed: _answers.isEmpty
                ? null
                : () {
                    ref.read(dayNotesProvider.notifier).recallYesterday(_answers);
                    _back();
                    ref.read(toastProvider.notifier).show('Yesterday saved. Thanks.', bottom: ToastOffset.today);
                  },
          ),
        ),
      ],
    );
  }
}
