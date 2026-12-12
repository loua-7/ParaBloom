import 'dart:io';

/// Saves a text file next to the current executable on desktop platforms.
/// Mobile builds share the content through the UI instead.
Future<bool> downloadTextFile(
  String filename,
  String content,
  String mimeType,
) async {
  try {
    final file = File(filename);
    await file.writeAsString(content);
    return true;
  } catch (_) {
    return false;
  }
}

/// Saves raw bytes (invoice PDF) next to the current executable.
Future<bool> downloadBytesFile(
  String filename,
  List<int> bytes,
  String mimeType,
) async {
  try {
    final file = File(filename);
    await file.writeAsBytes(bytes, flush: true);
    return true;
  } catch (_) {
    return false;
  }
}
