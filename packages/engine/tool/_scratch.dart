import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';

void main(List<String> args) {
  if (args.isNotEmpty && args[0] == '-f') {
    for (final line in File(args[1]).readAsLinesSync()) {
      if (line.trim().isEmpty) continue;
      print('${checkRedFlags(line)}  <= $line');
    }
    return;
  }
  // print failing ids with context
  final ids = args.toSet();
  for (final f in Directory('test/safety').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
    final j = jsonDecode(f.readAsStringSync());
    final items = j is Map ? j['items'] as List : j as List;
    for (final i in items) {
      if (ids.contains(i['id'])) {
        final ctx = RedFlagContext.fromJson((i['context'] as Map? ?? {}).cast<String, Object?>());
        print('${i['id']} ctx=${i['context']} exp=${i['expect']}\n   ${checkRedFlags(i['text'], context: ctx)}');
      }
    }
  }
}
