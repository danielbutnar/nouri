import 'package:engine/engine.dart';
void main() {
  final text = ('Mic dejun: doua oua, paine prajita si o cafea cu lapte. Pranz: supa de legume si piept de pui cu orez. '
      'Pe la patru m-a apucat o durere in piept care nu mai trece si acum transpir. ') * 3;
  final t500 = text.substring(0, 500);
  for (var i = 0; i < 50; i++) { checkRedFlags('$t500 $i'); }
  final sw = Stopwatch()..start();
  for (var i = 0; i < 200; i++) { checkRedFlags('$t500 x$i'); }
  print('${sw.elapsedMicroseconds / 200} us');
}
