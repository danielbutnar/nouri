import 'package:flutter/services.dart';

/// Puts [text] on the clipboard. False when the phone refuses (a browser
/// can deny clipboard access), so the caller never claims a copy that did
/// not happen.
Future<bool> copyText(String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  } on Object {
    return false;
  }
}
