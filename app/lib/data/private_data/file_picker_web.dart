import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Whether this build can open a file chooser.
const canPickFiles = true;

/// Opens the browser's file chooser and reads the chosen file as text.
/// Null when the person cancels. Nothing is uploaded: the file is read in
/// this page only.
Future<({String name, String text})?> pickTextFile({String accept = '.json'}) {
  final done = Completer<({String name, String text})?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept
    ..style.display = 'none';
  void finish(({String name, String text})? value) {
    if (!done.isCompleted) done.complete(value);
    input.remove();
  }

  input.addEventListener(
    'change',
    (web.Event _) {
      final file = input.files?.item(0);
      if (file == null) {
        finish(null);
        return;
      }
      file.text().toDart.then(
        (text) => finish((name: file.name, text: text.toDart)),
        onError: (Object _) => finish(null),
      );
    }.toJS,
  );
  input.addEventListener('cancel', ((web.Event _) => finish(null)).toJS);
  web.document.body?.append(input);
  input.click();
  return done.future;
}
