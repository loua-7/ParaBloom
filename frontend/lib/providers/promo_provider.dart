import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../core/l10n/runtime_l10n.dart';

/// Holds the promo code validated by the backend.
///
/// The cart only displays an estimate: the authoritative discount is always
/// recomputed by the server when the order is created.
class PromoProvider extends ChangeNotifier {
  PromoProvider(this._api);

  final ApiClient _api;

  String? _code;
  int _percent = 0;
  bool _busy = false;

  String? get code => _code;
  int get percent => _percent;
  bool get busy => _busy;
  bool get hasPromo => _code != null && _percent > 0;

  /// Returns the localized message on failure, null on success.
  Future<String?> apply(String code) async {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) {
      return RuntimeL10n.current.promoEnterCode;
    }
    _busy = true;
    notifyListeners();
    try {
      final data = await _api.post(
        '/api/promo/validate',
        body: {'code': trimmed},
      ) as Map<String, dynamic>;
      final valid = data['valid'] as bool? ?? false;
      if (!valid) {
        _code = null;
        _percent = 0;
        return data['message'] as String? ??
            RuntimeL10n.current.promoInvalidCode;
      }
      _code = data['code'] as String? ?? trimmed;
      _percent = (data['discountPercent'] as num?)?.toInt() ?? 0;
      return null;
    } on ApiException catch (error) {
      return error.message;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void clear() {
    if (_code == null) {
      return;
    }
    _code = null;
    _percent = 0;
    notifyListeners();
  }
}
