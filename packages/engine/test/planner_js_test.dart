// 0013 Q14: the same plan on every platform. The planner gate set (7- and
// 14-day dinner plans, a 7-day plan of 3 meals, also in slices, and the
// exact solver's plan) is compiled with `dart compile js -O4` (a Flutter web
// release's level), run under Node and compared with the Dart VM byte for
// byte. Skipped where node is not installed. The full set:
// `dart run tool/planner_bytes.dart --dates 48`.
@Timeout(Duration(minutes: 5))
library;

import 'dart:io';

import 'package:test/test.dart';

import '../tool/src/planner_js.dart';

void main() {
  final node = nodeAvailable();
  test('the JavaScript build makes the plans of the Dart VM, byte for byte', () async {
    final work = Directory.systemTemp.createTempSync('nouri_planner_js');
    addTearDown(() => work.deleteSync(recursive: true));
    final c = await compareWithJs(engineDir: Directory.current.path, workDir: work.path, dates: 4);
    expect(c.vm.length, 4 * 5);
    expect(c.js.length, c.vm.length, reason: c.firstDifference);
    expect(c.identical, isTrue, reason: c.firstDifference);
    expect(c.jsTiming, contains('heuristic objective equal to exact: 4,'));
  }, skip: node ? false : 'node is not installed here');
}
