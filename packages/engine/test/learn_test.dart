import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 17);

EatingScreen screen({
  bool positive = false,
  EatingDisorderHistory history = EatingDisorderHistory.no,
  BingeScreen binge = BingeScreen.negative,
}) => EatingScreen(takenOn: today, positive: positive, history: history, restrictsForOtherReasons: false, binge: binge);

/// An adult woman, screened negative (the binge-eating questions too), with
/// consent to conditions.
Profile person({
  DateTime? birthDate,
  Sex sex = Sex.female,
  EatingScreen? eating,
  Set<Condition> conditions = const {},
  bool consent = true,
  Set<Goal> goals = const {},
  Pregnancy? pregnancy,
  double? weight = 65,
}) => Profile(
  birthDate: birthDate ?? DateTime.utc(1995, 3, 1),
  sex: sex,
  heightCm: 168,
  weightKg: weight,
  eatingScreen: eating ?? screen(),
  consent: Consent(body: true, conditionsAndMedicines: consent),
  conditions: conditions,
  goals: goals,
  pregnancy: pregnancy,
);

LearnShelf shelf(
  Profile p, {
  Set<Condition> active = const {},
  bool numbersOn = true,
  bool safetyPause = false,
  bool checkInOpen = false,
  bool deficitPaused = false,
}) => learnShelf(
  LearnContext(
    profile: p,
    gates: SafetyGates.of(p, today),
    activeApproaches: active,
    numbersOn: numbersOn,
    safetyPause: safetyPause,
    checkInOpen: checkInOpen,
    deficitPaused: deficitPaused,
  ),
  learnTopics,
);

LearnTopic topic(String id) => learnTopics.singleWhere((t) => t.id == id);

int words(String text) => text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

/// Every audience inside [a], flattened.
Iterable<LearnAudience> leaves(LearnAudience a) => a is AnyOf ? a.audiences.expand(leaves) : [a];

/// A profile that matches [a], to prove every audience can be reached
/// from fields that exist.
({Profile profile, Set<Condition> active})? reach(LearnAudience a) => switch (a) {
  Everyone() => (profile: person(), active: const {}),
  NotPickedYet() => null,
  GoalIn(:final goals) => (profile: person(goals: {goals.first}), active: const {}),
  WhyIn(:final whys) => (profile: person().copyWith(whys: {whys.first}), active: const {}),
  ActivityIn(:final levels) => (profile: person().copyWith(activity: levels.first), active: const {}),
  Trains() => (profile: person().copyWith(trains: true), active: const {}),
  EatingPatternIn(:final patterns) => (profile: person().copyWith(eatingPattern: patterns.first), active: const {}),
  FastingIn(:final kinds) => (profile: person().copyWith(fasting: kinds.first), active: const {}),
  PregnancyIn(:final states) => (profile: person(pregnancy: states.first), active: const {}),
  AgeGroupIn(:final groups) => (
    profile: person(
      birthDate: switch (groups.first) {
        AgeGroup.under16 => DateTime.utc(2012, 1, 1),
        AgeGroup.minor => DateTime.utc(2009, 6, 1),
        AgeGroup.adult => DateTime.utc(1995, 1, 1),
        AgeGroup.older => DateTime.utc(1950, 1, 1),
      },
    ),
    active: const {},
  ),
  ConditionOn(:final condition) => (profile: person(conditions: {condition}), active: {condition}),
  ConditionReported(:final condition) => (profile: person(conditions: {condition}), active: const {}),
  SaidEatingDisorderHistory() => (
    profile: person(eating: screen(history: EatingDisorderHistory.yes)),
    active: const {},
  ),
  AnyOf() => null,
};

void main() {
  group('catalogue', () {
    test('ids are unique and kebab-case', () {
      final ids = learnTopics.map((t) => t.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final id in ids) {
        expect(id, matches(RegExp(r'^[a-z]+(-[a-z]+)*$')), reason: id);
      }
    });

    for (final t in learnTopics) {
      group(t.id, () {
        test('has both languages, 150–300 words each', () {
          for (final text in [t.title.en, t.title.ro, t.evidenceNote]) {
            expect(text.trim(), isNotEmpty);
          }
          for (final s in [t.summary.en, t.summary.ro]) {
            expect(words(s), inInclusiveRange(150, 300), reason: s.substring(0, 40));
          }
          expect(t.summary.ro, isNot(t.summary.en));
          expect(words(t.keyMessage.en), inInclusiveRange(5, 45));
          expect(words(t.keyMessage.ro), inInclusiveRange(5, 50));
          if (t.figures != null) {
            expect(t.figures!.en.trim(), isNotEmpty);
            expect(t.figures!.ro.trim(), isNotEmpty);
          }
        });

        test('Romanian has the "dumneavoastră" form wherever it addresses the reader (0011 item 9)', () {
          for (final b in [t.keyMessage, t.summary, ?t.figures]) {
            expect(b.roFormal, isNotNull);
            expect(b.roFormal!.trim(), isNotEmpty);
          }
          expect(t.summary.roFormal, isNot(t.summary.ro));
          expect(words(t.summary.roFormal!), inInclusiveRange(150, 300));
          expect(t.summary.of('ro', formal: true), t.summary.roFormal);
          expect(t.summary.of('ro'), t.summary.ro);
          expect(t.summary.of('en', formal: true), t.summary.en);
        });

        test('Romanian uses comma-below ș and ț, never the cedilla forms', () {
          final ro = [
            t.title.ro,
            t.keyMessage.ro,
            t.summary.ro,
            ?t.summary.roFormal,
            ?t.keyMessage.roFormal,
            ?t.figures?.ro,
            ?t.figures?.roFormal,
          ].join(' ');
          expect(ro, isNot(contains('ş')));
          expect(ro, isNot(contains('ţ')));
          expect(ro, isNot(contains('Ş')));
          expect(ro, isNot(contains('Ţ')));
          expect(ro, contains(RegExp('[ăâîșțĂÂÎȘȚ]')));
        });

        test('summaries carry no numbers (0003 part 4): only 112, "type 1/2", B12, omega-3 and the age 18', () {
          for (final s in [
            t.title.en,
            t.title.ro,
            t.keyMessage.en,
            t.keyMessage.ro,
            ?t.keyMessage.roFormal,
            t.summary.en,
            t.summary.ro,
            ?t.summary.roFormal,
          ]) {
            final allowed = s
                .replaceAll('112', '')
                .replaceAll(RegExp(r'\b(type|tip|tipul) [12]\b', caseSensitive: false), '');
            final names = allowed
                .replaceAll(RegExp(r'\bB12\b'), '')
                .replaceAll(RegExp(r'\bomega-3\b', caseSensitive: false), '');
            final ageOnly = names.replaceAll(RegExp(r'\b(under|over|sub|peste|de) 18\b'), '');
            expect(ageOnly, isNot(contains(RegExp(r'\d'))), reason: s);
          }
        });

        test('has 2–5 links, https, in en or ro', () {
          expect(t.links.length, inInclusiveRange(2, 5));
          for (final l in t.links) {
            expect(Uri.parse(l.url).scheme, 'https', reason: l.url);
            expect(Uri.parse(l.url).host, isNotEmpty);
            expect(['en', 'ro'], contains(l.language));
            expect(l.title.trim(), isNotEmpty);
            expect(l.publisher.trim(), isNotEmpty);
          }
          expect(t.links.map((l) => l.url).toSet().length, t.links.length);
        });

        test('states its certainty with the fixed phrase for its grade (research/learn/02 P3)', () {
          final (en, ro) = switch (t.grade) {
            Grade.a => (['strong evidence from many trials'], ['dovezi solide din multe studii']),
            Grade.b => (
              [
                'good evidence, from fewer or smaller trials',
                'good, consistent evidence from long studies and guidelines',
              ],
              ['dovezi bune, din mai puține studii', 'dovezi bune și constante, din studii lungi și ghiduri'],
            ),
            Grade.c => (['early or indirect evidence'], ['dovezi timpurii sau indirecte']),
          };
          expect(en.any(t.summary.en.toLowerCase().contains), isTrue, reason: 'en');
          expect(ro.any(t.summary.ro.toLowerCase().contains), isTrue, reason: 'ro');
          expect(ro.any(t.summary.roFormal!.toLowerCase().contains), isTrue, reason: 'roFormal');
        });

        test('has safety notes', () => expect(t.safetyNotes, isNotEmpty));

        test('its audience is valid and reachable from existing profile fields', () {
          final ls = leaves(t.forYou).toList();
          final reachable = ls.map(reach).whereType<({Profile profile, Set<Condition> active})>().toList();
          // Only a library topic waiting for phase 8 may have no reachable audience.
          if (reachable.isEmpty) {
            expect(ls, everyElement(isA<NotPickedYet>()));
            expect(t.browsable, isTrue);
          }
          for (final r in reachable) {
            final s = shelf(r.profile, active: r.active);
            expect(s.forYou, contains(t), reason: '${t.id} not picked for its own audience');
          }
        });

        test('a condition topic follows the condition switch and nothing else', () {
          if (t.kind == LearnKind.condition) {
            expect(t.condition, isNotNull);
            expect(t.forYou, isA<ConditionOn>());
            expect((t.forYou as ConditionOn).condition, t.condition);
            expect(t.browsable, isFalse);
          } else {
            expect(t.condition, isNull);
          }
        });
      });
    }

    test('topics that may reach eating-disorder readers carry no figures', () {
      for (final id in ['eating-problems', 'binge-eating', 'young-people']) {
        expect(topic(id).figures, isNull, reason: id);
      }
    });

    test('every reported condition the example list names has a topic', () {
      final covered = learnTopics.map((t) => t.condition).whereType<Condition>().toSet();
      expect(
        covered,
        containsAll([
          Condition.adhd,
          Condition.depression,
          Condition.anxiety,
          Condition.bingeEating,
          Condition.alcohol,
          Condition.quittingSmoking,
          Condition.insomnia,
        ]),
      );
    });
  });

  group('who sees what', () {
    test('everyone gets the basics and the library, never a condition or the weight topic', () {
      final s = shelf(person());
      expect(s.forYou, contains(topic('eating-basics')));
      expect(s.library, contains(topic('eating-problems')));
      expect(s.library.where((t) => t.kind == LearnKind.condition), isEmpty);
      expect(s.shows(topic('weight')), isFalse);
    });

    test('a positive screen or "rather not say" never picks eating-problems; "yes" does', () {
      final positive = shelf(person(eating: screen(positive: true)));
      final rather = shelf(person(eating: screen(history: EatingDisorderHistory.ratherNotSay)));
      final yes = shelf(person(eating: screen(history: EatingDisorderHistory.yes)));
      expect(positive.forYou, isNot(contains(topic('eating-problems'))));
      expect(rather.forYou, isNot(contains(topic('eating-problems'))));
      expect(yes.forYou, contains(topic('eating-problems')));
      // Still browsable for all three, like for everyone.
      for (final s in [positive, rather, yes]) {
        expect(s.library, contains(topic('eating-problems')));
      }
    });

    test('condition topics need the report, the consent and the active approach', () {
      final adhd = topic('adhd');
      expect(shelf(person(conditions: {Condition.adhd})).shows(adhd), isFalse, reason: 'approach not active');
      expect(
        shelf(person(conditions: {Condition.adhd}, consent: false), active: {Condition.adhd}).shows(adhd),
        isFalse,
      );
      expect(shelf(person(), active: {Condition.adhd}).shows(adhd), isFalse, reason: 'not reported');
      expect(shelf(person(conditions: {Condition.adhd}), active: {Condition.adhd}).forYou, contains(adhd));
    });

    test('a condition without an approach needs the report and the consent', () {
      final diabetes = topic('diabetes');
      expect(shelf(person(conditions: {Condition.diabetes})).forYou, contains(diabetes));
      expect(shelf(person(conditions: {Condition.diabetes}, consent: false)).shows(diabetes), isFalse);
      expect(shelf(person(conditions: {Condition.diabetes}, consent: false)).forYou, isNot(contains(topic('fibre'))));
    });

    test('figures show only with numbers on, no lock and no pause or check-in', () {
      expect(shelf(person()).showFigures, isTrue);
      expect(shelf(person(), numbersOn: false).showFigures, isFalse);
      expect(shelf(person(eating: screen(positive: true))).showFigures, isFalse);
      expect(shelf(person(eating: screen(history: EatingDisorderHistory.ratherNotSay))).showFigures, isFalse);
      expect(shelf(person(birthDate: DateTime.utc(2009, 6, 1))).showFigures, isFalse);
      expect(shelf(person(), safetyPause: true).showFigures, isFalse);
      expect(shelf(person(), checkInOpen: true).showFigures, isFalse);
      expect(shelf(Profile(birthDate: DateTime.utc(1995, 3, 1))).showFigures, isFalse, reason: 'not screened');
    });

    test('study links: open, behind a note, or publisher only (research/learn/02 P11)', () {
      expect(shelf(person()).linkAccess, LinkAccess.open);
      expect(shelf(person(), numbersOn: false).linkAccess, LinkAccess.behindNumbersNote);
      expect(shelf(person(eating: screen(history: EatingDisorderHistory.yes))).linkAccess, LinkAccess.publisherOnly);
      expect(shelf(person(birthDate: DateTime.utc(2009, 6, 1))).linkAccess, LinkAccess.publisherOnly);
      expect(shelf(person(), safetyPause: true).linkAccess, LinkAccess.publisherOnly);
      expect(shelf(person(), checkInOpen: true).linkAccess, LinkAccess.publisherOnly);
    });

    test('a pause or check-in hides restriction topics and the weight topic', () {
      final p = person(goals: {Goal.loseWeight});
      expect(shelf(p).forYou, contains(topic('weight')));
      for (final s in [shelf(p, safetyPause: true), shelf(p, checkInOpen: true)]) {
        for (final id in ['weight', 'sugar', 'fast-food']) {
          expect(s.shows(topic(id)), isFalse, reason: id);
        }
        expect(s.library, contains(topic('eating-basics')));
      }
    });

    test('the weight topic stays hidden unless the stored binge-eating screen is negative (BC-1, SG-21)', () {
      for (final binge in [BingeScreen.notAvailable, BingeScreen.declined, BingeScreen.positive]) {
        final p = person(
          goals: {Goal.loseWeight},
          eating: screen(binge: binge),
        );
        final s = learnShelf(LearnContext(profile: p, gates: SafetyGates.of(p, today), numbersOn: true), learnTopics);
        expect(s.shows(topic('weight')), isFalse, reason: '$binge');
      }
    });

    test('the weight topic needs the goal and no deficit block', () {
      expect(shelf(person(goals: {Goal.loseWeight}, eating: screen(positive: true))).shows(topic('weight')), isFalse);
      expect(shelf(person(goals: {Goal.loseWeight}, pregnancy: Pregnancy.pregnant)).shows(topic('weight')), isFalse);
      expect(shelf(person(goals: {Goal.loseWeight}, weight: 48)).shows(topic('weight')), isFalse);
      expect(
        shelf(person(goals: {Goal.loseWeight}, birthDate: DateTime.utc(2009, 6, 1))).shows(topic('weight')),
        isFalse,
      );
    });

    test('an eating answer hides restriction topics, even from the library', () {
      for (final eating in [
        screen(history: EatingDisorderHistory.yes),
        screen(history: EatingDisorderHistory.ratherNotSay),
        screen(positive: true),
      ]) {
        final p = person(conditions: {Condition.diabetes, Condition.highBloodPressure}, eating: eating);
        final s = shelf(p);
        for (final id in ['sugar', 'fast-food', 'salt']) {
          expect(s.shows(topic(id)), isFalse, reason: id);
        }
        expect(s.forYou, contains(topic('fibre')));
        expect(s.forYou, contains(topic('high-blood-pressure')));
      }
    });

    test('restriction topics are exactly sugar, fast food and salt; the weight topic is separate', () {
      expect(learnTopics.where((t) => t.restrictionAdjacent).map((t) => t.id).toSet(), {'sugar', 'fast-food', 'salt'});
      expect(learnTopics.where((t) => t.weightTopic).map((t) => t.id).toList(), ['weight']);
    });

    test('pregnancy topics never reach someone not asked about pregnancy', () {
      final man = Profile(
        birthDate: DateTime.utc(1990, 1, 1),
        sex: Sex.male,
        pregnancy: Pregnancy.pregnant,
        eatingScreen: screen(),
      );
      expect(shelf(man).forYou, isNot(contains(topic('pregnancy'))));
    });

    test('under 16 get nothing', () {
      final s = shelf(person(birthDate: DateTime.utc(2012, 1, 1)));
      expect(s.forYou, isEmpty);
      expect(s.library, isEmpty);
      expect(s.showFigures, isFalse);
      expect(s.linkAccess, LinkAccess.publisherOnly);
    });

    test('a baseline adult with no answers is picked eating basics only', () {
      expect(shelf(person()).forYou.map((t) => t.id).toList(), ['eating-basics']);
    });

    test('near-miss answers pick nothing extra', () {
      final base = shelf(person()).forYou.toSet();
      final nearMisses = <Profile>[
        person(pregnancy: Pregnancy.none),
        Profile(
          birthDate: DateTime.utc(1990, 1, 1),
          sex: Sex.male,
          pregnancy: Pregnancy.breastfeeding,
          eatingScreen: screen(),
        ),
        person().copyWith(fasting: Fasting.none),
        person().copyWith(eatingPattern: EatingPattern.omnivore),
        person().copyWith(activity: Activity.veryActive),
        person().copyWith(trains: false),
        person().copyWith(whys: {Why.other}),
        person(eating: screen(positive: true)),
        person(eating: screen(history: EatingDisorderHistory.ratherNotSay)),
        person(conditions: {Condition.adhd, Condition.depression}),
      ];
      for (final p in nearMisses) {
        final extra = shelf(p).forYou.toSet().difference(base).map((t) => t.id).toSet();
        // veryActive rightly picks protein; nothing else may appear.
        expect(extra.difference({'protein'}), isEmpty, reason: '$extra');
      }
    });

    test('alcohol is for adults only: hidden at 16–17 and with no birth date', () {
      expect(shelf(person(birthDate: DateTime.utc(2009, 6, 1))).shows(topic('alcohol')), isFalse);
      expect(shelf(Profile(sex: Sex.female, eatingScreen: screen())).shows(topic('alcohol')), isFalse);
      expect(shelf(person()).library, contains(topic('alcohol')));
      expect(shelf(person(birthDate: DateTime.utc(1950, 1, 1))).library, contains(topic('alcohol')));
    });

    test('an unknown age keeps figures and study links locked', () {
      final s = shelf(Profile(sex: Sex.female, eatingScreen: screen()));
      expect(s.showFigures, isFalse);
      expect(s.linkAccess, LinkAccess.publisherOnly);
    });

    test('fasting hides in a pause or check-in and is not pushed under an eating answer', () {
      final faster = person().copyWith(fasting: Fasting.orthodoxStrict);
      expect(shelf(faster).forYou, contains(topic('fasting')));
      expect(shelf(faster, safetyPause: true).shows(topic('fasting')), isFalse);
      expect(shelf(faster, checkInOpen: true).shows(topic('fasting')), isFalse);
      final ed = shelf(
        person(eating: screen(history: EatingDisorderHistory.yes)).copyWith(fasting: Fasting.orthodoxStrict),
      );
      expect(ed.forYou, isNot(contains(topic('fasting'))));
      expect(ed.library, contains(topic('fasting')));
    });

    test('salt hides in a pause too', () {
      final p = person(conditions: {Condition.highBloodPressure});
      expect(shelf(p).forYou, contains(topic('salt')));
      expect(shelf(p, safetyPause: true).shows(topic('salt')), isFalse);
      expect(shelf(p, checkInOpen: true).shows(topic('salt')), isFalse);
    });

    test('diabetes and high blood pressure stay in a pause: they carry medicine and 112 safety lines', () {
      final p = person(conditions: {Condition.diabetes, Condition.highBloodPressure});
      for (final s in [shelf(p, safetyPause: true), shelf(p, checkInOpen: true)]) {
        expect(s.forYou, containsAll([topic('diabetes'), topic('high-blood-pressure')]));
        expect(s.showFigures, isFalse);
      }
    });

    test('the weight topic is never in the library and hides under every block or pause', () {
      final goal = {Goal.loseWeight};
      expect(shelf(person(goals: goal)).library, isNot(contains(topic('weight'))));
      final blocked = <LearnShelf>[
        shelf(Profile(birthDate: DateTime.utc(1990, 1, 1), sex: Sex.female, heightCm: 168, weightKg: 65, goals: goal)),
        shelf(person(goals: goal, weight: null)),
        shelf(
          person(
            goals: goal,
            eating: screen(history: EatingDisorderHistory.ratherNotSay),
          ),
        ),
        shelf(person(goals: goal, conditions: {Condition.bingeEating})),
        shelf(person(goals: goal, pregnancy: Pregnancy.breastfeeding)),
        shelf(person(goals: goal), deficitPaused: true),
      ];
      for (final s in blocked) {
        expect(s.shows(topic('weight')), isFalse);
      }
    });

    test('binge-eating follows its approach; a reported binge-eating disorder still picks the support topic', () {
      final p = person(conditions: {Condition.bingeEating});
      expect(shelf(p).shows(topic('binge-eating')), isFalse);
      expect(shelf(p, active: {Condition.bingeEating}).forYou, contains(topic('binge-eating')));
      expect(shelf(p).forYou, contains(topic('eating-problems')));
      expect(
        shelf(person(conditions: {Condition.bingeEating}, consent: false)).forYou,
        isNot(contains(topic('eating-problems'))),
      );
    });

    test('condition-picked general topics need the consent too', () {
      final s = shelf(person(conditions: {Condition.diabetes, Condition.highBloodPressure}, consent: false));
      for (final id in ['salt', 'sugar', 'fibre', 'diabetes', 'high-blood-pressure']) {
        expect(s.forYou, isNot(contains(topic(id))), reason: id);
      }
    });

    test('pregnancy answers never pick alcohol or caffeine for a man', () {
      final man = Profile(
        birthDate: DateTime.utc(1990, 1, 1),
        sex: Sex.male,
        pregnancy: Pregnancy.pregnant,
        eatingScreen: screen(),
      );
      expect(shelf(man).forYou, isNot(contains(topic('alcohol'))));
      expect(shelf(man).forYou, isNot(contains(topic('caffeine'))));
    });

    test('drinking-less is hidden wherever Nouri advises no alcohol at all (0003 part 5)', () {
      final less = topic('alcohol-less');
      Profile drinker({DateTime? birthDate, Pregnancy? pregnancy, Set<Condition> more = const {}}) =>
          person(birthDate: birthDate, pregnancy: pregnancy, conditions: {Condition.alcohol, ...more});
      const on = {Condition.alcohol};
      expect(shelf(drinker(), active: on).forYou, contains(less));
      for (final p in [
        drinker(birthDate: DateTime.utc(2009, 6, 1)),
        drinker(pregnancy: Pregnancy.pregnant),
        drinker(pregnancy: Pregnancy.breastfeeding),
        drinker(pregnancy: Pregnancy.tryingToConceive),
        drinker(more: {Condition.liverDisease}),
        Profile(
          sex: Sex.female,
          eatingScreen: screen(),
          consent: const Consent(conditionsAndMedicines: true),
          conditions: {Condition.alcohol},
        ),
      ]) {
        expect(shelf(p, active: on).shows(less), isFalse);
      }
      // The general alcohol topic, which says "no alcohol", still reaches a pregnant adult.
      expect(shelf(drinker(pregnancy: Pregnancy.pregnant), active: on).forYou, contains(topic('alcohol')));
    });

    test('sugar and fast food carry no body-weight framing', () {
      for (final id in ['sugar', 'fast-food', 'fibre']) {
        final t = topic(id);
        for (final s in [t.keyMessage.en, t.summary.en]) {
          expect(s.toLowerCase(), isNot(contains('weight')), reason: id);
        }
        for (final s in [t.keyMessage.ro, t.summary.ro, t.summary.roFormal!]) {
          expect(s.toLowerCase(), isNot(contains(RegExp('greutat|îngrăș|slăb'))), reason: id);
        }
      }
    });

    test('insomnia replaces sleep in "for you"; sleep stays in the library', () {
      final p = person(conditions: {Condition.insomnia}).copyWith(whys: {Why.energy});
      expect(shelf(p).forYou, contains(topic('sleep')), reason: 'approach not active: no insomnia topic');
      final s = shelf(p, active: {Condition.insomnia});
      expect(s.forYou, contains(topic('insomnia')));
      expect(s.forYou, isNot(contains(topic('sleep'))));
      expect(s.library, contains(topic('sleep')));
    });
  });
}
