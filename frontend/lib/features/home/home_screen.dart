import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/l10n.dart';
import '../../core/market/market_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/product_card.dart';
import '../../models/catalogue_meta.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalogue_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/home_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/nav_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../cart/cart_screen.dart';
import '../catalogue/brand_page.dart';
import '../catalogue/category_page.dart';
import '../info/info_screen.dart';
import '../notifications/notifications_screen.dart';
import '../product/product_screen.dart';
import '../search/search_screen.dart';
import '../wishlist/wishlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _newsletter = TextEditingController();
  bool _subscribed = false;
  String? _newsletterError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final home = context.read<HomeProvider>();
      if (!home.initialized) {
        home.load();
      }
    });
  }

  @override
  void dispose() {
    _newsletter.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await Future.wait([
      context.read<HomeProvider>().load(),
      context.read<CatalogueProvider>().load(),
    ]);
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  void _openCategory(CategoryInfo category) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CategoryPage(category: category)),
    );
  }

  void _openBrand(BrandInfo brand) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BrandPage(brand: brand)),
    );
  }

  Future<void> _openBanner(BannerItem banner) async {
    final value = banner.linkValue?.trim();
    switch (banner.linkType) {
      case 'category':
        final category = context
            .read<HomeProvider>()
            .categories
            .where((item) => item.name == value || item.slug == value)
            .firstOrNull;
        if (category != null) {
          _openCategory(category);
        } else if (value != null) {
          context.read<CatalogueProvider>().applyScope(category: value);
          context.read<NavProvider>().goTo(1);
        }
      case 'brand':
        final brand = context
            .read<HomeProvider>()
            .brands
            .where((item) => item.name == value || item.slug == value)
            .firstOrNull;
        if (brand != null) {
          _openBrand(brand);
        } else if (value != null) {
          context.read<CatalogueProvider>().applyScope(brand: value);
          context.read<NavProvider>().goTo(1);
        }
      case 'product':
        final id = int.tryParse(value ?? '');
        if (id != null) {
          final product = await context.read<CatalogueProvider>().fetchProduct(id);
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductScreen(product: product)),
            );
          }
        }
      case 'search':
        if (value == 'sale') {
          context.read<CatalogueProvider>().setOnSaleOnly(true);
        }
        context.read<NavProvider>().goTo(1);
      default:
        break;
    }
  }

  void _submitNewsletter() {
    final value = _newsletter.text.trim();
    setState(() {
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
        _newsletterError = context.l10n.newsletterInvalid;
        return;
      }
      _newsletterError = null;
      _subscribed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final home = context.watch<HomeProvider>();
    final history = context.watch<HistoryProvider>();
    final orders = context.watch<OrdersProvider>();
    final firstName = auth.user?.name.split(' ').first;
    final recommended = home.recommendedFor(
      history.recentlyViewed,
      orderedProductIds: orders.orders
          .expand((order) => order.items)
          .map((item) => item.productId),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const BrandMark(size: 38),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                context.l10n.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.myFavourites,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WishlistScreen()),
            ),
            icon: Badge(
              isLabelVisible: context.watch<WishlistProvider>().count > 0,
              label: Text('${context.watch<WishlistProvider>().count}'),
              child: const Icon(Icons.favorite_border),
            ),
          ),
          IconButton(
            tooltip: context.l10n.cartTitle(0).split('(').first.trim(),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          IconButton(
            tooltip: context.l10n.notifications,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: CenteredBox(
                maxWidth: 1100,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        firstName == null
                            ? context.l10n.homeGreetingGuest
                            : context.l10n.homeGreeting(firstName),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.homeSubtitle,
                        style: const TextStyle(color: AppColors.textLight),
                      ),
                      const SizedBox(height: 14),
                      _SearchLauncher(onTap: _openSearch),
                    ],
                  ),
                ),
              ),
            ),
            if (home.error != null)
              SliverToBoxAdapter(
                child: ErrorState(message: home.error!, onRetry: home.load),
              )
            else if (home.loading && !home.initialized)
              const SliverToBoxAdapter(child: _HomeSkeleton())
            else ...[
              if (home.banners.isNotEmpty)
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: _HeroCarousel(
                      banners: home.banners,
                      onTap: _openBanner,
                    ),
                  ),
                ),
              if (home.categories.isNotEmpty) ...[
                const _SectionGap(),
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SectionTitle(context.l10n.categoryTitle),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 128,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: home.categories.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 10),
                            itemBuilder: (context, index) => _CategoryTile(
                              category: home.categories[index],
                              onTap: () => _openCategory(home.categories[index]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (home.flashSales.isNotEmpty) ...[
                const _SectionGap(),
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SectionTitle(
                            context.l10n.flashSales,
                            action: _Countdown(endsAt: home.flashEndsAt),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ProductRail(
                          products: home.flashSales,
                          onSeeAll: () {
                            context.read<CatalogueProvider>().setOnSaleOnly(true);
                            context.read<NavProvider>().goTo(1);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (home.bestSellers.isNotEmpty) ...[
                const _SectionGap(),
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SectionTitle(
                            context.l10n.bestSellers,
                            action: TextButton(
                              onPressed: () => context.read<NavProvider>().goTo(1),
                              child: Text(context.l10n.seeAll),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ProductRail(
                          products: home.bestSellers,
                          onSeeAll: () => context.read<NavProvider>().goTo(1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (home.newArrivals.isNotEmpty) ...[
                const _SectionGap(),
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SectionTitle(
                            context.l10n.newArrivals,
                            action: TextButton(
                              onPressed: () {
                                context.read<CatalogueProvider>().setSort('newest');
                                context.read<NavProvider>().goTo(1);
                              },
                              child: Text(context.l10n.seeAll),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ProductRail(
                          products: home.newArrivals,
                          onSeeAll: () => context.read<NavProvider>().goTo(1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (home.brands.isNotEmpty) ...[
                const _SectionGap(),
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SectionTitle(context.l10n.ourBrands),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 96,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: home.brands.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 10),
                            itemBuilder: (context, index) => _BrandTile(
                              brand: home.brands[index],
                              onTap: () => _openBrand(home.brands[index]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (recommended.isNotEmpty) ...[
                const _SectionGap(),
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SectionTitle(context.l10n.recommendedForYou),
                        ),
                        const SizedBox(height: 10),
                        _ProductRail(products: recommended),
                      ],
                    ),
                  ),
                ),
              ],
              if (history.recentlyViewed.isNotEmpty) ...[
                const _SectionGap(),
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SectionTitle(context.l10n.recentlyViewed),
                        ),
                        const SizedBox(height: 10),
                        _ProductRail(products: history.recentlyViewed),
                      ],
                    ),
                  ),
                ),
              ],
              const _SectionGap(),
              SliverToBoxAdapter(
                child: CenteredBox(
                  maxWidth: 1100,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        InfoPill(
                          icon: Icons.local_shipping_outlined,
                          label: context.l10n.trustFreeDelivery(
                            context.read<MarketProvider>().config.money(
                                  context.read<MarketProvider>()
                                      .market
                                      .freeDeliveryThresholdEur,
                                ),
                          ),
                        ),
                        InfoPill(
                          icon: Icons.verified_user_outlined,
                          label: context.l10n.trustSecurePayment,
                        ),
                        InfoPill(
                          icon: Icons.spa_outlined,
                          label: context.l10n.trustPharmacist,
                        ),
                        InfoPill(
                          icon: Icons.assignment_return_outlined,
                          label: context.l10n.trustReturns,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const _SectionGap(),
              SliverToBoxAdapter(
                child: CenteredBox(
                  maxWidth: 1100,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _NewsletterBlock(
                      controller: _newsletter,
                      subscribed: _subscribed,
                      error: _newsletterError,
                      onSubmit: _submitNewsletter,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: CenteredBox(
                  maxWidth: 1100,
                  child: _Footer(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ],
        ),
      ),
    );
  }
}

class _SearchLauncher extends StatelessWidget {
  const _SearchLauncher({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: AppColors.cardBorder,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.violet),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.searchHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textLight),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel({required this.banners, required this.onTap});

  final List<BannerItem> banners;
  final ValueChanged<BannerItem> onTap;

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_controller.hasClients || widget.banners.length < 2) {
        return;
      }
      final next = (_index + 1) % widget.banners.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - 32;
        final height = (width * 0.4).clamp(150.0, 270.0);
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: AppColors.cardBorder,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            children: [
              PageView.builder(
                controller: _controller,
                itemCount: widget.banners.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) {
                  final banner = widget.banners[index];
                  return InkWell(
                    onTap: () => widget.onTap(banner),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: AppConfig.mediaUrl(banner.imageUrl),
                          fit: BoxFit.cover,
                          placeholder: (_, _) => Container(color: AppColors.lavender),
                          errorWidget: (_, _, _) => Container(
                            color: AppColors.lavender,
                            child: const Icon(Icons.image_outlined,
                                size: 48, color: AppColors.violet),
                          ),
                        ),
                        Container(color: Colors.black.withValues(alpha: 0.28)),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                banner.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                banner.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => widget.onTap(banner),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.darkPurple,
                                  minimumSize: const Size(0, 42),
                                ),
                                child: Text(context.l10n.promoShopNow),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              if (widget.banners.length > 1)
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.banners.length, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: index == _index ? 16 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: index == _index ? Colors.white : Colors.white70,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final CategoryInfo category;
  final VoidCallback onTap;

  static const double _diameter = 72;

  @override
  Widget build(BuildContext context) {
    const fallback = Center(
      child: Icon(Icons.spa_outlined, color: AppColors.violet),
    );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 88,
        child: Column(
          children: [
            Container(
              width: _diameter,
              height: _diameter,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: AppColors.cardBorder,
              ),
              child: category.imageUrl == null
                  ? fallback
                  : CachedNetworkImage(
                      imageUrl: AppConfig.mediaUrl(category.imageUrl!),
                      fit: BoxFit.cover,
                      width: _diameter,
                      height: _diameter,
                      placeholder: (_, _) =>
                          Container(color: AppColors.lavender),
                      errorWidget: (_, _, _) => fallback,
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandTile extends StatelessWidget {
  const _BrandTile({required this.brand, required this.onTap});

  final BrandInfo brand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 118,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Expanded(
              child: brand.logoUrl == null
                  ? const Center(
                      child: Icon(Icons.storefront_outlined,
                          color: AppColors.violet),
                    )
                  : CachedNetworkImage(
                      imageUrl: AppConfig.mediaUrl(brand.logoUrl!),
                      fit: BoxFit.contain,
                      placeholder: (_, _) => const SizedBox.shrink(),
                      errorWidget: (_, _, _) => const Center(
                        child: Icon(Icons.storefront_outlined,
                            color: AppColors.violet),
                      ),
                    ),
            ),
            const SizedBox(height: 4),
            Text(
              brand.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductRail extends StatelessWidget {
  const _ProductRail({required this.products, this.onSeeAll});

  final List<Product> products;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 292,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) => SizedBox(
          width: 166,
          child: ProductCard(product: products[index]),
        ),
      ),
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown({required this.endsAt});

  final DateTime endsAt;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final value = widget.endsAt.difference(DateTime.now());
    if (mounted) {
      setState(() => _remaining = value.isNegative ? Duration.zero : value);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining == Duration.zero) {
      return Text(
        context.l10n.flashEnded,
        style: const TextStyle(color: AppColors.sale, fontWeight: FontWeight.w700),
      );
    }
    final hours = _remaining.inHours.toString().padLeft(2, '0');
    final minutes = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.sale,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        context.l10n.flashEndsIn('$hours:$minutes:$seconds'),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NewsletterBlock extends StatelessWidget {
  const _NewsletterBlock({
    required this.controller,
    required this.subscribed,
    required this.error,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool subscribed;
  final String? error;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: AppColors.cardBorder,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.newsletterTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.newsletterBody,
            style: const TextStyle(color: AppColors.textLight, height: 1.35),
          ),
          const SizedBox(height: 12),
          if (subscribed)
            Row(
              children: [
                const Icon(Icons.check_circle_outline, color: AppColors.violet),
                const SizedBox(width: 8),
                Expanded(child: Text(context.l10n.newsletterThanks)),
              ],
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 460;
                final field = TextField(
                  controller: controller,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: context.l10n.newsletterHint,
                    errorText: error,
                  ),
                );
                final button = ElevatedButton(
                  onPressed: onSubmit,
                  child: Text(context.l10n.newsletterButton),
                );
                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      field,
                      const SizedBox(height: 8),
                      button,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: field),
                    const SizedBox(width: 8),
                    SizedBox(height: 52, child: button),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final links = <(String, InfoPage)>[
      (context.l10n.footerAbout, InfoPage.about),
      (context.l10n.footerHelp, InfoPage.faq),
      (context.l10n.footerLegal, InfoPage.mentions),
      (context.l10n.footerContact, InfoPage.contact),
      (context.l10n.footerShipping, InfoPage.stores),
      (context.l10n.footerReturns, InfoPage.terms),
      (context.l10n.footerPrivacy, InfoPage.privacy),
      (context.l10n.footerTerms, InfoPage.terms),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: links
                .map(
                  (link) => TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InfoScreen(page: link.$2),
                      ),
                    ),
                    child: Text(link.$1),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.appFooter,
            style: const TextStyle(color: AppColors.textLight, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.appCopyright,
            style: const TextStyle(color: AppColors.textLight, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SectionGap extends StatelessWidget {
  const _SectionGap();

  @override
  Widget build(BuildContext context) => const SliverToBoxAdapter(
        child: SizedBox(height: 24),
      );
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 170,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: List.generate(
                3,
                (_) => Expanded(
                  child: Container(
                    height: 100,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: List.generate(
                2,
                (_) => Expanded(
                  child: Container(
                    height: 210,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
