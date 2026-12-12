import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/product_card.dart';
import '../../providers/catalogue_provider.dart';

/// Shared brand/category landing page: photo banner, count and a paginated
/// product grid with infinite scroll.
class CollectionPage extends StatefulWidget {
  const CollectionPage({
    super.key,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.brand,
    this.category,
  });

  final String title;
  final String? subtitle;
  final String? imageUrl;
  final String? brand;
  final String? category;

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<CatalogueProvider>().scopeTo(
            brand: widget.brand,
            category: widget.category,
          );
    });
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

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: RefreshIndicator(
        onRefresh: () => context.read<CatalogueProvider>().scopeTo(
              brand: widget.brand,
              category: widget.category,
            ),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: CenteredBox(
                  maxWidth: 1100,
                  child: _Header(
                    title: widget.title,
                    subtitle: widget.subtitle,
                    imageUrl: widget.imageUrl,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: CenteredBox(
                  maxWidth: 1100,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      catalogue.loading && !catalogue.initialized
                          ? context.l10n.loading
                          : catalogue.total == 1
                              ? context.l10n.resultOne(catalogue.total)
                              : context.l10n.resultsMany(catalogue.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textLight,
                      ),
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
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: LoadingState(),
                )
              else if (catalogue.products.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off,
                    title: context.l10n.noResultsTitle,
                    subtitle: context.l10n.noResultsSubtitle,
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: CenteredBox(
                    maxWidth: 1100,
                    child: ProductGrid(products: catalogue.products),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.subtitle, this.imageUrl});

  final String title;
  final String? subtitle;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      height: 170,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: AppColors.cardBorder,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null && imageUrl!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: AppConfig.mediaUrl(imageUrl!),
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(color: AppColors.lavender),
              errorWidget: (_, _, _) => Container(
                color: AppColors.lavender,
                child: const Icon(Icons.spa_outlined,
                    size: 52, color: AppColors.violet),
              ),
            ),
          Container(color: Colors.black.withValues(alpha: 0.3)),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
