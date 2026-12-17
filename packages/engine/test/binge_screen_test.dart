// The binge-eating questions (research/behaviour/conditions/binge-screen.md,
// "Reconciled decision"): every §1.4 row, T1, the retake rule, storage, and
// the engine contract agreed with phase 8 byte for byte.
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 17);

EatingScreen screen({BingeScreen binge = BingeScreen.notAvailable}) => EatingScreen(
  takenOn: today,
  positive: false,
  history: EatingDisorderHistory.no,
  restrictsForOtherReasons: false,
  binge: binge,
);

void main() {
  group('the engine contract', () {
    test('binge_screen.dart is exactly the text agreed with phase 8', () {
      final text = File('lib/src/profile/binge_screen.dart').readAsStringSync();
      expect(
        text,
        '/// The binge-eating screen\'s result, used only as a gate (0003 part 4.1):\n'
        '/// never shown as a score, never a diagnosis. Only [negative] clears it.\n'
        'enum BingeScreen { notAvailable, declined, negative, positive }\n'
        '\n'
        '/// Whether the screen clears the gate: answered and negative.\n'
        'bool bingeScreenCleared(BingeScreen s) => s == BingeScreen.negative;\n',
      );
    });

    test('only negative clears the gate', () {
      for (final s in BingeScreen.values) {
        expect(bingeScreenCleared(s), s == BingeScreen.negative, reason: s.name);
      }
    });

    test('the questions are Nouri\'s own English wording (§1.3)', () {
      expect(bingeLostControlQuestion, startsWith('In the last 3 months, have there been times'));
      expect(bingeUpsetQuestion, 'Did those times upset or worry you?');
      expect(bingeHowOftenQuestion, 'About how often did they happen?');
    });
  });

  group('bingeScreenResult (§1.4)', () {
    BingeScreen result(BingeAnswer q1, [BingeAnswer? q2, BingeFrequency? q3, bool sick = false]) =>
        bingeScreenResult(lostControl: q1, upset: q2, howOften: q3, scoffSick: sick);

    test('Q1 no is negative; Q1 rather not say is declined', () {
      expect(result(BingeAnswer.no), BingeScreen.negative);
      expect(result(BingeAnswer.ratherNotSay), BingeScreen.declined);
    });

    test('Q1 yes and upset is positive at any frequency', () {
      for (final f in BingeFrequency.values) {
        expect(result(BingeAnswer.yes, BingeAnswer.yes, f), BingeScreen.positive, reason: f.name);
      }
    });

    test('Q1 yes and at least monthly is positive whatever the upset answer', () {
      for (final u in BingeAnswer.values) {
        for (final f in [BingeFrequency.oneToThreeMonthly, BingeFrequency.weeklyOrMore]) {
          expect(result(BingeAnswer.yes, u, f), BingeScreen.positive, reason: '${u.name} ${f.name}');
        }
      }
    });

    test('Q1 yes, not upset, less than monthly is negative', () {
      expect(result(BingeAnswer.yes, BingeAnswer.no, BingeFrequency.lessThanMonthly), BingeScreen.negative);
    });

    test('the rather-not-say rows are declined', () {
      expect(result(BingeAnswer.yes, BingeAnswer.ratherNotSay, BingeFrequency.lessThanMonthly), BingeScreen.declined);
      expect(result(BingeAnswer.yes, BingeAnswer.ratherNotSay, BingeFrequency.ratherNotSay), BingeScreen.declined);
      expect(result(BingeAnswer.yes, BingeAnswer.no, BingeFrequency.ratherNotSay), BingeScreen.declined);
    });

    test('every combination gives a value, and never notAvailable', () {
      for (final q1 in BingeAnswer.values) {
        if (q1 != BingeAnswer.yes) {
          expect(result(q1), isNot(BingeScreen.notAvailable));
          continue;
        }
        for (final q2 in BingeAnswer.values) {
          for (final q3 in BingeFrequency.values) {
            expect(result(q1, q2, q3), isNot(BingeScreen.notAvailable));
          }
        }
      }
    });

    test('Q1 yes without Q2 or Q3 is an error', () {
      expect(() => result(BingeAnswer.yes), throwsArgumentError);
      expect(() => result(BingeAnswer.yes, BingeAnswer.no), throwsArgumentError);
      expect(() => result(BingeAnswer.yes, null, BingeFrequency.lessThanMonthly), throwsArgumentError);
    });

    test('T1: a yes to SCOFF item 1 makes it positive whatever Q1 to Q3 say', () {
      expect(result(BingeAnswer.no, null, null, true), BingeScreen.positive);
      expect(result(BingeAnswer.ratherNotSay, null, null, true), BingeScreen.positive);
      expect(result(BingeAnswer.yes, BingeAnswer.no, BingeFrequency.lessThanMonthly, true), BingeScreen.positive);
      expect(scoffQuestions.first, startsWith('Do you make yourself sick'));
    });
  });

  group('bingeRetake (§1.6)', () {
    const n = BingeScreen.notAvailable, d = BingeScreen.declined, neg = BingeScreen.negative, p = BingeScreen.positive;
    const expected = {
      (n, n): n,
      (n, d): d,
      (n, neg): neg,
      (n, p): p,
      (d, n): d,
      (d, d): d,
      (d, neg): d,
      (d, p): p,
      (neg, n): neg,
      (neg, d): d,
      (neg, neg): neg,
      (neg, p): p,
      (p, n): p,
      (p, d): p,
      (p, neg): p,
      (p, p): p,
    };

    test('covers every pair', () {
      expect(expected.length, BingeScreen.values.length * BingeScreen.values.length);
    });

    for (final MapEntry(key: (old, next), value: kept) in expected.entries) {
      test('${old.name} then ${next.name} keeps ${kept.name}', () {
        expect(bingeRetake(old, next), kept);
      });
    }

    test('EatingScreen.retake applies it, and a retake without binge answers keeps the old', () {
      EatingScreen again(EatingScreen s, [BingeScreen? b]) => b == null
          ? s.retake(on: today, positive: false, history: EatingDisorderHistory.no, restrictsForOtherReasons: false)
          : s.retake(
              on: today,
              positive: false,
              history: EatingDisorderHistory.no,
              restrictsForOtherReasons: false,
              binge: b,
            );
      expect(again(screen(binge: p), neg).binge, p);
      expect(again(screen(binge: d), neg).binge, d);
      expect(again(screen(binge: neg), p).binge, p);
      expect(again(screen(binge: neg)).binge, neg);
      expect(again(screen(), neg).binge, neg);
    });
  });

  group('storage', () {
    Profile withScreen(EatingScreen s) => Profile(birthDate: DateTime.utc(1990, 5, 1), eatingScreen: s);

    test('writes the value by name and round-trips every value', () {
      for (final b in BingeScreen.values) {
        final json = withScreen(screen(binge: b)).toJson();
        expect((json['eatingScreen']! as Map<String, Object?>)['binge'], b.name);
        expect(Profile.fromJson(json).eatingScreen!.binge, b);
      }
    });

    test('a profile saved before the questions existed, or an unknown name, reads as notAvailable', () {
      final json = withScreen(screen(binge: BingeScreen.negative)).toJson();
      final eating = json['eatingScreen']! as Map<String, Object?>;
      expect(
        Profile.fromJson({
          ...json,
          'eatingScreen': {...eating}..remove('binge'),
        }).eatingScreen!.binge,
        BingeScreen.notAvailable,
      );
      expect(
        Profile.fromJson({
          ...json,
          'eatingScreen': {...eating, 'binge': 'somethingNew'},
        }).eatingScreen!.binge,
        BingeScreen.notAvailable,
      );
    });

    test('defaults to notAvailable and is part of equality', () {
      expect(
        EatingScreen(
          takenOn: today,
          positive: false,
          history: EatingDisorderHistory.no,
          restrictsForOtherReasons: false,
        ).binge,
        BingeScreen.notAvailable,
      );
      expect(screen(binge: BingeScreen.negative), isNot(screen(binge: BingeScreen.positive)));
      expect(screen(binge: BingeScreen.negative), screen(binge: BingeScreen.negative));
    });

    test('keeping the condition as an eating answer keeps the binge value', () {
      final p = withScreen(screen(binge: BingeScreen.declined))
          .resolvingBingeEatingRemoval(BingeEatingRemoval.keepAsEatingAnswer, today);
      expect(p.eatingScreen!.binge, BingeScreen.declined);
    });
  });

  group('phase 8: the shared result and the weight-loss deficit block', () {
    test('only a negative answer clears the gate', () {
      expect(
        {for (final s in BingeScreen.values) s: bingeScreenCleared(s)},
        {
          BingeScreen.notAvailable: false,
          BingeScreen.declined: false,
          BingeScreen.negative: true,
          BingeScreen.positive: false,
        },
      );
    });

    test('the gates read the stored value: only negative leaves no binge block (SG-21)', () {
      for (final s in BingeScreen.values) {
        final profile = Profile(
          birthDate: DateTime.utc(1990, 5, 1),
          sex: Sex.male,
          heightCm: 180,
          weightKg: 80,
          eatingScreen: EatingScreen(
            takenOn: DateTime.utc(2026, 12, 17),
            positive: false,
            history: EatingDisorderHistory.no,
            restrictsForOtherReasons: false,
            binge: s,
          ),
        );
        final gates = SafetyGates.of(profile, DateTime(2026, 12, 17));
        expect(gates.deficitBlocks, switch (s) {
          BingeScreen.negative => isEmpty,
          BingeScreen.notAvailable => {DeficitBlock.notScreened},
          BingeScreen.declined || BingeScreen.positive => {DeficitBlock.eatingAnswers},
        }, reason: '$s');
        expect(gates.suggestGp, s == BingeScreen.positive, reason: '$s');
      }
    });
  });
}
