import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../providers/catalogue_provider.dart';
import '../../providers/nav_provider.dart';
import '../catalogue/brand_page.dart';
import '../catalogue/category_page.dart';
import '../product/product_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  String _query = '';

  @override
  void initState() {
    super.initState();
    final catalogue = context.read<CatalogueProvider>();
    _controller = TextEditingController(text: catalogue.query);
    _query = catalogue.query;
    if (_query.trim().length >= 2) {
      catalogue.requestSuggestions(_query, delay: Duration.zero);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit([String? value]) {
    final query = (value ?? _controller.text).trim();
    if (query.isEmpty) {
      return;
    }
    final catalogue = context.read<CatalogueProvider>();
    catalogue.setQuery(query);
    context.read<NavProvider>().goTo(1);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _applyRecent(String value) {
    _controller.text = value;
    setState(() => _query = value);
    _submit(value);
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();
    final suggestions = catalogue.suggestions;
    final isSearching = _query.trim().length >= 2;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (value) {
            setState(() => _query = value);
            catalogue.requestSuggestions(value);
          },
          onSubmitted: _submit,
          decoration: InputDecoration(
            hintText: context.l10n.searchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: context.l10n.clear,
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                      catalogue.requestSuggestions('');
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _submit,
            child: Text(context.l10n.search),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CenteredBox(
        maxWidth: 900,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (!isSearching) ...[
              if (catalogue.recentSearches.isNotEmpty) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.recentSearches,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkPurple,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: catalogue.clearRecentSearches,
                      child: Text(context.l10n.clearHistory),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: catalogue.recentSearches
                      .map(
                        (term) => ActionChip(
                          avatar: const Icon(Icons.history, size: 16),
                          label: Text(term),
                          onPressed: () => _applyRecent(term),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 24),
              ],
              Text(
                context.l10n.categoryTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkPurple,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: catalogue.categories
                    .map(
                      (category) => ActionChip(
                        label: Text(category.name),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryPage(category: category),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  context.l10n.searchTapHint,
                  style: const TextStyle(color: AppColors.textLight),
                ),
              ),
            ] else ...[
              if (catalogue.suggestionsLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: LinearProgressIndicator(),
                ),
              if (!catalogue.suggestionsLoading && suggestions.isEmpty)
                EmptyState(
                  icon: Icons.search_off,
                  title: context.l10n.noResultsTitle,
                  subtitle: context.l10n.noResultsSubtitle,
                )
              else ...[
                if (suggestions.products.isNotEmpty) ...[
                  _GroupTitle(text: context.l10n.suggestionsProducts),
                  ...suggestions.products.map(
                    (product) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 48,
                        height: 48,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.lavender,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ProductImage(product: product, iconSize: 24),
                      ),
                      title: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        product.brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.north_west, size: 18),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductScreen(product: product),
                        ),
                      ),
                    ),
                  ),
                ],
                if (suggestions.brands.isNotEmpty) ...[
                  _GroupTitle(text: context.l10n.suggestionsBrands),
                  ...suggestions.brands.map(
                    (brand) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.storefront_outlined,
                          color: AppColors.violet),
                      title: Text(brand.name),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => BrandPage(brand: brand)),
                      ),
                    ),
                  ),
                ],
                if (suggestions.categories.isNotEmpty) ...[
                  _GroupTitle(text: context.l10n.suggestionsCategories),
                  ...suggestions.categories.map(
                    (category) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.grid_view_outlined,
                          color: AppColors.violet),
                      title: Text(category.name),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryPage(category: category),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.search),
                    label: Text(
                      context.l10n.productsIn(_query.trim()),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: AppColors.textLight,
        ),
      ),
    );
  }
}
