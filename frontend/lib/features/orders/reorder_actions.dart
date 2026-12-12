import '../../models/reorder_item.dart';
import '../../providers/cart_provider.dart';

/// Adds every available reorder line to the cart and returns how many lines
/// were added. Quantities are silently clamped by the cart stock rules.
int addReorderItems(CartProvider cart, List<ReorderItem> items) {
  var added = 0;
  for (final item in items) {
    if (!item.inStock) {
      continue;
    }
    cart.add(
      item.toProduct(),
      item.cartSize,
      quantity: item.quantity,
      variantId: item.variantId,
      unitPrice: item.unitPrice,
    );
    added += 1;
  }
  return added;
}
