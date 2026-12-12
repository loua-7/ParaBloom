import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/market/market_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../models/cart_item.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalogue_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/nav_provider.dart';
import '../../providers/promo_provider.dart';
import '../checkout/checkout_screen.dart';
import '../product/product_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoCtrl = TextEditingController();
  String? _promoError;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyPromo() async {
    final error = await context.read<PromoProvider>().apply(_promoCtrl.text);
    if (!mounted) {
      return;
    }
    setState(() => _promoError = error);
  }

  void _checkout() {
    if (!context.read<AuthProvider>().isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.loginCheckout)),
      );
      context.read<NavProvider>().goTo(3);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
    );
  }

  void _warn(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final promo = context.watch<PromoProvider>();
    final catalogue = context.watch<CatalogueProvider>();
    final config = context.watch<MarketProvider>().config;
    final rate = config.market.vatRate;

    if (cart.isEmpty && cart.savedItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.navCart)),
        body: EmptyState(
          icon: Icons.shopping_bag_outlined,
          title: context.l10n.emptyCartTitle,
          subtitle: context.l10n.emptyCartBody,
          action: ElevatedButton(
            onPressed: () => context.read<NavProvider>().goTo(1),
            child: Text(context.l10n.discoverCatalogue),
          ),
        ),
      );
    }

    final delivery = cart.delivery(
      pickup: false,
      promoPercent: promo.percent,
    );
    final total = cart.total(pickup: false, promoPercent: promo.percent);
    final remaining = cart.remainingForFreeDelivery(promo.percent);
    final progress = cart.freeDeliveryProgress(promo.percent);

    final inCart = cart.items.map((item) => item.product.id).toSet();
    final upsell = cart.isEmpty
        ? <Product>[]
        : catalogue.products
            .where((product) => product.inStock && !inCart.contains(product.id))
            .take(4)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.cartTitle(cart.itemCount)),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: cart.clear,
              child: Text(context.l10n.clearCart),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: CenteredBox(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!cart.isEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                          Icon(
                            remaining == 0
                                ? Icons.check_circle_outline
                                : Icons.local_shipping_outlined,
                            color: AppColors.violet,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              remaining == 0
                                  ? context.l10n.freeDeliveryReached
                                  : context.l10n.freeDeliveryProgress(
                                      config.money(remaining),
                                    ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.white,
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.violet,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ...cart.items.map(
                (item) => _CartTile(
                  item: item,
                  config: config,
                  fresh: catalogue.productById(item.product.id),
                  onMaxReached: () => _warn(
                    context,
                    context.l10n.onlyXLeft(cart.maxQuantity(item)),
                  ),
                ),
              ),
              if (cart.savedItems.isNotEmpty) ...[
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionTitle(context.l10n.savedForLaterTitle),
                ),
                ...cart.savedItems.map(
                  (item) => _SavedTile(item: item, config: config),
                ),
              ],
              if (upsell.isNotEmpty) ...[
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionTitle(context.l10n.youMayAlsoLike),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 210,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: upsell.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final product = upsell[index];
                      return Container(
                        width: 168,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.lavender,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ProductImage(
                                  product: product,
                                  iconSize: 32,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              config.money(product.price),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkPurple,
                              ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  cart.add(
                                    product,
                                    product.variants.isNotEmpty
                                        ? product.variants.first.label
                                        : context.l10n.standardVariant,
                                    variantId: product.variants.isNotEmpty
                                        ? product.variants.first.id
                                        : null,
                                    unitPrice: product.variants.isNotEmpty
                                        ? product.variants.first.price
                                        : null,
                                  );
                                },
                                child: Text(context.l10n.add),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
              if (!cart.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(context.l10n.promoCode),
                      const SizedBox(height: 10),
                      if (promo.hasPromo)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: AppColors.cardBorder,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_offer_outlined,
                                color: AppColors.violet,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  context.l10n.promoApplied(
                                    promo.code ?? '',
                                    promo.percent,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  promo.clear();
                                  _promoCtrl.clear();
                                  setState(() => _promoError = null);
                                },
                                child: Text(context.l10n.remove),
                              ),
                            ],
                          ),
                        )
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _promoCtrl,
                                textCapitalization:
                                    TextCapitalization.characters,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _applyPromo(),
                                decoration: InputDecoration(
                                  hintText: context.l10n.promoHint,
                                  errorText: _promoError,
                                  prefixIcon: const Icon(
                                    Icons.local_offer_outlined,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: promo.busy ? null : _applyPromo,
                                child: promo.busy
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(context.l10n.apply),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: AppColors.cardBorder,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            SummaryRow(
                              context.l10n.subtotal,
                              config.money(cart.subtotal),
                            ),
                            if (promo.hasPromo)
                              SummaryRow(
                                '${context.l10n.discountLabel} (${promo.code})',
                                '-${config.money(cart.discount(promo.percent))}',
                                color: AppColors.sale,
                              ),
                            SummaryRow(
                              context.l10n.deliveryLabel,
                              delivery == 0
                                  ? context.l10n.free
                                  : config.money(delivery),
                            ),
                            const Divider(height: 22),
                            SummaryRow(
                              context.l10n.totalLabel,
                              config.money(total),
                              bold: true,
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                context.l10n.vatLine(
                                  rate.toStringAsFixed(0),
                                  config.vatAmount(total, rate: rate),
                                ),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _checkout,
                          icon: const Icon(Icons.lock_outline),
                          label: Text(context.l10n.checkout),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton.icon(
                          onPressed: () =>
                              context.read<NavProvider>().goTo(1),
                          icon: const Icon(Icons.add_shopping_cart),
                          label: Text(context.l10n.continueShopping),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({
    required this.item,
    required this.config,
    required this.onMaxReached,
    this.fresh,
  });

  final CartItem item;
  final MarketConfig config;
  final Product? fresh;
  final VoidCallback onMaxReached;

  double _freshPrice() {
    final product = fresh;
    if (product == null) {
      return item.unitPrice;
    }
    if (item.variantId != null) {
      for (final variant in product.variants) {
        if (variant.id == item.variantId) {
          return variant.price;
        }
      }
    }
    return product.price;
  }

  int _freshStock() {
    final product = fresh;
    if (product == null) {
      return item.product.stock;
    }
    if (item.variantId != null) {
      for (final variant in product.variants) {
        if (variant.id == item.variantId) {
          return variant.stock;
        }
      }
    }
    return product.stock;
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final priceChanged =
        fresh != null && (_freshPrice() - item.unitPrice).abs() > 0.001;
    final freshStock = _freshStock();
    final stockChanged = fresh != null && freshStock < item.quantity;
    final max = cart.maxQuantity(item);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductScreen(product: item.product),
                  ),
                ),
                child: Container(
                  width: 82,
                  height: 82,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.lavender,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ProductImage(product: item.product, iconSize: 34),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.brand,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textLight,
                      ),
                    ),
                    Text(
                      item.product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      item.size,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: AppColors.cardBorder,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              QtyButton(
                                icon: Icons.remove,
                                semanticLabel: context.l10n.quantityDecrease,
                                onTap: () => cart.decrement(item),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              QtyButton(
                                icon: Icons.add,
                                semanticLabel: context.l10n.quantityIncrease,
                                onTap: max == 0 || cart.isAtMax(item)
                                    ? onMaxReached
                                    : () => cart.increment(item),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          config.money(item.lineTotal),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkPurple,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    tooltip: context.l10n.saveForLater,
                    onPressed: () => cart.saveForLater(item),
                    icon: const Icon(
                      Icons.bookmark_border,
                      color: AppColors.textLight,
                      size: 20,
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.remove,
                    onPressed: () => cart.remove(item),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.textLight,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (priceChanged)
            _WarningRow(
              message: context.l10n.priceChanged(
                config.money(_freshPrice()),
              ),
              actionLabel: context.l10n.priceChangedApply,
              onTap: () => cart.applyLatestProduct(item, fresh!),
            ),
          if (stockChanged)
            _WarningRow(
              message: context.l10n.stockChanged(freshStock),
              actionLabel: context.l10n.priceChangedApply,
              onTap: () => cart.applyLatestProduct(item, fresh!),
            ),
          if (!stockChanged && max > 0 && max <= 5)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  context.l10n.onlyXLeft(max),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WarningRow extends StatelessWidget {
  const _WarningRow({
    required this.message,
    required this.actionLabel,
    required this.onTap,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.sale),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: AppColors.sale),
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _SavedTile extends StatelessWidget {
  const _SavedTile({required this.item, required this.config});

  final CartItem item;
  final MarketConfig config;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: AppColors.cardBorder,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ProductImage(product: item.product, iconSize: 24),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${item.size} · ${config.money(item.unitPrice)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => cart.moveToCart(item),
            child: Text(context.l10n.moveToCart),
          ),
          IconButton(
            tooltip: context.l10n.remove,
            onPressed: () => cart.removeSaved(item),
            icon: const Icon(
              Icons.delete_outline,
              size: 20,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}
