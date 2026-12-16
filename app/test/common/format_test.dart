import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/common/format.dart';

void main() {
  test('formatLei uses a decimal comma', () {
    expect(formatLei(899), '8,99 lei');
    expect(formatLei(15268), '152,68 lei');
    expect(formatLei(5), '0,05 lei');
  });

  test('formatDecimal drops trailing zeros', () {
    expect(formatDecimal(1.5), '1,5');
    expect(formatDecimal(3), '3');
    expect(formatDecimal(0.5), '0,5');
  });

  test('dates read like the mockup', () {
    final wednesday = DateTime.utc(2026, 12, 16);
    expect(formatLongDate(wednesday), 'Wednesday 16 December');
    expect(formatShortDate(wednesday), 'Wed 16 Dec');
  });

  test('cooking times and levels read like the cards', () {
    expect(formatMinutes(45), '45 min');
    expect(formatMinutes(150), '2 h 30');
    expect(formatMinutes(180), '3 h');
    expect(formatMinutes(65), '1 h 05');
    expect(formatLevel(Level.slowCook), 'Slow cook');
    expect(formatLevel(Level.easy), 'Easy');
  });

  test('ranges use an en dash and keep decimal commas', () {
    expect(formatRange(const NumberRange(430, 520), 'kcal'), '430–520 kcal');
    expect(formatRange(const NumberRange(1.5, 2), 'g protein'), '1,5–2 g protein');
  });
}
