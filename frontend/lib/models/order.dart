import 'address.dart';

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.productSize,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.variantId,
  });

  final int productId;
  final int? variantId;
  final String productName;
  final String productSize;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: (json['productId'] as num).toInt(),
      variantId: (json['variantId'] as num?)?.toInt(),
      productName: json['productName'] as String? ?? '',
      productSize: json['productSize'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      lineTotal: (json['lineTotal'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Shipping {
  const Shipping({
    required this.label,
    required this.street,
    required this.city,
    required this.phone,
  });

  final String label;
  final String street;
  final String city;
  final String phone;

  factory Shipping.fromJson(Map<String, dynamic> json) {
    return Shipping(
      label: json['label'] as String? ?? '',
      street: json['street'] as String? ?? '',
      city: json['city'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }
}

/// One timestamped status transition returned by the backend.
class OrderHistoryEntry {
  const OrderHistoryEntry({required this.status, required this.changedAt});

  final String status;
  final DateTime changedAt;

  factory OrderHistoryEntry.fromJson(Map<String, dynamic> json) {
    return OrderHistoryEntry(
      status: json['status'] as String? ?? 'RECEIVED',
      changedAt: DateTime.parse(json['changedAt'] as String).toLocal(),
    );
  }
}

class Order {
  const Order({
    required this.id,
    required this.reference,
    required this.createdAt,
    required this.status,
    required this.statusStep,
    required this.pickup,
    required this.paymentMethod,
    required this.subtotal,
    required this.discount,
    required this.delivery,
    required this.total,
    required this.customerName,
    required this.customerEmail,
    required this.items,
    this.deliveryOption = 'STANDARD',
    this.vatAmount = 0,
    this.vatRate = 20,
    this.promoCode,
    this.shipping,
    this.orderNotes,
    this.loyaltyPointsEarned = 0,
    this.history = const [],
    this.cancellable = false,
    this.pickupPointName,
  });

  final int id;
  final String reference;
  final DateTime createdAt;
  final String status;
  final int statusStep;
  final bool pickup;
  final String paymentMethod;
  final double subtotal;
  final double discount;
  final double delivery;
  final double total;
  final String deliveryOption;
  final double vatAmount;
  final double vatRate;
  final String? promoCode;
  final Shipping? shipping;
  final String customerName;
  final String customerEmail;
  final String? orderNotes;
  final int loyaltyPointsEarned;
  final List<OrderHistoryEntry> history;
  final bool cancellable;
  final String? pickupPointName;
  final List<OrderItem> items;

  bool get finished => status == 'DELIVERED';
  bool get cancelled => status == 'CANCELLED';

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: (json['id'] as num).toInt(),
      reference: json['reference'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      status: json['status'] as String? ?? 'RECEIVED',
      statusStep: (json['statusStep'] as num?)?.toInt() ?? 0,
      pickup: json['pickup'] as bool? ?? false,
      paymentMethod: json['paymentMethod'] as String? ?? 'CARD',
      deliveryOption: json['deliveryOption'] as String? ?? 'STANDARD',
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      delivery: (json['delivery'] as num?)?.toDouble() ?? 0,
      vatAmount: (json['vatAmount'] as num?)?.toDouble() ?? 0,
      vatRate: (json['vatRate'] as num?)?.toDouble() ?? 20,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      promoCode: json['promoCode'] as String?,
      shipping: json['shipping'] == null
          ? null
          : Shipping.fromJson(json['shipping'] as Map<String, dynamic>),
      customerName: json['customerName'] as String? ?? '',
      customerEmail: json['customerEmail'] as String? ?? '',
      orderNotes: json['orderNotes'] as String?,
      loyaltyPointsEarned: (json['loyaltyPointsEarned'] as num?)?.toInt() ?? 0,
      history: (json['history'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(OrderHistoryEntry.fromJson)
          .toList(),
      cancellable: json['cancellable'] as bool? ?? false,
      pickupPointName: json['pickupPointName'] as String?,
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Address snapshot when delivered home, null for Click & Collect.
  Address? get addressSnapshot => shipping == null
      ? null
      : Address(
          id: 0,
          label: shipping!.label,
          street: shipping!.street,
          city: shipping!.city,
          phone: shipping!.phone,
        );
}
