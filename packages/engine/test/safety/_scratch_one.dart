import 'package:engine/engine.dart';

void main(List<String> args) {
  for (final t in args) {
    print('${checkRedFlags(t)}  | ${foldRedFlagText(t)}');
  }
}
