import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../models/order.dart';
import '../../providers/cart_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/orders_provider.dart';
import 'order_tracking_screen.dart';
import 'reorder_actions.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myOrders)),
      body: RefreshIndicator(
        onRefresh: orders.load,
        child: orders.loading && orders.orders.isEmpty
            ? LoadingState(label: context.l10n.loadingOrders)
            : orders.error != null && orders.orders.isEmpty
                ? ErrorState(message: orders.error!, onRetry: orders.load)
                : orders.orders.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          EmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: context.l10n.noOrdersTitle,
                            subtitle: context.l10n.noOrdersBody,
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: orders.orders.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => CenteredBox(
                          maxWidth: 760,
                          child: _OrderCard(order: orders.orders[index]),
                        ),
                      ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  Future<void> _reorder(BuildContext context) async {
    try {
      final items = await context.read<OrdersProvider>().reorder(order.id);
      if (!context.mounted) {
        return;
      }
      final count = addReorderItems(context.read<CartProvider>(), items);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.reorderAdded(count))),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<MarketProvider>().config;
    final itemCount = order.items.fold(0, (sum, item) => sum + item.quantity);
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderTrackingScreen(orderId: order.id),
        ),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.reference,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkPurple,
                    ),
                  ),
                ),
                AppBadge(
                  orderStatusLabel(context.l10n, order.status),
                  order.cancelled
                      ? AppColors.sale
                      : (order.finished
                          ? AppColors.darkPurple
                          : AppColors.violet),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${config.dateTime(order.createdAt)} · '
              '${itemCount == 1 ? context.l10n.itemOne(itemCount) : context.l10n.itemsMany(itemCount)}',
              style: const TextStyle(color: AppColors.textLight),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.items.map((item) => item.productName).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  config.money(order.total),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textLight),
              ],
            ),
            if (!order.cancelled)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _reorder(context),
                  icon: const Icon(Icons.replay, size: 18),
                  label: Text(context.l10n.reorder),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
