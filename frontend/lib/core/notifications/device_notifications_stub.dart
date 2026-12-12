/// Non-web platforms use the in-app banner only. A native notification plugin
/// would be added here for a mobile release.
Future<bool> showDeviceNotification(String title, String body) async => false;
