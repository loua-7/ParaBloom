class ProductPhoto {
  const ProductPhoto({
    required this.id,
    required this.url,
    required this.position,
    this.alt,
    this.kind = 'gallery',
  });

  final int id;
  final String url;
  final String? alt;
  final int position;
  final String kind;

  factory ProductPhoto.fromJson(Map<String, dynamic> json) {
    return ProductPhoto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      url: json['url'] as String? ?? '',
      alt: json['alt'] as String?,
      position: (json['position'] as num?)?.toInt() ?? 0,
      kind: json['kind'] as String? ?? 'gallery',
    );
  }
}

class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.label,
    required this.price,
    required this.stock,
    this.oldPrice,
    this.discountPercent,
    this.inStock = false,
    this.sku,
    this.images = const [],
  });

  final int id;
  final String label;
  final double price;
  final double? oldPrice;
  final int? discountPercent;
  final int stock;
  final bool inStock;
  final String? sku;
  final List<ProductPhoto> images;

  bool get onSale => oldPrice != null && oldPrice! > price;

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: json['label'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      oldPrice: (json['oldPrice'] as num?)?.toDouble(),
      discountPercent: (json['discountPercent'] as num?)?.toInt(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      inStock: json['inStock'] as bool? ?? false,
      sku: json['sku'] as String?,
      images: (json['images'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ProductPhoto.fromJson)
          .toList(),
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.inStock,
    this.oldPrice,
    this.discountPercent,
    this.description,
    this.descriptionEn,
    this.ingredients,
    this.usageAdvice,
    this.precautions,
    this.imageUrl,
    this.needs = const [],
    this.images = const [],
    this.variants = const [],
    this.brandId,
    this.categoryId,
    this.vatRate = 20,
    this.loyaltyPoints = 0,
    this.featured = false,
    this.isNew = false,
    this.slug,
  });

  final int id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double? oldPrice;
  final int? discountPercent;
  final double rating;
  final int reviewCount;
  final int stock;
  final bool inStock;
  final String? description;
  final String? descriptionEn;
  final String? ingredients;
  final String? usageAdvice;
  final String? precautions;
  final String? imageUrl;
  final List<String> needs;
  final List<ProductPhoto> images;
  final List<ProductVariant> variants;
  final int? brandId;
  final int? categoryId;
  final double vatRate;
  final int loyaltyPoints;
  final bool featured;
  final bool isNew;
  final String? slug;

  bool get onSale => oldPrice != null && oldPrice! > price;

  String? get primaryImageUrl {
    if (images.isNotEmpty) {
      return images.first.url;
    }
    return imageUrl;
  }

  ProductVariant? findVariant(String label) {
    for (final variant in variants) {
      if (variant.label == label) {
        return variant;
      }
    }
    return null;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      oldPrice: (json['oldPrice'] as num?)?.toDouble(),
      discountPercent: (json['discountPercent'] as num?)?.toInt(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      inStock: json['inStock'] as bool? ?? false,
      description: json['description'] as String?,
      descriptionEn: json['descriptionEn'] as String?,
      ingredients: json['ingredients'] as String?,
      usageAdvice: json['usageAdvice'] as String?,
      precautions: json['precautions'] as String?,
      imageUrl: json['imageUrl'] as String?,
      needs: (json['needs'] as List<dynamic>? ?? const [])
          .map((need) => need.toString())
          .toList(),
      images: (json['images'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ProductPhoto.fromJson)
          .toList(),
      variants: (json['variants'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ProductVariant.fromJson)
          .toList(),
      brandId: (json['brandId'] as num?)?.toInt(),
      categoryId: (json['categoryId'] as num?)?.toInt(),
      vatRate: (json['vatRate'] as num?)?.toDouble() ?? 20,
      loyaltyPoints: (json['loyaltyPoints'] as num?)?.toInt() ?? 0,
      featured: json['featured'] as bool? ?? false,
      isNew: json['isNew'] as bool? ?? false,
      slug: json['slug'] as String?,
    );
  }
}
