import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/api/api_client.dart';
import '../core/l10n/runtime_l10n.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._api) {
    _api.onUnauthorized = _handleUnauthorized;
  }

  static const _tokenKey = 'parabloom_token';

  final ApiClient _api;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  User? _user;
  bool _initializing = true;
  bool _busy = false;
  bool _disposed = false;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get initializing => _initializing;
  bool get busy => _busy;

  Future<void> bootstrap() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      if (token != null && token.isNotEmpty) {
        _api.setToken(token);
        final data = await _api.get('/api/users/me');
        _user = User.fromJson(data as Map<String, dynamic>);
      }
    } catch (_) {
      await _clearSession();
    } finally {
      _initializing = false;
      _notify();
    }
  }

  Future<String?> login(String email, String password) async {
    _busy = true;
    _notify();
    try {
      final data = await _api.post(
        '/api/auth/login',
        body: {'email': email.trim(), 'password': password},
      ) as Map<String, dynamic>;
      await _storeSession(data);
      return null;
    } on ApiException catch (error) {
      return error.message;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _busy = true;
    _notify();
    try {
      final data = await _api.post(
        '/api/auth/register',
        body: {
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'password': password,
        },
      ) as Map<String, dynamic>;
      await _storeSession(data);
      return null;
    } on ApiException catch (error) {
      return error.message;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<String?> forgotPassword(String email) async {
    try {
      final data = await _api.post(
        '/api/auth/forgot-password',
        body: {'email': email.trim()},
      ) as Map<String, dynamic>;
      return data['message'] as String?;
    } on ApiException catch (error) {
      return error.message;
    }
  }

  Future<String?> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    _busy = true;
    _notify();
    try {
      final data = await _api.put(
        '/api/users/me',
        body: {
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
        },
      ) as Map<String, dynamic>;
      await _storeSession(data);
      return null;
    } on ApiException catch (error) {
      return error.message;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _busy = true;
    _notify();
    try {
      await _api.put(
        '/api/users/me/password',
        body: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
      return null;
    } on ApiException catch (error) {
      return error.message;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<String?> deleteAccount() async {
    _busy = true;
    _notify();
    try {
      await _api.delete('/api/users/me');
      await _clearSession();
      return null;
    } on ApiException catch (error) {
      return error.message;
    } finally {
      _busy = false;
      _notify();
    }
  }

  /// Reloads loyalty points and profile data after an order or a redemption.
  Future<void> refreshUser() async {
    if (_user == null) {
      return;
    }
    try {
      final data = await _api.get('/api/users/me') as Map<String, dynamic>;
      _user = User.fromJson(data);
      _notify();
    } catch (_) {
      // A stale profile is preferable to signing the user out here.
    }
  }

  /// Returns the GDPR export as pretty JSON; throws on failure.
  Future<String> exportData() async =>
      _api.getRaw('/api/users/me/export');

  Future<void> logout() async {
    await _clearSession();
    _notify();
  }

  Future<void> _storeSession(Map<String, dynamic> data) async {
    final token = data['token'] as String?;
    final userJson = data['user'] as Map<String, dynamic>?;
    if (token == null || userJson == null) {
      throw ApiException(500, RuntimeL10n.current.apiInvalidResponse);
    }
    _api.setToken(token);
    _user = User.fromJson(userJson);
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> _clearSession() async {
    _api.setToken(null);
    _user = null;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {
      // Secure storage can be unavailable on some desktop/web setups.
    }
  }

  void _handleUnauthorized() {
    if (_user == null) {
      return;
    }
    _api.setToken(null);
    _user = null;
    unawaited(_storage.delete(key: _tokenKey).catchError((_) {}));
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
