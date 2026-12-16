// The household (0014): each member's share of a shared pot and whether
// they see the plan and the shopping list. Recipe, Today and Shop scale to
// the pot through [householdProvider]; the engine owns every step.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';

final householdProvider = NotifierProvider<HouseholdController, List<Member>>(HouseholdController.new);

class HouseholdController extends Notifier<List<Member>> {
  @override
  List<Member> build() => ref.watch(repositoryProvider).members;

  /// Half a portion less for [id], down to [minShare].
  void less(String id) => _update(id, (m) => stepMemberShare(m, -1));

  /// Half a portion more for [id], up to [maxShare].
  void more(String id) => _update(id, (m) => stepMemberShare(m, 1));

  /// Switches whether [id] sees the plan and the list. The owner always does.
  void toggleSharing(String id) => _update(id, (m) => canToggleSharing(m) ? m.copyWith(seesPlan: !m.seesPlan) : m);

  void _update(String id, Member Function(Member) change) => state = [
    for (final m in state) m.id == id ? change(m) : m,
  ];
}

/// The member who shares the household's account: the first adult (Ana).
final householdAdultProvider = Provider<Member?>((ref) {
  final adults = ref.watch(householdProvider).where((m) => m.role == MemberRole.adult);
  return adults.isEmpty ? null : adults.first;
});
