import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/product_card.dart';
import '../../models/product.dart';
import '../../providers/catalogue_provider.dart';
import '../../providers/market_provider.dart';
import '../product/product_screen.dart';
import '../search/search_screen.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  bool _grid = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final catalogue = context.read<CatalogueProvider>();
      if (!catalogue.initialized) {
        catalogue.loadInitial();
      }
    });
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  Future<void> _openFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _FilterSheet(),
    );
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter < 400) {
      context.read<CatalogueProvider>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();
    final market = context.watch<MarketProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.catalogueTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.filters,
            onPressed: _openFilters,
            icon: Badge(
              isLabelVisible: catalogue.activeFilterCount > 0,
              label: Text('${catalogue.activeFilterCount}'),
              child: const Icon(Icons.tune),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: catalogue.load,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: CenteredBox(
                  maxWidth: 1100,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SearchLauncher(
                          query: catalogue.query,
                          onTap: _openSearch,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              FilterChip(
                                label: Text(context.l10n.all),
                                selected: catalogue.selectedCategories.isEmpty,
                                onSelected: (_) => catalogue.clearFilters(),
                              ),
                              const SizedBox(width: 8),
                              FilterChip(
                                label: Text(context.l10n.inStockOnly),
                                selected: catalogue.inStockOnly,
                                onSelected: catalogue.setInStockOnly,
                              ),
                              const SizedBox(width: 8),
                              FilterChip(
                                label: Text(context.l10n.onSaleOnly),
                                selected: catalogue.onSaleOnly,
                                onSelected: catalogue.setOnSaleOnly,
                              ),
                              const SizedBox(width: 8),
                              ...catalogue.categories.map(
                                (category) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(category.name),
                                    selected: catalogue.selectedCategories
                                        .contains(category.name),
                                    onSelected: (_) =>
                                        catalogue.toggleCategory(category.name),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (catalogue.hasActiveFilters) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  context.l10n.activeFilters,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkPurple,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: catalogue.clearFilters,
                                child: Text(context.l10n.clearAll),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: _activeChips(context, catalogue),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                catalogue.loading && !catalogue.initialized
                                    ? context.l10n.loading
                                    : catalogue.total == 1
                                        ? context.l10n.resultOne(catalogue.total)
                                        : context.l10n.resultsMany(catalogue.total),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: context.l10n.filters,
                              icon: const Icon(Icons.swap_vert),
                              initialValue: catalogue.sort,
                              onSelected: catalogue.setSort,
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'popular',
                                  child: Text(context.l10n.sortPopular),
                                ),
                                PopupMenuItem(
                                  value: 'priceAsc',
                                  child: Text(context.l10n.sortPriceAsc),
                                ),
                                PopupMenuItem(
                                  value: 'priceDesc',
                                  child: Text(context.l10n.sortPriceDesc),
                                ),
                                PopupMenuItem(
                                  value: 'rating',
                                  child: Text(context.l10n.sortRating),
                                ),
                                PopupMenuItem(
                                  value: 'newest',
                                  child: Text(context.l10n.sortNewest),
                                ),
                              ],
                            ),
                            IconButton(
                              tooltip: _grid
                                  ? context.l10n.listView
                                  : context.l10n.gridView,
                              onPressed: () => setState(() => _grid = !_grid),
                              icon: Icon(
                                _grid ? Icons.view_list_outlined : Icons.grid_view,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (catalogue.error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorState(
                    message: catalogue.error!,
                    onRetry: catalogue.load,
                  ),
                )
              else if (catalogue.loading && catalogue.products.isEmpty)
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: _CatalogueSkeleton(grid: _grid),
                  ),
                )
              else if (catalogue.products.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off,
                    title: context.l10n.noResultsTitle,
                    subtitle: context.l10n.noResultsSubtitle,
                    action: catalogue.recentSearches.isEmpty
                        ? null
                        : Wrap(
                            spacing: 8,
                            children: catalogue.recentSearches
                                .take(4)
                                .map(
                                  (term) => ActionChip(
                                    label: Text(term),
                                    onPressed: () => catalogue.setQuery(term),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                )
              else if (_grid)
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: ProductGrid(products: catalogue.products),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 900,
                    child: Column(
                      children: catalogue.products
                          .map(
                            (product) => _ProductListTile(
                              product: product,
                              market: market,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              if (catalogue.loadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _activeChips(
    BuildContext context,
    CatalogueProvider catalogue,
  ) {
    final chips = <Widget>[];
    if (catalogue.query.isNotEmpty) {
      chips.add(
        InputChip(
          label: Text(catalogue.query),
          onDeleted: () => catalogue.setQuery(''),
        ),
      );
    }
    for (final category in catalogue.selectedCategories) {
      chips.add(
        InputChip(
          label: Text(category),
          onDeleted: () => catalogue.toggleCategory(category),
        ),
      );
    }
    for (final brand in catalogue.selectedBrands) {
      chips.add(
        InputChip(
          label: Text(brand),
          onDeleted: () => catalogue.toggleBrand(brand),
        ),
      );
    }
    for (final need in catalogue.selectedNeeds) {
      chips.add(
        InputChip(
          label: Text(need),
          onDeleted: () => catalogue.toggleNeed(need),
        ),
      );
    }
    if (catalogue.inStockOnly) {
      chips.add(
        InputChip(
          label: Text(context.l10n.inStockOnly),
          onDeleted: () => catalogue.setInStockOnly(false),
        ),
      );
    }
    if (catalogue.onSaleOnly) {
      chips.add(
        InputChip(
          label: Text(context.l10n.onSaleOnly),
          onDeleted: () => catalogue.setOnSaleOnly(false),
        ),
      );
    }
    if (catalogue.minPrice != null || catalogue.maxPrice != null) {
      chips.add(
        InputChip(
          label: Text(
            '${context.l10n.filterPrice}: '
            '${context.read<MarketProvider>().config.money(catalogue.minPrice ?? 0)} – '
            '${context.read<MarketProvider>().config.money(catalogue.maxPrice ?? 120)}',
          ),
          onDeleted: () => catalogue.setPriceRange(null, null),
        ),
      );
    }
    return chips;
  }
}

class _SearchLauncher extends StatelessWidget {
  const _SearchLauncher({required this.query, required this.onTap});

  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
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
                query.isEmpty ? context.l10n.searchHint : query,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: query.isEmpty ? AppColors.textLight : AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductListTile extends StatelessWidget {
  const _ProductListTile({required this.product, required this.market});

  final Product product;
  final MarketProvider market;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductScreen(product: product)),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 84,
              height: 84,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ProductImage(product: product, iconSize: 32),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.brand,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  RatingStars(rating: product.rating, size: 13),
                  const SizedBox(height: 6),
                  Text(
                    market.config.money(product.price),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkPurple,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late RangeValues _prices;

  @override
  void initState() {
    super.initState();
    final catalogue = context.read<CatalogueProvider>();
    _prices = RangeValues(
      catalogue.minPrice ?? 0,
      catalogue.maxPrice ?? 120,
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();
    final market = context.watch<MarketProvider>();

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.filters,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: catalogue.clearFilters,
                      child: Text(context.l10n.clearAll),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _FilterTitle(context.l10n.filterCategories),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: catalogue.categories
                      .map(
                        (category) => FilterChip(
                          label: Text(
                            '${category.name} (${catalogue.categoryFacets[category.name] ?? 0})',
                          ),
                          selected: catalogue.selectedCategories
                              .contains(category.name),
                          onSelected: (_) =>
                              catalogue.toggleCategory(category.name),
                        ),
                      )
                      .toList(),
                ),
                if (catalogue.brands.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _FilterTitle(context.l10n.filterBrands),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: catalogue.brands
                        .map(
                          (brand) => FilterChip(
                            label: Text(
                              '$brand (${catalogue.brandFacets[brand] ?? 0})',
                            ),
                            selected: catalogue.selectedBrands.contains(brand),
                            onSelected: (_) => catalogue.toggleBrand(brand),
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (catalogue.needs.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _FilterTitle(context.l10n.filterNeeds),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: catalogue.needs
                        .map(
                          (need) => FilterChip(
                            label: Text(need),
                            selected: catalogue.selectedNeeds.contains(need),
                            onSelected: (_) => catalogue.toggleNeed(need),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                _FilterTitle(context.l10n.filterPrice),
                RangeSlider(
                  values: _prices,
                  min: 0,
                  max: 120,
                  divisions: 24,
                  labels: RangeLabels(
                    market.config.money(_prices.start),
                    market.config.money(_prices.end),
                  ),
                  onChanged: (values) => setState(() => _prices = values),
                  onChangeEnd: (values) => catalogue.setPriceRange(
                    values.start <= 0 ? null : values.start,
                    values.end >= 120 ? null : values.end,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.inStockOnly),
                  value: catalogue.inStockOnly,
                  onChanged: catalogue.setInStockOnly,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.onSaleOnly),
                  value: catalogue.onSaleOnly,
                  onChanged: catalogue.setOnSaleOnly,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(context.l10n.applyFilters),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterTitle extends StatelessWidget {
  const _FilterTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.darkPurple,
        ),
      ),
    );
  }
}

class _CatalogueSkeleton extends StatelessWidget {
  const _CatalogueSkeleton({required this.grid});

  final bool grid;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = grid ? 2 : 1;
          final height = grid ? 250.0 : 110.0;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: constraints.maxWidth / (columns * height),
            ),
            itemCount: 6,
            itemBuilder: (_, _) => Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        },
      ),
    );
  }
}
