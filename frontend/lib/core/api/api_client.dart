import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../l10n/runtime_l10n.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

/// Thin JSON client around `package:http`.
///
/// Everything is same-origin JSON: the JWT is injected here. Errors returned
/// by the backend keep their `{"error": "..."}` message; client-side network
/// and HTTP fallbacks are resolved through [RuntimeL10n] so they follow the
/// selected application locale.
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;
  String? _token;
  void Function()? onUnauthorized;

  String get baseUrl => AppConfig.apiBaseUrl;

  void setToken(String? token) {
    _token = token;
  }

  bool get hasToken => _token != null && _token!.isNotEmpty;

  Map<String, String> _headers() {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (hasToken) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> getUri(Uri uri) => _sendUri('GET', uri);

  /// Downloads a binary response (invoice PDF, media) with the JWT attached.
  Future<List<int>> getBytes(String path) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    late http.Response response;
    try {
      final request = http.Request('GET', uri)
        ..headers.addAll(_headers()..remove('Content-Type'));
      final streamed = await _http.send(request).timeout(AppConfig.requestTimeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException(0, RuntimeL10n.current.apiTimeout);
    } catch (_) {
      throw ApiException(0, RuntimeL10n.current.apiOffline);
    }
    if (response.statusCode >= 400) {
      throw ApiException(
        response.statusCode,
        response.body.isEmpty
            ? _fallbackMessage(response.statusCode)
            : response.body,
      );
    }
    return response.bodyBytes;
  }

  /// Returns the raw response body, used by the GDPR JSON export.
  Future<String> getRaw(String path) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    late http.Response response;
    try {
      final request = http.Request('GET', uri)..headers.addAll(_headers());
      final streamed = await _http.send(request).timeout(AppConfig.requestTimeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException(0, RuntimeL10n.current.apiTimeout);
    } catch (_) {
      throw ApiException(0, RuntimeL10n.current.apiOffline);
    }
    if (response.statusCode >= 400) {
      throw ApiException(response.statusCode, _fallbackMessage(response.statusCode));
    }
    return utf8.decode(response.bodyBytes);
  }

  /// Exact URL including the JWT, for links opened by the browser.
  String authenticatedUrl(String path) {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    if (!hasToken) {
      return uri.toString();
    }
    return uri.replace(queryParameters: {
      ...uri.queryParameters,
      'access_token': _token!,
    }).toString();
  }

  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<dynamic> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _sendUri(String method, Uri relative, {Object? body}) {
    final base = Uri.parse(AppConfig.apiBaseUrl);
    final uri = base.replace(
      path: '${base.path}${relative.path}',
      queryParameters: relative.hasQuery ? relative.queryParameters : null,
    );
    return _sendRequest(method, uri, body: body);
  }

  Future<dynamic> _send(String method, String path, {Object? body}) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    return _sendRequest(method, uri, body: body);
  }

  Future<dynamic> _sendRequest(String method, Uri uri, {Object? body}) async {
    late http.Response response;

    try {
      final request = http.Request(method, uri)..headers.addAll(_headers());
      if (body != null) {
        request.body = jsonEncode(body);
      }
      final streamed = await _http.send(request).timeout(AppConfig.requestTimeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException(0, RuntimeL10n.current.apiTimeout);
    } catch (_) {
      throw ApiException(0, RuntimeL10n.current.apiOffline);
    }

    if (response.statusCode == 401) {
      onUnauthorized?.call();
    }

    if (response.statusCode == 204 || response.body.isEmpty) {
      if (response.statusCode >= 400) {
        throw ApiException(response.statusCode, _fallbackMessage(response.statusCode));
      }
      return null;
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      if (response.statusCode >= 400) {
        throw ApiException(response.statusCode, _fallbackMessage(response.statusCode));
      }
      return null;
    }

    if (response.statusCode >= 400) {
      final message = decoded is Map<String, dynamic> && decoded['error'] is String
          ? decoded['error'] as String
          : _fallbackMessage(response.statusCode);
      throw ApiException(response.statusCode, message);
    }

    return decoded;
  }

  String _fallbackMessage(int status) {
    final l10n = RuntimeL10n.current;
    switch (status) {
      case 400:
        return l10n.apiInvalidRequest;
      case 401:
        return l10n.apiAuthenticationRequired;
      case 403:
        return l10n.apiForbidden;
      case 404:
        return l10n.apiNotFound;
      case 409:
        return l10n.apiConflict;
      default:
        return l10n.errorOccurred;
    }
  }
}
