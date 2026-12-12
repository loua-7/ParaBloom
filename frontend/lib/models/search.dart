import '../models/catalogue_meta.dart';
import '../models/product.dart';

/// Autocomplete payload returned by `/api/suggestions`.
class Suggestions {
  const Suggestions({
    this.products = const [],
    this.brands = const [],
    this.categories = const [],
  });

  final List<Product> products;
  final List<BrandInfo> brands;
  final List<CategoryInfo> categories;

  bool get isEmpty => products.isEmpty && brands.isEmpty && categories.isEmpty;

  factory Suggestions.fromJson(Map<String, dynamic> json) {
    return Suggestions(
      products: (json['products'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(),
      brands: (json['brands'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(BrandInfo.fromJson)
          .toList(),
      categories: (json['categories'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CategoryInfo.fromJson)
          .toList(),
    );
  }
}

/// Server page envelope for `/api/products/page`.
class ProductPage {
  const ProductPage({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.hasNext,
    required this.first,
    required this.last,
  });

  final List<Product> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool hasNext;
  final bool first;
  final bool last;

  factory ProductPage.fromJson(Map<String, dynamic> json) {
    return ProductPage(
      content: (json['content'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 0,
      totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      hasNext: json['hasNext'] as bool? ?? false,
      first: json['first'] as bool? ?? true,
      last: json['last'] as bool? ?? true,
    );
  }
}
