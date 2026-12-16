// Me › Account: sign in with Google or with email and password (0009,
// 0014). Without a backend, each button opens a sheet that says so plainly,
// lets the person carry on with Nouri on this phone, and can note that they
// would like sign-in when it arrives.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../design/design.dart';
import '../chat_me/widgets/settings_rows.dart';
import '../chat_me/widgets/sheets.dart';
import 'account_state.dart';

String methodName(SignInMethod method) => switch (method) {
  SignInMethod.google => 'Google',
  SignInMethod.email => 'email and password',
};

class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  Future<void> _signIn(BuildContext context, WidgetRef ref, SignInMethod method) async {
    final auth = ref.read(authRepositoryProvider);
    // A real backend takes over here (and asks for a password only then).
    if (auth.available) return;
    await showNouriSheet(context, SignInLaterSheet(method: method));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(authRepositoryProvider).status;
    final interest = ref.watch(accountInterestProvider);
    final (title, subtitle) = switch (status) {
      LocalOnly() => (
        'On this phone only',
        interest.any
            ? 'Not signed in. You asked to hear when sign-in is ready; it will show here.'
            : 'Not signed in. Nouri has no server yet, so your data stays on this phone.',
      ),
      SignedIn(:final email, :final method) => (email, 'Signed in with ${methodName(method)}'),
    };
    return SettingsCard(
      rows: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
          child: Row(
            spacing: NouriSpace.x12,
            children: [
              const NouriIcon(NouriIcons.phone, size: 20, strokeWidth: 1.8, color: NouriColors.oliveText),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x2,
                  children: [
                    Text(title, style: NouriText.bodyStrong),
                    Text(subtitle, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (status is LocalOnly) ...[
          SettingsTapRow(
            title: 'Sign in with Google',
            trailing: const RowChevron(),
            onTap: () => _signIn(context, ref, SignInMethod.google),
          ),
          SettingsTapRow(
            title: 'Sign in with email and password',
            trailing: const RowChevron(),
            onTap: () => _signIn(context, ref, SignInMethod.email),
          ),
        ],
      ],
    );
  }
}

/// "Sign-in comes with sync": the honest answer while there is no backend.
class SignInLaterSheet extends ConsumerWidget {
  const SignInLaterSheet({super.key, required this.method});

  final SignInMethod method;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interest = ref.watch(accountInterestProvider);
    final noted = interest.methods[method];
    final navigator = Navigator.of(context);
    return NouriSheet(
      title: 'Sign-in comes with sync',
      children: [
        Text(
          "Nouri doesn't have its server yet, so there is no account to sign in to. Everything you enter stays "
          'on this phone, and all of Nouri works without signing in.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        Text(
          'When sync arrives, you can sign in with ${methodName(method)} and take your data to another phone. '
          'Nothing you type here is sent anywhere.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        if (noted != null)
          NouriNote(
            text: 'You asked to hear about this on ${formatShortDate(noted)}. It will show in Me when it is ready.',
          ),
        NouriButton(label: 'Keep using Nouri on this phone', expand: true, onPressed: navigator.pop),
        if (noted == null)
          NouriButton(
            label: 'Tell me here when it is ready',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () {
              ref.read(accountInterestProvider.notifier).note(method);
              navigator.pop();
              ref
                  .read(toastProvider.notifier)
                  .show('Noted, on this phone only. Sign-in will show in Me when it is ready.');
            },
          ),
      ],
    );
  }
}
