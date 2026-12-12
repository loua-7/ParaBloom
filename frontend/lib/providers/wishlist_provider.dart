import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/product.dart';

class WishlistProvider extends ChangeNotifier {
  WishlistProvider(this._api);

  final ApiClient _api;

  List<Product> _products = const [];
  final Set<int> _ids = {};
  bool _loading = false;
  String? _error;

  List<Product> get products => _products;
  bool get loading => _loading;
  String? get error => _error;
  int get count => _ids.length;

  bool contains(int productId) => _ids.contains(productId);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.get('/api/wishlist');
      _products = (data as List<dynamic>)
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
      _ids
        ..clear()
        ..addAll(_products.map((product) => product.id));
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Returns the French error message when the call fails.
  Future<String?> toggle(Product product) async {
    final wasWished = _ids.contains(product.id);
    try {
      if (wasWished) {
        await _api.delete('/api/wishlist/${product.id}');
        _ids.remove(product.id);
        _products = _products.where((item) => item.id != product.id).toList();
      } else {
        await _api.put('/api/wishlist/${product.id}');
        _ids.add(product.id);
        _products = [product, ..._products];
      }
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      return error.message;
    }
  }

  void clear() {
    _products = const [];
    _ids.clear();
    _error = null;
    notifyListeners();
  }
}
