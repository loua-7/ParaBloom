import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../models/reorder_item.dart';
import '../../providers/cart_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/orders_provider.dart';
import '../cart/cart_screen.dart';
import 'reorder_actions.dart';

class EssentialsScreen extends StatefulWidget {
  const EssentialsScreen({super.key});

  @override
  State<EssentialsScreen> createState() => _EssentialsScreenState();
}

class _EssentialsScreenState extends State<EssentialsScreen> {
  List<ReorderItem> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await context.read<OrdersProvider>().essentials();
      if (!mounted) {
        return;
      }
      setState(() => _items = items);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _add(List<ReorderItem> items) {
    final count = addReorderItems(context.read<CartProvider>(), items);
    if (count == 0) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.reorderAdded(count)),
        action: SnackBarAction(
          label: context.l10n.navCart,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<MarketProvider>().config;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.myEssentials),
        actions: [
          if (_items.any((item) => item.inStock))
            TextButton(
              onPressed: () => _add(_items),
              child: Text(context.l10n.add),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading && _items.isEmpty
            ? LoadingState(label: context.l10n.loading)
            : _error != null && _items.isEmpty
                ? ErrorState(message: _error!, onRetry: _load)
                : _items.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          EmptyState(
                            icon: Icons.auto_awesome_outlined,
                            title: context.l10n.essentialsEmptyTitle,
                            subtitle: context.l10n.essentialsEmptyBody,
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return CenteredBox(
                            maxWidth: 760,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 54,
                                    height: 54,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.lavender,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.spa_outlined,
                                      color: AppColors.violet,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.productName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          config.money(item.unitPrice),
                                          style: const TextStyle(
                                            color: AppColors.textLight,
                                          ),
                                        ),
                                        if (!item.inStock)
                                          Text(
                                            context.l10n.outOfStock,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.sale,
                                            ),
                                          )
                                        else if (item.availableStock <= 5)
                                          Text(
                                            context.l10n.onlyXLeft(
                                              item.availableStock,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textLight,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: item.inStock
                                        ? () => _add([item])
                                        : null,
                                    child: Text(context.l10n.replenish),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
