// Joining a household from a code or a link (`…/nouri/#/join/{code}`;
// phase 5 spec, "Household"). The joining adult sees what is shared and what
// never is, and gives their own explicit consent before their member
// document is written (0014 decision 7; GDPR Art. 9, research/household
// §3.3). The rules let nobody read the household before joining, so the
// screen can name it only afterwards (review of B1).
//
// Behaviour evidence: research/behaviour/05 S4 (support from people the person chooses, with explicit consent and
// only behaviour-level sharing, never numbers) and S1 (autonomy: joining is a choice, nothing pre-ticked); the
// consent itself is a legal requirement (0014 decision 7, GDPR Art. 9) (review round 1).
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../data/sync/sync_config.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../onboarding/profile_state.dart';
import '../onboarding/widgets/setup_page.dart';
import 'household_panel.dart';
import 'household_sync.dart';
import 'pending_invite.dart';

class JoinScreen extends ConsumerStatefulWidget {
  const JoinScreen({super.key, required this.code});

  /// As it came in the link or was typed.
  final String code;

  @override
  ConsumerState<JoinScreen> createState() => _JoinScreenState();
}

enum _Stage { checking, invalid, ready, joining }

class _JoinScreenState extends ConsumerState<JoinScreen> {
  final _name = TextEditingController();
  _Stage _stage = _Stage.checking;
  bool _agreed = false;
  String? _error;
  HouseholdInvite? _invite;

  String? get _code => normalizeInviteCode(widget.code);

  @override
  void initState() {
    super.initState();
    _name.text = ref.read(profileProvider).name.trim();
    // After this frame: the check keeps or forgets the invite on this phone (pending_invite.dart).
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_check()));
  }

  /// Which link the screen is checking: a second link opened in the same tab (a hash change) keeps this State, so
  /// everything about the first link is reset and a check still running for it is ignored (review round 2).
  int _generation = 0;

  @override
  void didUpdateWidget(JoinScreen old) {
    super.didUpdateWidget(old);
    if (old.code == widget.code) return;
    _generation++;
    setState(() {
      _stage = _Stage.checking;
      _invite = null;
      _agreed = false;
      _error = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_check()));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (!mounted) return;
    final generation = _generation;
    final code = _code;
    final pending = ref.read(pendingInviteProvider.notifier);
    if (code == null) {
      pending.forget(widget.code);
      setState(() => _stage = _Stage.invalid);
      return;
    }
    if (!ref.read(firebaseConfigProvider).enabled) {
      // No accounts in this build: nothing to keep the invite for.
      pending.forget();
      return;
    }
    if (!ref.read(householdSyncProvider).available) {
      // Not signed in: the invite is kept, and Me offers it again after sign-in (F3).
      pending.keep(code);
      return;
    }
    // Wait for the first read of the household (is the person already in one?).
    await ref.read(householdSyncProvider.notifier).refresh();
    if (!mounted || generation != _generation) return;
    if (ref.read(householdSyncProvider).inHousehold) {
      pending.forget(code);
      return;
    }
    HouseholdInvite? invite;
    String? problem;
    var removed = false;
    try {
      invite = await ref.read(householdSyncProvider.notifier).lookupInvite(code);
    } on Object catch (e) {
      problem = householdProblem(e);
      removed = e is HouseholdException && e.kind == HouseholdErrorKind.removed;
    }
    if (!mounted || generation != _generation) return;
    // A code that does not work (or a household that removed this person) is not offered again; one that failed to
    // load (offline) is.
    if ((invite == null && problem == null) || removed) pending.forget(code);
    setState(() {
      _invite = invite;
      _error = problem;
      _stage = invite == null ? _Stage.invalid : _Stage.ready;
    });
  }

  Future<void> _join() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Type the name the household will see.');
      return;
    }
    // Join only the invite of the link on screen now (review round 2: a replaced link must never be joined).
    final invite = _invite;
    if (invite == null || invite.code != _code) {
      setState(() => _error = 'This invite is still being checked. Try again in a moment.');
      return;
    }
    setState(() {
      _stage = _Stage.joining;
      _error = null;
    });
    final problem = await ref
        .read(householdSyncProvider.notifier)
        .join(
          invite.code,
          me: MemberProfile(name: name, initials: initialsOf(name)),
        );
    if (!mounted) return;
    if (problem == null) {
      ref.read(pendingInviteProvider.notifier).forget();
      context.go(Routes.household);
    } else {
      setState(() {
        _stage = _Stage.ready;
        _error = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(householdSyncProvider);
    final List<Widget> body;
    if (!view.available && !ref.watch(firebaseConfigProvider.select((c) => c.enabled))) {
      // The default (and demo) build has no accounts at all: "sign in first" would send the person to a sheet that
      // says sign-in is not here yet (review of A4).
      body = [
        const NouriNote(
          text:
              'This version of Nouri has no accounts yet, so it cannot join a household. Households come with '
              'sign-in and sync; until then everything stays on this phone.',
        ),
        NouriButton(label: 'Back to Today', expand: true, onPressed: () => context.go(Routes.today)),
      ];
    } else if (!view.available) {
      body = [
        const NouriNote(
          text:
              'To join a household, sign in first (Me › Account). Households need an account because the shared list '
              'is kept there. Nouri keeps this invite on this phone: after you sign in, open it from Me.',
        ),
        NouriButton(label: 'Go to Me', expand: true, onPressed: () => context.go(Routes.meAccount)),
      ];
    } else if (view.inHousehold) {
      body = [
        NouriNote(
          text:
              'You are already in a household (${view.info?.name ?? 'yours'}). Nouri keeps one household per person: '
              'leave it first, then open this link again.',
        ),
        NouriButton(label: 'Open your household', expand: true, onPressed: () => context.go(Routes.household)),
      ];
    } else {
      body = switch (_stage) {
        _Stage.checking => [const NouriNote(text: 'Checking the invite…')],
        _Stage.invalid => [
          NouriNote(
            text:
                _error ??
                'This invite does not work: it expired, was cancelled, or the code is not complete. Ask for a new one.',
          ),
          NouriButton(label: 'Back to Household', expand: true, onPressed: () => context.go(Routes.household)),
        ],
        _Stage.ready || _Stage.joining => [
          Text(
            'Someone invited you to their household in Nouri. Before you join, here is what it means.',
            style: NouriText.body,
          ),
          HouseholdConsent(agreed: _agreed, onChanged: (v) => setState(() => _agreed = v)),
          SetupField(label: 'Your name in the household', controller: _name),
          Text(
            'You can choose rule labels to share after joining, or none.',
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
          if (_error case final e?) Text(e, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
          NouriButton(
            label: _stage == _Stage.joining ? 'One moment…' : 'Join the household',
            expand: true,
            onPressed: _agreed && _stage == _Stage.ready ? _join : null,
          ),
          NouriButton(
            label: 'Not now',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () {
              ref.read(pendingInviteProvider.notifier).forget();
              context.go(Routes.today);
            },
          ),
        ],
      };
    }
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: NouriInsets.top(context)),
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: NouriIconButton(
                    icon: NouriIcons.back,
                    semanticLabel: 'Back',
                    onPressed: () => context.canPop() ? context.pop() : context.go(Routes.today),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: NouriSpace.x16,
                children: [
                  Semantics(
                    header: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: NouriSpace.x4,
                      children: [
                        const Eyebrow('Household invite'),
                        Text('Join a household', style: NouriText.display),
                      ],
                    ),
                  ),
                  ...body,
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
