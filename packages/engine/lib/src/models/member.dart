import '../food/allergens.dart';
import '../profile/profile.dart';

/// How a household member takes part (0014).
enum MemberRole {
  /// Plans and shops; the account owner on this phone.
  owner,

  /// An adult with an account who sees the shared plan and list.
  adult,

  /// Someone without an account (a child under 16 or a guest): food facts only.
  eaterCard,
}

/// A member of the household.
class Member {
  const Member({
    required this.id,
    required this.name,
    required this.initials,
    required this.role,
    required this.portions,
    this.age,
    this.seesPlan = false,
    this.allergens = const {},
    this.eatingPattern,
    this.fasting,
    this.conditions = const {},
    this.pregnancy = Pregnancy.none,
  });

  final String id;
  final String name;

  /// What the avatar shows, for example "Tu" or "A".
  final String initials;
  final MemberRole role;

  /// Default share of a shared pot, in standard portions (0.5 steps).
  final double portions;

  /// Age in years, when known (eater cards).
  final int? age;

  /// Sees the shared plan and shopping list.
  final bool seesPlan;

  // The member's own food facts (0014 points 1 and 2: an eater card holds
  // allergies and the avoid list; an adult's own account holds their
  // answers). The planner applies every member's hard rules (0013 Q14,
  // `householdEaters`). The owner's come from their profile instead, so
  // these stay empty for the owner. No screen records them for other
  // members yet: eater cards and invites arrive with sync (0009, 0014).

  /// Allergens this member avoids.
  final Set<Allergen> allergens;

  /// Their eating pattern, when known.
  final EatingPattern? eatingPattern;

  /// Their fasting answer, when known.
  final Fasting? fasting;

  /// Diagnosed conditions that rule foods out (coeliac disease), when known.
  final Set<Condition> conditions;

  /// Pregnant or breastfeeding: the 0003 food-safety rules and caps apply.
  final Pregnancy pregnancy;
}
