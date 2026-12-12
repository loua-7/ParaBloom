import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Client-side cart. Prices are only used for the estimate: the backend
/// always recomputes the authoritative totals when the order is created.
class CartProvider extends ChangeNotifier {
  static const double deliveryFee = 3.00;
  static const double expressFee = 4.90;

  /// Free delivery threshold in catalogue euros. [MainShell] updates it from
  /// the selected market (50 EUR for FR, 30 GBP for UK, 150 TND for TN).
  double freeDeliveryFrom = 50.00;

  final List<CartItem> _items = [];
  final List<CartItem> _saved = [];

  List<CartItem> get items => List.unmodifiable(_items);

  /// Products kept aside without leaving the basket ("pour plus tard").
  List<CartItem> get savedItems => List.unmodifiable(_saved);

  bool get isEmpty => _items.isEmpty;
  int get savedCount => _saved.length;

  int get itemCount =>
      _items.fold(0, (total, item) => total + item.quantity);

  double get subtotal =>
      _round(_items.fold(0, (total, item) => total + item.lineTotal));

  /// Quantity the backend will accept for this line.
  int availableStock(CartItem item) {
    final variantId = item.variantId;
    if (variantId != null) {
      for (final variant in item.product.variants) {
        if (variant.id == variantId) {
          return variant.stock;
        }
      }
    }
    return item.product.stock;
  }

  int maxQuantity(CartItem item) {
    final stock = availableStock(item);
    return stock <= 0 ? 0 : (stock > 99 ? 99 : stock);
  }

  bool isAtMax(CartItem item) => item.quantity >= maxQuantity(item);

  /// Adds a product, merging identical lines and never exceeding the stock
  /// currently known by the client.
  void add(
    Product product,
    String size, {
    int quantity = 1,
    int? variantId,
    double? unitPrice,
  }) {
    if (quantity <= 0) {
      return;
    }
    final key = '${product.id}|${variantId ?? size}';
    CartItem? existing;
    for (final item in _items) {
      if (item.key == key) {
        existing = item;
        break;
      }
    }
    if (existing != null) {
      final max = maxQuantity(existing);
      existing.quantity =
          (existing.quantity + quantity) > max ? max : existing.quantity + quantity;
    } else {
      final item = CartItem(
        product: product,
        size: size,
        quantity: quantity,
        variantId: variantId,
        unitPrice: unitPrice,
      );
      final max = maxQuantity(item);
      if (max == 0) {
        return;
      }
      if (item.quantity > max) {
        item.quantity = max;
      }
      _items.add(item);
    }
    notifyListeners();
  }

  void increment(CartItem item) {
    if (isAtMax(item)) {
      return;
    }
    item.quantity += 1;
    notifyListeners();
  }

  void decrement(CartItem item) {
    if (item.quantity <= 1) {
      remove(item);
      return;
    }
    item.quantity -= 1;
    notifyListeners();
  }

  void remove(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  /// Keeps the line for a later visit instead of deleting it.
  void saveForLater(CartItem item) {
    _items.remove(item);
    _saved.add(item);
    notifyListeners();
  }

  void moveToCart(CartItem item) {
    _saved.remove(item);
    final max = maxQuantity(item);
    if (max == 0) {
      notifyListeners();
      return;
    }
    if (item.quantity > max) {
      item.quantity = max;
    }
    if (!_items.any((line) => line.key == item.key)) {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeSaved(CartItem item) {
    _saved.remove(item);
    notifyListeners();
  }

  /// Adopts the latest catalogue price/stock snapshot for a line.
  void applyLatestProduct(CartItem item, Product fresh) {
    item.product = fresh;
    final variantId = item.variantId;
    if (variantId != null) {
      for (final variant in fresh.variants) {
        if (variant.id == variantId) {
          item.unitPrice = variant.price;
          break;
        }
      }
    } else {
      item.unitPrice = fresh.price;
    }
    final max = maxQuantity(item);
    if (max > 0 && item.quantity > max) {
      item.quantity = max;
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  void clearAll() {
    _items.clear();
    _saved.clear();
    notifyListeners();
  }

  double discount(int percent) {
    if (percent <= 0) {
      return 0;
    }
    return _round(subtotal * percent / 100);
  }

  double delivery({
    required bool pickup,
    int promoPercent = 0,
    bool express = false,
  }) {
    if (pickup) {
      return 0;
    }
    final net = subtotal - discount(promoPercent);
    if (net >= freeDeliveryFrom) {
      return 0;
    }
    return _round(deliveryFee + (express ? expressFee : 0));
  }

  double total({
    required bool pickup,
    int promoPercent = 0,
    bool express = false,
  }) {
    return _round(
      subtotal -
          discount(promoPercent) +
          delivery(pickup: pickup, promoPercent: promoPercent, express: express),
    );
  }

  double remainingForFreeDelivery(int promoPercent) {
    final net = subtotal - discount(promoPercent);
    final remaining = freeDeliveryFrom - net;
    return remaining <= 0 ? 0 : _round(remaining);
  }

  double freeDeliveryProgress(int promoPercent) {
    if (freeDeliveryFrom <= 0) {
      return 1;
    }
    final net = subtotal - discount(promoPercent);
    final progress = net / freeDeliveryFrom;
    return progress.clamp(0, 1).toDouble();
  }

  double _round(double value) => (value * 100).roundToDouble() / 100;
}
