// The sheets of Me › Account in a build with a backend (phase 5): sign in
// (Google; email and password with create account and forgot password),
// confirm the email, the sync consent step with everyday data and one switch
// per health kind (slice S5a; phase 5 spec S5.5), switching sync or a kind
// off, signing out and deleting the account.
//
// The consent copy says plainly where data goes and what it costs to stop
// (0003 part 6; phase 5 spec, "Consent"): health data in the EU (Warsaw),
// sign-in data processed in the US by Google, no backups on the free plan
// (the export file is the backup), and switching off deletes the copy in the
// account.
import 'dart:async';

import 'package:engine/engine.dart' show Consent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../data/sync/sync_controller.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/widgets/settings_rows.dart';
import '../chat_me/widgets/sheets.dart';
import '../household/household_sync.dart';
import '../onboarding/profile_state.dart';
import '../onboarding/widgets/setup_page.dart';
import 'account_state.dart';
import 'google_sign_in.dart';

/// What "Everyday data" covers (packages/sync policy.dart, everyday keys, and the profile fields that are not health
/// answers). Review of A3: the profile's everyday part was not named, so the consent did not say that the name and
/// birth date go to the account. S5.9 R8: activity, the two consent flags and `eatingAnswered` sync as everyday data
/// too and are named (never the answers themselves).
const everydaySummary =
    'Your name, birth date, place, goals and activity; which answers you agreed to keep, and whether you answered '
    'the eating questions (never the answers); meals, plan, shopping list, household choices, settings, water, '
    'habits and reminders';

/// One piece of copy in English and Romanian (the Romanian is Claude's draft, not yet reviewed by a native speaker;
/// setup's account screens use it in S5b, Me › Account is in English like the rest of the account card).
typedef KindWords = ({String en, String ro});

/// The name of a health kind (S5.5 table). Behaviour evidence for one switch per kind: 0003 part 6 ("separate switches
/// per kind", binding) and research/behaviour/account-and-consent-timing.md K7-K9 (people want per-kind choices and
/// their willingness differs by kind; grade C, US clinical pilots).
KindWords healthKindTitle(HealthKind kind) => switch (kind) {
  HealthKind.body => (en: 'Body', ro: 'Corpul'),
  HealthKind.conditions => (
    en: 'Conditions, medicines and eating answers',
    ro: 'Afecțiuni, medicamente și răspunsuri despre alimentație',
  ),
  HealthKind.food => (en: 'Food, allergies and beliefs', ro: 'Mâncare, alergii și convingeri'),
  HealthKind.notes => (en: 'Day notes and chat', ro: 'Notițele zilei și chatul'),
};

/// What a health kind covers, in plain words (policy.dart maps every health field and record to one kind;
/// account_sync_test.dart pins these words to the policy).
KindWords healthKindLine(HealthKind kind) => switch (kind) {
  HealthKind.body => (en: 'Sex, height, weight, pregnancy', ro: 'Sexul, înălțimea, greutatea, sarcina'),
  HealthKind.conditions => (
    en:
        "Conditions, medicines, your clinician's limits, the approaches you chose, your answers to the eating "
        'questions (never a score), and whether numbers are hidden after an eating check-in (never why)',
    ro:
        'Afecțiuni, medicamente, limitele date de medic, abordările alese, răspunsurile la întrebările despre '
        'alimentație (niciodată un scor) și dacă numerele sunt ascunse după o verificare despre alimentație '
        '(niciodată de ce)',
  ),
  HealthKind.food => (
    en: 'Food preferences and allergies, eating pattern, fasting',
    ro: 'Preferințe și alergii, tipul de alimentație, postul',
  ),
  HealthKind.notes => (en: 'How your days went and what you typed', ro: 'Cum ți-au mers zilele și ce ai scris'),
};

/// Said with every kind being switched on (S5.5: no kind is added without its own consent words on screen).
const healthKindConsentLine = 'They are health data, so they sync only if you say yes here.';

/// Where the person changes what this phone keeps (the local consent in Your answers).
const healthKindNotKeptWhere = 'Change it in Your answers › What may Nouri keep.';

/// Said under a kind part of whose answers this phone does not keep (the local consent is off; S5.5): the switch then
/// only says the kind may sync when there is something to sync. Nothing is kept because of a sync switch. The local
/// "body" consent covers height and weight only; "conditions and medicines" does not cover the eating answers, which
/// are safety answers kept whatever it says (0003 part 4.1). Null when everything of the kind is kept.
String? healthKindNotKept(HealthKind kind, Consent local) => switch (kind) {
  HealthKind.body when !local.body => 'Height and weight are not kept on this phone. $healthKindNotKeptWhere',
  HealthKind.conditions when !local.conditionsAndMedicines =>
    'Conditions and medicines are not kept on this phone; eating answers are. $healthKindNotKeptWhere',
  _ => null,
};

/// The toast after a kind was switched off.
String healthKindOffToast(HealthKind kind) =>
    '${healthKindTitle(kind).en} no longer syncs. Deleted from your account, kept on your devices.';

/// The one-time notice after the migration from the single switch (S5.2, D6).
const healthKindsNotice = 'Health answers are now chosen kind by kind. Yours are all still on, as before. Check them';

/// The toast after "Delete your account?" succeeded. When Nouri's reminder server could not be reached, the person
/// hears what happens to what it holds (review round 4; docs/design/push-worker.md section 5, retention).
String deletedToast({required bool reminderServerMissed}) => reminderServerMissed
    ? "Your account is deleted. Nouri's reminder server couldn't be reached; it deletes what it holds for you by "
          'itself within two months.'
    : 'Your account is deleted.';

/// Where sign-in is processed and where the data is kept (0003 part 6), said before any sign-in or account creation
/// and wherever a household is started or joined without the sync consent sheet (review round 4). Firestore is in
/// `europe-central2` (0009, audit question D).
const signInWhere =
    'Your sign-in (your email, or your Google account) is processed in the US by Google. What you sync or share in '
    'a household is stored in the EU, in Warsaw.';

/// One line for a failed account action.
String resultMessage(SignInResult result) => switch (result) {
  SignInResult.wrongCredentials => "That email and password don't match an account.",
  SignInResult.emailExists => 'There is already an account with this email. Sign in instead.',
  SignInResult.weakPassword => 'Use a longer password: at least 6 characters.',
  SignInResult.invalidEmail => 'Check the email address.',
  SignInResult.offline => "No connection. Try again when you're online.",
  SignInResult.tooManyAttempts => 'Too many tries. Wait a few minutes, then try again.',
  SignInResult.requiresRecentLogin => 'For safety, sign in again first, then try once more.',
  SignInResult.accountGone => 'This account no longer exists.',
  SignInResult.wrongAccount => 'That is a different account. Use the one you are signed in with.',
  SignInResult.unavailable => 'Sign-in is not available in this version of Nouri.',
  _ => 'Something went wrong. Try again.',
};

String _actionMessage(SyncActionResult result) => result == SyncActionResult.offline
    ? "No connection. Nothing changed; try again when you're online."
    : "Couldn't change it. Nothing changed; try again.";

/// Error text under a form.
class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(text, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
  );
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: NouriText.body.copyWith(color: NouriColors.textSecondary));
}

/// Signs in with Google: the build's account chooser, then Firebase. True when signed in.
Future<bool> signInWithGoogle(BuildContext context, WidgetRef ref) async {
  final google = ref.read(googleSignInProvider);
  final toast = ref.read(toastProvider.notifier);
  if (google == null) {
    toast.show('Google sign-in is not set up in this version of Nouri.');
    return false;
  }
  final String? token;
  try {
    token = await google.idToken(context);
  } on GoogleSignInUnavailable catch (e) {
    toast.show(e.message);
    return false;
  }
  if (token == null) return false;
  final result = await ref.read(authRepositoryProvider).signInWithGoogle(token);
  if (result != SignInResult.signedIn) {
    toast.show(resultMessage(result));
    return false;
  }
  return true;
}

/// After sign-in, or from "Sync is off": the consent step, with the switches as the account has them. When this
/// phone holds another account's records (F2, a shared phone), the person first chooses what happens to them.
Future<void> offerSync(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(syncControllerProvider.notifier);
  await controller.ready();
  if (!context.mounted) return;
  if (ref.read(syncControllerProvider).foreignData) {
    await resolveForeignData(context, ref);
    return;
  }
  if (ref.read(syncControllerProvider).active) return;
  final consent = await controller.fetchConsent();
  if (!context.mounted) return;
  await showNouriSheet(context, SyncConsentSheet(everyday: true, kinds: consent?.kinds ?? const {}));
}

/// What to do with another account's records on this phone (F2).
enum ForeignDataChoice { remove, keep }

/// Another account's records are on this phone (F2): remove them first (then the consent step, so the signed-in
/// account's data can come in their place), or keep them on this phone only, with sync off. Removing happens whatever
/// the person then says to sync. Reads through the [ProviderContainer], since removing the records sends the app back
/// to setup and Me (with [ref]'s widget) is gone by then.
Future<void> resolveForeignData(BuildContext context, WidgetRef ref) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(syncControllerProvider.notifier);
  final toast = container.read(toastProvider.notifier);
  final choice = await showNouriSheet<ForeignDataChoice>(context, const ForeignDataSheet());
  if (choice == ForeignDataChoice.keep) {
    toast.show("Kept on this phone only. Sync stays off while it's here.");
    return;
  }
  if (choice != ForeignDataChoice.remove) return;
  final consent = await controller.fetchConsent();
  if (context.mounted) {
    await showNouriSheet(
      context,
      SyncConsentSheet(everyday: true, kinds: consent?.kinds ?? const {}, replacingPhoneData: true),
    );
  }
  if (container.read(syncControllerProvider).foreignData) {
    await controller.removeForeignData();
    toast.show('Removed from this phone. Sync is off; you can switch it on in Me.');
  }
}

/// "This phone has another account's data" (F2, a shared phone; research/household/README.md section 3.5: what one
/// person keeps is never shown to or merged with another's). Pops a [ForeignDataChoice].
class ForeignDataSheet extends StatelessWidget {
  const ForeignDataSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return SheetScroll(
      child: NouriSheet(
        title: "This phone has another account's data",
        subtitle: 'Nouri never puts it into your account.',
        children: [
          const _Paragraph(
            'The answers, meals and settings on this phone were used with a different account. Sync stays off until '
            'you choose what happens to them.',
          ),
          _Choice(
            label: "Remove this phone's data",
            detail:
                "Deletes everything Nouri keeps on this phone. The other account's synced copy is not touched. Then "
                'you can switch sync on and your own data comes here.',
            variant: NouriButtonVariant.destructive,
            onPressed: () => navigator.pop(ForeignDataChoice.remove),
          ),
          _Choice(
            label: 'Keep it on this phone only',
            detail: 'Nothing is deleted or synced. Sync stays off for your account on this phone while it is here.',
            variant: NouriButtonVariant.secondary,
            onPressed: () => navigator.pop(ForeignDataChoice.keep),
          ),
        ],
      ),
    );
  }
}

/// A button with a line under it that says what it does; one node for a screen reader (the label, then the line as
/// its hint).
class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.detail, required this.onPressed, this.variant});

  final String label;
  final String detail;
  final VoidCallback? onPressed;
  final NouriButtonVariant? variant;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: onPressed != null,
    label: label,
    hint: detail,
    onTap: onPressed,
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        NouriButton(label: label, variant: variant ?? NouriButtonVariant.primary, expand: true, onPressed: onPressed),
        Text(detail, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
      ],
    ),
  );
}

/// The first sync of a phone that already has answers of its own, with an account that has others (F2): which to
/// keep where they differ. Pops a [FirstSyncChoice]; closing it changes nothing. "Use my account's data" comes first:
/// a phone new to the account usually holds only fresh setup answers. Evidence: none on this choice in research; an
/// explicit choice with a recommended option keeps the person in control (research/behaviour/05, S1 autonomy) and
/// nothing is overwritten silently.
class FirstSyncSheet extends StatelessWidget {
  const FirstSyncSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return SheetScroll(
      child: NouriSheet(
        title: 'Your account already has data',
        subtitle: 'This phone and your account have different answers.',
        children: [
          const _Paragraph('Choose which Nouri keeps where they differ. It asks only this once, on this phone.'),
          _Choice(
            label: "Use my account's data",
            detail:
                "Recommended when this phone is new. This phone's answers are replaced where they differ; what only "
                'this phone has is kept and synced.',
            onPressed: () => navigator.pop(FirstSyncChoice.account),
          ),
          _Choice(
            label: "Keep this phone's answers",
            detail: "Where they differ, this phone's answers replace your account's, on all your devices.",
            variant: NouriButtonVariant.secondary,
            onPressed: () => navigator.pop(FirstSyncChoice.phone),
          ),
        ],
      ),
    );
  }
}

/// Sign in with email and password, create an account, or reset the password. Pops `true` once signed in.
/// Behaviour evidence: none specific to sign-in forms; it follows the account decision (0009, 0014) and the legal
/// rules for accounts. Plain errors and the same answer for any email on reset are security practice, not behaviour
/// science (review round 1).
class EmailSignInSheet extends ConsumerStatefulWidget {
  const EmailSignInSheet({super.key});

  @override
  ConsumerState<EmailSignInSheet> createState() => _EmailSignInSheetState();
}

enum _EmailMode { signIn, create, reset }

class _EmailSignInSheetState extends ConsumerState<EmailSignInSheet> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  _EmailMode _mode = _EmailMode.signIn;
  bool _busy = false;
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Check the email address.');
      return;
    }
    if (_mode != _EmailMode.reset && password.isEmpty) {
      setState(() => _error = 'Type your password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authRepositoryProvider);
    final result = switch (_mode) {
      _EmailMode.signIn => await auth.signInWithEmail(email: email, password: password),
      _EmailMode.create => await auth.createAccount(email: email, password: password),
      _EmailMode.reset => await auth.sendPasswordReset(email),
    };
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case SignInResult.signedIn:
        Navigator.of(context).pop(true);
      case SignInResult.done:
        setState(() => _sentTo = email);
      default:
        setState(() => _error = resultMessage(result));
    }
  }

  void _switch(_EmailMode mode) => setState(() {
    _mode = mode;
    _error = null;
    _sentTo = null;
  });

  @override
  Widget build(BuildContext context) {
    final (title, action) = switch (_mode) {
      _EmailMode.signIn => ('Sign in with email', 'Sign in'),
      _EmailMode.create => ('Create an account', 'Create the account'),
      _EmailMode.reset => ('Reset your password', 'Send the link'),
    };
    return SheetScroll(
      child: AutofillGroup(
        child: NouriSheet(
          title: title,
          subtitle: _mode == _EmailMode.create
              ? 'We send a link to confirm the email. Sync stays off until you switch it on.'
              : null,
          children: [
            if (_mode != _EmailMode.reset)
              NouriSegmented(
                segments: const [(_EmailMode.signIn, 'Sign in'), (_EmailMode.create, 'New account')],
                selected: _mode,
                onChanged: _switch,
              ),
            SetupField(
              label: 'Email',
              controller: _email,
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            if (_mode != _EmailMode.reset)
              SetupField(
                label: 'Password',
                controller: _password,
                obscureText: true,
                hint: _mode == _EmailMode.create ? 'At least 6 characters' : null,
                autofillHints: [_mode == _EmailMode.create ? AutofillHints.newPassword : AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
            Text(signInWhere, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
            if (_error case final text?) _ErrorText(text),
            if (_sentTo case final email?)
              NouriNote(
                text:
                    'If there is an account for $email, we sent it a link to choose a new password. Check your '
                    'inbox and spam folder.',
              ),
            NouriButton(label: _busy ? 'One moment…' : action, expand: true, onPressed: _busy ? null : _submit),
            if (_mode == _EmailMode.signIn)
              NouriButton(
                label: 'Forgot your password?',
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: () => _switch(_EmailMode.reset),
              ),
            if (_mode == _EmailMode.reset)
              NouriButton(
                label: 'Back to sign in',
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: () => _switch(_EmailMode.signIn),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Confirm your email": send the link again, or check that it was opened.
/// Behaviour evidence: none; account security practice. The nudge is a choice the person can leave for later
/// (research/behaviour/05 S1 autonomy: real choices, "not now" always one of them).
class VerifyEmailSheet extends ConsumerStatefulWidget {
  const VerifyEmailSheet({super.key, required this.email});

  final String email;

  @override
  ConsumerState<VerifyEmailSheet> createState() => _VerifyEmailSheetState();
}

class _VerifyEmailSheetState extends ConsumerState<VerifyEmailSheet> {
  String? _message;
  bool _busy = false;

  Future<void> _run(Future<String> Function() action) async {
    setState(() => _busy = true);
    final message = await action();
    if (mounted) {
      setState(() {
        _busy = false;
        _message = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.read(authRepositoryProvider);
    final navigator = Navigator.of(context);
    return NouriSheet(
      title: 'Confirm your email',
      children: [
        _Paragraph(
          'We sent a link to ${widget.email}. Opening it confirms the address is yours, so you can reset the '
          'password if you forget it. Nouri works the same until then.',
        ),
        if (_message case final text?) NouriNote(text: text),
        NouriButton(
          label: "I've opened the link",
          expand: true,
          onPressed: _busy
              ? null
              : () => _run(() async {
                  final check = await auth.check();
                  final status = auth.status;
                  if (check == AccountCheck.ok && status is SignedIn && status.emailVerified == true) {
                    navigator.pop();
                    ref.read(toastProvider.notifier).show('Email confirmed. Thank you.');
                    return '';
                  }
                  return check == AccountCheck.offline
                      ? "No connection. Try again when you're online."
                      : 'Not confirmed yet. The link can take a minute to arrive; check the spam folder too.';
                }),
        ),
        NouriButton(
          label: 'Send the link again',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: _busy
              ? null
              : () => _run(() async {
                  final result = await auth.sendVerificationEmail();
                  return result == SignInResult.done ? 'Sent again to ${widget.email}.' : resultMessage(result);
                }),
        ),
      ],
    );
  }
}

/// A switch row inside a sheet.
class _SheetSwitches extends StatelessWidget {
  const _SheetSwitches({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => NouriCard(
    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
    child: Column(
      children: [
        for (final (i, row) in rows.indexed) ...[if (i > 0) const CardDivider(), row],
      ],
    ),
  );
}

/// The four health kinds as switches (S5.5): the same widget in the consent sheet, Me › Account and the migration
/// sheet, so the words are the same everywhere. [onTap] gets the kind and whether it is to be switched on. A kind
/// whose answers this phone does not keep says so (it still shows: the choice is the account's).
/// Behaviour evidence: 0003 part 6 (separate switches per kind) and research/behaviour/account-and-consent-timing.md
/// K4-K9 (defaults stick, so every kind starts off unless the account already has it; no "share all": a pre-selected
/// "all" raises sharing and regret; willingness differs by kind). Grade C; none tested in a nutrition app.
class HealthKindSwitches extends ConsumerWidget {
  const HealthKindSwitches({super.key, required this.kinds, required this.onTap, this.enabled = true});

  final Set<HealthKind> kinds;
  final void Function(HealthKind kind, bool on) onTap;

  /// False while everyday data is off: a kind needs it.
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(profileProvider.select((p) => p.consent));
    return Column(
      children: [
        for (final (i, kind) in HealthKind.values.indexed) ...[
          if (i > 0) const CardDivider(),
          SettingsSwitchRow(
            title: healthKindTitle(kind).en,
            subtitle: !enabled
                ? 'Needs everyday data on'
                : [healthKindLine(kind).en, ?healthKindNotKept(kind, local)].join('. '),
            value: enabled && kinds.contains(kind),
            onTap: () => onTap(kind, !kinds.contains(kind)),
          ),
        ],
      ],
    );
  }
}

/// "Sync {kind} too?": the one-kind confirm before a kind is switched on (S5.5; like A3's adding health). With
/// [apply], the kind is switched on for the account here (Me › Account); otherwise the sheet only answers (pops true)
/// for the consent sheet that asked.
/// Behaviour evidence: 05 S1 (autonomy support: a real choice with its rationale); the explicit consent per kind is a
/// legal requirement (0003 part 6, GDPR Art. 9).
class AddHealthKindSheet extends ConsumerStatefulWidget {
  const AddHealthKindSheet({super.key, required this.kind, this.apply = true});

  final HealthKind kind;
  final bool apply;

  @override
  ConsumerState<AddHealthKindSheet> createState() => _AddHealthKindSheetState();
}

class _AddHealthKindSheetState extends ConsumerState<AddHealthKindSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _yes() async {
    final navigator = Navigator.of(context);
    if (!widget.apply) {
      navigator.pop(true);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final toast = ref.read(toastProvider.notifier);
    final result = await ref.read(syncControllerProvider.notifier).setHealthKind(widget.kind, true);
    if (!mounted) return;
    if (result != SyncActionResult.done) {
      setState(() {
        _busy = false;
        _error = _actionMessage(result);
      });
      return;
    }
    navigator.pop(true);
    toast.show('${healthKindTitle(widget.kind).en} syncs too now.');
  }

  @override
  Widget build(BuildContext context) {
    final title = healthKindTitle(widget.kind).en;
    return SheetScroll(
      child: NouriSheet(
        title: 'Sync ${title[0].toLowerCase()}${title.substring(1)} too?',
        subtitle: 'Only if you want them on your other devices.',
        children: [
          _Paragraph('${healthKindLine(widget.kind).en}. $healthKindConsentLine'),
          const _Paragraph(
            'Where it is kept: in the EU, in Warsaw. Switching it off later deletes it from your account; each device '
            'keeps its own.',
          ),
          if (_error case final text?) _ErrorText(text),
          NouriButton(label: _busy ? 'One moment…' : 'Sync it', expand: true, onPressed: _busy ? null : _yes),
          NouriButton(
            label: 'Not now',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}

/// The sync consent step (0003 part 6; phase 5 spec, "Consent" and S5.5): separate from sign-in, off until switched
/// on, everyday data and one switch per health kind, and the plain facts. [kinds] pre-sets the health kinds from the
/// account's own earlier choice (a second device, as A3 did); on a new account every kind starts off.
/// Behaviour evidence: research/behaviour/05 S1 (autonomy support: a real choice with its rationale, nothing
/// pre-ticked by Nouri), research area 09 decision rule 16 ("keep on device unless the user opts into sync"), and
/// research/behaviour/account-and-consent-timing.md K4-K9 (per kind, no "share all"); the consent itself is a legal
/// requirement (0003 part 6, GDPR Art. 9).
class SyncConsentSheet extends ConsumerStatefulWidget {
  const SyncConsentSheet({super.key, this.everyday = true, this.kinds = const {}, this.replacingPhoneData = false});

  final bool everyday;
  final Set<HealthKind> kinds;

  /// The person chose to remove another account's records from this phone (F2): they go once sync is on.
  final bool replacingPhoneData;

  @override
  ConsumerState<SyncConsentSheet> createState() => _SyncConsentSheetState();
}

class _SyncConsentSheetState extends ConsumerState<SyncConsentSheet> {
  late bool _everyday = widget.everyday;
  late Set<HealthKind> _kinds = {...widget.kinds};
  bool _busy = false;
  String? _error;

  Future<void> _tapKind(HealthKind kind, bool on) async {
    if (!_everyday) return;
    if (!on) {
      setState(() => _kinds = {..._kinds}..remove(kind));
      return;
    }
    // A kind is added only with its own consent words on screen (S5.5).
    final yes = await showNouriSheet<bool>(context, AddHealthKindSheet(kind: kind, apply: false));
    if (yes == true && mounted) setState(() => _kinds = {..._kinds, kind});
  }

  Future<void> _turnOn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final controller = ref.read(syncControllerProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    final consent = SyncConsent(everyday: true, health: _kinds);
    var result = await controller.turnOn(consent, removeForeignData: widget.replacingPhoneData);
    if (result == SyncActionResult.needsChoice && mounted) {
      // F2: this phone has never synced with the account and both have answers that differ.
      final choice = await showNouriSheet<FirstSyncChoice>(context, const FirstSyncSheet());
      if (!mounted) return;
      if (choice == null) {
        setState(() => _busy = false);
        return;
      }
      result = await controller.turnOn(consent, start: choice);
    }
    if (!mounted) {
      // Removing this phone's data took the app back to setup; the person still hears how it went.
      if (widget.replacingPhoneData) {
        toast.show(
          result == SyncActionResult.done
              ? 'Sync is on. Your data is coming from your account.'
              : _actionMessage(result),
        );
      }
      return;
    }
    if (result != SyncActionResult.done) {
      setState(() {
        _busy = false;
        _error = _actionMessage(result);
      });
      return;
    }
    Navigator.of(context).pop();
    toast.show(
      widget.replacingPhoneData
          ? 'Sync is on. Your data is coming from your account.'
          : 'Sync is on. Your other devices get it next.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return SheetScroll(
      child: NouriSheet(
        title: 'Sync between your devices?',
        subtitle: 'Off until you switch it on. You choose what goes to your account.',
        children: [
          if (widget.replacingPhoneData)
            const NouriNote(
              text:
                  "This phone's data is removed first, whatever you choose here. With sync on, your account's data "
                  'comes in its place.',
            ),
          _SheetSwitches(
            rows: [
              SettingsSwitchRow(
                title: 'Everyday data',
                subtitle: everydaySummary,
                value: _everyday,
                onTap: () => setState(() {
                  _everyday = !_everyday;
                  // A kind needs everyday data: switching it off clears every kind.
                  if (!_everyday) _kinds = {};
                }),
              ),
            ],
          ),
          Text('Health answers, kind by kind', style: NouriText.bodyStrong),
          const _Paragraph('Each stays on this phone unless you switch it on. Off by default.'),
          NouriCard(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
            child: HealthKindSwitches(kinds: _kinds, enabled: _everyday, onTap: _tapKind),
          ),
          const _Paragraph(
            'Where it is kept: what you sync is stored in the EU, in Warsaw. Your sign-in (your email, or your Google '
            'account) is processed in the US by Google.',
          ),
          const _Paragraph(
            'No backups: Nouri uses the free plan, which keeps no backups. Your export file (Me › Export my data) '
            'is your backup.',
          ),
          const _Paragraph(
            'These choices are for your account: they apply on every device where you switch sync on. Changing '
            'them here changes them there too.',
          ),
          const _Paragraph(
            'You can switch sync, or any kind, off any time here. That deletes it from your account; each device '
            'keeps its own. Safety notes never leave this phone.',
          ),
          if (_error case final text?) _ErrorText(text),
          NouriButton(
            label: _busy ? 'One moment…' : 'Turn on sync',
            expand: true,
            onPressed: _busy || !_everyday ? null : _turnOn,
          ),
          NouriButton(label: 'Not now', variant: NouriButtonVariant.secondary, expand: true, onPressed: navigator.pop),
        ],
      ),
    );
  }
}

/// Health answers kind by kind, after the migration notice's "Check" (S5.2, D6): the same switches as Me › Account,
/// acting at once.
class HealthKindsSheet extends ConsumerWidget {
  const HealthKindsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncControllerProvider);
    return SheetScroll(
      child: NouriSheet(
        title: 'Health answers, kind by kind',
        subtitle: 'Each kind syncs only if it is on. Switching one off deletes it from your account.',
        children: [
          NouriCard(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
            child: HealthKindSwitches(
              kinds: sync.consent.kinds,
              onTap: (kind, on) => toggleHealthKind(context, ref, kind, on),
            ),
          ),
          NouriButton(label: 'Done', expand: true, onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

/// A kind's switch in Me › Account: on asks first ([AddHealthKindSheet]); off removes it from the account at once
/// (withdrawing is as easy as giving: GDPR Art. 7(3)), kept on every device.
Future<void> toggleHealthKind(BuildContext context, WidgetRef ref, HealthKind kind, bool on) async {
  if (on) {
    await showNouriSheet<bool>(context, AddHealthKindSheet(kind: kind));
    return;
  }
  final toast = ref.read(toastProvider.notifier);
  final result = await ref.read(syncControllerProvider.notifier).setHealthKind(kind, false);
  toast.show(result == SyncActionResult.done ? healthKindOffToast(kind) : _actionMessage(result));
}

/// Switching sync off: the copy in the account is deleted; every device keeps its own.
/// Behaviour evidence: none specific; withdrawing consent as easily as giving it is a legal requirement (0003 part 6,
/// GDPR Art. 7(3)).
class SyncOffSheet extends ConsumerStatefulWidget {
  const SyncOffSheet({super.key});

  @override
  ConsumerState<SyncOffSheet> createState() => _SyncOffSheetState();
}

class _SyncOffSheetState extends ConsumerState<SyncOffSheet> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return NouriSheet(
      title: 'Switch sync off?',
      showClose: false,
      children: [
        const _Paragraph(
          'The copy in your account is deleted. This phone and your other devices keep their own data, but changes '
          'no longer travel between them. You stay signed in.',
        ),
        if (_error case final text?) _ErrorText(text),
        Row(
          spacing: NouriSpace.x12,
          children: [
            Expanded(
              child: NouriButton(
                label: 'Keep sync on',
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: navigator.pop,
              ),
            ),
            Expanded(
              child: NouriButton(
                label: _busy ? 'One moment…' : 'Switch off',
                variant: NouriButtonVariant.destructive,
                expand: true,
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        final result = await ref.read(syncControllerProvider.notifier).turnOff();
                        if (!mounted) return;
                        if (result != SyncActionResult.done) {
                          setState(() {
                            _busy = false;
                            _error = _actionMessage(result);
                          });
                          return;
                        }
                        navigator.pop();
                        ref.read(toastProvider.notifier).show('Sync is off. The copy in your account is deleted.');
                      },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Sign out?": keep this phone's data, or remove it.
/// Behaviour evidence: none; data control (0003 part 6). Two explicit options, neither preselected
/// (research/behaviour/05 S1 autonomy).
class SignOutSheet extends ConsumerStatefulWidget {
  const SignOutSheet({super.key});

  @override
  ConsumerState<SignOutSheet> createState() => _SignOutSheetState();
}

class _SignOutSheetState extends ConsumerState<SignOutSheet> {
  bool _busy = false;

  Future<void> _signOut({required bool removeData}) async {
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final toast = ref.read(toastProvider.notifier);
    await ref.read(syncControllerProvider.notifier).signOut(removeData: removeData);
    navigator.pop();
    toast.show(
      removeData ? 'Signed out. Nothing of yours is left on this phone.' : 'Signed out. Your data stays here.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final syncing = ref.watch(syncControllerProvider).active;
    // Signing out does not leave the household (review round 2): the sheet says so and offers leaving first.
    final household = ref.watch(householdSyncProvider.select((v) => v.inHousehold ? (v.info?.name ?? '') : null));
    return NouriSheet(
      title: 'Sign out?',
      children: [
        _Paragraph(
          syncing
              ? 'Your account and your other devices are not changed. Nouri sends this phone\'s last changes first '
                    'if it can.'
              : 'Your account and your other devices are not changed.',
        ),
        if (household != null) ...[
          _Paragraph(
            'You stay a member of ${household.isEmpty ? 'your household' : household}: the others still see your '
            'name and the labels you chose. To leave it, leave the household first; signed out, you can\'t.',
          ),
          NouriButton(
            label: 'Leave the household first',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: _busy
                ? null
                : () {
                    Navigator.of(context).pop();
                    GoRouter.of(context).go(Routes.household);
                  },
          ),
        ],
        _Paragraph(
          syncing
              ? 'Removing deletes everything Nouri keeps on this phone. What was synced stays in your account; what '
                    'was not (health answers of a kind that is off, safety notes) is lost unless you export it '
                    'first.'
              : 'Removing deletes everything Nouri keeps on this phone. Sync is off, so it is lost unless you export '
                    'it first.',
        ),
        NouriButton(
          label: 'Sign out, keep my data here',
          expand: true,
          onPressed: _busy ? null : () => _signOut(removeData: false),
        ),
        NouriButton(
          label: 'Sign out and remove my data',
          variant: NouriButtonVariant.destructive,
          expand: true,
          onPressed: _busy ? null : () => _signOut(removeData: true),
        ),
      ],
    );
  }
}

/// "Delete your account?": everywhere, after confirming it is the person (recent login).
/// Behaviour evidence: none; a legal requirement (0003 part 6, GDPR Art. 17) and account security (recent login).
class DeleteAccountSheet extends ConsumerStatefulWidget {
  const DeleteAccountSheet({super.key, required this.status});

  final SignedIn status;

  @override
  ConsumerState<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<DeleteAccountSheet> {
  final _password = TextEditingController();
  bool _removeLocal = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  bool get _google => widget.status.method == SignInMethod.google;

  Future<void> _delete() async {
    final auth = ref.read(authRepositoryProvider);
    final navigator = Navigator.of(context);
    final toast = ref.read(toastProvider.notifier);
    setState(() {
      _busy = true;
      _error = null;
    });
    // Recent login: deleting needs a sign-in in the last few minutes, so the person confirms it is them now.
    SignInResult result;
    if (_google) {
      final google = ref.read(googleSignInProvider);
      String? token;
      try {
        token = await google?.idToken(context);
      } on GoogleSignInUnavailable catch (e) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = e.message;
        });
        return;
      }
      if (!mounted) return;
      if (token == null) {
        setState(() => _busy = false);
        return;
      }
      result = await auth.reauthenticate(googleIdToken: token);
    } else {
      if (_password.text.isEmpty) {
        setState(() {
          _busy = false;
          _error = 'Type your password to confirm it is you.';
        });
        return;
      }
      result = await auth.reauthenticate(password: _password.text);
    }
    if (result == SignInResult.done) {
      result = await ref.read(syncControllerProvider.notifier).deleteAccount(removeLocal: _removeLocal);
    }
    if (!mounted) return;
    if (result != SignInResult.done) {
      setState(() {
        _busy = false;
        _error = result == SignInResult.wrongCredentials ? "That password isn't right." : resultMessage(result);
      });
      return;
    }
    navigator.pop();
    toast.show(deletedToast(reminderServerMissed: ref.read(syncControllerProvider.notifier).reminderServerMissed));
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return SheetScroll(
      child: NouriSheet(
        title: 'Delete your account?',
        showClose: false,
        children: [
          _Paragraph(
            'This deletes the account ${widget.status.email} and everything synced to it. The copy in your account '
            'is deleted now; your other devices remove their synced copy the next time they go online with Nouri open. '
            "This can't be undone.",
          ),
          const _Paragraph(
            'Google removes your sign-in data from its own backups within 180 days. Nouri keeps no backups.',
          ),
          // F2: another account's records on this phone are not this account's to delete.
          if (!ref.watch(syncControllerProvider).foreignData)
            NouriCheckChip(
              label: 'Also delete my data on this phone',
              checked: _removeLocal,
              onTap: () => setState(() => _removeLocal = !_removeLocal),
            ),
          if (_google)
            const NouriNote(text: 'To confirm it is you, choose your Google account again.')
          else
            SetupField(
              label: 'Your password, to confirm it is you',
              controller: _password,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
            ),
          if (_error case final text?) _ErrorText(text),
          Row(
            spacing: NouriSpace.x12,
            children: [
              Expanded(
                child: NouriButton(
                  label: 'Keep it',
                  variant: NouriButtonVariant.secondary,
                  expand: true,
                  onPressed: _busy ? null : navigator.pop,
                ),
              ),
              Expanded(
                child: NouriButton(
                  label: _busy ? 'Deleting…' : 'Delete',
                  variant: NouriButtonVariant.destructive,
                  expand: true,
                  onPressed: _busy ? null : () => unawaited(_delete()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
