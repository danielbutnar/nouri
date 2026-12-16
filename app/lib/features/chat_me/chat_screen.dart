import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_mode.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../today_log/log_demo.dart';
import '../today_log/today_log_state.dart';
import '../today_log/water_copy.dart';
import '../today_log/water_state.dart';
import '../voice/dictation.dart';
import '../today_log/widgets/day_parts.dart';
import '../ai/typed_chat_state.dart';
import '../ai/typed_chat_view.dart';
import 'chat_state.dart';
import 'emergency_screen.dart';
import 'safety_state.dart';
import 'widgets/sheets.dart';
import 'household_state.dart';
import 'widgets/chat_parts.dart';

/// Chat with Nouri, on tap paths only: short questions with tap answers and
/// suggested messages. Every number comes from the meal cards (0005).
///
/// The family build has no typing box and none of mockup A's demo
/// conversation: typed words are not checked for red flags yet (0003 part 2,
/// 0005 release gate; TASK.md), so the chat keeps fixed, safe content, the
/// "Call 112" line and says plainly that typing comes later. The demo build
/// (`NOURI_DEMO`) keeps the typed chat and the red-flag demo link.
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
    if (_message.text.trim().isEmpty || ref.read(typedChatProvider).busy) return;
    ref.read(typedChatProvider.notifier).send(_message.text);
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
    ref.listen(typedChatProvider, (_, _) => _scrollToEnd());
    // A level-3 red flag holds the emergency screen (0003 part 2): open it.
    ref.listen(emergencyHoldProvider, (was, holds) {
      if (holds && was != true) context.push(Routes.emergency);
    });
    final chat = ref.watch(chatProvider);
    final controller = ref.read(chatProvider.notifier);
    final typing = ref.watch(chatTypingProvider);
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: NouriInsets.top(context)),
          ChatHeader(onBack: () => context.canPop() ? context.pop() : context.go(Routes.today)),
          const _HelpLine(),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, NouriSpace.x24),
              child: !typing
                  ? const _FixedConversation()
                  : ref.watch(demoContentProvider)
                  ? const _Conversation()
                  : const _FamilyConversation(),
            ),
          ),
          if (!typing)
            const _TypingLater()
          else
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
                  if (ref.watch(demoContentProvider))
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

/// The family chat: fixed, safe content only. Nouri says what it can do
/// now and that typing comes later; the lapse flow stays one tap away.
class _FixedConversation extends StatelessWidget {
  const _FixedConversation();

  @override
  Widget build(BuildContext context) => Column(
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
      const ChatBubble(ChatCopy.typingLater, from: Sender.nouri),
      const ChatBubble(ChatCopy.meanwhile, from: Sender.nouri),
      // The lapse flow, started by the person (audit X3; gaps S2).
      ReplyChips(replies: [('More than planned?', () => showNouriSheet(context, const LapseSheet()))]),
    ],
  );
}

/// The family chat with typing (phase 4): what Nouri can do, then the
/// typed conversation. Every message is checked for red flags on the phone
/// first (0003 part 2; 0005 release gate, docs/safety/red-flags.md).
class _FamilyConversation extends StatelessWidget {
  const _FamilyConversation();

  @override
  Widget build(BuildContext context) => Column(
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
      const ChatBubble(ChatCopy.typingNow, from: Sender.nouri),
      const TypedChatTurns(),
      // The lapse flow, started by the person (audit X3; gaps S2).
      ReplyChips(replies: [('More than planned?', () => showNouriSheet(context, const LapseSheet()))]),
    ],
  );
}

/// In the family build, where the typing box would be: a plain line that typing
/// comes later, and the way to log food now.
class _TypingLater extends StatelessWidget {
  const _TypingLater();

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      NouriSpace.gutter,
      NouriSpace.x12,
      NouriSpace.gutter,
      NouriInsets.bottom(context) + NouriSpace.x12,
    ),
    decoration: const BoxDecoration(
      color: NouriColors.paperRaised,
      border: Border(top: BorderSide(color: NouriColors.lineRule)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Text(
          ChatCopy.typingFooter,
          textAlign: TextAlign.center,
          style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
        ),
        NouriButton(
          label: 'Add a meal on Today',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () => context.go(Routes.add(Routes.today)),
        ),
      ],
    ),
  );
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
    final onLunch = ref.watch(todayProvider.select((d) => d.lunch != null));
    // Bread only once the lunch is on Today; the dinner question after it,
    // or straight after "something else" / "not a meal".
    final askBread = chat.lunch == LunchAnswer.yes || (onLunch && chat.lunch == null);
    final cookingAsked = askBread ? chat.bread != null : chat.lunch != null;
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
        // Propose, then confirm (0011 point 6): nothing goes on Today
        // before "Yes". A lunch already on Today was confirmed there.
        ChatBubble(
          onLunch && chat.lunch == null
              ? 'Your ${LogDemo.lunchTime} photo is on lunch: ${_lower(lunchDish.name)}. '
                    'One question: bread with the soup?'
              : 'Your ${LogDemo.lunchTime} photo looks like ${_lower(lunchDish.name)}, a large bowl. Put it on lunch?',
          from: Sender.nouri,
        ),
        ChatMealCard(
          picture: lunchDish.picture,
          name: lunchDish.name,
          meta: 'Lunch · large bowl · ${LogDemo.lunchTime}',
        ),
        if (chat.lunch case final lunch?) ...[
          ChatBubble(_lunchLabels[lunch]!, from: Sender.you),
          ChatBubble(switch (lunch) {
            LunchAnswer.yes => 'On lunch. One question: bread with the soup?',
            LunchAnswer.somethingElse => 'Fine, it stays off your card. Add what it was from Today whenever you like.',
            LunchAnswer.notAMeal => 'Got it. It stays off your card.',
          }, from: Sender.nouri),
        ] else if (!onLunch)
          ReplyChips(
            replies: [
              for (final answer in LunchAnswer.values) (_lunchLabels[answer]!, () => controller.answerLunch(answer)),
            ],
          ),
        if (askBread)
          if (chat.bread case final bread?) ...[
            ChatBubble(bread.label, from: Sender.you),
            ChatBubble(
              bread == BreadAnswer.none
                  ? 'No bread. Noted on your lunch card.'
                  : 'Noted: ${bread.label} of bread with the ${_lower(lunchDish.name.split(' ').first)}.',
              from: Sender.nouri,
            ),
          ] else
            ReplyChips(
              replies: [for (final answer in BreadAnswer.values) (answer.label, () => controller.answerBread(answer))],
            ),
        if (cookingAsked)
          ChatBubble(
            'Tonight is ${dinner == null ? 'still open' : _lower(dinner.name)}. Cooking for all ${_count(members.length)} of you?',
            from: Sender.nouri,
          ),
        if (cookingAsked)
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
        // Typed and dictated messages: red flags first, then reading (phase 4).
        const TypedChatTurns(),
        // The lapse flow, started by the person (audit X3; gaps S2).
        ReplyChips(replies: [('More than planned?', () => showNouriSheet(context, const LapseSheet()))]),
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

const _lunchLabels = {
  LunchAnswer.yes: 'Yes',
  LunchAnswer.somethingElse: 'It was something else',
  LunchAnswer.notAMeal: 'Not a meal',
};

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

/// A fixed, quiet line under the header (audit C2; 0003 part 2.2: only
/// 112 until the helplines are checked). Always there, one tap to call.
class _HelpLine extends ConsumerWidget {
  const _HelpLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: NouriColors.lineRule)),
    ),
    child: SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: () => ref.read(dialerProvider)(EmergencyScreen.emergencyCall),
        semanticLabel: 'Need help now? Call 112',
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: NouriSpace.x8,
          children: [
            const NouriIcon(NouriIcons.phone, size: 16, strokeWidth: 1.8, color: NouriColors.textSecondary),
            Text('Need help now? Call 112', style: NouriText.captionStrong.copyWith(color: NouriColors.textSecondary)),
          ],
        ),
      ),
    ),
  );
}

/// Opens the emergency screen, to show how a red-flag message is handled
/// (0003 level 3). Only in the demo build, with the typed chat
/// (`--dart-define=NOURI_DEMO=true`, the local web walk). Never in the
/// build the family uses: level 3 is fixed rules, never a button (0003
/// part 2; audit C2).
class _RedFlagDemo extends ConsumerWidget {
  const _RedFlagDemo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(demoContentProvider)) return const SizedBox.shrink();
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
