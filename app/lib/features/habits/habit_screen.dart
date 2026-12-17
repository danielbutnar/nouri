// "One small step": the plan builder for the current habit (audit X1).
// It starts from the person's own goal and reason (setup), offers cue and
// action ideas, and checks the plan says what to do rather than what to
// avoid (research/behaviour/03 S1: replacement plans; the check is the
// engine's avoidanceIn). The person can still save their own words: the
// note advises, it does not block (05 S1, autonomy support). Stopping the
// plan also removes its cue reminder (phase 8; H "Reminders").
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../cut_down/cut_down_copy.dart';
import '../cut_down/cut_down_state.dart';
import '../onboarding/profile_state.dart';
import '../onboarding/setup_copy.dart';
import '../reminders/reminders_state.dart';
import '../today_log/widgets/add_parts.dart';
import 'habit_state.dart';

class HabitScreen extends ConsumerStatefulWidget {
  const HabitScreen({super.key, this.cue});

  /// A cue to start from ("When I'm tired"), from the lapse flow.
  final String? cue;

  @override
  ConsumerState<HabitScreen> createState() => _HabitScreenState();
}

class _HabitScreenState extends ConsumerState<HabitScreen> {
  late final TextEditingController _cue;
  late final TextEditingController _action;

  @override
  void initState() {
    super.initState();
    final habit = ref.read(habitProvider);
    _cue = TextEditingController(text: widget.cue ?? habit?.cue ?? '');
    _action = TextEditingController(text: widget.cue == null ? habit?.action ?? '' : '');
  }

  @override
  void dispose() {
    _cue.dispose();
    _action.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go(Routes.today);

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final habit = ref.watch(habitProvider);
    // A goal the gates switch off (a stored weight-loss goal under any 0003
    // deficit block) is not named back, as on "Your answers".
    final goals = [for (final g in ref.watch(gatesProvider).allowedGoals(profile.goals)) goalLabels[g]!];
    final whys = [for (final w in profile.whys) whyLabels[w]!];
    return NouriBackPage(
      eyebrow: 'One small step',
      title: habit == null ? 'Make a plan' : 'Your plan',
      onBack: _back,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
          child: Text(
            'Pick a moment that already happens every day, and one small thing to do then. '
            'Habits usually take about two months, sometimes more. Missing a day doesn\'t reset anything.',
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
        ),
        if (goals.isNotEmpty || whys.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(
              leading: const NouriIcon(NouriIcons.heart, strokeWidth: 1.8, color: NouriColors.olive),
              text: [
                if (goals.isNotEmpty) 'You want: ${goals.join(', ').toLowerCase()}.',
                if (whys.isNotEmpty) 'For: ${whys.join(', ').toLowerCase()}.',
              ].join(' '),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
          child: ListenableBuilder(
            listenable: Listenable.merge([_cue, _action]),
            builder: (context, _) {
              final avoid = avoidanceIn('${_cue.text} ${_action.text}');
              final ready = _cue.text.trim().isNotEmpty && _action.text.trim().isNotEmpty;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: NouriSpace.x12,
                children: [
                  TypedInput(controller: _cue, label: 'When I…'),
                  _Ideas(ideas: cueIdeas, onPick: (idea) => _cue.text = idea),
                  const SizedBox(height: NouriSpace.x4),
                  TypedInput(controller: _action, label: 'I will…'),
                  _Ideas(ideas: actionIdeas, onPick: (idea) => _action.text = idea),
                  if (avoid.isNotEmpty)
                    const NouriNote(
                      leading: NouriIcon(NouriIcons.info, strokeWidth: 1.8, color: NouriColors.textSecondary),
                      text: 'Plans that say what you will do work better. What could you have or do instead?',
                    ),
                  if (ready)
                    Text(
                      'When I ${_cue.text.trim()}, I will ${_action.text.trim()}.',
                      style: NouriText.quote.copyWith(color: NouriColors.textSecondary),
                    ),
                  const SizedBox(height: NouriSpace.x8),
                  NouriButton(
                    label: 'Save the plan',
                    expand: true,
                    onPressed: ready
                        ? () {
                            ref.read(habitProvider.notifier).save(cue: _cue.text, action: _action.text);
                            _back();
                            ref
                                .read(toastProvider.notifier)
                                .show('Saved. It shows on Today; tick it when it happens.', bottom: ToastOffset.today);
                          }
                        : null,
                  ),
                  if (habit != null && (ref.watch(shownCutDownGoalProvider)?.planIsGoal ?? false))
                    Center(
                      child: SizedBox(
                        height: NouriSize.touch,
                        child: NouriTap(
                          onTap: () => context.push(Routes.cutDown),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              habitLinkLabel,
                              style: NouriText.label.copyWith(color: NouriColors.paprikaText),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (habit != null)
                    NouriButton(
                      label: 'Stop this plan',
                      variant: NouriButtonVariant.secondary,
                      expand: true,
                      onPressed: () {
                        ref.read(habitProvider.notifier).remove();
                        // The cue reminder is for this plan: it goes with it.
                        ref.read(reminderRecordProvider.notifier).setCue(null);
                        _back();
                        ref
                            .read(toastProvider.notifier)
                            .show('Plan stopped. Make a new one any time.', bottom: ToastOffset.today);
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Ideas extends StatelessWidget {
  const _Ideas({required this.ideas, required this.onPick});

  final List<String> ideas;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: NouriSpace.x8,
    runSpacing: NouriSpace.x8,
    children: [for (final idea in ideas) NouriChoiceChip(label: idea, selected: false, onTap: () => onPick(idea))],
  );
}
