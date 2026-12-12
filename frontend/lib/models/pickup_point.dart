class PickupPoint {
  const PickupPoint({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.postcode,
    required this.hours,
  });

  final int id;
  final String name;
  final String address;
  final String city;
  final String postcode;
  final String hours;

  String get fullAddress => '$address, $postcode $city';

  factory PickupPoint.fromJson(Map<String, dynamic> json) {
    return PickupPoint(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      postcode: json['postcode'] as String? ?? '',
      hours: json['hours'] as String? ?? '',
    );
  }
}
