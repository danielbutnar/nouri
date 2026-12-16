// The household (0014): each member's share of a shared pot and whether
// they see the plan and the shopping list. Recipe, Today and Shop scale to
// the pot through [householdProvider]; the engine owns every step.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';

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

/// The household: the seed members with the person's own choices on top.
class HouseholdController extends Notifier<List<Member>> {
  @override
  List<Member> build() {
    final choices = ref.watch(userRecordsProvider).load(householdRecord) ?? const {};
    return [
      for (final member in ref.watch(repositoryProvider).members)
        if (choices[member.id] case final c?)
          member.copyWith(
            portions: c.portions.clamp(minShare, maxShare).toDouble(),
            seesPlan: member.role == MemberRole.owner || c.seesPlan,
          )
        else
          member,
    ];
  }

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

/// The member who shares the household's account: the first adult (Ana).
final householdAdultProvider = Provider<Member?>((ref) {
  final adults = ref.watch(householdProvider).where((m) => m.role == MemberRole.adult);
  return adults.isEmpty ? null : adults.first;
});
