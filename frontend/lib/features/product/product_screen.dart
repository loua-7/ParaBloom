import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/product_card.dart';
import '../../models/catalogue_meta.dart';
import '../../models/product.dart';
import '../../models/review.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalogue_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../cart/cart_screen.dart';
import '../catalogue/brand_page.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  static const _fallbackSizes = ['50 ml', '100 ml'];
  late Product _product = widget.product;
  late ProductVariant? _selectedVariant = widget.product.variants.isEmpty
      ? null
      : widget.product.variants.first;
  late String _size = _selectedVariant?.label ?? _fallbackSizes.first;
  final PageController _galleryController = PageController();
  int _imageIndex = 0;
  int _quantity = 1;
  List<Review> _reviews = const [];
  List<Product> _related = const [];
  bool _loadingDetails = true;
  String? _detailsError;
  String _reviewSort = 'recent';
  bool _loadingReviews = false;
  final Set<int> _votedReviews = {};

  double get _unitPrice => _selectedVariant?.price ?? _product.price;
  double? get _oldPrice => _selectedVariant?.oldPrice ?? _product.oldPrice;
  int get _stock => _selectedVariant?.stock ?? _product.stock;
  bool get _available => _stock > 0;
  bool get _onSale => _oldPrice != null && _oldPrice! > _unitPrice;

  int? get _discountPercent {
    final oldPrice = _oldPrice;
    if (oldPrice == null || oldPrice <= _unitPrice) return null;
    return ((oldPrice - _unitPrice) / oldPrice * 100).round();
  }

  bool get _isSupplement =>
      _product.category.toLowerCase().contains('compl');

  List<ProductPhoto> get _productPhotos => _product.images.isNotEmpty
      ? _product.images
      : (_product.imageUrl != null && _product.imageUrl!.isNotEmpty
          ? [
              ProductPhoto(
                id: 0,
                url: _product.imageUrl!,
                alt: _product.name,
                position: 0,
              ),
            ]
          : const <ProductPhoto>[]);

  /// Variant-specific packshots win; otherwise the product gallery is used.
  List<ProductPhoto> get _photos {
    final variantImages = _selectedVariant?.images ?? const <ProductPhoto>[];
    return variantImages.isNotEmpty ? variantImages : _productPhotos;
  }

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _loadingDetails = true;
      _detailsError = null;
    });
    try {
      final catalogue = context.read<CatalogueProvider>();
      final results = await Future.wait([
        catalogue.fetchProduct(_product.id),
        catalogue.fetchReviews(_product.id, sort: _reviewSort),
        catalogue.fetchRelated(_product.id),
      ]);
      if (!mounted) {
        return;
      }
      final loaded = results[0] as Product;
      setState(() {
        _product = loaded;
        _selectedVariant =
            loaded.variants.isEmpty ? null : loaded.variants.first;
        _size = _selectedVariant?.label ?? _fallbackSizes.first;
        _imageIndex = 0;
        _reviews = results[1] as List<Review>;
        _related = results[2] as List<Product>;
      });
      if (_galleryController.hasClients) {
        _galleryController.jumpToPage(0);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _detailsError = context.l10n.errorOccurred;
      });
    } finally {
      if (mounted) {
        setState(() => _loadingDetails = false);
      }
    }
  }

  Future<void> _loadReviews() async {
    setState(() => _loadingReviews = true);
    try {
      final reviews = await context
          .read<CatalogueProvider>()
          .fetchReviews(_product.id, sort: _reviewSort);
      if (!mounted) {
        return;
      }
      setState(() => _reviews = reviews);
    } catch (_) {
      // Keep the current list when the refresh fails.
    } finally {
      if (mounted) {
        setState(() => _loadingReviews = false);
      }
    }
  }

  void _selectSize(String label) {
    final nextVariant = _product.findVariant(label);
    final variantImages = nextVariant?.images ?? const <ProductPhoto>[];
    final nextPhotos = variantImages.isNotEmpty ? variantImages : _productPhotos;
    // The gallery may shrink when switching from the product gallery to a
    // single variant packshot: move back to the first page before rebuilding.
    if (_galleryController.hasClients && nextPhotos.isNotEmpty) {
      final page = _galleryController.page?.round() ?? 0;
      if (page >= nextPhotos.length) {
        _galleryController.jumpToPage(0);
      }
    }
    setState(() {
      _size = label;
      _selectedVariant = nextVariant;
      _quantity = 1;
      _imageIndex = 0;
    });
  }

  String _defaultSize(Product product) {
    if (product.variants.isNotEmpty) {
      return product.variants.first.label;
    }
    return _fallbackSizes.first;
  }

  void _addToCart({Product? product, String? size, int? quantity}) {
    final target = product ?? _product;
    final targetSize = size ?? _size;
    final variant = target.findVariant(targetSize);
    HapticFeedback.lightImpact();
    context.read<CartProvider>().add(
          target,
          targetSize,
          quantity: quantity ?? _quantity,
          variantId: variant?.id,
          unitPrice: variant?.price ?? target.price,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.addedToCart(target.name)),
        action: SnackBarAction(
          label: context.l10n.viewCart,
          textColor: Colors.white,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
        ),
      ),
    );
  }

  void _addBundle() {
    final bundle = _related.take(2).toList();
    if (bundle.isEmpty) {
      return;
    }
    final cart = context.read<CartProvider>();
    HapticFeedback.mediumImpact();
    if (_available) {
      cart.add(
        _product,
        _size,
        variantId: _selectedVariant?.id,
        unitPrice: _unitPrice,
      );
    }
    for (final product in bundle) {
      final size = _defaultSize(product);
      final variant = product.findVariant(size);
      cart.add(
        product,
        size,
        variantId: variant?.id,
        unitPrice: variant?.price ?? product.price,
      );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.bundleAdded)),
    );
  }

  Future<void> _toggleWishlist() async {
    if (!context.read<AuthProvider>().isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.loginWishlist)),
      );
      return;
    }
    final error = await context.read<WishlistProvider>().toggle(_product);
    if (!mounted) {
      return;
    }
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _share() async {
    final link = 'https://parabloom.app/produits/${_product.id}';
    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.shareCopied)),
    );
  }

  Future<void> _addReview() async {
    if (!context.read<AuthProvider>().isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.loginReview)),
      );
      return;
    }

    var stars = 5;
    final controller = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.l10n.reviewDialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    onPressed: () => setDialogState(() => stars = index + 1),
                    icon: Icon(
                      index < stars ? Icons.star : Icons.star_border,
                      color: AppColors.violet,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: context.l10n.reviewHint,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(context.l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(context.l10n.publish),
            ),
          ],
        ),
      ),
    );

    if (!mounted || submitted != true || controller.text.trim().isEmpty) {
      controller.dispose();
      return;
    }
    try {
      final review = await context.read<CatalogueProvider>().addReview(
            _product.id,
            stars,
            controller.text,
          );
      if (!mounted) {
        return;
      }
      setState(() => _reviews = [review, ..._reviews]);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.thanksReview)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _markHelpful(Review review) async {
    if (!context.read<AuthProvider>().isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.loginToVote)),
      );
      return;
    }
    if (_votedReviews.contains(review.id)) {
      return;
    }
    try {
      final updated = await context
          .read<CatalogueProvider>()
          .markHelpful(_product.id, review.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _votedReviews.add(review.id);
        _reviews = _reviews
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.helpfulThanks)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.errorOccurred)),
      );
    }
  }

  void _openBrand() {
    BrandInfo? brandInfo;
    for (final brand in context.read<CatalogueProvider>().brandDetails) {
      if (brand.name == _product.brand) {
        brandInfo = brand;
        break;
      }
    }
    if (brandInfo == null) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BrandPage(brand: brandInfo!)),
    );
  }

  Widget _buildGallery() {
    final photos = _photos;

    return Hero(
      tag: 'product-image-${_product.id}',
      child: Container(
        margin: const EdgeInsets.all(16),
        height: 300,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: AppColors.cardBorder,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            if (photos.isEmpty)
              const Center(
                child: Icon(
                  Icons.spa_outlined,
                  size: 80,
                  color: AppColors.violet,
                ),
              )
            else
              PageView.builder(
                controller: _galleryController,
                itemCount: photos.length,
                onPageChanged: (index) => setState(() => _imageIndex = index),
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.all(18),
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: ProductImage(
                      product: _product,
                      url: photos[index].url,
                      iconSize: 72,
                    ),
                  ),
                ),
              ),
            if (_onSale)
              Positioned(
                top: 0,
                left: 0,
                child: AppBadge(
                  context.l10n.saleLabel(_discountPercent ?? 0),
                  AppColors.sale,
                ),
              ),
            if (_product.isNew && !_onSale)
              Positioned(
                top: 0,
                left: 0,
                child: AppBadge(context.l10n.newLabel, AppColors.violet),
              ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filledTonal(
                tooltip: context.l10n.shareProduct,
                onPressed: _share,
                icon: const Icon(Icons.ios_share),
              ),
            ),
            if (photos.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(photos.length, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: index == _imageIndex
                            ? AppColors.violet
                            : Colors.white,
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wished = context.watch<WishlistProvider>().contains(_product.id);
    final config = context.watch<MarketProvider>().config;
    final deliveryDate =
        DateTime.now().add(const Duration(days: 3));
    final bundle = _related.take(2).toList();
    final bundleTotal = bundle.fold<double>(
      0,
      (sum, product) => sum + product.price,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_product.brand),
        actions: [
          IconButton(
            tooltip: l10n.shareProduct,
            onPressed: _share,
            icon: const Icon(Icons.ios_share),
          ),
          IconButton(
            tooltip: wished ? l10n.wishlistRemove : l10n.wishlistAdd,
            onPressed: _toggleWishlist,
            icon: Icon(
              wished ? Icons.favorite : Icons.favorite_border,
              color: wished ? AppColors.sale : AppColors.darkPurple,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final price = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    config.money(_unitPrice * _quantity),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkPurple,
                    ),
                  ),
                  Text(
                    l10n.vatIncludedLabel(_product.vatRate.toStringAsFixed(0)),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              );
              final button = AddToCartButton(
                onPressed: _available ? _addToCart : null,
                label: _available ? l10n.addToCart : l10n.unavailable,
                addedLabel: l10n.addedShort,
              );
              // Very narrow screens and large text sizes cannot fit the price
              // and the button side by side: stack them instead of clipping.
              if (constraints.maxWidth < 340) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    price,
                    const SizedBox(height: 8),
                    button,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: price),
                  button,
                ],
              );
            },
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadDetails,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 28),
          child: CenteredBox(
            maxWidth: 980,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGallery(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _product.brand.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _product.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkPurple,
                        ),
                      ),
                      if (_product.brand.isNotEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _openBrand,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 32),
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(l10n.brandLink),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          RatingStars(rating: _product.rating, size: 18),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.ratingSummary(
                                config.number(_product.rating, digits: 1),
                                _product.reviewCount,
                              ),
                              style: const TextStyle(
                                color: AppColors.textLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            config.money(_unitPrice),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkPurple,
                            ),
                          ),
                          if (_onSale) ...[
                            const SizedBox(width: 10),
                            Text(
                              config.money(_oldPrice!),
                              style: const TextStyle(
                                fontSize: 15,
                                decoration: TextDecoration.lineThrough,
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_available && _stock <= 5)
                            InfoPill(
                              icon: Icons.hourglass_bottom,
                              label: l10n.lowStock(_stock),
                            )
                          else if (_available)
                            InfoPill(
                              icon: Icons.check_circle_outline,
                              label: l10n.inStockLabel,
                            )
                          else
                            InfoPill(
                              icon: Icons.remove_shopping_cart_outlined,
                              label: l10n.outOfStock,
                            ),
                          InfoPill(
                            icon: Icons.local_shipping_outlined,
                            label: l10n.deliveryEstimate(
                              config.date(deliveryDate),
                            ),
                          ),
                          InfoPill(
                            icon: Icons.storefront_outlined,
                            label: l10n.freePickup,
                          ),
                          InfoPill(
                            icon: Icons.receipt_long_outlined,
                            label: l10n.vatIncludedLabel(
                              _product.vatRate.toStringAsFixed(0),
                            ),
                          ),
                          if (_product.loyaltyPoints > 0)
                            InfoPill(
                              icon: Icons.workspace_premium_outlined,
                              label: l10n.loyaltyPoints(_product.loyaltyPoints),
                            ),
                        ],
                      ),
                      if (_detailsError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _detailsError!,
                          style: const TextStyle(color: AppColors.sale),
                        ),
                      ],
                      if (_product.description != null &&
                          _product.description!.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        SectionTitle(l10n.description),
                        const SizedBox(height: 8),
                        Text(
                          _product.description!,
                          style: const TextStyle(
                            height: 1.5,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                      if (_product.ingredients != null) ...[
                        const SizedBox(height: 12),
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text(l10n.ingredients),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  _product.ingredients!,
                                  style: const TextStyle(height: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_product.usageAdvice != null)
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text(l10n.usageAdvice),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  _product.usageAdvice!,
                                  style: const TextStyle(height: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (_product.precautions != null)
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text(l10n.precautions),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  _product.precautions!,
                                  style: const TextStyle(height: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (_product.needs.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _product.needs
                              .map(
                                (need) => Chip(
                                  label: Text(need),
                                  avatar: const Icon(
                                    Icons.spa_outlined,
                                    size: 16,
                                    color: AppColors.violet,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (_isSupplement) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.errorSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: AppColors.sale,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.supplementDisclaimer,
                                  style: const TextStyle(height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: AppColors.cardBorder,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.health_and_safety_outlined,
                              color: AppColors.violet,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.pharmacistAdviceTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkPurple,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.pharmacistAdviceBody,
                                    style: const TextStyle(height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SectionTitle(l10n.sizeLabel),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: (_product.variants.isNotEmpty
                                ? _product.variants
                                    .map((variant) => variant.label)
                                    .toList()
                                : _fallbackSizes)
                            .asMap()
                            .entries
                            .map(
                              (entry) => ChoiceChip(
                                label: Text(entry.value),
                                selected: _size == entry.value,
                                onSelected: (_) => _selectSize(entry.value),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Text(
                            l10n.quantityLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              border: AppColors.cardBorder,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: _quantity > 1
                                      ? () => setState(() => _quantity--)
                                      : null,
                                  icon: const Icon(Icons.remove),
                                ),
                                Text(
                                  '$_quantity',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                IconButton(
                                  onPressed: _quantity < 99
                                      ? () => setState(() => _quantity++)
                                      : null,
                                  icon: const Icon(Icons.add),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _available ? _addToCart : null,
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: Text(
                            _available
                                ? '${l10n.addToCart} · '
                                    '${config.money(_unitPrice * _quantity)}'
                                : l10n.unavailable,
                          ),
                        ),
                      ),
                      if (bundle.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        SectionTitle(l10n.boughtTogether),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.border,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  for (final product in bundle) ...[
                                    Expanded(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: 88,
                                            child: ProductImage(
                                              product: product,
                                              iconSize: 36,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            product.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            config.money(product.price),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textLight,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (product != bundle.last)
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        child: Icon(
                                          Icons.add,
                                          color: AppColors.textLight,
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _addBundle,
                                  child: Text(
                                    l10n.bundleAddTotal(
                                      config.money(bundleTotal),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      SectionTitle(
                        l10n.reviewsTitle(_product.reviewCount),
                        action: TextButton(
                          onPressed: _addReview,
                          child: Text(l10n.writeReview),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_reviews.isNotEmpty) ...[
                        _RatingDistribution(
                          reviews: _reviews,
                          rating: _product.rating,
                          title: l10n.starDistribution,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text(l10n.reviewSortRecent),
                              selected: _reviewSort == 'recent',
                              onSelected: (_) =>
                                  _changeSort('recent'),
                            ),
                            ChoiceChip(
                              label: Text(l10n.reviewSortRating),
                              selected: _reviewSort == 'rating',
                              onSelected: (_) =>
                                  _changeSort('rating'),
                            ),
                            ChoiceChip(
                              label: Text(l10n.reviewSortHelpful),
                              selected: _reviewSort == 'helpful',
                              onSelected: (_) =>
                                  _changeSort('helpful'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (_loadingDetails || _loadingReviews)
                        LoadingState(label: l10n.loadingReviews)
                      else if (_reviews.isEmpty)
                        EmptyState(
                          icon: Icons.rate_review_outlined,
                          title: l10n.noReviewsTitle,
                          subtitle: l10n.noReviewsSubtitle,
                        )
                      else
                        ..._reviews.map(
                          (review) => _ReviewCard(
                            review: review,
                            voted: _votedReviews.contains(review.id),
                            onHelpful: () => _markHelpful(review),
                          ),
                        ),
                      if (_related.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        SectionTitle(l10n.completeRoutine),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 300,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _related.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) => SizedBox(
                              width: 172,
                              child: ProductCard(product: _related[index]),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _changeSort(String value) {
    if (_reviewSort == value) {
      return;
    }
    setState(() => _reviewSort = value);
    _loadReviews();
  }
}

class _RatingDistribution extends StatelessWidget {
  const _RatingDistribution({
    required this.reviews,
    required this.rating,
    required this.title,
  });

  final List<Review> reviews;
  final double rating;
  final String title;

  @override
  Widget build(BuildContext context) {
    final total = reviews.isEmpty ? 1 : reviews.length;
    final counts = List<int>.filled(5, 0);
    for (final review in reviews) {
      final index = review.stars.clamp(1, 5) - 1;
      counts[index] += 1;
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: AppColors.cardBorder,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkPurple,
                ),
              ),
              RatingStars(rating: rating, size: 14),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                final stars = 5 - index;
                final count = counts[stars - 1];
                final ratio = count / total;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 12,
                        child: Text(
                          '$stars',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 7,
                            backgroundColor: Colors.white,
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.violet,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 26,
                        child: Text(
                          '$count',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.voted,
    required this.onHelpful,
  });

  final Review review;
  final bool voted;
  final VoidCallback onHelpful;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final config = context.watch<MarketProvider>().config;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: AppColors.cardBorder,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.authorName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (review.verified)
                AppBadge(
                  l10n.verifiedPurchase,
                  AppColors.violet,
                  icon: Icons.verified,
                ),
            ],
          ),
          const SizedBox(height: 4),
          RatingStars(rating: review.stars.toDouble(), size: 14),
          const SizedBox(height: 6),
          Text(review.content),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  config.shortDate(review.createdAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLight,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: voted ? null : onHelpful,
                icon: Icon(
                  voted ? Icons.thumb_up : Icons.thumb_up_outlined,
                  size: 16,
                ),
                label: Text(l10n.helpfulCount(review.helpfulCount)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
