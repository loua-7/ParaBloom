import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/market/market_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/product_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../auth/register_screen.dart';
import '../info/info_screen.dart';
import '../loyalty/loyalty_screen.dart';
import '../notifications/notifications_screen.dart';
import '../orders/essentials_screen.dart';
import '../orders/orders_screen.dart';
import '../wishlist/wishlist_screen.dart';
import 'addresses_screen.dart';
import 'profile_edit_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.isAuthenticated) {
        context.read<OrdersProvider>().load();
        context.read<WishlistProvider>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.myAccount)),
        body: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.person_outline,
                  size: 44,
                  color: AppColors.violet,
                ),
              ),
              AuthPrompt(
                title: context.l10n.accountPromptTitle,
                subtitle: context.l10n.accountPromptSubtitle,
                showRegister: false,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        ),
                        child: Text(context.l10n.createAccount),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _GuestPerks(),
            ],
          ),
        ),
      );
    }

    final user = auth.user!;
    final orders = context.watch<OrdersProvider>();
    final wishlist = context.watch<WishlistProvider>();
    final initials = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase())
        .take(2)
        .join();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.myAccount),
        actions: [
          IconButton(
            tooltip: context.l10n.notifications,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await orders.load();
          await wishlist.load();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            CenteredBox(
              maxWidth: 760,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.darkPurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.lavender,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                initials.isEmpty ? 'PB' : initials,
                                style: const TextStyle(
                                  color: AppColors.darkPurple,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    user.email,
                                    style: const TextStyle(
                                      color: AppColors.onDarkMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: context.l10n.editProfile,
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ProfileEditScreen(),
                                ),
                              ),
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _Stat(
                              value: '${orders.orders.length}',
                              label: context.l10n.statOrders,
                            ),
                            Container(
                              width: 1,
                              height: 34,
                              color: AppColors.darkAccent,
                            ),
                            _Stat(
                              value: '${wishlist.count}',
                              label: context.l10n.statFavourites,
                            ),
                            Container(
                              width: 1,
                              height: 34,
                              color: AppColors.darkAccent,
                            ),
                            _Stat(
                              value: user.isAdmin
                                  ? context.l10n.statusAdmin
                                  : context.l10n.statusClient,
                              label: context.l10n.statStatus,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _LoyaltyBanner(
                    points: user.loyaltyPoints,
                    tier: user.loyaltyTier,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoyaltyScreen()),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.receipt_long_outlined,
                    title: context.l10n.myOrders,
                    subtitle: context.l10n.myOrdersSubtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const OrdersScreen()),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.auto_awesome_outlined,
                    title: context.l10n.myEssentials,
                    subtitle: context.l10n.essentialsSubtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EssentialsScreen(),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.location_on_outlined,
                    title: context.l10n.myAddresses,
                    subtitle: context.l10n.myAddressesSubtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddressesScreen(),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.favorite_border,
                    title: context.l10n.myFavourites,
                    subtitle: context.l10n.favouritesCount(wishlist.count),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WishlistScreen()),
                    ),
                  ),
                  if (user.isAdmin)
                    _MenuTile(
                      icon: Icons.admin_panel_settings_outlined,
                      title: context.l10n.adminPanel,
                      subtitle: context.l10n.adminPanelSubtitle,
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: Text(context.l10n.adminDialogTitle),
                          content: Text(context.l10n.adminDialogBody),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(context.l10n.close),
                            ),
                          ],
                        ),
                      ),
                    ),
                  _MenuTile(
                    icon: Icons.help_outline,
                    title: context.l10n.faqTitle,
                    subtitle: context.l10n.faqSubtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InfoScreen(page: InfoPage.faq),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.support_agent_outlined,
                    title: context.l10n.contactTitle,
                    subtitle: context.l10n.contactSubtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InfoScreen(page: InfoPage.contact),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.policy_outlined,
                    title: context.l10n.legalTitle,
                    subtitle: context.l10n.legalSubtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InfoScreen(page: InfoPage.terms),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.storefront_outlined,
                    title: context.l10n.storesTitle,
                    subtitle: context.l10n.storesSubtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InfoScreen(page: InfoPage.stores),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.settings_outlined,
                    title: context.l10n.settings,
                    subtitle: context.l10n.settingsSubtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.logout,
                    title: context.l10n.logout,
                    subtitle: context.l10n.logoutSubtitle,
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: Text(context.l10n.logoutConfirm),
                          content: Text(context.l10n.logoutBody),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: Text(context.l10n.cancel),
                            ),
                            ElevatedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              child: Text(context.l10n.logout),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && context.mounted) {
                        await context.read<AuthProvider>().logout();
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.appFooter,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestPerks extends StatelessWidget {
  const _GuestPerks();

  @override
  Widget build(BuildContext context) {
    final config = context.watch<MarketProvider>().config;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          InfoPill(
            icon: Icons.local_shipping_outlined,
            label: context.l10n.guestPerksFreeDelivery(
              config.money(config.market.freeDeliveryThreshold),
            ),
          ),
          const SizedBox(height: 8),
          InfoPill(
            icon: Icons.storefront_outlined,
            label: context.l10n.guestPerksPickup,
          ),
          const SizedBox(height: 8),
          InfoPill(
            icon: Icons.favorite_border,
            label: context.l10n.guestPerksFavourites,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onDarkMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoyaltyBanner extends StatelessWidget {
  const _LoyaltyBanner({
    required this.points,
    required this.tier,
    required this.onTap,
  });

  final int points;
  final String tier;
  final VoidCallback onTap;

  String _tierLabel(BuildContext context) {
    return switch (tier) {
      'GOLD' => context.l10n.tierGold,
      'SILVER' => context.l10n.tierSilver,
      _ => context.l10n.tierBronze,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: AppColors.cardBorder,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.workspace_premium_outlined,
            color: AppColors.violet,
          ),
        ),
        title: Text(
          context.l10n.loyaltyTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${context.l10n.pointsLabel} : $points · ${_tierLabel(context)}',
          style: const TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textLight),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.lavender,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.violet, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textLight),
      ),
    );
  }
}
