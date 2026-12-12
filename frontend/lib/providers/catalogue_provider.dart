import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/catalogue_meta.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../models/search.dart';

/// Catalogue state: server-side search, filters, pagination, brands, facets,
/// autocomplete suggestions and reviews.
class CatalogueProvider extends ChangeNotifier {
  CatalogueProvider(this._api);

  final ApiClient _api;

  List<Product> _products = const [];
  List<String> _brands = const [];
  List<BrandInfo> _brandDetails = const [];
  List<CategoryInfo> _categories = const [];
  List<String> _needs = const [];
  Map<String, int> _categoryFacets = const {};
  Map<String, int> _brandFacets = const {};
  bool _loading = false;
  bool _loadingMore = false;
  bool _initialized = false;
  String? _error;
  int _page = 0;
  int _total = 0;
  bool _hasNext = false;
  int _generation = 0;

  String _query = '';
  final Set<String> _selectedCategories = {};
  final Set<String> _selectedBrands = {};
  final Set<String> _selectedNeeds = {};
  bool _inStockOnly = false;
  bool _onSaleOnly = false;
  String _sort = 'popular';
  double? _minPrice;
  double? _maxPrice;

  Suggestions _suggestions = const Suggestions();
  final List<String> _recentSearches = [];
  Timer? _suggestionTimer;
  int _suggestionGeneration = 0;
  bool _suggestionsLoading = false;

  List<Product> get products => _products;
  List<String> get brands => _brands;

  /// The freshest snapshot known for a product, used by the cart to warn
  /// about price or stock changes.
  Product? productById(int id) {
    for (final product in _products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }
  List<BrandInfo> get brandDetails => _brandDetails;
  List<CategoryInfo> get categories => _categories;
  List<String> get needs => _needs;
  Map<String, int> get categoryFacets => _categoryFacets;
  Map<String, int> get brandFacets => _brandFacets;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get initialized => _initialized;
  String? get error => _error;
  int get page => _page;
  int get total => _total;
  bool get hasNext => _hasNext;

  String get query => _query;
  Set<String> get selectedCategories => Set.unmodifiable(_selectedCategories);
  Set<String> get selectedBrands => Set.unmodifiable(_selectedBrands);
  Set<String> get selectedNeeds => Set.unmodifiable(_selectedNeeds);
  bool get inStockOnly => _inStockOnly;
  bool get onSaleOnly => _onSaleOnly;
  String get sort => _sort;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  Suggestions get suggestions => _suggestions;
  bool get suggestionsLoading => _suggestionsLoading;
  List<String> get recentSearches => List.unmodifiable(_recentSearches);

  int get activeFilterCount =>
      _selectedCategories.length +
      _selectedBrands.length +
      _selectedNeeds.length +
      (_inStockOnly ? 1 : 0) +
      (_onSaleOnly ? 1 : 0) +
      (_minPrice != null || _maxPrice != null ? 1 : 0);

  bool get hasActiveFilters =>
      _query.isNotEmpty || activeFilterCount > 0;

  List<Product> get onSale =>
      _products.where((product) => product.onSale).toList();

  Future<void> ensureLoaded() async {
    if (_initialized) {
      return;
    }
    await loadInitial();
  }

  Future<void> loadInitial() async {
    await Future.wait([
      load(),
      loadFacets(),
      loadBrands(),
      loadCategories(),
    ]);
  }

  Map<String, String> _params({required int page}) {
    final params = <String, String>{'page': '$page', 'size': '12'};
    if (_query.trim().isNotEmpty) {
      params['q'] = _query.trim();
    }
    if (_selectedCategories.isNotEmpty) {
      params['category'] = _selectedCategories.join(',');
    }
    if (_selectedBrands.isNotEmpty) {
      params['brand'] = _selectedBrands.join(',');
    }
    if (_selectedNeeds.isNotEmpty) {
      params['need'] = _selectedNeeds.join(',');
    }
    if (_minPrice != null) {
      params['minPrice'] = _minPrice!.toStringAsFixed(2);
    }
    if (_maxPrice != null) {
      params['maxPrice'] = _maxPrice!.toStringAsFixed(2);
    }
    if (_inStockOnly) {
      params['inStock'] = 'true';
    }
    if (_onSaleOnly) {
      params['onSale'] = 'true';
    }
    params['sort'] = _sort;
    return params;
  }

  Uri _pageUri(int page) => Uri(
        path: '/api/products/page',
        queryParameters: _params(page: page),
      );

  Future<void> load() async {
    final generation = ++_generation;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _fetchPage(0);
      if (generation != _generation) {
        return;
      }
      _products = page.content;
      _page = page.page;
      _total = page.totalElements;
      _hasNext = page.hasNext;
      _initialized = true;
    } on ApiException catch (error) {
      if (generation == _generation) {
        _error = error.message;
      }
    } finally {
      if (generation == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (_loading || _loadingMore || !_hasNext) {
      return;
    }
    final generation = _generation;
    _loadingMore = true;
    notifyListeners();
    try {
      final page = await _fetchPage(_page + 1);
      if (generation != _generation) {
        return;
      }
      final ids = _products.map((product) => product.id).toSet();
      _products = [
        ..._products,
        ...page.content.where((product) => !ids.contains(product.id)),
      ];
      _page = page.page;
      _total = page.totalElements;
      _hasNext = page.hasNext;
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  Future<ProductPage> _fetchPage(int page) async {
    final data = await _api.getUri(_pageUri(page));
    return ProductPage.fromJson(data as Map<String, dynamic>);
  }

  Future<void> loadFacets() async {
    try {
      final data = await _api.get('/api/products/facets') as Map<String, dynamic>;
      _categoryFacets = _intMap(data['categories']);
      _brandFacets = _intMap(data['brands']);
      _needs = _intMap(data['needs']).keys.toList()..sort();
      notifyListeners();
    } on ApiException {
      // Facets are an enhancement, the catalogue still works without them.
    }
  }

  Future<void> loadBrands() async {
    try {
      final data = await _api.get('/api/brands') as List<dynamic>;
      _brands = data.map((brand) => brand.toString()).toList();
      final detailed = await _api.get('/api/brands/detailed') as List<dynamic>;
      _brandDetails = detailed
          .whereType<Map<String, dynamic>>()
          .map(BrandInfo.fromJson)
          .toList();
      notifyListeners();
    } on ApiException {
      // Brands are a convenience filter: a failure must not break the page.
    }
  }

  Future<void> loadCategories() async {
    try {
      final data = await _api.get('/api/categories') as List<dynamic>;
      _categories = data
          .whereType<Map<String, dynamic>>()
          .map(CategoryInfo.fromJson)
          .toList();
      notifyListeners();
    } on ApiException {
      // Category tiles fall back to facet names.
    }
  }

  Future<void> setQuery(String value) async {
    final trimmed = value.trim();
    if (_query == trimmed) {
      return;
    }
    _query = trimmed;
    if (trimmed.isNotEmpty) {
      addRecentSearch(trimmed);
    }
    await load();
  }

  /// Applies a search scope in one request: used by brand/category pages and
  /// by the suggestion panel.
  Future<void> applyScope({
    String? query,
    String? brand,
    String? category,
  }) async {
    _query = query?.trim() ?? _query;
    if (brand != null) {
      _selectedBrands
        ..clear()
        ..add(brand);
    }
    if (category != null) {
      _selectedCategories
        ..clear()
        ..add(category);
    }
    if (_query.isNotEmpty) {
      addRecentSearch(_query);
    }
    await load();
  }

  /// Opens a brand/category landing page with a clean filter state.
  Future<void> scopeTo({String? brand, String? category}) async {
    _query = '';
    _selectedCategories.clear();
    _selectedBrands.clear();
    _selectedNeeds.clear();
    _inStockOnly = false;
    _onSaleOnly = false;
    _minPrice = null;
    _maxPrice = null;
    _sort = 'popular';
    if (brand != null) {
      _selectedBrands.add(brand);
    }
    if (category != null) {
      _selectedCategories.add(category);
    }
    await load();
  }

  Future<void> toggleCategory(String category) async {
    _toggle(_selectedCategories, category);
    await load();
  }

  Future<void> selectCategory(String category) async {
    _selectedCategories
      ..clear()
      ..add(category);
    await load();
  }

  Future<void> toggleBrand(String brand) async {
    _toggle(_selectedBrands, brand);
    await load();
  }

  Future<void> toggleNeed(String need) async {
    _toggle(_selectedNeeds, need);
    await load();
  }

  Future<void> setInStockOnly(bool value) async {
    _inStockOnly = value;
    await load();
  }

  Future<void> setOnSaleOnly(bool value) async {
    _onSaleOnly = value;
    await load();
  }

  Future<void> setSort(String value) async {
    _sort = value;
    await load();
  }

  Future<void> setPriceRange(double? min, double? max) async {
    _minPrice = min;
    _maxPrice = max;
    await load();
  }

  Future<void> clearFilters() async {
    _query = '';
    _selectedCategories.clear();
    _selectedBrands.clear();
    _selectedNeeds.clear();
    _inStockOnly = false;
    _onSaleOnly = false;
    _sort = 'popular';
    _minPrice = null;
    _maxPrice = null;
    await load();
  }

  void _toggle(Set<String> target, String value) {
    if (!target.remove(value)) {
      target.add(value);
    }
  }

  /// Debounced autocomplete call. Empty or one-character queries clear the
  /// panel without a network round trip.
  void requestSuggestions(String value, {Duration delay = const Duration(milliseconds: 220)}) {
    _suggestionTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      _suggestions = const Suggestions();
      _suggestionsLoading = false;
      notifyListeners();
      return;
    }
    _suggestionTimer = Timer(delay, () => _fetchSuggestions(trimmed));
  }

  Future<void> _fetchSuggestions(String query) async {
    final generation = ++_suggestionGeneration;
    _suggestionsLoading = true;
    notifyListeners();
    try {
      final data = await _api.getUri(
        Uri(
          path: '/api/suggestions',
          queryParameters: {'q': query, 'limit': '6'},
        ),
      );
      if (generation != _suggestionGeneration) {
        return;
      }
      _suggestions = Suggestions.fromJson(data as Map<String, dynamic>);
      notifyListeners();
    } on ApiException {
      if (generation == _suggestionGeneration) {
        _suggestions = const Suggestions();
      }
    } finally {
      if (generation == _suggestionGeneration) {
        _suggestionsLoading = false;
        notifyListeners();
      }
    }
  }

  void addRecentSearch(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _recentSearches
      ..remove(trimmed)
      ..insert(0, trimmed);
    if (_recentSearches.length > 8) {
      _recentSearches.removeRange(8, _recentSearches.length);
    }
    notifyListeners();
  }

  void clearRecentSearches() {
    _recentSearches.clear();
    notifyListeners();
  }

  Future<Product> fetchProduct(int id) async {
    final data = await _api.get('/api/products/$id');
    return Product.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Product>> fetchRelated(int id) async {
    final data = await _api.get('/api/products/$id/related');
    return (data as List<dynamic>)
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Review>> fetchReviews(int id, {String sort = 'recent'}) async {
    final data = await _api.getUri(
      Uri(
        path: '/api/products/$id/reviews',
        queryParameters: {'sort': sort},
      ),
    );
    return (data as List<dynamic>)
        .map((json) => Review.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Review> addReview(int productId, int stars, String content) async {
    final data = await _api.post(
      '/api/products/$productId/reviews',
      body: {'stars': stars, 'content': content.trim()},
    );
    return Review.fromJson(data as Map<String, dynamic>);
  }

  Future<Review> markHelpful(int productId, int reviewId) async {
    final data = await _api.post(
      '/api/products/$productId/reviews/$reviewId/helpful',
    );
    return Review.fromJson(data as Map<String, dynamic>);
  }

  static Map<String, int> _intMap(dynamic value) {
    if (value is! Map) {
      return const {};
    }
    return value.map(
      (key, count) => MapEntry(key.toString(), (count as num?)?.toInt() ?? 0),
    );
  }

  @override
  void dispose() {
    _suggestionTimer?.cancel();
    super.dispose();
  }
}
