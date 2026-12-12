import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../providers/market_provider.dart';
import '../../providers/notifications_provider.dart';
import '../orders/order_tracking_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<NotificationsProvider>();
    final config = context.watch<MarketProvider>().config;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notificationsTitle),
        actions: [
          if (notifications.notifications.isNotEmpty)
            TextButton(
              onPressed: notifications.markAllRead,
              child: Text(context.l10n.markAllRead),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: notifications.loading && notifications.notifications.isEmpty
          ? LoadingState(label: context.l10n.loading)
          : notifications.notifications.isEmpty
              ? EmptyState(
                  icon: Icons.notifications_none,
                  title: context.l10n.noNotificationsTitle,
                  subtitle: notifications.error ?? context.l10n.noNotificationsBody,
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.notifications.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = notifications.notifications[index];
                    final orderId = item.orderId;
                    final reference = item.reference ?? '';
                    final status = item.status == null
                        ? null
                        : orderStatusLabel(context.l10n, item.status!);
                    return CenteredBox(
                      maxWidth: 760,
                      child: InkWell(
                        onTap: orderId == null
                            ? null
                            : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        OrderTrackingScreen(orderId: orderId),
                                  ),
                                ),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: item.read
                                ? AppColors.surface
                                : AppColors.chipSelected,
                            borderRadius: BorderRadius.circular(14),
                            border: item.read
                                ? AppColors.cardBorder
                                : Border.all(color: AppColors.violet),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                orderId == null
                                    ? Icons.notifications_none
                                    : Icons.local_shipping_outlined,
                                color: AppColors.violet,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      status == null
                                          ? context.l10n.notificationsTitle
                                          : context.l10n.notificationOrder(
                                              reference,
                                              status,
                                            ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      config.dateTime(item.createdAt),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!item.read)
                                Container(
                                  width: 9,
                                  height: 9,
                                  margin: const EdgeInsets.only(top: 5),
                                  decoration: const BoxDecoration(
                                    color: AppColors.violet,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
