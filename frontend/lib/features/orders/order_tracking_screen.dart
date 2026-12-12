import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/market/market_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/file_download.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../models/order.dart';
import '../../providers/cart_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/orders_provider.dart';
import '../cart/cart_screen.dart';
import 'reorder_actions.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  Order? _order;
  String? _error;
  bool _loading = true;
  bool _busy = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load(initial: true);
    // The backend status is polled every 15 seconds while tracking is open.
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _load(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool initial = false}) async {
    if (initial) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final order = await context.read<OrdersProvider>().fetch(widget.orderId);
      if (!mounted) {
        return;
      }
      setState(() {
        _order = order;
        _error = null;
      });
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

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.cancelOrderConfirm),
        content: Text(context.l10n.cancelOrderBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.close),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.cancelOrder),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      final order = await context.read<OrdersProvider>().cancel(widget.orderId);
      if (!mounted) {
        return;
      }
      setState(() => _order = order);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.orderCancelled)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _reorder() async {
    setState(() => _busy = true);
    try {
      final items = await context.read<OrdersProvider>().reorder(widget.orderId);
      if (!mounted) {
        return;
      }
      final count = addReorderItems(context.read<CartProvider>(), items);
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
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _downloadInvoice() async {
    final order = _order;
    if (order == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      final bytes = await context.read<OrdersProvider>().invoice(order.id);
      final saved = await downloadBytesFile(
        'facture-${order.reference}.pdf',
        bytes,
        'application/pdf',
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved ? context.l10n.invoiceDownloaded : context.l10n.invoiceUnavailable,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${context.l10n.invoiceUnavailable} $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<MarketProvider>().config;
    return Scaffold(
      appBar: AppBar(
        title: Text(_order?.reference ?? context.l10n.trackingTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.refresh,
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _loading && _order == null
          ? LoadingState(label: context.l10n.loadingOrder)
          : _order == null
              ? ErrorState(
                  message: _error ?? context.l10n.orderNotFound,
                  onRetry: () => _load(initial: true),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 32),
                    child: CenteredBox(
                      maxWidth: 760,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _statusHeader(_order!),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: Text(
                                context.l10n.updateFailed(_error!),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.sale,
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                            child: SectionTitle(context.l10n.orderTimeline),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: _timeline(_order!),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                if (_order!.cancellable)
                                  OutlinedButton.icon(
                                    onPressed: _busy ? null : _cancel,
                                    icon: const Icon(Icons.close),
                                    label: Text(context.l10n.cancelOrder),
                                  ),
                                OutlinedButton.icon(
                                  onPressed: _busy ? null : _reorder,
                                  icon: const Icon(Icons.replay),
                                  label: Text(context.l10n.reorder),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _busy ? null : _downloadInvoice,
                                  icon: const Icon(Icons.download_outlined),
                                  label: Text(context.l10n.downloadInvoice),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                border: AppColors.cardBorder,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SectionTitle(context.l10n.articlesTitle),
                                  const SizedBox(height: 8),
                                  ..._order!.items.map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 5,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.productName,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Text(
                                                  '${item.productSize} · '
                                                  '${item.quantity} × '
                                                  '${config.money(item.unitPrice)}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: AppColors.textLight,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            config.money(item.lineTotal),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(height: 22),
                                  SummaryRow(
                                    context.l10n.subtotal,
                                    config.money(_order!.subtotal),
                                  ),
                                  if (_order!.discount > 0)
                                    SummaryRow(
                                      '${context.l10n.discountLabel}'
                                      '${_order!.promoCode == null ? '' : ' (${_order!.promoCode})'}',
                                      '-${config.money(_order!.discount)}',
                                      color: AppColors.sale,
                                    ),
                                  SummaryRow(
                                    context.l10n.deliveryLabel,
                                    _order!.delivery == 0
                                        ? context.l10n.free
                                        : config.money(_order!.delivery),
                                  ),
                                  const Divider(height: 22),
                                  SummaryRow(
                                    context.l10n.totalLabel,
                                    config.money(_order!.total),
                                    bold: true,
                                  ),
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      context.l10n.vatLine(
                                        config.market.vatRate.toStringAsFixed(0),
                                        config.vatAmount(_order!.total),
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
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SectionTitle(context.l10n.deliverySection),
                                  const SizedBox(height: 8),
                                  if (_order!.pickup)
                                    Text(
                                      _order!.pickupPointName == null
                                          ? context.l10n.pickupAddress
                                          : '${_order!.pickupPointName}\n'
                                              '${context.l10n.pickupAddress}',
                                    )
                                  else if (_order!.shipping != null)
                                    Text(
                                      '${_order!.shipping!.label}\n'
                                      '${_order!.shipping!.street}\n'
                                      '${_order!.shipping!.city}\n'
                                      '${_order!.shipping!.phone}',
                                    ),
                                  if (!_order!.pickup) ... [
                                    const SizedBox(height: 6),
                                    Text(
                                      _order!.deliveryOption == 'EXPRESS'
                                          ? context.l10n.deliveryExpress
                                          : context.l10n.deliveryStandard,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textLight,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Text(
                                    context.l10n.paymentPrefix(
                                      paymentMethodLabel(
                                        context.l10n,
                                        _order!.paymentMethod,
                                      ),
                                    ),
                                    style: const TextStyle(
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                  Text(
                                    context.l10n.orderedOn(
                                      config.dateTime(_order!.createdAt),
                                    ),
                                    style: const TextStyle(
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                  if (_order!.orderNotes != null &&
                                      _order!.orderNotes!.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      context.l10n.orderNotes,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      _order!.orderNotes!,
                                      style: const TextStyle(
                                        color: AppColors.textLight,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _statusHeader(Order order) {
    final cancelled = order.cancelled;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cancelled
            ? AppColors.sale
            : (order.finished ? AppColors.darkPurple : AppColors.promoBanner),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                cancelled
                    ? Icons.cancel_outlined
                    : (order.finished
                        ? Icons.check_circle_outline
                        : Icons.local_shipping_outlined),
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cancelled
                      ? context.l10n.statusCancelled
                      : (order.finished
                          ? context.l10n.orderDeliveredTitle
                          : orderStatusLabel(context.l10n, order.status)),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            cancelled
                ? context.l10n.cancelOrderBody
                : (order.finished
                    ? context.l10n.orderDeliveredBody
                    : context.l10n.orderPreparingBody),
            style: const TextStyle(color: Colors.white, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _timeline(Order order) {
    final steps = [
      (context.l10n.statusReceived, Icons.receipt_long_outlined),
      (context.l10n.statusPreparing, Icons.inventory_2_outlined),
      (context.l10n.statusInDelivery, Icons.local_shipping_outlined),
      (context.l10n.statusDelivered, Icons.check_circle_outline),
    ];

    if (order.cancelled) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: order.history.isEmpty
              ? [
                  Row(
                    children: [
                      const Icon(Icons.cancel_outlined, color: AppColors.sale),
                      const SizedBox(width: 10),
                      Text(context.l10n.statusCancelled),
                    ],
                  ),
                ]
              : order.history
                  .map(
                    (entry) => _HistoryRow(
                      label: orderStatusLabel(context.l10n, entry.status),
                      date: context
                          .read<MarketProvider>()
                          .config
                          .dateTime(entry.changedAt),
                      last: entry == order.history.last,
                    ),
                  )
                  .toList(),
        ),
      );
    }

    final historyByStatus = {
      for (final entry in order.history) entry.status: entry.changedAt,
    };
    final current = order.statusStep.clamp(0, 3);
    const statuses = ['RECEIVED', 'PREPARING', 'IN_DELIVERY', 'DELIVERED'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          final done = index <= current;
          final last = index == steps.length - 1;
          final stamp = historyByStatus[statuses[index]];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: done ? AppColors.violet : AppColors.lavender,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      steps[index].$2,
                      size: 17,
                      color: done ? Colors.white : AppColors.textLight,
                    ),
                  ),
                  if (!last)
                    Container(
                      width: 2,
                      height: 34,
                      color: index < current
                          ? AppColors.violet
                          : AppColors.border,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[index].$1,
                        style: TextStyle(
                          fontWeight: index == current
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color:
                              done ? AppColors.darkPurple : AppColors.textLight,
                        ),
                      ),
                      if (stamp != null)
                        Text(
                          context
                              .read<MarketProvider>()
                              .config
                              .dateTime(stamp),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.label,
    required this.date,
    required this.last,
  });

  final String label;
  final String date;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.only(top: 4),
              decoration: const BoxDecoration(
                color: AppColors.violet,
                shape: BoxShape.circle,
              ),
            ),
            if (!last)
              Container(width: 2, height: 30, color: AppColors.border),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                date,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
