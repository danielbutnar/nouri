// Me › AI helper: what the helper does, what is sent and where, the
// separate consent (0003 part 6; 0005 item 3), and the helper's address and
// family code. Anthropic's terms ask that people are told they talk to an
// AI and not to rely on its words without checking
// (research/engine-hosting/05-anthropic-terms.md), so both are said here and
// in the chat.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/widgets/settings_rows.dart';
import '../today_log/widgets/add_parts.dart';
import 'ai_settings.dart';

abstract final class AiHelperCopy {
  static const what =
      'The AI helper reads what you type or say in the chat, so Nouri can understand messy messages like '
      '"ciorbă la prânz, două felii de pâine". It proposes what it understood; nothing is saved until you '
      'confirm. Calories and portion sizes still come from Nouri\'s own rules, never from the AI.';
  static const sent =
      'Sent: only the words of each message, the time of day, and for replies the facts Nouri gives it. '
      'Not your name, profile, medicines or history.';
  static const where =
      'Where: through Nouri\'s own small server to Anthropic, the company that makes the Claude models. '
      'Anthropic processes it outside the EU (there is no EU-only option), under EU standard contractual '
      'clauses. It does not train its models on it and deletes it within 30 days. Messages its safety '
      'checks flag can be kept for up to 2 years.';
  static const health =
      'What you type can be health information (how you feel, what you eat). That is why this has its own '
      'switch, off until you turn it on, and you can turn it off at any time. Nouri checks every message for '
      'signs you need help on your phone first, before anything is sent, with or without the helper.';
  static const accuracy =
      'The helper is an AI, not a person, and it can misunderstand. Check what it proposes before you confirm.';
  static const without =
      'With the helper off, Nouri reads messages on your phone with a simpler reader and answers with fixed words.';
  static const adultsOnly =
      'The AI helper is for adults (18 and over), so it is not offered here. The chat still works on your phone.';
  static const ageUnknown = 'The AI helper is for adults. Add your date of birth in your answers to see it.';
}

class AiHelperScreen extends ConsumerStatefulWidget {
  const AiHelperScreen({super.key});

  @override
  ConsumerState<AiHelperScreen> createState() => _AiHelperScreenState();
}

class _AiHelperScreenState extends ConsumerState<AiHelperScreen> {
  late final _endpoint = TextEditingController(text: ref.read(aiSettingsProvider).endpoint);
  late final _code = TextEditingController(text: ref.read(aiSettingsProvider).familyCode);

  @override
  void dispose() {
    _endpoint.dispose();
    _code.dispose();
    super.dispose();
  }

  void _save() {
    ref.read(aiSettingsProvider.notifier).connect(endpoint: _endpoint.text, familyCode: _code.text);
    final ok = ref.read(aiSettingsProvider).configured;
    ref
        .read(toastProvider.notifier)
        .show(ok ? 'Helper address saved' : 'Check the address (https://…) and the code', bottom: ToastOffset.page);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(aiSettingsProvider);
    final offered = ref.watch(aiOfferedProvider);
    final controller = ref.read(aiSettingsProvider.notifier);
    final explain = NouriText.body.copyWith(color: NouriColors.textSecondary);
    return NouriBackPage(
      eyebrow: 'Me',
      title: 'AI helper',
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.me),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x12,
            children: [
              Text(AiHelperCopy.what, style: explain),
              Text(AiHelperCopy.accuracy, style: explain),
            ],
          ),
        ),
        if (!offered)
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: Text(
              ref.watch(aiAgeKnownProvider) ? AiHelperCopy.adultsOnly : AiHelperCopy.ageUnknown,
              style: NouriText.bodyStrong,
            ),
          )
        else ...[
          const GroupLabel('What is sent, and where'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NouriSpace.x12,
              children: [
                Text(AiHelperCopy.sent, style: explain),
                Text(AiHelperCopy.where, style: explain),
                Text(AiHelperCopy.health, style: explain),
              ],
            ),
          ),
          const GroupLabel('Your consent'),
          SettingsCard(
            rows: [
              SettingsSwitchRow(
                title: 'Send my messages to the AI helper',
                subtitle: settings.consented ? 'On. Turn off to stop at once.' : 'Off. ${AiHelperCopy.without}',
                value: settings.consented,
                onTap: settings.consented ? controller.withdraw : controller.consent,
              ),
            ],
          ),
          const GroupLabel('Helper address'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NouriSpace.x12,
              children: [
                TypedInput(controller: _endpoint, label: 'Address (from server/README.md)'),
                TypedInput(controller: _code, label: 'Family code'),
                NouriButton(label: 'Save', variant: NouriButtonVariant.secondary, expand: true, onPressed: _save),
                Text(
                  settings.configured
                      ? (settings.consented
                            ? 'Ready: messages go to the helper.'
                            : 'Set up. Turn on consent to use it.')
                      : 'Not set up yet.',
                  style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: NouriSpace.x32),
      ],
    );
  }
}
