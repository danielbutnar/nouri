import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import 'household_state.dart';
import 'safety_state.dart';
import 'widgets/sheets.dart';

/// After "I'm safe now": a calm follow-up. No reminders today, an offer to
/// tell someone (the household's other adult in the demo build), and a
/// record kept for the doctor.
class SafeScreen extends ConsumerWidget {
  const SafeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          NouriSpace.gutter,
          NouriInsets.top(context) + NouriSpace.x32,
          NouriSpace.gutter,
          NouriInsets.bottom(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NouriSpace.x16,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: NouriColors.oliveTint, shape: BoxShape.circle),
                child: const NouriIcon(NouriIcons.heart, size: 26, color: NouriColors.oliveDeep),
              ),
            ),
            Semantics(
              header: true,
              child: Text("Glad you're safe.", style: NouriText.display.copyWith(letterSpacing: 0)),
            ),
            Text(
              "If it comes back, call 112 straight away. It's worth telling your doctor this week, even if it has passed.",
              style: NouriText.body.copyWith(color: NouriColors.textSecondary),
            ),
            const _FollowUpCard(),
            const Spacer(),
            NouriButton(label: 'Back to Today', expand: true, onPressed: () => context.go(Routes.today)),
          ],
        ),
      ),
    );
  }
}

class _FollowUpCard extends ConsumerWidget {
  const _FollowUpCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adult = ref.watch(householdAdultProvider);
    final told = ref.watch(toldHouseholdProvider);
    return NouriCard(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FollowUpRow(
            icon: NouriIcons.clock,
            padding: NouriSpace.x16,
            child: Text('No reminders until tomorrow. Nothing to log today.'),
          ),
          const CardDivider(),
          _FollowUpRow(
            icon: NouriIcons.person,
            padding: NouriSpace.x12,
            child: told
                ? ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: NouriSize.touch),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        adult == null
                            ? 'Your note is ready for you to send. Nouri sends nothing itself.'
                            : 'Your note to ${adult.name} is ready for you to send. Nouri sends nothing itself.',
                        style: const TextStyle(color: NouriColors.oliveDeep),
                      ),
                    ),
                  )
                : Row(
                    spacing: NouriSpace.x12,
                    children: [
                      Expanded(child: Text(adult == null ? 'Let someone you trust know?' : 'Let ${adult.name} know?')),
                      NouriButton(
                        label: adult == null ? 'Tell someone' : 'Tell ${adult.name}',
                        variant: NouriButtonVariant.dark,
                        size: NouriButtonSize.small,
                        onPressed: () => showNouriSheet(context, _TellSheet(name: adult?.name)),
                      ),
                    ],
                  ),
          ),
          const CardDivider(),
          const _FollowUpRow(
            icon: NouriIcons.document,
            padding: NouriSpace.x16,
            child: Text('What happened and the time are kept on this phone, so you can show your doctor.'),
          ),
        ],
      ),
    );
  }
}

/// The note, shown in full, for the person to send themselves: in their
/// message or email app, or copied (audit S2). Nouri has no channel to
/// anyone and never claims to have sent anything; if the phone cannot open
/// the app, nothing is marked as done.
class _TellSheet extends ConsumerWidget {
  const _TellSheet({required this.name});

  /// Who the note is for, when the household has another adult (demo
  /// build); null: whoever the person chooses.
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final note = householdNote();
    final safety = ref.read(safetyProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    final dial = ref.read(dialerProvider);
    final navigator = Navigator.of(context);
    void done() {
      safety.tellHousehold();
      navigator.pop();
    }

    Future<void> open(Uri link) async {
      final opened = await dial(link).catchError((Object _) => false);
      if (opened) {
        done();
      } else {
        toast.show("Your phone couldn't open it. Copy the note instead.", bottom: ToastOffset.page);
      }
    }

    return NouriSheet(
      title: name == null ? 'A note to send' : 'A note for $name',
      subtitle: name == null
          ? 'Send it to someone you trust, yourself. Nouri shares nothing.'
          : 'You send it yourself. Nouri shares nothing.',
      children: [
        NouriNote(text: '„$note”'),
        NouriButton(label: 'Open my messages', expand: true, onPressed: () => open(smsLink(note))),
        NouriButton(
          label: 'Open my email',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () => open(mailLink(note)),
        ),
        NouriButton(
          label: 'Copy the note',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () async {
            // A browser can refuse the clipboard: then nothing is marked as
            // done, and the person is told (audit S2).
            try {
              await Clipboard.setData(ClipboardData(text: note));
            } on Object {
              toast.show("Your phone couldn't copy it. Open your messages instead.", bottom: ToastOffset.page);
              return;
            }
            done();
            toast.show('Copied. Paste it in a message to ${name ?? 'them'}.', bottom: ToastOffset.page);
          },
        ),
      ],
    );
  }
}

/// An olive icon beside 15 px text.
class _FollowUpRow extends StatelessWidget {
  const _FollowUpRow({required this.icon, required this.padding, required this.child});

  final NouriIconData icon;

  /// Top and bottom padding (16, or 12 around a 44 px button).
  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: padding),
      child: Row(
        spacing: NouriSpace.x12,
        children: [
          NouriIcon(icon, size: 22, strokeWidth: 1.8, color: NouriColors.olive),
          Expanded(
            child: DefaultTextStyle.merge(style: NouriText.body, child: child),
          ),
        ],
      ),
    );
  }
}
