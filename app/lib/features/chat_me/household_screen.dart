import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../account/account_state.dart';
import '../household/household_panel.dart';
import '../household/household_sync.dart';
import '../today_log/today_log_state.dart';
import 'household_state.dart';
import 'widgets/member_avatar.dart';

/// Household (0014): tonight's pot by member, who sees the shared plan and
/// list, and the eater card of the child. A household of one (everyone who
/// set Nouri up, until sync can invite others) sees an honest empty state.
class HouseholdScreen extends ConsumerWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(householdProvider);
    final eaters = members.where((m) => m.role == MemberRole.eaterCard);
    // Signed in to a build with a backend: the real household (phase 5). The
    // default and demo builds keep the view below unchanged.
    final synced = ref.watch(householdSyncProvider.select((v) => (v.available, v.info?.name)));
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
                    onPressed: () => context.canPop() ? context.pop() : context.go(Routes.me),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x4,
                  children: [
                    Eyebrow(
                      synced.$1 && synced.$2 != null
                          ? '${synced.$2} · ${members.length} ${members.length == 1 ? 'person' : 'people'}'
                          : cooksForOthers(members)
                          ? '${members.length} people · shared plan and list'
                          : 'Just you for now',
                    ),
                    Text('Household', style: NouriText.display),
                  ],
                ),
              ),
            ),
            const SizedBox(height: NouriSpace.x24),
            if (synced.$1)
              const SyncedHouseholdBody(potCard: _PotCard())
            else if (!cooksForOthers(members))
              const _JustYou()
            else ...[
              const _PotCard(),
              const GroupLabel('Members'),
              const _MembersCard(),
              Padding(
                padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
                child: Text(
                  'Switched on: they see the plan and the shopping list, never your notes or numbers.',
                  style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                ),
              ),
              for (final eater in eaters) ...[const SizedBox(height: NouriSpace.x24), _EaterCard(member: eater)],
            ],
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

/// The household of one: who Nouri plans for, and what comes with sync.
/// Nobody is made up and no invitation is pretended (0014; 0009).
class _JustYou extends ConsumerWidget {
  const _JustYou();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(householdProvider).single;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x16,
        children: [
          NouriCard(
            padding: const EdgeInsets.all(NouriSpace.x16),
            child: Row(
              spacing: NouriSpace.x12,
              children: [
                MemberAvatar(member: me),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(me.name, style: NouriText.bodyStrong),
                      Text(
                        'Plans and shops · ${potText([me])} a meal',
                        style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Signed out while still in a household (review round 2): the membership goes on on the server, so the
          // screen never says that nothing is shared.
          if (ref.watch(lastHouseholdProvider) case final name?)
            NouriNote(
              text:
                  'You are still a member of $name with your account: the others there see your name and the labels '
                  'you chose. Sign in (Me › Account) to leave it.',
            )
          // A build with accounts, signed out (review round 3): a household needs only sign-in, not sync, so the
          // default build's "comes with sync" would be untrue here; the way in is offered, as on the join screen.
          else if (ref.watch(authRepositoryProvider).available) ...[
            const NouriNote(
              text:
                  'To start or join a household, sign in first (Me › Account). Households need an account because '
                  'the shared list is kept there; sync can stay off. Until then Nouri plans, scales recipes and '
                  'writes the shopping list for you alone, and nothing is shared with anyone.',
            ),
            NouriButton(label: 'Go to Me', expand: true, onPressed: () => context.go(Routes.meAccount)),
          ] else
            const NouriNote(
              text:
                  'Inviting others comes with sync. Until then Nouri plans, scales recipes and writes the '
                  'shopping list for you alone, and nothing is shared with anyone.',
            ),
        ],
      ),
    );
  }
}

class _PotCard extends ConsumerWidget {
  const _PotCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(householdProvider);
    final tonight = ref.watch(tonightProvider);
    final dinner = tonight == null ? null : ref.watch(repositoryProvider).dish(tonight.dishId);
    final portions = potPortions(members);
    final pot = formatDecimal(portions);
    final controller = ref.read(householdProvider.notifier);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (dinner == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(NouriSpace.x16, NouriSpace.x16, NouriSpace.x16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Eyebrow("Tonight's pot"),
                    Text('Dinner is still open', style: NouriText.title),
                  ],
                ),
              )
            else
              SizedBox(
                height: 136,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Illustration.id(dinner.picture, alignment: Alignment.center),
                    const DecoratedBox(decoration: BoxDecoration(gradient: NouriColors.cardShade)),
                    Positioned(
                      left: NouriSpace.x16,
                      right: NouriSpace.x16,
                      bottom: NouriSpace.x12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Eyebrow("Tonight's pot", color: NouriColors.onPicture),
                          Text('${dinner.name} for $pot', style: NouriText.title.copyWith(color: NouriColors.surface)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NouriSpace.x8, horizontal: NouriSpace.x16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: NouriSpace.x8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Eyebrow('Who eats'),
                        SizedBox(width: 136, child: Center(child: Eyebrow('Servings to cook'))),
                      ],
                    ),
                  ),
                  for (final member in members)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x8),
                      child: Row(
                        spacing: NouriSpace.x12,
                        children: [
                          MemberAvatar(member: member),
                          Expanded(child: Text(member.name, style: NouriText.bodyStrong)),
                          NouriStepper(
                            value: formatDecimal(member.portions),
                            valueWidth: 48,
                            iconSize: 14,
                            // Pot wording only: the cook sets the pot, each
                            // adult's own log keeps their own portion (0014
                            // decision 5); never "less" tied to a person.
                            decrementLabel: 'Half a serving fewer in the pot (${member.name})',
                            incrementLabel: 'Half a serving more in the pot (${member.name})',
                            onDecrement: () => controller.less(member.id),
                            onIncrement: () => controller.more(member.id),
                          ),
                        ],
                      ),
                    ),
                  const CardDivider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: NouriSpace.x8),
                    child: Text(
                      "Tonight's recipe and the shopping list scale to $pot ${portions == 1 ? 'portion' : 'portions'}. "
                      'Only the pot changes: '
                      'what each adult logs stays their own.',
                      style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
                    ),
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

class _MembersCard extends ConsumerWidget {
  const _MembersCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(householdProvider);
    final controller = ref.read(householdProvider.notifier);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
        child: Column(
          children: [
            for (final (i, member) in members.indexed)
              // The divider sits on the row's top edge, as in the mockup
              // (`border-top` with `margin-top: -1px`).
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
                    MemberAvatar(member: member),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(member.name, style: NouriText.bodyStrong),
                          Text(_roleLine(member), style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
                        ],
                      ),
                    ),
                    if (canToggleSharing(member))
                      SizedBox(
                        width: 59,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: NouriSwitch(
                            value: member.seesPlan,
                            semanticLabel: '${member.name} sees the plan and list',
                            onChanged: (_) => controller.toggleSharing(member.id),
                          ),
                        ),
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

/// "Adult · plans and shops", "12 years · eater card".
String _roleLine(Member member) => switch (member.role) {
  MemberRole.owner => 'Adult · plans and shops',
  MemberRole.adult => 'Adult · sees the plan and list',
  MemberRole.eaterCard => member.age == null ? 'Eater card' : '${member.age} years · eater card',
};

/// The child's eater card: favourite meals and what they skip. Under-16s
/// never see numbers or weights.
class _EaterCard extends StatefulWidget {
  const _EaterCard({required this.member});

  final Member member;

  @override
  State<_EaterCard> createState() => _EaterCardState();
}

class _EaterCardState extends State<_EaterCard> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              expanded: _open,
              child: NouriTap(
                onTap: () => setState(() => _open = !_open),
                child: Padding(
                  padding: const EdgeInsets.all(NouriSpace.x16),
                  child: Row(
                    spacing: NouriSpace.x12,
                    children: [
                      MemberAvatar(member: member),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EATER CARD · UNDER 16',
                              style: NouriText.eyebrow.inButton.copyWith(color: NouriColors.textMuted),
                            ),
                            Text(
                              member.age == null ? member.name : '${member.name}, ${member.age}',
                              style: NouriText.title,
                            ),
                          ],
                        ),
                      ),
                      RotatedBox(
                        quarterTurns: _open ? 2 : 0,
                        child: const NouriIcon(
                          NouriIcons.chevronDown,
                          size: 20,
                          strokeWidth: 1.8,
                          color: NouriColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_open)
              Padding(
                padding: const EdgeInsets.fromLTRB(NouriSpace.x16, 0, NouriSpace.x16, NouriSpace.x16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: NouriSpace.x12,
                  children: [
                    const Row(
                      spacing: NouriSpace.x8,
                      children: [
                        Expanded(
                          child: _FavouriteTile(picture: 'pui-orez', label: 'Loves pui cu orez'),
                        ),
                        Expanded(
                          child: _FavouriteTile(picture: 'papanasi', label: 'Papanași on Sundays'),
                        ),
                      ],
                    ),
                    Text(
                      'Skips fish with bones and raw onion. Usually eats about half an adult serving. '
                      'Under-16s never see numbers or weights, only meals.',
                      style: NouriText.caption.copyWith(height: 1.5, color: NouriColors.textSecondary),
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

class _FavouriteTile extends StatelessWidget {
  const _FavouriteTile({required this.picture, required this.label});

  final String picture;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(NouriRadius.thumb),
      child: ColoredBox(
        color: NouriColors.paper,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 88, child: Illustration.id(picture, alignment: Alignment.center)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NouriSpace.x8, horizontal: NouriSpace.x12),
              child: Text(label, style: NouriText.captionStrong),
            ),
          ],
        ),
      ),
    );
  }
}
