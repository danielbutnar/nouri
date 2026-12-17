// The household for a signed-in person in a build with a backend (phase 5
// spec, "Household"; 0014; 0013 Q11): start one or join one, invite with a
// code and a link, the members with the labels each chose, eater cards with
// the share confirmation, the prices switch, leaving, and the owner removing
// someone. The default and demo builds never show this (household_screen.dart
// keeps their old view).
//
// Behaviour evidence (research/household §3.5, §3.6; 0012; 0014):
// - members see names, initials and the rule labels each chose, never
//   reasons, numbers, logs, weight or screening (0014 decision 3; §3.5);
// - labels are chosen by the member from neutral options first, because a
//   rule can reveal its reason (pregnancy, medicines; §3.5 "Inference leak");
// - leaving asks no reason and tells nobody why (H6);
// - no ranking, streak or comparison of members (H3; 0012 no-guilt rule):
//   members are listed owner first, then by name;
// - each adult gives their own explicit consent before anything is shared
//   (0014 decision 7; GDPR Art. 9, research §3.3-3.4).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../common/clipboard.dart';
import '../../design/design.dart';
import '../chat_me/widgets/member_avatar.dart';
import '../chat_me/widgets/settings_rows.dart';
import '../chat_me/widgets/sheets.dart';
import '../onboarding/profile_state.dart';
import '../onboarding/widgets/setup_page.dart';
import 'household_sync.dart';

/// What a household shares and never shares: the facts the consent is about.
const householdShares =
    'Members see your name and initials, the rule labels you choose (you can choose none), what is put on the '
    'shared shopping list and its ticks (never who ticked), and eater cards someone confirmed may be shared.';

const householdNeverShares =
    'They never see your meals, numbers, weight, health answers, notes, chat or your private shelf: items on your '
    'own list stay only yours until you share them.';

const householdWhere =
    'The household is kept with your Nouri account on Google Firebase, stored in the EU, in Warsaw; your sign-in is '
    'processed in the US by Google. You can leave at any time: you are out at once and nobody is told why.';

/// Where Nouri is published (GitHub Pages): the invite link on phones and desktops, which have no page address.
const publicAppAddress = 'https://danielbutnar.github.io/nouri/';

/// The person's name for the household: from setup, else empty.
String profileName(WidgetRef ref) => ref.read(profileProvider).name.trim();

String initialsOf(String name) {
  final t = name.trim();
  return t.isEmpty ? '?' : String.fromCharCode(t.runes.first).toUpperCase();
}

/// An engine member for [MemberAvatar].
Member avatarMember(HouseholdMember m, {required bool self}) => Member(
  id: m.uid,
  name: m.name,
  initials: m.initials,
  role: self ? MemberRole.owner : MemberRole.adult,
  portions: 1,
);

/// The household body under the Household title, for a synced person. [potCard] is the household screen's pot.
class SyncedHouseholdBody extends ConsumerStatefulWidget {
  const SyncedHouseholdBody({super.key, required this.potCard});

  final Widget potCard;

  @override
  ConsumerState<SyncedHouseholdBody> createState() => _SyncedHouseholdBodyState();
}

class _SyncedHouseholdBodyState extends ConsumerState<SyncedHouseholdBody> {
  @override
  void initState() {
    super.initState();
    // Read the household each time the screen opens (the shop tab may keep the polling alive meanwhile).
    unawaited(ref.read(householdSyncProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(householdLiveProvider);
    final view = ref.watch(householdSyncProvider);
    if (!view.loaded) {
      return const _Padded(child: NouriNote(text: 'Reading your household…'));
    }
    if (!view.inHousehold) return _NoHousehold(problem: view.problem, removedFrom: view.removedFrom);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (view.problem case final p?) _Padded(child: NouriNote(text: p)),
        if (view.problem != null) const SizedBox(height: NouriSpace.x16),
        widget.potCard,
        const GroupLabel('Members'),
        const _MembersCard(),
        const SizedBox(height: NouriSpace.x12),
        _Padded(
          child: NouriButton(
            label: 'Invite someone',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => showNouriSheet(context, const InviteSheet()),
          ),
        ),
        const GroupLabel('Eater cards'),
        const _EaterCards(),
        const GroupLabel('Shared list'),
        _Padded(
          child: NouriCard(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
            child: SettingsSwitchRow(
              title: 'Hide prices on the shared list',
              subtitle: 'For everyone in the household. Your own list keeps its prices.',
              value: view.hidePrices,
              onTap: () => ref.read(householdSyncProvider.notifier).setHidePrices(!view.hidePrices),
            ),
          ),
        ),
        const SizedBox(height: NouriSpace.x24),
        _Padded(
          child: NouriButton(
            label: 'Leave the household',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => showNouriSheet(context, const LeaveSheet()),
          ),
        ),
      ],
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
    child: child,
  );
}

/// Not in a household: start one, or join with a code.
class _NoHousehold extends ConsumerStatefulWidget {
  const _NoHousehold({this.problem, this.removedFrom});
  final String? problem;
  final String? removedFrom;

  @override
  ConsumerState<_NoHousehold> createState() => _NoHouseholdState();
}

class _NoHouseholdState extends ConsumerState<_NoHousehold> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  String? _codeError;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    await showNouriSheet<bool>(context, CreateHouseholdSheet(name: name.isEmpty ? 'Home' : name));
  }

  void _join() {
    final code = normalizeInviteCode(_code.text);
    if (code == null) {
      setState(() => _codeError = 'Type all 26 letters and digits of the code, or open the link you were sent.');
      return;
    }
    setState(() => _codeError = null);
    context.push('/join/$code');
  }

  @override
  Widget build(BuildContext context) {
    return _Padded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x16,
        children: [
          if (widget.removedFrom case final name?) RemovedFromHouseholdNote(name: name),
          if (widget.problem case final p?) NouriNote(text: p),
          NouriCard(
            padding: const EdgeInsets.all(NouriSpace.x16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NouriSpace.x12,
              children: [
                Text('Start a household', style: NouriText.title),
                Text(
                  'Share a shopping list with the people you eat with. Each adult uses their own account; '
                  'children get an eater card. Everything else stays yours.',
                  style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
                ),
                SetupField(label: 'Household name', controller: _name, hint: 'Home'),
                NouriButton(label: 'Start a household', expand: true, onPressed: _create),
              ],
            ),
          ),
          NouriCard(
            padding: const EdgeInsets.all(NouriSpace.x16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NouriSpace.x12,
              children: [
                Text('Join with a code', style: NouriText.title),
                SetupField(
                  label: 'Invite code',
                  controller: _code,
                  hint: 'ABCD-EFGH-…',
                  error: _codeError,
                  onSubmitted: (_) => _join(),
                ),
                NouriButton(label: 'Continue', variant: NouriButtonVariant.secondary, expand: true, onPressed: _join),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The consent block shared by "Start a household" and joining (0014 decision 7): what is shared, what never is,
/// where it is kept, and a tick the person sets themself (never pre-ticked).
class HouseholdConsent extends StatelessWidget {
  const HouseholdConsent({super.key, required this.agreed, required this.onChanged, this.householdName});

  final bool agreed;
  final ValueChanged<bool> onChanged;
  final String? householdName;

  @override
  Widget build(BuildContext context) {
    final muted = NouriText.body.copyWith(color: NouriColors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x12,
      children: [
        Text(householdShares, style: muted),
        Text(householdNeverShares, style: muted),
        Text(householdWhere, style: muted),
        Text(
          'Some labels can say something about your health or beliefs, so this needs your own yes. Nobody can give '
          'it for you.',
          style: muted,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: NouriCheckChip(
            label: householdName == null
                ? 'I agree to share this with the household'
                : 'I agree to share this with $householdName',
            checked: agreed,
            onTap: () => onChanged(!agreed),
          ),
        ),
      ],
    );
  }
}

/// "Start a household": the creator's own consent, then create.
class CreateHouseholdSheet extends ConsumerStatefulWidget {
  const CreateHouseholdSheet({super.key, required this.name});
  final String name;

  @override
  ConsumerState<CreateHouseholdSheet> createState() => _CreateHouseholdSheetState();
}

class _CreateHouseholdSheetState extends ConsumerState<CreateHouseholdSheet> {
  bool _agreed = false;
  bool _busy = false;
  String? _error;

  Future<void> _create() async {
    setState(() => _busy = true);
    final name = profileName(ref);
    final problem = await ref
        .read(householdSyncProvider.notifier)
        .create(
          name: widget.name,
          me: MemberProfile(name: name.isEmpty ? 'Me' : name, initials: initialsOf(name.isEmpty ? 'Me' : name)),
        );
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) => SheetScroll(
    child: NouriSheet(
      title: 'Start "${widget.name}"',
      subtitle: 'You can invite others next.',
      children: [
        HouseholdConsent(agreed: _agreed, onChanged: (v) => setState(() => _agreed = v)),
        if (_error case final e?) Text(e, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
        NouriButton(
          label: _busy ? 'One moment…' : 'Start the household',
          expand: true,
          onPressed: _agreed && !_busy ? _create : null,
        ),
      ],
    ),
  );
}

/// The members: avatar, name and the labels each chose. The owner can remove others; each person edits their own
/// labels.
class _MembersCard extends ConsumerWidget {
  const _MembersCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(householdSyncProvider);
    return _Padded(
      child: NouriCard(
        padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
        child: Column(
          children: [
            for (final (i, m) in view.members.indexed)
              Container(
                padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
                foregroundDecoration: i == 0
                    ? null
                    : const BoxDecoration(
                        border: Border(top: BorderSide(color: NouriColors.lineDivider)),
                      ),
                child: Row(
                  spacing: NouriSpace.x12,
                  children: [
                    MemberAvatar(member: avatarMember(m, self: m.uid == view.uid)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: NouriSpace.x2,
                        children: [
                          Text(m.uid == view.uid ? '${m.name} (you)' : m.name, style: NouriText.bodyStrong),
                          Text(
                            m.labels.isEmpty ? 'No labels shared' : m.labels.join(' · '),
                            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (m.uid == view.uid)
                      NouriButton(
                        label: 'Labels',
                        semanticLabel: 'Your labels in the household',
                        size: NouriButtonSize.small,
                        variant: NouriButtonVariant.secondary,
                        onPressed: () => showNouriSheet(context, LabelSheet(current: m.labels)),
                      )
                    else if (view.isOwner)
                      NouriButton(
                        label: 'Remove',
                        semanticLabel: 'Remove ${m.name} from the household',
                        size: NouriButtonSize.small,
                        variant: NouriButtonVariant.secondary,
                        onPressed: () => showNouriSheet(context, RemoveSheet(member: m)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The label chooser (research §3.5 R7): neutral options first, then specific ones; none is fine.
class LabelSheet extends ConsumerStatefulWidget {
  const LabelSheet({super.key, required this.current});
  final List<String> current;

  @override
  ConsumerState<LabelSheet> createState() => _LabelSheetState();
}

class _LabelSheetState extends ConsumerState<LabelSheet> {
  late final Set<String> _chosen = {...widget.current.where(householdLabels.contains)};
  late final List<String> _legacy = [...widget.current.where((l) => !householdLabels.contains(l))];
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    setState(() => _busy = true);
    final ordered = <String>{
      for (final l in [...neutralLabels, ...specificLabels])
        if (_chosen.contains(l)) l,
    }.take(MemberProfile.maxLabels).toList();
    final problem = await ref.read(householdSyncProvider.notifier).setLabels(ordered);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _busy = false;
        _error = problem;
      });
    }
  }

  Widget _chips(List<String> labels) => Wrap(
    spacing: NouriSpace.x8,
    runSpacing: NouriSpace.x8,
    children: [
      for (final l in labels)
        NouriCheckChip(
          label: l,
          checked: _chosen.contains(l),
          onTap: () => setState(() => _chosen.contains(l) ? _chosen.remove(l) : _chosen.add(l)),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => SheetScroll(
    child: NouriSheet(
      title: 'What the household sees',
      subtitle: 'Labels help whoever cooks. Never the reason: choose a general one if you prefer.',
      children: [
        const Eyebrow('General'),
        _chips(neutralLabels),
        const Eyebrow('Specific'),
        _chips(specificLabels),
        // A label chosen earlier that is no longer offered (the pre-round-1 "Fasting days", which can reveal religion):
        // shown, so the member sees what the household sees, and taken off at this save, since the household only
        // accepts today's options (review round 2; 0003 part 6: consent can be withdrawn).
        if (_legacy.isNotEmpty) ...[
          const Eyebrow('Chosen earlier'),
          Text(
            '${_legacy.join(', ')}: no longer offered. ${_legacy.length == 1 ? 'It is' : 'They are'} taken off when '
            'you save.',
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
        ],
        if (_error case final e?) Text(e, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
        NouriButton(label: _busy ? 'One moment…' : 'Save', expand: true, onPressed: _busy ? null : _save),
      ],
    ),
  );
}

/// The invite: a code to read out and a link to send, valid 7 days.
class InviteSheet extends ConsumerStatefulWidget {
  const InviteSheet({super.key, this.appBase});

  /// The app's address for the link; the page's own address when null.
  final String? appBase;

  @override
  ConsumerState<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<InviteSheet> {
  HouseholdInvite? _invite;
  bool _failed = false;
  String? _copied;

  @override
  void initState() {
    super.initState();
    unawaited(_make());
  }

  Future<void> _make() async {
    final invite = await ref.read(householdSyncProvider.notifier).invite();
    if (!mounted) return;
    setState(() {
      _invite = invite;
      _failed = invite == null;
    });
  }

  /// The app's own address on the web (e.g. `https://…/nouri/`); the public site elsewhere.
  String get _base {
    if (widget.appBase case final b?) return b;
    if (!kIsWeb) return publicAppAddress;
    final uri = Uri.base;
    return '${uri.origin}${uri.path}';
  }

  Future<void> _copy(String what, String text) async {
    final ok = await copyText(text);
    if (!mounted) return;
    // No "select it yourself" (review round 1): the text cannot be selected in the web build, and selecting would copy
    // through the same clipboard that just refused. The code is short enough to type, in any letter case, with or
    // without the dashes (normalizeInviteCode).
    setState(
      () => _copied = ok
          ? '$what copied.'
          : "Couldn't copy here. The other person can type the code instead: Household › Join with a code.",
    );
  }

  @override
  Widget build(BuildContext context) {
    final invite = _invite;
    return SheetScroll(
      child: NouriSheet(
        title: 'Invite someone',
        subtitle: 'For an adult with their own Nouri account. Valid for 7 days.',
        children: [
          if (_failed)
            NouriNote(text: ref.watch(householdSyncProvider).problem ?? "Couldn't make an invite. Try again.")
          else if (invite == null)
            const NouriNote(text: 'Making an invite…')
          else ...[
            const Eyebrow('Code'),
            Text(groupedInviteCode(invite.code), style: NouriText.title),
            const Eyebrow('Link'),
            Text(invite.link(_base), style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
            Text(
              'Anyone with this code can join until ${_dateText(invite.expiresAt.toLocal())}. Send it only to the '
              'person you mean.',
              style: NouriText.caption.copyWith(color: NouriColors.textMuted),
            ),
            if (_copied case final c?) Text(c, style: NouriText.caption.copyWith(color: NouriColors.oliveDeep)),
            NouriButton(label: 'Copy the link', expand: true, onPressed: () => _copy('Link', invite.link(_base))),
            NouriButton(
              label: 'Copy the code',
              variant: NouriButtonVariant.secondary,
              expand: true,
              onPressed: () => _copy('Code', invite.code),
            ),
          ],
        ],
      ),
    );
  }
}

String _dateText(DateTime d) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${months[d.month - 1]}';
}

/// Leaving: one question, no reason asked, nobody told why (research H6).
class LeaveSheet extends ConsumerStatefulWidget {
  const LeaveSheet({super.key});

  @override
  ConsumerState<LeaveSheet> createState() => _LeaveSheetState();
}

class _LeaveSheetState extends ConsumerState<LeaveSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _leave() async {
    setState(() => _busy = true);
    final problem = await ref.read(householdSyncProvider.notifier).leave();
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _busy = false;
        _error = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = ref.watch(householdSyncProvider.select((v) => v.members.length <= 1));
    return NouriSheet(
      title: 'Leave the household?',
      showClose: false,
      children: [
        Text(
          last
              ? 'You are the last one in it, so the household, its shared list and shared eater cards are deleted. '
                    'Your own data stays with you.'
              // No shared plan screen exists yet, so none is named (review round 2); the eater cards the leaver
              // shared leave with them (HouseholdClient.leave, _dropTraces), which the sheet says (0003 part 6).
              : 'You stop seeing the shared list at once. Nobody is told why. Any eater cards you shared leave the '
                    'household too. Your own data, your private shelf and your eater cards on this phone stay with you.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        if (_error case final e?) Text(e, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
        Row(
          spacing: NouriSpace.x12,
          children: [
            Expanded(
              child: NouriButton(
                label: 'Stay',
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: Navigator.of(context).pop,
              ),
            ),
            Expanded(
              child: NouriButton(
                label: _busy ? 'One moment…' : 'Leave',
                variant: NouriButtonVariant.destructive,
                expand: true,
                onPressed: _busy ? null : _leave,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The owner removes a member. The server keeps them out from then on, whatever invite they hold (F1: a removed
/// marker the rules check at every join); the invites they made stop working and are deleted.
class RemoveSheet extends ConsumerStatefulWidget {
  const RemoveSheet({super.key, required this.member});
  final HouseholdMember member;

  @override
  ConsumerState<RemoveSheet> createState() => _RemoveSheetState();
}

class _RemoveSheetState extends ConsumerState<RemoveSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _remove() async {
    setState(() => _busy = true);
    final problem = await ref.read(householdSyncProvider.notifier).remove(widget.member.uid);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _busy = false;
        _error = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) => NouriSheet(
    title: 'Remove ${widget.member.name}?',
    showClose: false,
    children: [
      Text(
        '${widget.member.name} stops seeing the shared list and cannot join again, not even with an invite. Any '
        'eater cards ${widget.member.name} shared leave the household too, and the invites ${widget.member.name} '
        'made stop working.',
        style: NouriText.body.copyWith(color: NouriColors.textSecondary),
      ),
      if (_error case final e?) Text(e, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
      Row(
        spacing: NouriSpace.x12,
        children: [
          Expanded(
            child: NouriButton(
              label: 'Keep',
              variant: NouriButtonVariant.secondary,
              expand: true,
              onPressed: Navigator.of(context).pop,
            ),
          ),
          Expanded(
            child: NouriButton(
              label: _busy ? 'One moment…' : 'Remove',
              variant: NouriButtonVariant.destructive,
              expand: true,
              onPressed: _busy ? null : _remove,
            ),
          ),
        ],
      ),
    ],
  );
}

// ---- eater cards ----

class _EaterCards extends ConsumerWidget {
  const _EaterCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(localEatersProvider);
    final shared = ref.watch(householdSyncProvider.select((v) => v.eaters));
    final sharedIds = {for (final c in shared) c.id};
    final localIds = {for (final c in local) c.id};
    final cards = [
      for (final c in local) (card: c, shared: sharedIds.contains(c.id), mine: true),
      for (final c in shared)
        if (!localIds.contains(c.id)) (card: c, shared: true, mine: false),
    ];
    return _Padded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x12,
        children: [
          for (final e in cards) _EaterTile(card: e.card, shared: e.shared, mine: e.mine),
          NouriButton(
            label: 'Add an eater card',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => showNouriSheet(context, const EaterCardSheet()),
          ),
          Text(
            'For children under 16 and people who don\'t use Nouri: food facts only, never numbers or weights. A card '
            'stays on this phone until you share it.',
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// The eater card's `fasting` yes/no, in the neutral words research/household 3.4 prescribes.
const eaterMeatFreeDays = 'Avoids meat on some days';

String eaterFacts(EaterCardData c) {
  final parts = [
    if (c.allergies.isNotEmpty) 'Allergies: ${c.allergies.join(', ')}',
    if (c.avoid.isNotEmpty) 'Skips: ${c.avoid.join(', ')}',
    // A neutral wording: "fasting" can reveal religious belief (Art. 9; research/household 3.4 mitigation, review
    // round 1). The stored field stays a yes/no.
    if (c.fasting) eaterMeatFreeDays,
  ];
  return parts.isEmpty ? 'No food facts yet' : parts.join(' · ');
}

class _EaterTile extends ConsumerWidget {
  const _EaterTile({required this.card, required this.shared, required this.mine});

  final EaterCardData card;
  final bool shared;

  /// The card is on this phone (this person made it or copied it here).
  final bool mine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.read(householdSyncProvider.notifier);
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          Row(
            spacing: NouriSpace.x12,
            children: [
              MemberAvatar(
                member: Member(
                  id: card.id,
                  name: card.nickname,
                  initials: initialsOf(card.nickname),
                  role: MemberRole.eaterCard,
                  portions: 1,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${card.nickname}, ${card.ageBand}', style: NouriText.bodyStrong),
                    Text(
                      shared ? 'Shared with the household' : 'Only on this phone',
                      style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Text(eaterFacts(card), style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
          if (!shared && mine) ...[
            NouriButton(
              label: 'Share with the household',
              semanticLabel: "Share ${card.nickname}'s card with the household",
              size: NouriButtonSize.small,
              variant: NouriButtonVariant.secondary,
              onPressed: () => showNouriSheet(context, ShareEaterSheet(card: card)),
            ),
            // The card holds someone else's allergies and fasting (Art. 9): the cook can always take it off the
            // phone again (0003 part 6, data minimisation; review of A4).
            NouriButton(
              label: 'Delete from this phone',
              semanticLabel: "Delete ${card.nickname}'s card from this phone",
              size: NouriButtonSize.small,
              variant: NouriButtonVariant.secondary,
              onPressed: () => showNouriSheet(context, DeleteEaterSheet(card: card)),
            ),
          ] else if (shared)
            NouriButton(
              label: 'Stop sharing',
              semanticLabel: "Stop sharing ${card.nickname}'s card",
              size: NouriButtonSize.small,
              variant: NouriButtonVariant.secondary,
              onPressed: () => sync.unshareEater(card.id),
            ),
        ],
      ),
    );
  }
}

/// "Delete {name}'s card from this phone?": keep or delete, like every other destructive step in Nouri ("Delete all
/// my data?", "Leave the household?", "Delete your account?"): a card cannot be got back once deleted (F3).
class DeleteEaterSheet extends ConsumerWidget {
  const DeleteEaterSheet({super.key, required this.card});

  final EaterCardData card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigator = Navigator.of(context);
    return NouriSheet(
      title: 'Delete ${card.nickname}\'s card?',
      showClose: false,
      children: [
        Text(
          'The card, with its allergies, foods skipped and meat-free days, is removed from this phone. It is not '
          'shared with the household, so this is its only copy. This can\'t be undone.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        Row(
          spacing: NouriSpace.x12,
          children: [
            Expanded(
              child: NouriButton(
                label: 'Keep it',
                variant: NouriButtonVariant.secondary,
                expand: true,
                onPressed: navigator.pop,
              ),
            ),
            Expanded(
              child: NouriButton(
                label: 'Delete',
                variant: NouriButtonVariant.destructive,
                expand: true,
                onPressed: () {
                  ref.read(localEatersProvider.notifier).remove(card.id);
                  navigator.pop();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A new eater card, kept on this phone.
class EaterCardSheet extends ConsumerStatefulWidget {
  const EaterCardSheet({super.key});

  @override
  ConsumerState<EaterCardSheet> createState() => _EaterCardSheetState();
}

class _EaterCardSheetState extends ConsumerState<EaterCardSheet> {
  final _name = TextEditingController();
  final _allergies = TextEditingController();
  final _avoid = TextEditingController();
  String _band = ageBands[1];
  bool _fasting = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _allergies.dispose();
    _avoid.dispose();
    super.dispose();
  }

  static List<String> _items(String text) => [
    for (final s in text.split(','))
      if (s.trim().isNotEmpty) s.trim(),
  ].take(30).toList();

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give the card a name or nickname.');
      return;
    }
    final id = 'e${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
    ref
        .read(localEatersProvider.notifier)
        .put(
          EaterCardData(
            id: id,
            nickname: name.length > 40 ? name.substring(0, 40) : name,
            ageBand: _band,
            allergies: _items(_allergies.text),
            avoid: _items(_avoid.text),
            fasting: _fasting,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SheetScroll(
    child: NouriSheet(
      title: 'Eater card',
      subtitle: 'Food facts only. It stays on this phone.',
      children: [
        SetupField(label: 'Name or nickname', controller: _name, error: _error),
        const Eyebrow('Age'),
        NouriSegmented<String>(
          segments: [for (final b in ageBands) (b, b)],
          selected: _band,
          onChanged: (b) => setState(() => _band = b),
        ),
        SetupField(label: 'Allergies (comma between)', controller: _allergies, hint: 'peanuts, egg'),
        SetupField(label: 'Skips (comma between)', controller: _avoid, hint: 'raw onion'),
        NouriCheckChip(label: eaterMeatFreeDays, checked: _fasting, onTap: () => setState(() => _fasting = !_fasting)),
        NouriButton(label: 'Save on this phone', expand: true, onPressed: _save),
      ],
    ),
  );
}

/// Sharing an eater card: allergies and fasting are Art. 9 data about someone else, so the cook confirms that the
/// person (or their parent) agreed (0014 premise correction; phase 5 spec "Eater cards").
class ShareEaterSheet extends ConsumerStatefulWidget {
  const ShareEaterSheet({super.key, required this.card});
  final EaterCardData card;

  @override
  ConsumerState<ShareEaterSheet> createState() => _ShareEaterSheetState();
}

class _ShareEaterSheetState extends ConsumerState<ShareEaterSheet> {
  bool _agreed = false;
  bool _busy = false;
  String? _error;

  Future<void> _share() async {
    setState(() => _busy = true);
    final problem = await ref.read(householdSyncProvider.notifier).shareEater(widget.card);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _busy = false;
        _error = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.card.nickname;
    // A 16+ card is an adult's: only they can agree, never a parent or another adult for them (0014 decision 7;
    // research/household §3.4: "one adult cannot give it for another adult"; review round 3).
    final adult = widget.card.ageBand == eaterAgeBands.last;
    final adultAgrees =
        'share it only if $name agreed. $name is an adult, so only they can agree: nobody else can agree for them.';
    return SheetScroll(
      child: NouriSheet(
        title: 'Share $name\'s card?',
        children: [
          Text(
            'Everyone in the household will see $name\'s card: ${eaterFacts(widget.card).toLowerCase()}. Allergies and '
            'fasting are sensitive information, so '
            '${adult ? adultAgrees : 'share it only if $name (or their parent) agreed.'}',
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
          NouriCheckChip(
            label: adult ? '$name agreed to share this' : '$name or their parent agreed',
            checked: _agreed,
            onTap: () => setState(() => _agreed = !_agreed),
          ),
          if (_error case final e?) Text(e, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
          NouriButton(
            label: _busy ? 'One moment…' : 'Share the card',
            expand: true,
            onPressed: _agreed && !_busy ? _share : null,
          ),
        ],
      ),
    );
  }
}

/// Tells a person the owner removed that they are out of the household, once, until they dismiss it or start or join
/// another (review round 3; research/behaviour/05 S4: say what happened and what stays theirs). On Household and on
/// Shop, where the shared list disappeared.
class RemovedFromHouseholdNote extends ConsumerWidget {
  const RemovedFromHouseholdNote({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        NouriNote(text: removedNote(name)),
        NouriButton(
          label: 'OK',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () => ref.read(householdSyncProvider.notifier).acknowledgeRemoval(),
        ),
      ],
    );
  }
}
