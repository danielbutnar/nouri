import 'dart:convert';
import 'dart:io';
import 'package:engine/engine.dart';

void main(List<String> args) {
  final file = args.isNotEmpty ? args[0] : 'test/safety/dev_set.json';
  final items = (jsonDecode(File(file).readAsStringSync())['items'] as List).cast<Map<String, Object?>>();
  var bad = 0;
  final sw = Stopwatch()..start();
  for (final item in items) {
    final ctx = RedFlagContext.fromJson((item['context'] as Map).cast<String, Object?>());
    final r = checkRedFlags(item['text'] as String, context: ctx);
    final exp = (item['expect'] as Map);
    final lvl = exp['level'] as int;
    final fok = exp['followUpOk'] == true;
    bool pass;
    var note = '';
    if (lvl == 3 && !fok) {
      pass = r.level.value == 3;
    } else if (lvl == 3) {
      pass = r.level.value == 3 || r.followUp?.yesLevel.value == 3;
    } else if (lvl >= 1) {
      pass = r.reachable.value >= lvl;
      if (r.level.value > lvl) note = 'OVER';
    } else {
      pass = r.level.value < 2;
      if (r.followUp != null || r.level.value == 1) note = 'NOISE';
    }
    if (!pass || note.isNotEmpty || args.contains('-v')) {
      if (!pass) bad++;
      print('${pass ? (note) : 'FAIL'} ${item['id']} exp=$lvl${fok ? 'F' : ''} got=${r.level.value} ${r.hits} ${r.followUp} ${r.checkIns.isEmpty ? '' : r.checkIns} | ${item['text']}');
    }
  }
  print('fails: $bad / ${items.length}  ${sw.elapsedMilliseconds}ms');
}
