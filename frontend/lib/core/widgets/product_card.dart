import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/product/product_screen.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  Future<void> _toggleWishlist(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.loginWishlist)),
      );
      return;
    }
    final error = await context.read<WishlistProvider>().toggle(product);
    if (!context.mounted) {
      return;
    }
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wished = context.watch<WishlistProvider>().contains(product.id);
    final market = context.watch<MarketProvider>().config;

    return Semantics(
      button: true,
      label: context.l10n.productCardLabel(
        product.name,
        product.brand,
        market.money(product.price),
      ),
      child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductScreen(product: product)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: ProductImage(
                          product: product,
                          iconSize: 46,
                          heroTag: 'product-image-${product.id}',
                        ),
                      ),
                    ),
                    if (product.onSale)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: AppBadge(
                          context.l10n.saleLabel(product.discountPercent ?? 0),
                          AppColors.sale,
                        ),
                      ),
                    if (!product.inStock)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: AppBadge(
                          context.l10n.outOfStock,
                          AppColors.textLight,
                        ),
                      ),
                    Positioned(
                      top: -6,
                      right: -6,
                      child: IconButton(
                        onPressed: () => _toggleWishlist(context),
                        constraints: const BoxConstraints.tightFor(
                          width: 44,
                          height: 44,
                        ),
                        padding: EdgeInsets.zero,
                        tooltip: wished
                            ? context.l10n.wishlistRemove
                            : context.l10n.wishlistAdd,
                        icon: Icon(
                          wished ? Icons.favorite : Icons.favorite_border,
                          size: 21,
                          color: wished ? AppColors.sale : AppColors.textLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                product.brand,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.textLight),
              ),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, height: 1.25),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  RatingStars(rating: product.rating, size: 13),
                  const SizedBox(width: 4),
                  Text(
                    '(${product.reviewCount})',
                    style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    market.money(product.price),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkPurple,
                    ),
                  ),
                  if (product.onSale) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        market.money(product.oldPrice!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

/// Grid helper used by the home, catalogue and wishlist screens.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    this.padding = const EdgeInsets.all(16),
  });

  final List<Product> products;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = gridColumns(constraints.maxWidth);
        final textScale =
            MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
        return GridView.builder(
          padding: padding,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.66 / textScale,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) => ProductCard(product: products[index]),
        );
      },
    );
  }
}

/// Compact "connect to continue" card used by profile and checkout.
class AuthPrompt extends StatelessWidget {
  const AuthPrompt({
    super.key,
    required this.title,
    required this.subtitle,
    this.showRegister = true,
  });

  final String title;
  final String subtitle;
  final bool showRegister;

  @override
  Widget build(BuildContext context) {
    return CenteredBox(
      maxWidth: 480,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 64, color: AppColors.violet),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textLight),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                child: Text(context.l10n.loginButton),
              ),
            ),
            if (showRegister) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
                child: Text(context.l10n.createAccount),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
