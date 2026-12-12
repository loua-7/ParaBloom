import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small persistent preference store used for onboarding, cookie consent and
/// notification settings. Secure storage is already a dependency and works on
/// web (localStorage) as well as mobile and desktop.
class AppPrefs {
  AppPrefs._();

  static const _storage = FlutterSecureStorage();

  static const onboardingSeenKey = 'parabloom_onboarding_seen';
  static const cookieConsentKey = 'parabloom_cookie_consent';
  static const cookieAnalyticsKey = 'parabloom_cookie_analytics';
  static const cookieMarketingKey = 'parabloom_cookie_marketing';
  static const orderNotificationsKey = 'parabloom_notify_orders';
  static const promoNotificationsKey = 'parabloom_notify_promos';
  static const deviceNotificationsKey = 'parabloom_notify_device';
  static const reorderRemindersKey = 'parabloom_reorder_reminders';

  static Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null;
    }
  }

  static Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Preferences are best-effort on platforms without secure storage.
    }
  }

  static Future<bool> readBool(String key, {bool fallback = false}) async {
    final value = await read(key);
    if (value == null) {
      return fallback;
    }
    return value == 'true';
  }

  static Future<void> writeBool(String key, bool value) =>
      write(key, value ? 'true' : 'false');
}
