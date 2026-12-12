import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/loyalty.dart';

class LoyaltyProvider extends ChangeNotifier {
  LoyaltyProvider(this._api);

  final ApiClient _api;

  LoyaltyAccount? _account;
  bool _loading = false;
  bool _redeeming = false;
  String? _error;
  String? _lastPromoCode;

  LoyaltyAccount? get account => _account;
  int get points => _account?.points ?? 0;
  String get tier => _account?.tier ?? 'BRONZE';
  List<LoyaltyReward> get rewards => _account?.rewards ?? const [];
  bool get loading => _loading;
  bool get redeeming => _redeeming;
  String? get error => _error;
  String? get lastPromoCode => _lastPromoCode;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.get('/api/loyalty') as Map<String, dynamic>;
      _account = LoyaltyAccount.fromJson(data);
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Returns the new promo code, or null with [error] set on failure.
  Future<String?> redeem(int points) async {
    _redeeming = true;
    _error = null;
    _lastPromoCode = null;
    notifyListeners();
    try {
      final data = await _api.post(
        '/api/loyalty/redeem',
        body: {'points': points},
      ) as Map<String, dynamic>;
      _account = LoyaltyAccount.fromJson(data);
      _lastPromoCode = data['promoCode'] as String?;
      return _lastPromoCode;
    } on ApiException catch (error) {
      _error = error.message;
      return null;
    } finally {
      _redeeming = false;
      notifyListeners();
    }
  }

  void clear() {
    _account = null;
    _error = null;
    _lastPromoCode = null;
    notifyListeners();
  }
}
