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

/// Shown while prompts are paused for the day, with Undo.
class PausedNotice extends StatelessWidget {
  const PausedNotice({super.key, required this.onUndo});

  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(NouriSpace.x16, NouriSpace.x8, NouriSpace.x8, NouriSpace.x8),
      decoration: BoxDecoration(color: NouriColors.oliveTint, borderRadius: BorderRadius.circular(NouriRadius.medium)),
      child: Row(
        spacing: NouriSpace.x12,
        children: [
          Expanded(
            child: Text(
              'Prompts paused until tomorrow. Nouri stays quiet, nothing is lost.',
              style: NouriText.caption.copyWith(height: 1.4, color: NouriColors.oliveDeep),
            ),
          ),
          SizedBox(
            height: NouriSize.touch,
            child: NouriTap(
              onTap: onUndo,
              color: NouriColors.surface,
              borderRadius: BorderRadius.circular(NouriRadius.small),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
                child: Center(
                  widthFactor: 1,
                  child: Text('Undo', style: NouriText.label.copyWith(color: NouriColors.oliveDeep)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
