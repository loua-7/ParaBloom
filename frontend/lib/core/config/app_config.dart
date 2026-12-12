import 'package:flutter/foundation.dart';

/// Single place where the API base URL is configured.
///
/// Android emulators reach the host through 10.0.2.2, every other platform
/// (Chrome, iOS simulator, desktop) uses localhost. Override it for a physical
/// device or a remote server with:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
class AppConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Single market switch: FR (default), UK or TN.
  /// Override with `--dart-define=MARKET=UK` (or `TN`).
  static const String market = String.fromEnvironment('MARKET', defaultValue: 'FR');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) {
      return _override;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  /// Backend root without the `/api` suffix, used for `/media/**` URLs.
  static String get mediaBaseUrl {
    final base = apiBaseUrl;
    final trimmed = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return trimmed.replaceFirst(RegExp(r'/api$'), '');
  }

  /// Turns a backend-relative media path into a loadable URL.
  static String mediaUrl(String path) {
    if (path.isEmpty) return path;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    if (path.startsWith('/media/')) return '$mediaBaseUrl$path';
    return path;
  }

  static const Duration requestTimeout = Duration(seconds: 15);
}
