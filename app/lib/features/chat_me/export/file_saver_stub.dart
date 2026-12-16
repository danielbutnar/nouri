/// No file saving outside the browser yet: returns false, so the caller
/// offers the copy instead.
Future<bool> saveTextFile(String name, String text, {String type = 'text/plain'}) async => false;
