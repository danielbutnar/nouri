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
}
