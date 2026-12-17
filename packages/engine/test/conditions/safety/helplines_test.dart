import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  final today = DateTime.utc(2026, 12, 17);

  test('exactly 112, TelVerde Antisuicid and Stop Fumat ship, 112 first', () {
    final lines = shippableHelplines(today);
    expect(lines.first, same(emergency112));
    expect(lines.map((l) => l.number), ['112', '0800 801 200', '0800 878 673']);
    expect(lines.map((l) => l.purpose), [
      HelplinePurpose.emergency,
      HelplinePurpose.crisis,
      HelplinePurpose.quitSmoking,
    ]);
    expect(helplines.map((l) => l.number), ['112', '0800 801 200', '0800 878 673']);
    expect(withdrawnHelplines(today), isEmpty);
  });

  test('each Romanian line carries its operator, hours, cost, both sources and dates', () {
    for (final line in helplines.where((l) => l.id != '112')) {
      expect(line.operator, isNotEmpty, reason: line.id);
      expect(line.hours.en, isNotEmpty, reason: line.id);
      expect(line.hours.ro, isNotEmpty, reason: line.id);
      expect(line.cost.en, contains('Free'), reason: line.id);
      expect(line.cost.ro, contains('Gratuit'), reason: line.id);
      expect(line.operatorSource, startsWith('https://'), reason: line.id);
      expect(line.officialSource, startsWith('https://'), reason: line.id);
      expect(line.officialSource, contains('ms.ro'), reason: line.id);
      expect(line.checkedOn, DateTime.utc(2026, 12, 17), reason: line.id);
      expect(line.recheckBy, DateTime.utc(2027, 12, 17), reason: line.id);
    }
    expect(telVerdeAntisuicid.operator, 'Alianța Română de Prevenție a Suicidului');
    expect(telVerdeAntisuicid.operatorSource, contains('antisuicid.com/contact'));
    expect(telVerdeAntisuicid.officialSource, contains('Pliant-alcool-2022.pdf'));
    // The operator's narrower hours win over the 2022 leaflet.
    expect(telVerdeAntisuicid.hours.en, 'Friday, Saturday and Sunday nights, 19:00–07:00');
    expect(telVerdeAntisuicid.hours.ro, contains('vineri, sâmbătă și duminică, 19:00–07:00'));
    expect(telVerdeStopFumat.operator, contains('Marius Nasta'));
    expect(telVerdeStopFumat.operatorSource, contains('stopfumat.eu'));
    expect(telVerdeStopFumat.officialSource, contains('Legea-nr.-201_2016'));
  });

  test('the yearly re-check is not forgotten', () {
    final now = DateTime.now();
    for (final line in helplines.where((l) => l.id != '112')) {
      expect(
        helplineCheckCurrent(line, now),
        isTrue,
        reason:
            'RE-CHECK DUE: ${line.name} (${line.number}) had to be re-checked by '
            '${line.recheckBy!.toIso8601String().substring(0, 10)}. Until it is, Nouri shows only 112 for it. '
            'Re-verify number, operator, hours and cost from the operator site and one official source '
            '(research/behaviour/conditions/helplines-ro.md), then update checkedOn and recheckBy in helplines.dart.',
      );
    }
  });

  test('a line is withdrawn on its re-check day, and before its check day', () {
    expect(shippableHelplines(DateTime.utc(2027, 12, 16)), hasLength(3));
    expect(shippableHelplines(DateTime.utc(2027, 12, 17)), [emergency112]);
    expect(withdrawnHelplines(DateTime.utc(2027, 12, 17)), [telVerdeAntisuicid, telVerdeStopFumat]);
    expect(shippableHelplines(DateTime.utc(2026, 12, 16)), [emergency112]);
    // A local time late on the last day still counts as that day.
    expect(shippableHelplines(DateTime(2027, 12, 16, 23, 59)), hasLength(3));
  });

  test('a line with no sources never ships, nor does a fake 112; 112 comes first whatever the order', () {
    final noSources = Helpline(
      id: 'x',
      purpose: HelplinePurpose.alcohol,
      name: 'x',
      number: '0800 000 000',
      operator: 'x',
      forWhom: (en: 'x', ro: 'x'),
      hours: (en: 'x', ro: 'x'),
      cost: (en: 'x', ro: 'x'),
      checkedOn: DateTime.utc(2026, 12, 1),
      recheckBy: DateTime.utc(2027, 12, 1),
    );
    const fake = Helpline(
      id: '112',
      purpose: HelplinePurpose.crisis,
      name: '112',
      number: '0800',
      operator: 'x',
      forWhom: (en: 'x', ro: 'x'),
      hours: (en: 'x', ro: 'x'),
      cost: (en: 'x', ro: 'x'),
    );
    expect(shippableHelplines(today, lines: [noSources, fake]), isEmpty);
    expect(shippableHelplines(today, lines: [telVerdeStopFumat, emergency112]), [emergency112, telVerdeStopFumat]);
  });

  test('alcohol and eating disorders show 112 only', () {
    expect(purposesWithoutALine, {HelplinePurpose.alcohol, HelplinePurpose.eatingDisorders});
    for (final purpose in purposesWithoutALine) {
      expect(helplinesFor({purpose}, today), [emergency112]);
    }
    expect(helplinesFor(const {}, today), [emergency112]);
  });

  test('approach safety notes: crisis beside the mood approaches, Stop Fumat beside quitting smoking', () {
    for (final c in [Condition.depression, Condition.anxiety, Condition.bipolarDisorder]) {
      expect(helplinesFor(helplinePurposesFor(c), today), [emergency112, telVerdeAntisuicid], reason: c.name);
    }
    expect(helplinesFor(helplinePurposesFor(Condition.quittingSmoking), today), [emergency112, telVerdeStopFumat]);
    for (final c in [Condition.alcohol, Condition.bingeEating, Condition.adhd, Condition.insomnia]) {
      expect(helplinesFor(helplinePurposesFor(c), today), [emergency112], reason: c.name);
    }
  });

  group('findings', () {
    SafetyFinding finding(Urgency level, String trigger, {String ruleId = SafetyRuleIds.mentalHealth}) =>
        SafetyFinding(level: level, ruleId: ruleId, trigger: trigger, messageKey: 'x', evidence: const []);

    test('a level-3 hard stop shows 112 only', () {
      for (final f in mentalHealthFindings(
        answers: const MentalHealthAnswers(planOrIntentNow: true, overdoseTaken: true),
      ).where((f) => f.level == Urgency.emergency)) {
        expect(helplinesForFinding(f, today), [emergency112], reason: f.trigger);
      }
      expect(helplinesForFinding(finding(Urgency.emergency, 'thoughts-of-death'), today), [emergency112]);
    });

    test('level-2 mental-health findings from the 2.1 row add the crisis line after 112', () {
      final level2 = mentalHealthFindings(answers: const MentalHealthAnswers(thoughtsOfDeath: true, selfHarm: true))
          .where((f) => f.level == Urgency.seeDoctorSoon);
      expect(level2, isNotEmpty);
      for (final f in level2) {
        expect(helplinesForFinding(f, today), [emergency112, telVerdeAntisuicid], reason: f.trigger);
      }
      expect(helplinesForFinding(finding(Urgency.seeDoctorSoon, 'signs-of-a-high'), today), [emergency112]);
      expect(helplinesForFinding(finding(Urgency.seeDoctorSoon, 'self-harm', ruleId: SafetyRuleIds.alcohol), today), [
        emergency112,
      ]);
      expect(helplinesForFinding(finding(Urgency.askDoctor, 'phq2-positive'), today), [emergency112]);
    });
  });

  group('words', () {
    final digits = RegExp(r'\d{3,}');
    final allowed = {'112', '0800801200', '0800878673'};

    test('every line has hours and says check hours; the crisis line sends any other time to 112', () {
      for (final line in helplines.where((l) => l.id != '112')) {
        final w = helplineWords(line);
        expect(w.en, contains(line.number));
        expect(w.ro, contains(line.number));
        expect(w.en, contains(line.hours.en));
        expect(w.ro, contains(line.hours.ro));
        expect(w.en, contains('check hours'));
        expect(w.ro, contains('verifică programul'));
        expect(w.en, endsWith('call 112.'));
        expect(w.ro, endsWith('sună la 112.'));
      }
      expect(
        helplineWords(telVerdeAntisuicid).en,
        contains('At any other time, or if you are in danger now, call 112.'),
      );
      expect(helplineWords(telVerdeAntisuicid).ro, contains('În orice alt moment, sau dacă ești în pericol acum'));
      expect(helplineWords(emergency112).en, contains('112'));
    });

    test('no other number and no condition named in any line', () {
      for (final line in helplines) {
        final w = helplineWords(line);
        for (final text in [w.en, w.ro]) {
          final found = digits.allMatches(text.replaceAll(RegExp(r'[\s.-]'), '')).map((m) => m[0]!).toSet();
          expect(allowed.containsAll(found), isTrue, reason: text);
          for (final banned in [
            'depress',
            'anxiety',
            'anxiet',
            'bipolar',
            'eating disorder',
            'tulbur',
            'alcohol',
            'alcool',
            'diagnos',
          ]) {
            expect(text.toLowerCase(), isNot(contains(banned)), reason: '$banned in $text');
          }
        }
      }
    });
  });
}
