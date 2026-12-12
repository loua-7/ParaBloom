import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../features/cart/cart_screen.dart';
import '../../features/catalogue/catalogue_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/orders/essentials_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../providers/address_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalogue_provider.dart';
import '../../providers/loyalty_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/nav_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/promo_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../l10n/l10n.dart';
import '../l10n/labels.dart';
import '../market/market_config.dart';
import '../notifications/device_notifications.dart';
import '../prefs/app_prefs.dart';
import '../theme/app_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _pages = [
    HomeScreen(),
    CatalogueScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  int? _syncedUserId;
  Timer? _pollTimer;
  bool _reminderShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<CatalogueProvider>().ensureLoaded();
    });
    _pollTimer = Timer.periodic(
      const Duration(seconds: 45),
      (_) => _pollNotifications(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _pollNotifications() async {
    if (!mounted || context.read<AuthProvider>().user == null) {
      return;
    }
    final fresh = await context.read<NotificationsProvider>().load(
      detectNew: true,
    );
    if (!mounted || fresh.isEmpty) {
      return;
    }
    final deviceEnabled = await AppPrefs.readBool(
      AppPrefs.deviceNotificationsKey,
      fallback: true,
    );
    if (!mounted || !deviceEnabled) {
      return;
    }
    final first = fresh.first;
    final reference = first.reference ?? '';
    final status = first.status == null
        ? ''
        : orderStatusLabel(context.l10n, first.status!);
    await showDeviceNotification(
      context.l10n.notificationsTitle,
      context.l10n.notificationDeviceBody(reference, status),
    );
  }

  void _syncSession(int? userId) {
    if (userId == _syncedUserId) {
      return;
    }
    _syncedUserId = userId;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      final wishlist = context.read<WishlistProvider>();
      final orders = context.read<OrdersProvider>();
      final addresses = context.read<AddressProvider>();
      final promo = context.read<PromoProvider>();
      final notifications = context.read<NotificationsProvider>();
      final loyalty = context.read<LoyaltyProvider>();
      if (userId == null) {
        wishlist.clear();
        orders.clear();
        addresses.clear();
        promo.clear();
        notifications.clear();
        loyalty.clear();
        _reminderShown = false;
      } else {
        await wishlist.load();
        await orders.load();
        await addresses.load();
        await notifications.load();
        await loyalty.load();
        if (!mounted) {
          return;
        }
        await _maybeShowReorderReminder();
      }
    });
  }

  /// One gentle nudge when the latest order is older than 30 days.
  Future<void> _maybeShowReorderReminder() async {
    if (_reminderShown) {
      return;
    }
    final enabled = await AppPrefs.readBool(
      AppPrefs.reorderRemindersKey,
      fallback: true,
    );
    if (!mounted || !enabled) {
      return;
    }
    final orders = context.read<OrdersProvider>().orders;
    if (orders.isEmpty) {
      return;
    }
    final latest = orders.first.createdAt;
    final days = DateTime.now().difference(latest).inDays;
    if (days < 30) {
      return;
    }
    _reminderShown = true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.reorderReminderBody(days)),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: context.l10n.reorderReminderAction,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EssentialsScreen()),
          ),
        ),
      ),
    );
  }

  Widget _cartIcon(int count, {required bool selected}) {
    final icon = Icon(
      selected ? Icons.shopping_bag : Icons.shopping_bag_outlined,
    );
    if (count == 0) {
      return icon;
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(count),
      tween: Tween(begin: 1.25, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Badge.count(count: count, child: icon),
    );
  }

  Widget _profileIcon(int unread, {required bool selected}) {
    final icon = Icon(selected ? Icons.person : Icons.person_outline);
    if (unread == 0) {
      return icon;
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(unread),
      tween: Tween(begin: 1.2, end: 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Badge.count(count: unread, child: icon),
    );
  }

  void _goTo(int index) {
    HapticFeedback.selectionClick();
    context.read<NavProvider>().goTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavProvider>();
    final cart = context.watch<CartProvider>();
    final market = context.watch<MarketProvider>();
    final cartCount = cart.itemCount;
    final userId = context.watch<AuthProvider>().user?.id;
    final unread = context.watch<NotificationsProvider>().unreadCount;
    // Delivery thresholds are market-specific; the cart estimate follows the
    // selected market while the backend remains the source of truth.
    cart.freeDeliveryFrom = market.market.freeDeliveryThresholdEur;
    _syncSession(userId);

    final body = IndexedStack(index: nav.index, children: _pages);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 720) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: nav.index,
                  onDestinationSelected: _goTo,
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: Colors.white,
                  indicatorColor: AppColors.lavender,
                  selectedIconTheme: const IconThemeData(
                    color: AppColors.violet,
                  ),
                  selectedLabelTextStyle: const TextStyle(
                    color: AppColors.violet,
                    fontWeight: FontWeight.w600,
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: Text(context.l10n.navHome),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.grid_view_outlined),
                      selectedIcon: const Icon(Icons.grid_view),
                      label: Text(context.l10n.navCatalogue),
                    ),
                    NavigationRailDestination(
                      icon: _cartIcon(cartCount, selected: false),
                      selectedIcon: _cartIcon(cartCount, selected: true),
                      label: Text(context.l10n.navCart),
                    ),
                    NavigationRailDestination(
                      icon: _profileIcon(unread, selected: false),
                      selectedIcon: _profileIcon(unread, selected: true),
                      label: Text(context.l10n.navProfile),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: SafeArea(top: false, bottom: false, child: body),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: SafeArea(top: false, bottom: false, child: body),
          bottomNavigationBar: NavigationBar(
            selectedIndex: nav.index,
            onDestinationSelected: _goTo,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home, color: AppColors.violet),
                label: context.l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.grid_view_outlined),
                selectedIcon: const Icon(
                  Icons.grid_view,
                  color: AppColors.violet,
                ),
                label: context.l10n.navCatalogue,
              ),
              NavigationDestination(
                icon: _cartIcon(cartCount, selected: false),
                selectedIcon: _cartIcon(cartCount, selected: true),
                label: context.l10n.navCart,
              ),
              NavigationDestination(
                icon: _profileIcon(unread, selected: false),
                selectedIcon: _profileIcon(unread, selected: true),
                label: context.l10n.navProfile,
              ),
            ],
          ),
        );
      },
    );
  }
}
