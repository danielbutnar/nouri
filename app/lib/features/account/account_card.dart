// Me › Account: sign in with Google or with email and password (0009,
// 0014). In the default build (no backend) each button opens a sheet that
// says so plainly, lets the person carry on with Nouri on this phone, and can
// note that they would like sign-in when it arrives. In a build with a
// backend (`NOURI_FIREBASE`), the same rows sign in for real; sync then asks
// for consent separately (phase 5 spec, "Consent") and shows its status here,
// with one switch per health kind (slice S5a, spec S5.5).
//
// Behaviour evidence: none specific to an account screen; sign-in and sync follow decisions 0009 and 0014 and the
// legal rules of 0003 part 6. Sync is opt-in and off by default (research area 09 decision rule 16, "keep on device
// unless the user opts into sync"; research/behaviour/05 S1 autonomy: a real choice, explained) (review round 1).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/sync/sync_controller.dart';
import '../../design/design.dart';
import '../chat_me/widgets/settings_rows.dart';
import '../chat_me/widgets/sheets.dart';
import 'account_sheets.dart';
import 'account_state.dart';

String methodName(SignInMethod method) => switch (method) {
  SignInMethod.google => 'Google',
  SignInMethod.email => 'email and password',
};

/// "14:05", or "Wed 16 Dec, 14:05" on another day.
String syncTime(DateTime time, DateTime now) {
  final clock = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  final sameDay = time.year == now.year && time.month == now.month && time.day == now.day;
  return sameDay ? clock : '${formatShortDate(time)}, $clock';
}

/// The status line under "Sync".
String syncStatusLine(SyncState sync, DateTime now) => switch (sync.phase) {
  SyncPhase.syncing => 'Syncing…',
  SyncPhase.offline => "Offline. It syncs when you're back online",
  SyncPhase.error => "Couldn't sync. It tries again by itself",
  _ when sync.lastSynced != null => 'Synced at ${syncTime(sync.lastSynced!, now)}',
  _ => 'Not synced yet',
};

/// What the person should hear once, as plain text.
String noticeText(AccountNotice notice) => switch (notice) {
  AccountNotice.accountGone =>
    'Your account was deleted on another device. The synced copy is removed from this phone; anything that was '
        'never synced is still here.',
  AccountNotice.sessionEnded =>
    'Your sign-in on this phone ended: you signed out somewhere else or the password changed. Your data is still '
        'here. Sign in again to keep syncing.',
  AccountNotice.syncOffElsewhere =>
    'Sync was switched off on another device, so the copy in your account was deleted. This phone keeps its own.',
  AccountNotice.deletionUnfinished =>
    'Your account is being deleted, so sync is paused. If that did not finish, choose "Delete my account" again '
        'on any of your devices.',
  AccountNotice.accountDeleted =>
    'Your account is deleted, with everything that was synced to it. Google removes sign-in data from its backups '
        'within 180 days.',
};

class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  Future<void> _signIn(BuildContext context, WidgetRef ref, SignInMethod method) async {
    final auth = ref.read(authRepositoryProvider);
    if (!auth.available) {
      await showNouriSheet(context, SignInLaterSheet(method: method));
      return;
    }
    final signedIn = method == SignInMethod.google
        ? await signInWithGoogle(context, ref)
        : await showNouriSheet<bool>(context, const EmailSignInSheet()) ?? false;
    if (signedIn && context.mounted) await offerSync(context, ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(accountStatusProvider);
    final interest = ref.watch(accountInterestProvider);
    final sync = ref.watch(syncControllerProvider);
    final (title, subtitle) = switch (status) {
      LocalOnly() when !sync.configured => (
        'On this phone only',
        interest.any
            ? 'Not signed in. You asked to hear when sign-in is ready; it will show here.'
            : 'Not signed in. Nouri has no server yet, so your data stays on this phone.',
      ),
      LocalOnly() => (
        'On this phone only',
        'Not signed in. Sign in to sync your data between your devices. Nouri works fully without it.',
      ),
      SignedIn(:final email, :final method) => (email, 'Signed in with ${methodName(method)}'),
    };
    final now = DateTime.now();
    return SettingsCard(
      rows: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
          child: Row(
            spacing: NouriSpace.x12,
            children: [
              const NouriIcon(NouriIcons.me, size: 20, strokeWidth: 1.8, color: NouriColors.oliveText),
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
        if (sync.notice case final notice?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NouriSpace.x8,
              children: [
                NouriNote(text: noticeText(notice)),
                Align(
                  alignment: Alignment.centerRight,
                  child: NouriButton(
                    label: 'Got it',
                    variant: NouriButtonVariant.secondary,
                    size: NouriButtonSize.small,
                    onPressed: ref.read(syncControllerProvider.notifier).dismissNotice,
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
          // Where sign-in and the data go, before either row is used (0003 part 6; review round 4: a person who
          // signs in only for a household never saw it).
          if (sync.configured)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
              child: Text(signInWhere, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
            ),
        ],
        if (status case SignedIn(method: SignInMethod.email, emailVerified: false, :final email))
          SettingsTapRow(
            title: 'Confirm your email',
            subtitle: 'We sent a link to $email',
            titleColor: NouriColors.paprikaText,
            trailing: const RowChevron(color: NouriColors.paprikaText),
            onTap: () => showNouriSheet(context, VerifyEmailSheet(email: email)),
          ),
        if (status is SignedIn) ...[
          if (sync.foreignData)
            SettingsTapRow(
              title: "Another account's data is on this phone",
              subtitle: 'Sync stays off until you choose what happens to it',
              titleColor: NouriColors.paprikaText,
              trailing: Text('Choose', style: NouriText.label.inButton.copyWith(color: NouriColors.paprika)),
              onTap: () => resolveForeignData(context, ref),
            )
          else if (!sync.active)
            SettingsTapRow(
              title: 'Sync is off',
              subtitle: 'Turn it on to have the same data on your devices',
              trailing: Text('Turn on', style: NouriText.label.inButton.copyWith(color: NouriColors.paprika)),
              onTap: () => offerSync(context, ref),
            )
          else ...[
            SettingsTapRow(
              title: 'Sync',
              subtitle: syncStatusLine(sync, now),
              trailing: Text('Sync now', style: NouriText.label.inButton.copyWith(color: NouriColors.paprika)),
              onTap: () => ref.read(syncControllerProvider.notifier).syncNow(),
            ),
            SettingsSwitchRow(
              title: 'Everyday data',
              subtitle: everydaySummary,
              value: true,
              onTap: () => showNouriSheet(context, const SyncOffSheet()),
            ),
            // S5.5: one switch per health kind, each off unless the person switched it on (0003 part 6).
            if (sync.showKindsNotice)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: NouriSpace.x8,
                  children: [
                    const NouriNote(text: healthKindsNotice),
                    Align(
                      alignment: Alignment.centerRight,
                      child: NouriButton(
                        label: 'Check',
                        variant: NouriButtonVariant.secondary,
                        size: NouriButtonSize.small,
                        onPressed: () async {
                          await ref.read(syncControllerProvider.notifier).dismissKindsNotice();
                          if (context.mounted) await showNouriSheet(context, const HealthKindsSheet());
                        },
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: NouriSpace.x12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Health answers, kind by kind', style: NouriText.bodyStrong),
              ),
            ),
            HealthKindSwitches(
              kinds: sync.consent.kinds,
              onTap: (kind, on) => toggleHealthKind(context, ref, kind, on),
            ),
          ],
          SettingsTapRow(
            title: 'Sign out',
            trailing: const RowChevron(),
            onTap: () => showNouriSheet(context, const SignOutSheet()),
          ),
          SettingsTapRow(
            title: 'Delete my account',
            subtitle: 'Everywhere, with everything synced to it',
            titleColor: NouriColors.paprikaText,
            trailing: const RowChevron(color: NouriColors.paprikaText),
            onTap: () => showNouriSheet(context, DeleteAccountSheet(status: status)),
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
