// OWNER: chat_me feature agent.
import 'models/member.dart';

/// Pot shares move in half portions (Household: "1,5", "1", "0,5").
const shareStep = 0.5;

/// The smallest share of a pot: half a standard portion.
const minShare = 0.5;

/// The largest share of a pot: three standard portions.
const maxShare = 3.0;

/// A person's share of a pot when they cook only for themselves: one
/// standard portion.
const soloShare = 1.0;

/// The id of the person who set Nouri up on this phone.
const ownerId = 'you';

/// A new person's household: just them (0014 scope 1: Nouri is built for
/// the individual first). Others join only when sync can invite them, so
/// nobody is made up. Pots and recipes then scale to [soloShare].
List<Member> soloHousehold({String name = 'You', String initials = 'Tu'}) => [
  Member(id: ownerId, name: name, initials: initials, role: MemberRole.owner, portions: soloShare, seesPlan: true),
];

/// Whether anyone besides the owner eats from the household's pots.
bool cooksForOthers(Iterable<Member> members) => members.any((m) => m.role != MemberRole.owner);

/// [share] moved by [steps] half portions, snapped to the half-portion grid
/// and kept within [minShare] and [maxShare].
///
/// Throws an [ArgumentError] for a share that is not a finite number.
double stepShare(double share, int steps) {
  if (!share.isFinite) throw ArgumentError.value(share, 'share', 'A share must be a finite number');
  final halves = (share / shareStep).round() + steps;
  return (halves * shareStep).clamp(minShare, maxShare);
}

/// [member] with a new pot share, moved by [steps] half portions.
Member stepMemberShare(Member member, int steps) => member.copyWith(portions: stepShare(member.portions, steps));

/// How many other people see the shared plan and list (Me: "shared with 2
/// people"). The owner is not counted.
int sharedWith(Iterable<Member> members) => members.where((m) => m.role != MemberRole.owner && m.seesPlan).length;

/// Whether [member] can be switched between seeing and not seeing the plan
/// and list. The owner always sees them (0014).
bool canToggleSharing(Member member) => member.role != MemberRole.owner;

extension MemberEdits on Member {
  /// A copy with the given fields replaced.
  Member copyWith({String? name, String? initials, double? portions, bool? seesPlan}) => Member(
    id: id,
    name: name ?? this.name,
    initials: initials ?? this.initials,
    role: role,
    portions: portions ?? this.portions,
    age: age,
    seesPlan: seesPlan ?? this.seesPlan,
    allergens: allergens,
    eatingPattern: eatingPattern,
    fasting: fasting,
    conditions: conditions,
    pregnancy: pregnancy,
  );
}
