import 'app_prefs.dart';

/// Cookie preferences stored locally. Essential cookies are always on.
class ConsentSettings {
  const ConsentSettings({
    this.analytics = false,
    this.marketing = false,
  });

  final bool analytics;
  final bool marketing;
}

Future<ConsentSettings?> readConsent() async {
  final decided = await AppPrefs.readBool(AppPrefs.cookieConsentKey);
  if (!decided) {
    return null;
  }
  return ConsentSettings(
    analytics: await AppPrefs.readBool(AppPrefs.cookieAnalyticsKey),
    marketing: await AppPrefs.readBool(AppPrefs.cookieMarketingKey),
  );
}

Future<void> saveConsent({required bool analytics, required bool marketing}) async {
  await AppPrefs.writeBool(AppPrefs.cookieAnalyticsKey, analytics);
  await AppPrefs.writeBool(AppPrefs.cookieMarketingKey, marketing);
  await AppPrefs.writeBool(AppPrefs.cookieConsentKey, true);
}
