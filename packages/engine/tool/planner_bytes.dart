// Compares the planner's plans in the Dart VM and in the JavaScript build
// byte for byte (0013 Q14), on the gate set of tool/planner_gates.dart, and
// prints the gate timings measured under Node (the JS engine of the web
// build; Safari and phones are not measured here). Needs `node`.
//
//     dart run tool/planner_bytes.dart [--dates 48]
import 'dart:io';

import 'src/planner_js.dart';

Future<void> main(List<String> args) async {
  final i = args.indexOf('--dates');
  final dates = i >= 0 ? int.parse(args[i + 1]) : 48;
  if (!nodeAvailable()) {
    stderr.writeln('node is not installed here: nothing compared.');
    exitCode = 2;
    return;
  }
  final engine = Directory.current.path;
  final c = await compareWithJs(engineDir: engine, workDir: '$engine/.dart_tool/planner_js', dates: dates);
  stdout
    ..writeln(
      'Planner plans, Dart VM vs dart compile js -O4 under Node ${Process.runSync('node', ['--version']).stdout}'
          .trim(),
    )
    ..writeln('${c.vm.length} plans ($dates start dates): ${c.identical ? 'byte-identical' : 'DIFFERENT'}')
    ..writeln('compile ${c.compileMillis} ms, Node run ${c.runMillis} ms');
  if (!c.identical) {
    stdout.writeln(c.firstDifference);
    exitCode = 1;
  }
  stdout
    ..writeln('\nGate timings under Node:')
    ..writeln(c.jsTiming);
}
