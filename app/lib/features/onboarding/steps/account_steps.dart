// The account at setup (slice S5b; phase 5 spec S5.1–S5.3), only in a build with accounts (`NOURI_FIREBASE`):
// - Start, right after Language: "Have you used Nouri before?" New to Nouri, or I already use Nouri on another
//   device → sign in → "Bring your data to this phone?" → restoring → Consent and only the missing steps.
// - Account, after Reminders: "Keep your data in an account?" Google, email, or Later (Me › Account).
// The default and demo builds never show either (S5.0 D2; router.dart redirects their addresses).
//
// Behaviour evidence (research/behaviour/account-and-consent-timing.md, research/behaviour/01 and 05):
// - An account is never required and both screens cost one tap to pass (D1: K1, 18% abandon a purchase when an
//   account is required, shopping, grade C; K2 login walls, expert, C; 01 S11 short, value-first onboarding, B/C;
//   research area 09 rule 16: keep on the device unless the person opts in).
// - Start after Language: no direct study (D3); a second setup doubles the burden (01 S11).
// - The account offer at the end, once there is something to keep (D4: K3, account creation after the task, C);
//   a household is only named as a reason, not offered (05 S4: social features after week 2).
// - One question per screen with a "Why" line, neither option pre-selected, "Later" on the first layer (05 S1
//   autonomy support, grade A for motivation; K6, the way out on the first layer, C).
// - The restore sheet: per-kind health switches pre-set from the account's own earlier choice and labelled so, no
//   "share all" (D5: 0003 part 6; K4–K9, C). Switching a kind off says it deletes it from the account (S5.9 R6).
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../../data/sync/sync_controller.dart';
import '../../../design/design.dart';
import '../../../router.dart';
import '../../account/account_sheets.dart';
import '../../account/account_state.dart';
import '../../chat_me/widgets/settings_rows.dart';
import '../../chat_me/widgets/sheets.dart';
import '../../household/pending_invite.dart';
import '../setup_flow.dart';
import '../setup_restore.dart';
import '../widgets/setup_page.dart';

/// The Start step's two choices.
enum StartChoice { newHere, existing }

const startWhy =
    "so you don't answer everything twice. Signing in is only for people who already keep Nouri in an account; "
    'everything works without one.';

const startInviteNote = 'You opened a household invite. It waits until setup is done, whichever you choose.';

const restoreFailedTitle = "Couldn't reach your account";
const restoreFailedLead = 'Nothing on this phone changed. Check the connection and try again.';
const noDataTitle = 'Your account has no Nouri data yet';
const noDataLead =
    'Sync may be off on your other device: turn it on there (Me › Account), then choose Try again. Or set up this '
    'phone now.';
const mistakenSignInNote = 'A new sign-in made by mistake can be deleted in Me › Account › Delete my account.';
const noSetupAnswersNote =
    'Your account has no setup answers yet, so this phone asks them. What you already synced is here.';

/// "Have you used Nouri before?" and, once someone signed in here, where that setup is (S5.2, S5.3).
class StartStep extends ConsumerStatefulWidget {
  const StartStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<StartStep> createState() => _StartStepState();
}

class _StartStepState extends ConsumerState<StartStep> with SheetsCloseWithStep {
  bool _busy = false;

  SetupRestoreController get _restore => ref.read(setupRestoreProvider.notifier);

  Future<void> _choose(StartChoice choice) async {
    if (choice == StartChoice.newHere) {
      // Nothing is stored and nothing is sent (S5.3).
      _restore.finish();
      continueFrom(context, ref, SetupStep.start, editing: false);
      return;
    }
    final method = await withSheets(() => showNouriSheet<SignInMethod>(context, const StartSignInSheet()));
    if (method == null || !mounted) return;
    final signedIn = await withSheets(
      () async => method == SignInMethod.google
          ? await signInWithGoogle(context, ref)
          : await showNouriSheet<bool>(context, const EmailSignInSheet()) ?? false,
    );
    if (!signedIn || !mounted) return;
    // The repository's own status, not accountStatusProvider: that one follows the auth stream, which may not have
    // delivered the sign-in yet when the Google path returns (S5 review: Google at Start signed in silently and
    // dropped back to the first Start screen).
    final status = ref.read(authRepositoryProvider).status;
    if (status is! SignedIn) return;
    _restore.signedIn(status.uid);
    await _offer();
  }

  /// Reads the account's choices and asks "Bring your data to this phone?".
  Future<void> _offer() async {
    setState(() => _busy = true);
    final consent = await _restore.readAccount();
    if (!mounted) return;
    setState(() => _busy = false);
    if (consent == null) return; // The page now says why (failed or no data).
    final answer = await withSheets(
      () => showNouriSheet<RestoreAnswer>(context, RestoreConsentSheet(account: consent)),
    );
    if (!mounted || answer == null) return;
    if (answer.consent case final wanted?) {
      await _bring(wanted);
    } else {
      await _instead();
    }
  }

  Future<void> _bring(SyncConsent consent) async {
    final ok = await _restore.bring(consent);
    if (!mounted) return;
    if (ok) {
      context.go(Routes.setup(SetupStep.consent));
    } else if (ref.read(setupRestoreProvider) == null) {
      // Case j: the account's birth date is under 16. This phone keeps nothing; the person is signed out.
      Router.neglect(context, () => context.go(Routes.setupTooYoung()));
    }
  }

  /// "Set up this phone instead": signed in, sync off here, setup as on a new phone.
  Future<void> _instead() async {
    setState(() => _busy = true);
    await _restore.decline();
    if (!mounted) return;
    setState(() => _busy = false);
    continueFrom(context, ref, SetupStep.start, editing: false);
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    await _restore.signOut();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _retry() async {
    final restore = ref.read(setupRestoreProvider);
    // A failure after "Bring my data" retries the restore with the account's choices; one before it reads them again.
    if (restore != null && restore.stage == RestoreStage.failed && ref.read(syncControllerProvider).deviceOn) {
      await _bring(ref.read(syncControllerProvider).consent);
    } else {
      await _offer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final restore = ref.watch(setupRestoreProvider);
    final status = ref.watch(accountStatusProvider);
    final invite = ref.watch(pendingInviteProvider) != null;
    final email = status is SignedIn ? status.email : null;
    final inviteNote = [if (invite) const NouriNote(text: startInviteNote)];
    Widget button(String label, VoidCallback? onPressed, {bool primary = false}) => NouriButton(
      label: label,
      variant: primary ? NouriButtonVariant.primary : NouriButtonVariant.secondary,
      expand: true,
      onPressed: _busy ? null : onPressed,
    );
    if (restore == null || email == null) {
      return SetupPage(
        step: SetupStep.start,
        editing: false,
        eyebrow: 'Bun venit · Welcome',
        title: 'Have you used Nouri before?',
        why: startWhy,
        onContinue: null,
        actions: const [],
        children: [
          OptionList<StartChoice>(
            options: const [
              (
                value: StartChoice.newHere,
                label: 'New to Nouri',
                detail: 'Set up this phone: a few questions, one at a time.',
              ),
              (
                value: StartChoice.existing,
                label: 'I already use Nouri on another device',
                detail: 'Sign in to bring your answers here instead of setting up again.',
              ),
            ],
            // Neither is pre-selected (05 S1).
            selected: null,
            onChanged: (choice) => unawaited(_choose(choice)),
          ),
          if (invite) ...[const SizedBox(height: NouriSpace.x16), ...inviteNote],
        ],
      );
    }
    final (title, lead, body, actions) = switch (restore.stage) {
      RestoreStage.consent || RestoreStage.declined => (
        'Have you used Nouri before?',
        'Signed in as $email.',
        inviteNote,
        [
          button('Bring my data here', () => unawaited(_offer()), primary: true),
          button('Set up this phone instead', () => unawaited(_instead())),
          button('Sign out', () => unawaited(_signOut())),
        ],
      ),
      RestoreStage.restoring => (
        'Getting your answers from your account…',
        null,
        <Widget>[const Center(child: CircularProgressIndicator(color: NouriColors.olive))],
        <Widget>[],
      ),
      RestoreStage.failed => (
        restoreFailedTitle,
        restoreFailedLead,
        inviteNote,
        [
          button('Try again', () => unawaited(_retry()), primary: true),
          button('Set up this phone instead', () => unawaited(_instead())),
        ],
      ),
      RestoreStage.noData => (
        noDataTitle,
        noDataLead,
        [Text(mistakenSignInNote, style: NouriText.caption.copyWith(color: NouriColors.textMuted)), ...inviteNote],
        [
          button('Try again', () => unawaited(_offer()), primary: true),
          button('Set up this phone', () => unawaited(_instead())),
          button('Sign out', () => unawaited(_signOut())),
        ],
      ),
      // Back from Consent after a restore (S5.9 R11): a second restore would replace answers given here since.
      RestoreStage.restored => (
        'Have you used Nouri before?',
        'Signed in as $email. Your data is on this phone.',
        [if (!restore.setupFromAccount) const NouriNote(text: noSetupAnswersNote), ...inviteNote],
        [
          button('Continue', () => continueFrom(context, ref, SetupStep.start, editing: false), primary: true),
          button('Sign out', () => unawaited(_signOut())),
        ],
      ),
    };
    return SetupPage(
      step: SetupStep.start,
      editing: false,
      eyebrow: 'Bun venit · Welcome',
      title: title,
      lead: lead,
      why: restore.stage == RestoreStage.restoring ? null : startWhy,
      onContinue: null,
      actions: actions,
      children: [
        if (_busy) const LinearProgressIndicator(color: NouriColors.olive),
        ...body,
      ],
    );
  }
}

/// Closes the sheets a setup step opened when the step itself goes, e.g. on the browser's Back while a sheet is open
/// (S5 review: the sign-in sheet stayed over the Language page and its buttons did nothing). Setup steps share one
/// route (`/setup/:step`), so the router updates that page in place and the sheets above it would stay.
mixin SheetsCloseWithStep<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  int _sheets = 0;
  NavigatorState? _root;

  /// Runs [open], which shows one or more sheets, so that they close if this step goes meanwhile.
  Future<R> withSheets<R>(Future<R> Function() open) async {
    _root = Navigator.of(context, rootNavigator: true);
    _sheets++;
    try {
      return await open();
    } finally {
      _sheets--;
    }
  }

  @override
  void dispose() {
    final root = _root;
    if (_sheets > 0 && root != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (root.mounted) root.popUntil((route) => route is! PopupRoute);
      });
    }
    super.dispose();
  }
}

/// "I already use Nouri on another device": Google or email (S5.2). Pops a [SignInMethod]; Back or close return to
/// Start with nothing stored (S5.9 R10).
class StartSignInSheet extends StatelessWidget {
  const StartSignInSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return SheetScroll(
      child: NouriSheet(
        title: 'Sign in to bring your data',
        subtitle: 'With the account you use on your other device.',
        children: [
          NouriButton(label: 'Continue with Google', expand: true, onPressed: () => navigator.pop(SignInMethod.google)),
          NouriButton(
            label: 'Sign in with email',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => navigator.pop(SignInMethod.email),
          ),
          Text(signInWhere, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
          const NouriNote(text: 'New to Nouri? Close this and choose "New to Nouri" instead.'),
        ],
      ),
    );
  }
}

/// Under "Bring your data to this phone?" (S5.2, reworded by the S5 review: everyday data cannot be changed here).
const restoreSheetSubtitle =
    "These are your account's sync choices. Change any health kind here; it then changes on every device.";

/// The everyday row of the restore sheet: on, and why it is not a switch.
const restoreEverydayLine = 'On in your account: needed to bring anything here.';

/// What the restore sheet answered: bring the data with [consent], or (null) set up this phone instead.
typedef RestoreAnswer = ({SyncConsent? consent});

/// "Bring your data to this phone?" (S5.2): the account's sync choices, pre-set from the account (its own earlier
/// choice, labelled "On in your account"). Switching a kind off deletes it from the account when the data is brought
/// (consent is the account's); switching one on asks with that kind's own words first. Pops a [RestoreAnswer].
class RestoreConsentSheet extends ConsumerStatefulWidget {
  const RestoreConsentSheet({super.key, required this.account});

  /// The account's sync choices as read from the server.
  final SyncConsent account;

  @override
  ConsumerState<RestoreConsentSheet> createState() => _RestoreConsentSheetState();
}

class _RestoreConsentSheetState extends ConsumerState<RestoreConsentSheet> {
  late Set<HealthKind> _kinds = {...widget.account.kinds};

  Future<void> _tap(HealthKind kind) async {
    if (_kinds.contains(kind)) {
      setState(() => _kinds = {..._kinds}..remove(kind));
      return;
    }
    if (widget.account.kinds.contains(kind)) {
      // Back on as the account has it: no new consent.
      setState(() => _kinds = {..._kinds, kind});
      return;
    }
    final yes = await showNouriSheet<bool>(context, AddHealthKindSheet(kind: kind, apply: false));
    if (yes == true && mounted) setState(() => _kinds = {..._kinds, kind});
  }

  String _line(HealthKind kind) {
    final inAccount = widget.account.kinds.contains(kind);
    final on = _kinds.contains(kind);
    if (inAccount && !on) return 'Deleted from your account when you choose Bring my data. Your other devices keep it.';
    if (!inAccount && on) return '${healthKindLine(kind).en}. $healthKindConsentLine';
    return '${healthKindLine(kind).en}. ${inAccount ? 'On in your account' : 'Off in your account'}';
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return SheetScroll(
      child: NouriSheet(
        title: 'Bring your data to this phone?',
        subtitle: restoreSheetSubtitle,
        children: [
          // Everyday data is what brings anything, so it is not a switch here (S5 review: an enabled switch that did
          // nothing); "Set up this phone instead" is the way to bring nothing.
          NouriCard(
            padding: const EdgeInsets.all(NouriSpace.x16),
            child: Semantics(
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: NouriSpace.x4,
                children: [
                  Text('Everyday data', style: NouriText.bodyStrong),
                  Text(
                    '$everydaySummary. $restoreEverydayLine',
                    style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          Text('Health answers, kind by kind', style: NouriText.bodyStrong),
          NouriCard(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
            child: Column(
              children: [
                for (final (i, kind) in HealthKind.values.indexed) ...[
                  if (i > 0) const CardDivider(),
                  SettingsSwitchRow(
                    title: healthKindTitle(kind).en,
                    subtitle: _line(kind),
                    value: _kinds.contains(kind),
                    onTap: () => unawaited(_tap(kind)),
                  ),
                ],
              ],
            ),
          ),
          Text(
            'To keep your account as it is and bring nothing here, choose "Set up this phone instead". Safety notes '
            'never leave a phone.',
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
          NouriButton(
            label: 'Bring my data',
            expand: true,
            onPressed: () => navigator.pop<RestoreAnswer>((consent: SyncConsent(everyday: true, health: _kinds))),
          ),
          NouriButton(
            label: 'Set up this phone instead',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => navigator.pop<RestoreAnswer>((consent: null)),
          ),
        ],
      ),
    );
  }
}

const accountStepWhy =
    'now that your answers exist, you can choose where they are kept. Nothing is sent until you sign in and switch '
    'sync on.';

const accountInviteNote =
    'To join the household you were invited to, you need an account. "Later" keeps the invite in Me.';

/// "Keep your data in an account?" (S5.2): optional, after Reminders and before You're set.
class AccountStep extends ConsumerStatefulWidget {
  const AccountStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<AccountStep> createState() => _AccountStepState();
}

class _AccountStepState extends ConsumerState<AccountStep> with SheetsCloseWithStep {
  bool _busy = false;

  void _next() => continueFrom(context, ref, SetupStep.account, editing: false);

  Future<void> _signIn(SignInMethod method) async {
    setState(() => _busy = true);
    final signedIn = await withSheets(
      () async => method == SignInMethod.google
          ? await signInWithGoogle(context, ref)
          : await showNouriSheet<bool>(context, const EmailSignInSheet()) ?? false,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!signedIn) return;
    await _turnOn();
  }

  /// The consent sheet (S5.5, every kind off on a new account); "Not now" leaves the person signed in with sync off.
  Future<void> _turnOn() async {
    await withSheets(() => offerSync(context, ref));
    if (mounted) _next();
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(accountStatusProvider);
    final syncing = ref.watch(syncingHereProvider);
    final invite = ref.watch(pendingInviteProvider) != null;
    Widget button(String label, VoidCallback onPressed, {bool primary = false}) => NouriButton(
      label: label,
      variant: primary ? NouriButtonVariant.primary : NouriButtonVariant.secondary,
      expand: true,
      onPressed: _busy ? null : onPressed,
    );
    final later = button('Later (Me › Account)', _next);
    final (lead, actions) = switch (status) {
      SignedIn(:final email) when syncing => ('Signed in as $email. Sync is on.', [button('Continue', _next)]),
      SignedIn(:final email) => (
        'Signed in as $email. Sync is off.',
        [button('Turn on sync…', () => unawaited(_turnOn()), primary: true), later],
      ),
      _ => (
        'Optional. With an account you can use Nouri on another device or share a household. Without one, '
            'everything stays on this phone.',
        [
          button('Continue with Google', () => unawaited(_signIn(SignInMethod.google)), primary: true),
          button('Use email', () => unawaited(_signIn(SignInMethod.email))),
          later,
        ],
      ),
    };
    Widget card(String title, String text) => NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          Text(title, style: NouriText.bodyStrong),
          Text(text, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
        ],
      ),
    );
    return SetupPage(
      step: SetupStep.account,
      editing: false,
      title: 'Keep your data in an account?',
      lead: lead,
      why: accountStepWhy,
      onContinue: null,
      actions: actions,
      children: [
        card(
          'Can go to your account',
          'Everyday data, only if you switch sync on: ${everydaySummary[0].toLowerCase()}${everydaySummary.substring(1)}.',
        ),
        const SizedBox(height: NouriSpace.x12),
        card(
          'Health answers',
          'Off unless you switch on each kind yourself: body; conditions, medicines and eating answers; food '
              'preferences, allergies and beliefs; day notes and chat.',
        ),
        const SizedBox(height: NouriSpace.x12),
        card(
          'Never leaves this phone',
          "Safety notes, what opened an eating check-in, the AI helper's family code, eater cards you have not shared, and this "
              "phone's notifications.",
        ),
        const SizedBox(height: NouriSpace.x12),
        Text(signInWhere, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
        if (invite) ...[const SizedBox(height: NouriSpace.x12), const NouriNote(text: accountInviteNote)],
      ],
    );
  }
}
