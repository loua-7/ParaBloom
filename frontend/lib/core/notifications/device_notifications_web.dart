import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Shows a browser notification when the visitor has granted permission.
/// Returns false when notifications are unavailable or refused.
Future<bool> showDeviceNotification(String title, String body) async {
  try {
    var permission = web.Notification.permission;
    if (permission == 'default') {
      permission = (await web.Notification.requestPermission().toDart).toDart;
    }
    if (permission != 'granted') {
      return false;
    }
    web.Notification(
      title,
      web.NotificationOptions(body: body, lang: 'fr'),
    );
    return true;
  } catch (_) {
    return false;
  }
}
