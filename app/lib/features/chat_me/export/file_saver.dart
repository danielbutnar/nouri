// Saves a text file: a browser download on the web, nothing elsewhere yet
// (native builds are not shipped; 0001).
export 'file_saver_stub.dart' if (dart.library.js_interop) 'file_saver_web.dart';
