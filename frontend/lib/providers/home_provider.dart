import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/catalogue_meta.dart';
import '../models/product.dart';

/// Content blocks shown on the home page.
class HomeProvider extends ChangeNotifier {
  HomeProvider(this._api);

  final ApiClient _api;

  List<BannerItem> _banners = const [];
  List<CategoryInfo> _categories = const [];
  List<BrandInfo> _brands = const [];
  List<Product> _bestSellers = const [];
  List<Product> _flashSales = const [];
  List<Product> _newArrivals = const [];
  bool _loading = false;
  bool _initialized = false;
  String? _error;
  DateTime _flashEndsAt = DateTime.now().add(const Duration(hours: 8));

  List<BannerItem> get banners => _banners;
  List<CategoryInfo> get categories => _categories;
  List<BrandInfo> get brands => _brands;
  List<Product> get bestSellers => _bestSellers;
  List<Product> get flashSales => _flashSales;
  List<Product> get newArrivals => _newArrivals;
  bool get loading => _loading;
  bool get initialized => _initialized;
  String? get error => _error;
  DateTime get flashEndsAt => _flashEndsAt;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.get('/api/banners'),
        _api.get('/api/categories'),
        _api.get('/api/brands/detailed'),
        _api.getUri(Uri(path: '/api/products/page', queryParameters: {
          'size': '24',
          'sort': 'popular',
        })),
        _api.getUri(Uri(path: '/api/products/page', queryParameters: {
          'size': '12',
          'onSale': 'true',
          'sort': 'popular',
        })),
        _api.getUri(Uri(path: '/api/products/page', queryParameters: {
          'size': '12',
          'sort': 'newest',
        })),
      ]);

      _banners = _list(results[0]).map(BannerItem.fromJson).toList();
      _categories = _list(results[1]).map(CategoryInfo.fromJson).toList();
      _brands = _list(results[2]).map(BrandInfo.fromJson).toList();
      _bestSellers = _products(results[3]);
      _flashSales = _products(results[4]);
      _newArrivals = _products(results[5]);
      _flashEndsAt = DateTime.now().add(const Duration(hours: 8));
      _initialized = true;
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Recommendation score based on the categories the customer viewed or
  /// already ordered, then rating/popularity as a fallback.
  List<Product> recommendedFor(
    Iterable<Product> viewed, {
    Iterable<int> orderedProductIds = const [],
  }) {
    final viewedIds = viewed.map((product) => product.id).toSet();
    final categories = <String, int>{};
    for (final product in viewed) {
      categories.update(product.category, (value) => value + 1, ifAbsent: () => 1);
    }
    for (final product in _bestSellers) {
      if (orderedProductIds.contains(product.id)) {
        categories.update(product.category, (value) => value + 2, ifAbsent: () => 2);
      }
    }
    final scored = _bestSellers.where((product) => !viewedIds.contains(product.id)).toList();
    scored.sort((a, b) {
      final scoreA = (categories[a.category] ?? 0) * 100 + a.rating * 10 + a.reviewCount;
      final scoreB = (categories[b.category] ?? 0) * 100 + b.rating * 10 + b.reviewCount;
      return scoreB.compareTo(scoreA);
    });
    return scored.take(6).toList();
  }

  static List<Map<String, dynamic>> _list(dynamic value) =>
      (value as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();

  static List<Product> _products(dynamic value) {
    final map = value as Map<String, dynamic>? ?? const {};
    return (map['content'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }
}
