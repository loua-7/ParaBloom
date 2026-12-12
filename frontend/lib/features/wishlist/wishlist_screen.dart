import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/product_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/nav_provider.dart';
import '../../providers/wishlist_provider.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthProvider>().isAuthenticated) {
        context.read<WishlistProvider>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AuthProvider>().isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.myFavourites)),
        body: AuthPrompt(
          title: context.l10n.wishlistGuestTitle,
          subtitle: context.l10n.wishlistGuestBody,
        ),
      );
    }

    final wishlist = context.watch<WishlistProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myFavourites)),
      body: RefreshIndicator(
        onRefresh: wishlist.load,
        child: wishlist.loading && wishlist.products.isEmpty
            ? LoadingState(label: context.l10n.loadingFavourites)
            : wishlist.error != null && wishlist.products.isEmpty
                ? ErrorState(message: wishlist.error!, onRetry: wishlist.load)
                : wishlist.products.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          EmptyState(
                            icon: Icons.favorite_border,
                            title: context.l10n.noFavouritesTitle,
                            subtitle: context.l10n.noFavouritesBody,
                            action: ElevatedButton(
                              onPressed: () {
                                context.read<NavProvider>().goTo(1);
                                Navigator.pop(context);
                              },
                              child: Text(context.l10n.discoverCatalogue),
                            ),
                          ),
                        ],
                      )
                    : SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 24),
                        child: CenteredBox(
                          maxWidth: 1100,
                          child: ProductGrid(products: wishlist.products),
                        ),
                      ),
      ),
    );
  }
}
