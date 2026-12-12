class Review {
  const Review({
    required this.id,
    required this.productId,
    required this.authorName,
    required this.stars,
    required this.content,
    required this.verified,
    required this.createdAt,
    this.helpfulCount = 0,
  });

  final int id;
  final int productId;
  final String authorName;
  final int stars;
  final String content;
  final bool verified;
  final DateTime createdAt;
  final int helpfulCount;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: (json['id'] as num).toInt(),
      productId: (json['productId'] as num).toInt(),
      authorName: json['authorName'] as String? ?? '',
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      content: json['content'] as String? ?? '',
      verified: json['verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      helpfulCount: (json['helpfulCount'] as num?)?.toInt() ?? 0,
    );
  }
}
