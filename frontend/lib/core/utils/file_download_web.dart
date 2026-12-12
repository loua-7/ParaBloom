import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Triggers a browser download through a temporary `data:` link.
Future<bool> downloadTextFile(
  String filename,
  String content,
  String mimeType,
) async {
  return downloadBytesFile(
    filename,
    utf8.encode(content),
    mimeType,
  );
}

/// Triggers a browser download for binary content with a blob URL.
Future<bool> downloadBytesFile(
  String filename,
  List<int> bytes,
  String mimeType,
) async {
  try {
    final data = Uint8List.fromList(bytes);
    final blob = web.Blob(
      [data.toJS].toJS,
      web.BlobPropertyBag(type: mimeType),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = filename;
    anchor.click();
    web.URL.revokeObjectURL(url);
    return true;
  } catch (_) {
    return false;
  }
}
