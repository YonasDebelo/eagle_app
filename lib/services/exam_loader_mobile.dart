import 'dart:io';

/// Reads asset directly from file system during local testing to prevent
/// BinaryMessenger platform channel mock timeouts in testWidgets.
String? readAssetFileIfTest(String path) {
  try {
    final file = File(path);
    return file.existsSync() ? file.readAsStringSync() : null;
  } catch (_) {
    return null;
  }
}
