class Address {
  const Address({
    required this.id,
    required this.label,
    required this.street,
    required this.city,
    required this.phone,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String label;
  final String street;
  final String city;
  final String phone;

  /// Optional coordinates captured from the device location.
  final double? latitude;
  final double? longitude;

  String get full => '$street, $city';

  bool get hasCoordinates => latitude != null && longitude != null;

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: (json['id'] as num).toInt(),
      label: json['label'] as String? ?? '',
      street: json['street'] as String? ?? '',
      city: json['city'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}
