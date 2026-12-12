class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.active,
    this.phone,
    this.loyaltyPoints = 0,
    this.loyaltyTier = 'BRONZE',
  });

  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final bool active;
  final int loyaltyPoints;
  final String loyaltyTier;

  bool get isAdmin => role == 'ADMIN';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'USER',
      active: json['active'] as bool? ?? true,
      loyaltyPoints: (json['loyaltyPoints'] as num?)?.toInt() ?? 0,
      loyaltyTier: json['loyaltyTier'] as String? ?? 'BRONZE',
    );
  }
}
