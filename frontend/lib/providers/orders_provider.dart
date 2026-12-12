import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/reorder_item.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._api);

  final ApiClient _api;

  List<Order> _orders = const [];
  bool _loading = false;
  String? _error;

  List<Order> get orders => _orders;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.get('/api/orders');
      _orders = (data as List<dynamic>)
          .map((json) => Order.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Order> create({
    required List<CartItem> items,
    required bool pickup,
    int? addressId,
    required String paymentMethod,
    String? promoCode,
    String deliveryOption = 'STANDARD',
    String? pickupPointId,
    String? pickupPointName,
    String? orderNotes,
  }) async {
    final data = await _api.post(
      '/api/orders',
      body: {
        'items': items
            .map((item) => {
                  'productId': item.product.id,
                  'variantId': item.variantId,
                  'size': item.size,
                  'quantity': item.quantity,
                })
            .toList(),
        'pickup': pickup,
        'addressId': pickup ? null : addressId,
        'paymentMethod': paymentMethod,
        'promoCode': (promoCode == null || promoCode.isEmpty) ? null : promoCode,
        'deliveryOption': pickup ? 'PICKUP' : deliveryOption,
        'pickupPointId': pickup ? pickupPointId : null,
        'pickupPointName': pickup ? pickupPointName : null,
        'orderNotes':
            (orderNotes == null || orderNotes.trim().isEmpty) ? null : orderNotes.trim(),
      },
    ) as Map<String, dynamic>;
    final order = Order.fromJson(data);
    _orders = [order, ..._orders];
    notifyListeners();
    return order;
  }

  Future<Order> fetch(int id) async {
    final data = await _api.get('/api/orders/$id');
    final order = Order.fromJson(data as Map<String, dynamic>);
    _orders = _orders.map((item) => item.id == order.id ? order : item).toList();
    notifyListeners();
    return order;
  }

  Future<Order> cancel(int id) async {
    final data = await _api.post('/api/orders/$id/cancel');
    final order = Order.fromJson(data as Map<String, dynamic>);
    _orders = _orders.map((item) => item.id == order.id ? order : item).toList();
    notifyListeners();
    return order;
  }

  Future<List<ReorderItem>> reorder(int id) async {
    final data = await _api.get('/api/orders/$id/reorder') as List<dynamic>;
    return data
        .map((json) => ReorderItem.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<ReorderItem>> essentials() async {
    final data = await _api.get('/api/orders/essentials') as List<dynamic>;
    return data
        .map((json) => ReorderItem.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Returns the invoice PDF bytes; the caller writes or opens the file.
  Future<List<int>> invoice(int id) => _api.getBytes('/api/orders/$id/invoice');

  /// Browser-friendly invoice URL for the current session token.
  String invoiceUrl(int id) => _api.authenticatedUrl('/api/orders/$id/invoice');

  void clear() {
    _orders = const [];
    _error = null;
    notifyListeners();
  }
}
