import 'product.dart';

/// A product proposed by the backend for a one-tap reorder.
class ReorderItem {
  const ReorderItem({
    required this.productId,
    required this.productName,
    required this.productSize,
    required this.quantity,
    required this.unitPrice,
    required this.availableStock,
    this.variantId,
  });

  final int productId;
  final int? variantId;
  final String productName;
  final String productSize;
  final int quantity;
  final double unitPrice;
  final int availableStock;

  bool get inStock => availableStock > 0;

  /// Minimal catalogue snapshot so the reorder can be placed in the cart.
  Product toProduct() => Product(
        id: productId,
        name: productName,
        brand: '',
        category: '',
        price: unitPrice,
        rating: 0,
        reviewCount: 0,
        stock: availableStock,
        inStock: availableStock > 0,
      );

  String get cartSize => productSize.trim().isEmpty ? 'Standard' : productSize;

  factory ReorderItem.fromJson(Map<String, dynamic> json) {
    return ReorderItem(
      productId: (json['productId'] as num).toInt(),
      variantId: (json['variantId'] as num?)?.toInt(),
      productName: json['productName'] as String? ?? '',
      productSize: json['productSize'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      availableStock: (json['availableStock'] as num?)?.toInt() ?? 0,
    );
  }
}
