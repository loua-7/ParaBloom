class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.status,
    required this.reference,
    required this.createdAt,
    required this.read,
    this.orderId,
  });

  final int id;
  final String type;
  final String? status;
  final String? reference;
  final int? orderId;
  final DateTime createdAt;
  final bool read;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String? ?? 'ORDER_STATUS',
      status: json['status'] as String?,
      reference: json['reference'] as String?,
      orderId: (json['orderId'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      read: json['read'] as bool? ?? false,
    );
  }
}
