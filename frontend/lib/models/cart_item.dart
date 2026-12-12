import 'product.dart';

class CartItem {
  CartItem({
    required this.product,
    required this.size,
    required this.quantity,
    this.variantId,
    double? unitPrice,
  }) : unitPrice = unitPrice ?? product.price;

  /// Mutable so the cart can adopt a fresher catalogue snapshot.
  Product product;
  final String size;
  final int? variantId;
  double unitPrice;
  int quantity;

  double get lineTotal => unitPrice * quantity;

  String get key => '${product.id}|${variantId ?? size}';
}
