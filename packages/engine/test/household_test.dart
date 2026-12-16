import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _you = Member(id: 'you', name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1.5);
const _ana = Member(id: 'ana', name: 'Ana', initials: 'A', role: MemberRole.adult, portions: 1, seesPlan: true);
const _mihai = Member(
  id: 'mihai',
  name: 'Mihai',
  initials: 'M',
  role: MemberRole.eaterCard,
  portions: 0.5,
  age: 12,
  seesPlan: true,
);

void main() {
  group('stepShare', () {
    test('moves in half portions', () {
      expect(stepShare(1.5, 1), 2);
      expect(stepShare(1.5, -1), 1);
      expect(stepShare(1, 2), 2);
    });

    test('never goes below half a portion', () {
      expect(stepShare(0.5, -1), minShare);
      expect(stepShare(1, -5), minShare);
    });

    test('never goes above three portions', () {
      expect(stepShare(3, 1), maxShare);
      expect(stepShare(2.5, 4), maxShare);
    });

    test('zero steps keeps a share that is on the grid', () {
      expect(stepShare(1.5, 0), 1.5);
    });

    test('snaps an off-grid share to the nearest half first', () {
      expect(stepShare(1.2, 0), 1);
      expect(stepShare(1.3, 1), 2);
      expect(stepShare(0.1, 0), minShare);
    });

    test('rejects a share that is not finite', () {
      expect(() => stepShare(double.nan, 1), throwsArgumentError);
      expect(() => stepShare(double.infinity, -1), throwsArgumentError);
    });
  });

  group('stepMemberShare', () {
    test('changes only the share', () {
      final more = stepMemberShare(_mihai, 1);
      expect(more.portions, 1);
      expect(more.id, 'mihai');
      expect(more.age, 12);
      expect(more.seesPlan, isTrue);
      expect(more.role, MemberRole.eaterCard);
    });

    test('feeds the pot total', () {
      final pot = [stepMemberShare(_you, 1), _ana, stepMemberShare(_mihai, -1)];
      expect(potPortions(pot), 3.5);
    });
  });

  group('sharedWith', () {
    test('counts the others who see the plan', () {
      expect(sharedWith(const [_you, _ana, _mihai]), 2);
    });

    test('does not count the owner or people switched off', () {
      expect(sharedWith([_you.copyWith(seesPlan: true), _ana.copyWith(seesPlan: false), _mihai]), 1);
    });

    test('is zero for someone alone', () {
      expect(sharedWith(const [_you]), 0);
      expect(sharedWith(const []), 0);
    });
  });

  test('only the owner cannot be switched off', () {
    expect(canToggleSharing(_you), isFalse);
    expect(canToggleSharing(_ana), isTrue);
    expect(canToggleSharing(_mihai), isTrue);
  });

  test('copyWith keeps every field it is not given', () {
    final copy = _ana.copyWith();
    expect(
      [copy.id, copy.name, copy.initials, copy.role, copy.portions, copy.age, copy.seesPlan],
      [_ana.id, _ana.name, _ana.initials, _ana.role, _ana.portions, _ana.age, _ana.seesPlan],
    );
  });

  group('soloHousehold', () {
    test('is just the owner, sharing with nobody', () {
      final solo = soloHousehold(name: 'Daniel', initials: 'D');
      expect(solo, hasLength(1));
      expect(solo.single.role, MemberRole.owner);
      expect(solo.single.name, 'Daniel');
      expect(solo.single.id, ownerId);
      expect(sharedWith(solo), 0);
      expect(cooksForOthers(solo), isFalse);
    });

    test('pots and servings are for one', () {
      final solo = soloHousehold();
      expect(potPortions(solo), soloShare);
      expect(potPortions(solo), 1);
      expect(servingsForPot(solo), 1);
    });

    test('a household with others cooks for them', () {
      expect(cooksForOthers(const [_you, _ana, _mihai]), isTrue);
      expect(cooksForOthers(const [_you]), isFalse);
    });
  });
}
