import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../today_log/log_demo.dart';
import '../today_log/today_log_state.dart';
import '../today_log/water_copy.dart';
import '../today_log/water_state.dart';
import '../voice/dictation.dart';
import 'chat_state.dart';
import 'household_state.dart';
import 'widgets/chat_parts.dart';

/// Chat with Nouri, on tap paths only: short questions with tap answers and
/// suggested messages. Every number comes from the meal cards (0005).
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scroll = ScrollController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _scroll.dispose();
    _message.dispose();
    super.dispose();
  }

  /// Sends what was typed or dictated, then clears the field.
  void _send() {
    if (_message.text.trim().isEmpty) return;
    ref.read(chatProvider.notifier).sendTyped(_message.text);
    ref.read(dictationHintSeenProvider.notifier).seen();
    _message.clear();
  }

  /// Keeps the newest message in view after an answer.
  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(_scroll.position.maxScrollExtent, duration: NouriDurations.medium, curve: Curves.easeOut);
  });

  @override
  Widget build(BuildContext context) {
    ref.listen(chatProvider, (_, _) => _scrollToEnd());
    final chat = ref.watch(chatProvider);
    final controller = ref.read(chatProvider.notifier);
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: NouriInsets.top(context)),
          ChatHeader(onBack: () => context.canPop() ? context.pop() : context.go(Routes.today)),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, NouriSpace.x24),
              child: const _Conversation(),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              NouriSpace.gutter,
              NouriSpace.x8,
              NouriSpace.gutter,
              NouriInsets.bottom(context),
            ),
            decoration: const BoxDecoration(
              color: NouriColors.paperRaised,
              border: Border(top: BorderSide(color: NouriColors.lineRule)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NouriSpace.x4,
              children: [
                const DictationHint(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: NouriSpace.x8,
                  children: [
                    Expanded(
                      child: DictationField(
                        controller: _message,
                        hint: 'Tell Nouri what you ate…',
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    _SendButton(controller: _message, onSend: _send),
                  ],
                ),
                if (!chat.sentCoffee)
                  SuggestedMessage(text: ChatDemo.coffee, onSend: controller.sendCoffee)
                else if (!chat.sentWater)
                  SuggestedMessage(text: ChatDemo.water, onSend: controller.sendWater),
                const _RedFlagDemo(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The conversation so far, in the order the mockup shows it.
class _Conversation extends ConsumerWidget {
  const _Conversation();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(chatProvider);
    final controller = ref.read(chatProvider.notifier);
    final members = ref.watch(householdProvider);
    final repository = ref.watch(repositoryProvider);
    final tonight = ref.watch(tonightProvider);
    final dinner = tonight == null ? null : repository.dish(tonight.dishId);
    final waterMl = ref.watch(todayWaterProvider);
    final waterSize = ref.watch(waterLogProvider.select((log) => log.size));
    final fluid = ref.watch(fluidTargetProvider);
    final pot = formatDecimal(potPortions(members));
    final ownShare = formatDecimal(members.firstWhere((m) => m.role == MemberRole.owner).portions);
    final eater = members.where((m) => m.role == MemberRole.eaterCard).firstOrNull;
    final lunchDish = repository.dish(LogDemo.photoDishId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x12,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              'Nouri asks short questions. Every number comes from your meal cards, never from the AI.',
              textAlign: TextAlign.center,
              style: NouriText.caption.copyWith(color: NouriColors.textMuted),
            ),
          ),
        ),
        ChatBubble(
          'Your ${LogDemo.lunchTime} photo looks like ${_lower(lunchDish.name)}, a large bowl. '
          'I put it on lunch. One question: bread with the soup?',
          from: Sender.nouri,
        ),
        ChatMealCard(
          picture: lunchDish.picture,
          name: lunchDish.name,
          meta: 'Lunch · large bowl · ${LogDemo.lunchTime}',
        ),
        if (chat.bread case final bread?) ...[
          ChatBubble(bread.label, from: Sender.you),
          ChatBubble(
            bread == BreadAnswer.none
                ? 'No bread. Noted on your lunch card.'
                : 'Noted: ${bread.label} of bread with the ${_lower(lunchDish.name.split(' ').first)}.',
            from: Sender.nouri,
          ),
          ChatBubble(
            'Tonight is ${dinner == null ? 'still open' : _lower(dinner.name)}. Cooking for all ${_count(members.length)} of you?',
            from: Sender.nouri,
          ),
        ] else
          ReplyChips(
            replies: [for (final answer in BreadAnswer.values) (answer.label, () => controller.answerBread(answer))],
          ),
        if (chat.bread != null)
          if (chat.cookingFor case final cookingFor?) ...[
            ChatBubble(cookingFor == CookingFor.everyone ? 'Yes, for $pot' : 'Just me tonight', from: Sender.you),
            ChatBubble(
              cookingFor == CookingFor.everyone
                  ? 'Pot for $pot it is.${eater == null ? '' : ' I kept ${eater.name} at ${_share(eater.portions)}.'}'
                  : 'Then it is a pot for $ownShare: you eat tonight, the rest is lunch tomorrow.',
              from: Sender.nouri,
            ),
          ] else
            ReplyChips(
              replies: [
                ('Yes, for $pot', () => controller.answerCookingFor(CookingFor.everyone)),
                ('Just me tonight', () => controller.answerCookingFor(CookingFor.justMe)),
              ],
            ),
        if (chat.sentCoffee) ...[
          const ChatBubble(ChatDemo.coffee, from: Sender.you),
          const ChatBubble(
            'Added to today as a snack. The milk is from your fridge, so nothing changes on the list.',
            from: Sender.nouri,
          ),
        ],
        if (chat.sentWater) ...[
          const ChatBubble(ChatDemo.water, from: Sender.you),
          ChatBubble(chatWaterReply(fluid, waterMl, waterSize), from: Sender.nouri),
        ],
        for (final text in chat.typed) ...[
          ChatBubble(text, from: Sender.you),
          const ChatBubble(ChatDemo.typedReply, from: Sender.nouri),
        ],
      ],
    );
  }
}

/// The round paprika send button; dimmed while the field is empty.
class _SendButton extends StatelessWidget {
  const _SendButton({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) {
      final empty = value.text.trim().isEmpty;
      return Semantics(
        button: true,
        enabled: !empty,
        label: 'Send',
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: NouriSize.touch,
          child: NouriTap(
            onTap: empty ? null : onSend,
            color: empty ? NouriColors.outline : NouriColors.paprika,
            borderRadius: BorderRadius.circular(NouriSize.touch / 2),
            child: const Center(
              child: NouriIcon(NouriIcons.arrowUp, size: 20, strokeWidth: 2, color: NouriColors.surface),
            ),
          ),
        ),
      );
    },
  );
}

/// "Ciorbă de burtă" -> "ciorbă de burtă" inside a sentence.
String _lower(String name) => name.isEmpty ? name : name[0].toLowerCase() + name.substring(1);

/// A pot share in words: "half a portion", "one portion", "1,5 portions".
String _share(double portions) => switch (portions) {
  0.5 => 'half a portion',
  1 => 'one portion',
  _ => '${formatDecimal(portions)} portions',
};

/// "all three of you"; digits beyond ten.
String _count(int n) =>
    const ['no', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten'].elementAtOrNull(n) ??
    '$n';

/// Opens the emergency screen, to show how a red-flag message is handled
/// (0003 level 3).
class _RedFlagDemo extends StatelessWidget {
  const _RedFlagDemo();

  @override
  Widget build(BuildContext context) {
    final style = NouriText.captionStrong.copyWith(
      color: NouriColors.paprikaText,
      decoration: TextDecoration.underline,
      decorationColor: NouriColors.paprikaText,
    );
    return SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: () => context.push(Routes.emergency),
        child: Center(child: Text('Demo: send a red-flag message', style: style)),
      ),
    );
  }
}
