import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads [text] as a file called [name]: a Blob and a hidden link with
/// `download`, clicked once. Nothing leaves the device: the Blob URL is
/// local to this page and is revoked a little later (Safari reads it after
/// the click returns).
Future<bool> saveTextFile(String name, String text, {String type = 'text/plain'}) async {
  final blob = web.Blob([text.toJS].toJS, web.BlobPropertyBag(type: '$type;charset=utf-8'));
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..style.display = 'none';
  web.document.body?.append(link);
  link.click();
  link.remove();
  Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
  return true;
}
