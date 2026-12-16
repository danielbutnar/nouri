import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/illustrations.dart';

void main() {
  test('every picture is rendered at 1x, 2x and 3x', () {
    for (final picture in Picture.values) {
      for (final folder in ['', '2.0x/', '3.0x/']) {
        expect(File('assets/img/$folder${picture.id}.webp').existsSync(), isTrue, reason: '$folder${picture.id}');
      }
    }
  });

  test('focal points map to the same place as CSS object-position', () {
    final focus = Picture.fasoleTocanita.focus;
    expect(focus.x, closeTo(-0.06, 1e-9));
    expect(focus.y, closeTo(0.02, 1e-9));
    expect(Picture.oua.focus, Alignment.center);
  });

  test('pictures are found by id', () {
    expect(Picture.byId('ciorba-burta'), Picture.ciorbaBurta);
    expect(() => Picture.byId('nope'), throwsArgumentError);
  });
}
