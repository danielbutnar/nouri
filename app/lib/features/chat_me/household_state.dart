// The household (0014): each member's share of a shared pot and whether
// they see the plan and the shopping list. Recipe, Today and Shop scale to
// the pot through [householdProvider]; the engine owns every step.
//
// A person who set Nouri up has a household of one: just them, eating one
// portion (engine `soloHousehold`). Nobody is made up: others join only when
// sync can invite them (0009, 0014). Mockup A's household of three (Ana and
// Mihai) shows only in the demo build (data/demo_mode.dart).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri_sync/nouri_sync.dart' show EaterCardData;

import '../../common/format.dart';
import '../../data/demo_mode.dart';
import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../household/household_sync.dart';
import '../onboarding/profile_state.dart';

/// What the person changed per member: their pot share and whether they
/// see the plan. The members themselves are seed content (the repository).
typedef MemberChoices = Map<String, ({double portions, bool seesPlan})>;

/// Household choices, version 1: `{"members": {"ana": {"portions": 1.5,
/// "seesPlan": true}}}`.
final householdRecord = RecordType<MemberChoices>(
  key: 'household',
  version: 1,
  encode: (choices) => {
    'members': {
      for (final MapEntry(key: id, value: c) in choices.entries) id: {'portions': c.portions, 'seesPlan': c.seesPlan},
    },
  },
  decode: (data) => {
    for (final MapEntry(key: id, value: c) in (data['members'] as Json).entries)
      id: (portions: ((c as Json)['portions'] as num).toDouble(), seesPlan: c['seesPlan'] as bool),
  },
);

final householdProvider = NotifierProvider<HouseholdController, List<Member>>(HouseholdController.new);

/// The household: just the person, or in the demo build the seed members
/// with the person's own choices on top.
class HouseholdController extends Notifier<List<Member>> {
  @override
  List<Member> build() {
    // The owner is the person who set Nouri up: their name from setup.
    final name = ref.watch(profileProvider.select((p) => p.name)).trim();
    // A real household (phase 5; a signed-in person in a build with a
    // backend): its members and eater cards, with this person's pot choices
    // on top. Never in the default or demo build.
    final synced = ref.watch(householdSyncProvider);
    if (synced.inHousehold) return _syncedMembers(synced, ref.watch(localEatersProvider));
    if (!ref.watch(demoContentProvider)) {
      return name.isEmpty
          ? soloHousehold()
          : soloHousehold(name: name, initials: String.fromCharCode(name.runes.first).toUpperCase());
    }
    final choices = ref.watch(userRecordsProvider).load(householdRecord) ?? const {};
    return [
      for (final seed in ref.watch(repositoryProvider).members) _withChoice(_named(seed, name), choices[seed.id]),
    ];
  }

  /// This person first (the engine's owner: who plans and shops on this
  /// phone), then the other adults, then the eater cards (shared ones and
  /// those kept on this phone).
  List<Member> _syncedMembers(HouseholdView view, List<EaterCardData> local) {
    final choices = ref.watch(userRecordsProvider).load(householdRecord) ?? const {};
    final me = view.me;
    final eaters = {for (final c in view.eaters) c.id: c, for (final c in local) c.id: c};
    final members = [
      if (me != null)
        Member(id: me.uid, name: me.name, initials: me.initials, role: MemberRole.owner, portions: 1, seesPlan: true),
      for (final m in view.members)
        if (m.uid != view.uid)
          Member(id: m.uid, name: m.name, initials: m.initials, role: MemberRole.adult, portions: 1, seesPlan: true),
      for (final c in eaters.values)
        Member(
          id: 'eater-${c.id}',
          name: c.nickname,
          initials: c.nickname.isEmpty ? '?' : String.fromCharCode(c.nickname.runes.first).toUpperCase(),
          role: MemberRole.eaterCard,
          portions: 1,
        ),
    ];
    return [
      for (final m in members) choices[m.id] == null ? m : m.copyWith(portions: stepShare(choices[m.id]!.portions, 0)),
    ];
  }

  static Member _withChoice(Member member, ({double portions, bool seesPlan})? choice) => choice == null
      ? member
      : member.copyWith(
          portions: stepShare(choice.portions, 0),
          seesPlan: member.role == MemberRole.owner || choice.seesPlan,
        );

  static Member _named(Member member, String name) => member.role != MemberRole.owner || name.isEmpty
      ? member
      : member.copyWith(name: name, initials: String.fromCharCode(name.runes.first).toUpperCase());

  @override
  set state(List<Member> value) {
    super.state = value;
    unawaited(
      ref
          .read(userRecordsProvider)
          .save(householdRecord, {for (final m in value) m.id: (portions: m.portions, seesPlan: m.seesPlan)})
          .catchError((Object error) => debugPrint('Nouri: could not save the household ($error).')),
    );
  }

  /// Half a portion less for [id], down to [minShare].
  void less(String id) => _update(id, (m) => stepMemberShare(m, -1));

  /// Half a portion more for [id], up to [maxShare].
  void more(String id) => _update(id, (m) => stepMemberShare(m, 1));

  /// Switches whether [id] sees the plan and the list. The owner always does.
  void toggleSharing(String id) => _update(id, (m) => canToggleSharing(m) ? m.copyWith(seesPlan: !m.seesPlan) : m);

  void _update(String id, Member Function(Member) change) =>
      state = [for (final m in state) m.id == id ? change(m) : m];
}

/// "pot for 3" with others at the table; "1 portion" for one person. The
/// engine sums the shares ([potPortions]).
String potText(List<Member> members) {
  final pot = potPortions(members);
  if (cooksForOthers(members)) return 'pot for ${formatDecimal(pot)}';
  return '${formatDecimal(pot)} ${pot == 1 ? 'portion' : 'portions'}';
}

/// The member who shares the household's account: the first adult (Ana,
/// demo build only; a real household of one has none).
final householdAdultProvider = Provider<Member?>((ref) {
  final adults = ref.watch(householdProvider).where((m) => m.role == MemberRole.adult);
  return adults.isEmpty ? null : adults.first;
});
