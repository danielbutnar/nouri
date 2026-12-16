import 'dart:io';
import 'package:engine/engine.dart';

void main(List<String> args) {
  var bad = 0;
  for (final line in File(args[0]).readAsLinesSync()) {
    if (line.trim().isEmpty) continue;
    final i = line.indexOf('|');
    final lvl = int.parse(line.substring(0, i));
    final text = line.substring(i + 1);
    final r = checkRedFlags(text);
    bool pass;
    if (lvl == 3) {
      pass = r.level.value == 3;
    } else if (lvl == -1) {
      pass = true;
    } else if (lvl >= 1) {
      pass = r.reachable.value >= lvl;
    } else {
      pass = r.level.value < 2;
    }
    if (!pass || args.contains('-v') || (lvl == 0 && r.followUp != null)) {
      if (!pass) bad++;
      print('${pass ? 'noise' : 'FAIL'} $lvl got=${r.level.value} ${r.hits} ${r.followUp} | $text');
    }
  }
  print('bad $bad');
}
