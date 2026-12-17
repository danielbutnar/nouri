import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  final today = DateTime.utc(2026, 12, 16);

  test('only 112 ships today', () {
    expect(shippableHelplines(today), [emergency112]);
    expect(emergency112.number, '112');
  });

  test('no number is written for any line that has not been phoned', () {
    for (final line in helplines.where((l) => l.id != '112')) {
      expect(line.number, isNull, reason: line.id);
      expect(line.hours, isNull, reason: line.id);
      expect(line.verifiedOn, isNull, reason: line.id);
    }
    expect({for (final l in helplines) l.purpose}, HelplinePurpose.values.toSet());
    expect(unverifiedHelplines(today).map((l) => l.id), [
      'ro-crisis',
      'ro-alcohol',
      'ro-eating-disorders',
      'ro-quit-smoking',
    ]);
  });

  test('a line ships for a year after it is phoned, then is withdrawn', () {
    final phoned = Helpline(
      id: 'test-line',
      purpose: HelplinePurpose.crisis,
      number: '0000',
      hours: 'test',
      verifiedOn: DateTime.utc(2026, 1, 1),
    );
    final lines = [emergency112, phoned];
    expect(shippableHelplines(DateTime.utc(2026, 12, 31), lines: lines), lines);
    expect(shippableHelplines(DateTime.utc(2027, 1, 2), lines: lines), [emergency112]);
    expect(shippableHelplines(DateTime.utc(2025, 12, 31), lines: lines), [emergency112]);
  });

  test('a line with a date but no number never ships, nor does a fake 112', () {
    final noNumber = Helpline(id: 'x', purpose: HelplinePurpose.alcohol, verifiedOn: DateTime.utc(2026, 12, 1));
    const fake = Helpline(id: '112', purpose: HelplinePurpose.crisis, number: '0800');
    expect(shippableHelplines(today, lines: [noNumber, fake]), isEmpty);
  });
}
