// "Had more than planned" for a cutting-down goal (research/behaviour/
// habits.md, "H" below: S8, "Lapses"; 04 P3, S3, S4).
//
// - A heavier day is a lapse, not a relapse: normalise, an optional cue
//   chip, one next step, no compensation and no streak reset (H S8; B/C).
// - It opens only when the person taps it, never by itself (under any
//   eating-disorder flag it must be user-initiated; gaps S2).
// - The "lost control" chip ships with the goal: 2 tags in 14 days pause
//   counting (H "More fixed rules"; the engine's CutDownAccess).
// - Planned flexibility: a day can be marked a celebration and is left out
//   of the weekly comparison (H "Lapses"; 04 S4).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../design/design.dart';
import '../../router.dart';
import 'cut_down_copy.dart';
import 'cut_down_state.dart';

class CutDownLapseSheet extends ConsumerStatefulWidget {
  const CutDownLapseSheet({super.key, required this.kind});

  final CutDownKind kind;

  @override
  ConsumerState<CutDownLapseSheet> createState() => _CutDownLapseSheetState();
}

/// A cue chip as the start of an if-then plan ("When I feel tired, ...").
const _chipCues = {
  CueChip.tired: 'feel tired',
  CueChip.stressed: 'feel stressed',
  CueChip.bored: 'feel bored',
  CueChip.withOthers: 'am out with others',
  CueChip.atWork: 'am at work',
};

class _CutDownLapseSheetState extends ConsumerState<CutDownLapseSheet> {
  CueChip? _cue;
  var _lostControl = false;

  /// Keeps what was chosen: the cue on today's latest tap, and a lost-
  /// control tag.
  void _keep() {
    final controller = ref.read(cutDownProvider.notifier);
    if (_cue case final cue?) controller.tagLatest(cues: {cue});
    if (_lostControl) controller.markLostControl();
  }

  void _close(String message) {
    _keep();
    final toast = ref.read(toastProvider.notifier);
    Navigator.of(context).pop();
    toast.show(message, bottom: ToastOffset.today);
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(currentDateProvider);
    final celebrating = ref.watch(cutDownProvider.select((r) => r.celebrations.contains(today)));
    return NouriSheet(
      title: lapseTitle,
      subtitle: lapseSubtitle,
      children: [
        const Eyebrow(cueChipsEyebrow),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final chip in _chipCues.keys)
              NouriChoiceChip(
                label: cueChipLabel(chip),
                selected: _cue == chip,
                onTap: () => setState(() => _cue = _cue == chip ? null : chip),
              ),
            if (widget.kind != CutDownKind.caffeine)
              NouriCheckChip(
                label: lostControlChip,
                checked: _lostControl,
                onTap: () => setState(() => _lostControl = !_lostControl),
              ),
          ],
        ),
        if (_lostControl) const NouriNote(text: lapseLostControlLine),
        Align(
          alignment: Alignment.centerLeft,
          child: NouriCheckChip(
            label: lapseCelebrationLabel,
            checked: celebrating,
            onTap: () => ref.read(cutDownProvider.notifier).toggleCelebration(),
          ),
        ),
        const Eyebrow(lapseNextEyebrow),
        NouriButton(label: lapseBackLabel, expand: true, onPressed: () => _close(lapseBackToast)),
        NouriButton(
          label: lapsePlanLabel,
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () {
            _keep();
            final router = GoRouter.of(context);
            final cue = _chipCues[_cue];
            Navigator.of(context).pop();
            router.push(Routes.habit(cue: cue)).ignore();
          },
        ),
        NouriButton(
          label: lapseNothingLabel,
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () => _close(lapseNothingToast),
        ),
      ],
    );
  }
}
