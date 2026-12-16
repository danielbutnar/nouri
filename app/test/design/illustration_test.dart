import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/illustrations.dart';

void main() {
  test('every picture has a 1x, 2x and 3x asset in the pubspec folders', () {
    for (final picture in Picture.values) {
      expect(picture.asset, 'assets/img/${picture.id}.webp');
    }
  });

  test('focal points map to the same place as CSS object-position', () {
    expect(Picture.fasoleTocanita.focus, const Alignment(-0.06, 0.02));
    expect(Picture.oua.focus, Alignment.center);
  });

  test('pictures are found by id', () {
    expect(Picture.byId('ciorba-burta'), Picture.ciorbaBurta);
    expect(() => Picture.byId('nope'), throwsArgumentError);
  });
}
