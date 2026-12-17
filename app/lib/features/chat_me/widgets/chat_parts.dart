// Pieces of the chat: the header, message bubbles, the logged-meal card and
// the composer's suggested message.
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// The chat's top bar: back, Nouri's avatar and name, and the "AI" badge
/// (0003: always clear it is an AI, not a person).
class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      // CSS `height: 64px` plus the 1 px bottom border (content-box), as a
      // minimum: with large text the header grows instead of its second
      // line running into the 112 bar (audit pre-pass A11Y-3, WCAG 1.4.4).
      constraints: const BoxConstraints(minHeight: 65),
      padding: const EdgeInsets.only(left: NouriSpace.x8, right: NouriSpace.gutter),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: NouriColors.lineRule)),
      ),
      child: Row(
        spacing: NouriSpace.x8,
        children: [
          NouriIconButton(icon: NouriIcons.back, semanticLabel: 'Back', onPressed: onBack),
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: NouriColors.paprika, shape: BoxShape.circle),
            child: ExcludeSemantics(
              child: Text(
                'N',
                style: NouriText.title.copyWith(fontStyle: FontStyle.italic, height: 1.45, color: NouriColors.surface),
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Nouri', style: NouriText.bodyStrong),
                  Text('AI assistant, not a person', style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
                ],
              ),
            ),
          ),
          Container(
            // CSS `height: 28px` plus the 1 px border above and below (a span is content-box).
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: NouriColors.ink),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'AI',
              style: NouriText.eyebrow.copyWith(fontWeight: FontWeight.w700, fontVariations: _bold),
            ),
          ),
        ],
      ),
    );
  }
}

const _bold = [FontVariation.weight(700)];

/// Who wrote a message.
enum Sender { nouri, you }

/// A message bubble: Nouri's on the left on paper, yours on the right in ink.
class ChatBubble extends StatelessWidget {
  const ChatBubble(this.text, {super.key, required this.from});

  final String text;
  final Sender from;

  @override
  Widget build(BuildContext context) {
    final mine = from == Sender.you;
    const big = Radius.circular(NouriRadius.card);
    const small = Radius.circular(6);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        // CSS `max-width: 300px` sizes the text box; padding and border add 34.
        constraints: mine ? null : const BoxConstraints(maxWidth: 334),
        padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12, horizontal: NouriSpace.x16),
        decoration: BoxDecoration(
          color: mine ? NouriColors.ink : NouriColors.surface,
          border: mine ? null : Border.all(color: NouriColors.lineCard),
          borderRadius: BorderRadius.only(
            topLeft: big,
            topRight: big,
            bottomLeft: mine ? big : small,
            bottomRight: mine ? small : big,
          ),
        ),
        child: Text(text, style: NouriText.body.copyWith(color: mine ? NouriColors.surface : NouriColors.ink)),
      ),
    );
  }
}

/// The meal Nouri logged, as a small card in the conversation.
class ChatMealCard extends StatelessWidget {
  const ChatMealCard({super.key, required this.picture, required this.name, required this.meta});

  final String picture;
  final String name;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 278, // CSS `width: 260px` plus padding and border
        padding: const EdgeInsets.all(NouriSpace.x8),
        decoration: BoxDecoration(
          color: NouriColors.surface,
          border: Border.all(color: NouriColors.lineCard),
          borderRadius: BorderRadius.circular(NouriRadius.medium),
        ),
        child: Row(
          spacing: NouriSpace.x12,
          children: [
            SizedBox.square(
              dimension: 56,
              child: Illustration.id(picture, borderRadius: BorderRadius.circular(NouriRadius.small)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: NouriText.bodyStrong),
                  Text(meta, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick replies under Nouri's question.
class ReplyChips extends StatelessWidget {
  const ReplyChips({super.key, required this.replies});

  /// Labels and what each one does.
  final List<(String, VoidCallback)> replies;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: NouriSpace.x8,
    runSpacing: NouriSpace.x8,
    children: [for (final (label, onTap) in replies) NouriReplyChip(label: label, onTap: onTap)],
  );
}

/// The composer's one suggested message: tap anywhere to send it.
class SuggestedMessage extends StatelessWidget {
  const SuggestedMessage({super.key, required this.text, required this.onSend});

  final String text;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NouriSize.buttonMedium,
      child: NouriTap(
        onTap: onSend,
        color: NouriColors.surface,
        border: const BorderSide(color: NouriColors.outline),
        borderRadius: BorderRadius.circular(NouriSize.buttonMedium / 2),
        child: Padding(
          padding: const EdgeInsets.only(left: NouriSpace.x16, right: NouriSpace.x8),
          child: Row(
            spacing: NouriSpace.x8,
            children: [
              Expanded(
                child: Text('Send: “$text”', maxLines: 1, overflow: TextOverflow.ellipsis, style: NouriText.body),
              ),
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: NouriColors.paprika, shape: BoxShape.circle),
                child: const NouriIcon(NouriIcons.arrowUp, size: 16, strokeWidth: 2.2, color: NouriColors.surface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
