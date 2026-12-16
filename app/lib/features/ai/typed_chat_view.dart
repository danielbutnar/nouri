// The typed chat's turns: the person's messages, Nouri's replies (an "AI"
// mark on words the helper wrote), proposals to confirm, the engine's tap
// questions and red-flag notices. Level 3 never shows here: it is the
// emergency screen (0003 part 2).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../chat_me/chat_state.dart';
import '../chat_me/emergency_screen.dart';
import '../chat_me/safety_state.dart';
import '../chat_me/widgets/chat_parts.dart';
import 'ai_settings.dart';
import 'typed_chat_state.dart';

/// The line at the start of the typed chat. With the helper on it says an
/// AI reads the messages and can be wrong (Anthropic's terms: disclose at
/// the start of each chat; research/engine-hosting/05-anthropic-terms.md).
class TypedChatIntro extends ConsumerWidget {
  const TypedChatIntro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Text(
        ref.watch(aiActiveProvider) ? ChatCopy.helperOnHeader : ChatCopy.helperOffHeader,
        textAlign: TextAlign.center,
        style: NouriText.caption.copyWith(color: NouriColors.textMuted),
      ),
    ),
  );
}

class TypedChatTurns extends ConsumerWidget {
  const TypedChatTurns({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(typedChatProvider);
    final controller = ref.read(typedChatProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x12,
      children: [
        for (final (index, turn) in chat.turns.indexed)
          switch (turn.kind) {
            TurnKind.you => ChatBubble(turn.text, from: Sender.you),
            TurnKind.nouri =>
              turn.fromHelper ? _HelperBubble(turn.text, lang: turn.lang) : ChatBubble(turn.text, from: Sender.nouri),
            TurnKind.proposal when turn.fromHelper => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NouriSpace.x4,
              children: [
                _ProposalCard(
                  turn: turn,
                  onRemove: (item) => controller.removeItem(index, item),
                  onAdd: () => controller.confirm(index),
                  onDismiss: () => controller.dismiss(index),
                ),
                _AiMark(read: true, lang: turn.lang),
              ],
            ),
            TurnKind.proposal => _ProposalCard(
              turn: turn,
              onRemove: (item) => controller.removeItem(index, item),
              onAdd: () => controller.confirm(index),
              onDismiss: () => controller.dismiss(index),
            ),
            TurnKind.followUp => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NouriSpace.x8,
              children: [
                ChatBubble(turn.text, from: Sender.nouri),
                if (turn.answer == null)
                  ReplyChips(
                    replies: [
                      (turn.lang == 'ro' ? 'Da, acum' : 'Yes, now', () => controller.answerFollowUp(index, true)),
                      (turn.lang == 'ro' ? 'Nu' : 'No', () => controller.answerFollowUp(index, false)),
                    ],
                  ),
              ],
            ),
            TurnKind.notice => _NoticeCard(turn: turn),
          },
        if (chat.busy)
          Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              liveRegion: true,
              child: Text('Nouri is reading…', style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
            ),
          ),
      ],
    );
  }
}

/// A reply the AI helper wrote (it passed the output filter): marked as AI
/// (Anthropic's disclosure rule; 0003).
class _HelperBubble extends StatelessWidget {
  const _HelperBubble(this.text, {required this.lang});

  final String text;
  final String lang;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: NouriSpace.x4,
    children: [
      ChatBubble(text, from: Sender.nouri),
      _AiMark(read: false, lang: lang),
    ],
  );
}

/// The AI mark under helper words, or under a proposal the helper read
/// (its names and counts come from the model; check before "Add").
class _AiMark extends StatelessWidget {
  const _AiMark({required this.read, required this.lang});

  final bool read;
  final String lang;

  static String text({required bool read, required String lang}) => switch ((read, lang == 'ro')) {
    (false, true) => 'Scris de AI · poate greși',
    (false, false) => 'Written by AI · it can be wrong',
    (true, true) => 'Citit de AI · verifică înainte să adaugi',
    (true, false) => 'Read by AI · check it before you add',
  };

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: NouriSpace.x8),
    child: Text(
      text(read: read, lang: lang),
      style: NouriText.caption.copyWith(color: NouriColors.textMuted),
    ),
  );
}

/// "Here's what I understood": each item can be removed; nothing is logged
/// before "Add" (0011 point 6; research/behaviour/02 S5).
class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.turn, required this.onRemove, required this.onAdd, required this.onDismiss});

  final ChatTurn turn;
  final ValueChanged<int> onRemove;
  final VoidCallback onAdd;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final ro = turn.lang == 'ro';
    final open = turn.status == ProposalStatus.open;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 334),
        padding: const EdgeInsets.all(NouriSpace.x12),
        decoration: BoxDecoration(
          color: NouriColors.surface,
          border: Border.all(color: NouriColors.lineCard),
          borderRadius: BorderRadius.circular(NouriRadius.medium),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NouriSpace.x8,
          children: [
            Text(turn.text, style: NouriText.body),
            for (final (i, item) in turn.items.indexed)
              Row(
                spacing: NouriSpace.x12,
                children: [
                  SizedBox.square(
                    dimension: 40,
                    child: Illustration.id(item.picture, borderRadius: BorderRadius.circular(NouriRadius.small)),
                  ),
                  Expanded(child: Text(item.label, style: NouriText.bodyStrong)),
                  if (open)
                    NouriIconButton(
                      icon: NouriIcons.close,
                      semanticLabel: ro ? 'Scoate ${item.name}' : 'Remove ${item.name}',
                      onPressed: () => onRemove(i),
                    ),
                ],
              ),
            if (open)
              Row(
                spacing: NouriSpace.x8,
                children: [
                  Expanded(
                    child: NouriButton(label: ro ? 'Adaugă' : 'Add', expand: true, onPressed: onAdd),
                  ),
                  Expanded(
                    child: NouriButton(
                      label: ro ? 'Nu asta' : 'Not this',
                      variant: NouriButtonVariant.secondary,
                      expand: true,
                      onPressed: onDismiss,
                    ),
                  ),
                ],
              )
            else
              Text(
                turn.status == ProposalStatus.added
                    ? (ro ? 'Adăugat pe Azi' : 'Added to Today')
                    : (ro ? 'Neadăugat' : 'Not added'),
                style: NouriText.caption.copyWith(color: NouriColors.textMuted),
              ),
          ],
        ),
      ),
    );
  }
}

/// A red-flag notice (level 2 "see a doctor soon" or level 1 "ask your
/// doctor") or a kind check-in. Fixed words from the engine's rules; the
/// 112 line stays one tap away.
class _NoticeCard extends ConsumerWidget {
  const _NoticeCard({required this.turn});

  final ChatTurn turn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ro = turn.lang == 'ro';
    final eyebrow = switch (turn.level) {
      2 => ro ? 'MERGI LA MEDIC CURÂND' : 'SEE A DOCTOR SOON',
      1 => ro ? 'ÎNTREABĂ-ȚI MEDICUL' : 'ASK YOUR DOCTOR',
      _ => ro ? 'O ÎNTREBARE BLÂNDĂ' : 'A GENTLE CHECK-IN',
    };
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(NouriSpace.x16),
        decoration: BoxDecoration(
          color: NouriColors.surface,
          border: Border.all(color: turn.level >= 2 ? NouriColors.paprika : NouriColors.lineCard),
          borderRadius: BorderRadius.circular(NouriRadius.medium),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NouriSpace.x8,
          children: [
            Text(eyebrow, style: NouriText.eyebrow.copyWith(color: NouriColors.paprikaText)),
            Text(turn.text, style: NouriText.body),
            if (turn.level >= 2)
              NouriButton(
                label: ro ? 'Dacă se agravează, sună la 112' : 'If it gets worse, call 112',
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: () => ref.read(dialerProvider)(EmergencyScreen.emergencyCall),
              ),
          ],
        ),
      ),
    );
  }
}
