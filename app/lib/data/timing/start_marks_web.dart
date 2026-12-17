import 'package:web/web.dart' as web;

/// Puts [name] on the page's performance timeline.
void startMark(String name) {
  try {
    web.window.performance.mark(name);
  } on Object {
    // A browser without user timing: nothing to measure.
  }
}
