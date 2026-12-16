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
}
