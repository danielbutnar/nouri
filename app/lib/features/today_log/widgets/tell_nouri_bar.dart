import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// The floating "Tell Nouri what you ate…" bar that opens the chat. Where
/// the chat has no typing box (the family build, until red flags in free
/// text are checked: 0003 part 2, 0005), it says so and shows no microphone.
class TellNouriBar extends StatelessWidget {
  const TellNouriBar({super.key, required this.onTap, this.typing = true});

  final VoidCallback onTap;

  /// Whether the chat takes typed or dictated words.
  final bool typing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NouriSize.buttonLarge,
      child: NouriTap(
        onTap: onTap,
        color: NouriColors.ink,
        shadows: NouriShadows.tellBar,
        borderRadius: BorderRadius.circular(NouriSize.buttonLarge / 2),
        child: Padding(
          padding: const EdgeInsets.only(left: NouriSpace.x20, right: NouriSpace.x6),
          child: Row(
            spacing: NouriSpace.x12,
            children: [
              Expanded(
                child: Text(
                  typing ? 'Tell Nouri what you ate…' : 'Tell Nouri · typing comes later',
                  style: NouriText.body.copyWith(color: NouriColors.onInk),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: NouriColors.paprika, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: NouriIcon(
                  typing ? NouriIcons.mic : NouriIcons.chevronRight,
                  size: 18,
                  color: NouriColors.surface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown on Today after the emergency screen: no prompts for the rest of
/// the day, and no Undo (a stray tap must not bring prompts back after a
/// 112 stop; audit pre-pass round 2). After a part 2.1 emergency
/// ([safetyPause], 0003 part 2.1) the pause has no end date and only the
/// person ends it, so the notice says where, by the row names shown on Me.
class PausedNotice extends StatelessWidget {
  const PausedNotice({super.key, this.safetyPause = false});

  /// Whether the 0003 part 2.1 pause of reminders, welcome-back messages and
  /// goals is on.
  final bool safetyPause;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16, vertical: NouriSpace.x12),
      decoration: BoxDecoration(color: NouriColors.oliveTint, borderRadius: BorderRadius.circular(NouriRadius.medium)),
      child: Text(
        safetyPause
            ? 'Reminders, welcome-back messages and goals are paused after what you told Nouri. Turn them back on '
                  "in Me › Reminder times and pauses › “I'm OK now”."
            : 'Prompts paused until tomorrow. Nouri stays quiet, nothing is lost.',
        style: NouriText.caption.copyWith(height: 1.4, color: NouriColors.oliveDeep),
      ),
    );
  }
}
