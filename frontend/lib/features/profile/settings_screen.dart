import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/l10n.dart';
import '../../core/market/market_config.dart';
import '../../core/prefs/app_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/file_download.dart';
import '../../core/widgets/common.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/market_provider.dart';
import '../info/info_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _orderUpdates = true;
  bool _promotions = true;
  bool _deviceNotifications = true;
  bool _reorderReminders = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final values = await Future.wait([
      AppPrefs.readBool(AppPrefs.orderNotificationsKey, fallback: true),
      AppPrefs.readBool(AppPrefs.promoNotificationsKey, fallback: true),
      AppPrefs.readBool(AppPrefs.deviceNotificationsKey, fallback: true),
      AppPrefs.readBool(AppPrefs.reorderRemindersKey, fallback: true),
    ]);
    if (!mounted) {
      return;
    }
    setState(() {
      _orderUpdates = values[0];
      _promotions = values[1];
      _deviceNotifications = values[2];
      _reorderReminders = values[3];
    });
  }

  void _setLanguage(String code) {
    final market = context.read<MarketProvider>();
    if (market.languageCode == code) {
      return;
    }
    market.setLanguage(code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.languageChanged)),
    );
  }

  void _setMarket(Market value) {
    final market = context.read<MarketProvider>();
    if (market.market == value) {
      return;
    }
    market.setMarket(value);
    context.read<CartProvider>().freeDeliveryFrom =
        value.freeDeliveryThresholdEur;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.marketChanged)),
    );
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final json = await context.read<AuthProvider>().exportData();
      final saved =
          await downloadTextFile('parabloom-donnees.json', json, 'application/json');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.exportReady)),
      );
      if (!saved) {
        // The JSON is still shown to the visitor when the browser blocks files.
        if (mounted) {
          await showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(context.l10n.downloadData),
              content: SingleChildScrollView(child: SelectableText(json)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(context.l10n.close),
                ),
              ],
            ),
          );
        }
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.exportFailed('$error'))),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteAccountConfirm),
        content: Text(context.l10n.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.deleteAccount),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _busy = true);
    final error = await context.read<AuthProvider>().deleteAccount();
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.deleteAccountDone)),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final config = market.config;
    final auth = context.watch<AuthProvider>();
    final languages = [
      ('fr', context.l10n.frenchLanguage),
      ('en', context.l10n.englishLanguage),
      ('ar', context.l10n.arabicLanguage),
    ];
    final markets = [
      (Market.fr, context.l10n.marketFrance),
      (Market.uk, context.l10n.marketUK),
      (Market.tn, context.l10n.marketTunisia),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CenteredBox(
            maxWidth: 760,
            child: SectionTitle(context.l10n.notificationsSection),
          ),
          CenteredBox(
            maxWidth: 760,
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: _orderUpdates,
                    onChanged: (value) {
                      setState(() => _orderUpdates = value);
                      AppPrefs.writeBool(AppPrefs.orderNotificationsKey, value);
                    },
                    title: Text(context.l10n.orderUpdates),
                    subtitle: Text(context.l10n.orderUpdatesSubtitle),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _promotions,
                    onChanged: (value) {
                      setState(() => _promotions = value);
                      AppPrefs.writeBool(AppPrefs.promoNotificationsKey, value);
                    },
                    title: Text(context.l10n.offersPromos),
                    subtitle: Text(context.l10n.offersPromosSubtitle),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _deviceNotifications,
                    onChanged: (value) {
                      setState(() => _deviceNotifications = value);
                      AppPrefs.writeBool(
                        AppPrefs.deviceNotificationsKey,
                        value,
                      );
                    },
                    title: Text(context.l10n.deviceNotifications),
                    subtitle: Text(context.l10n.deviceNotificationsSubtitle),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _reorderReminders,
                    onChanged: (value) {
                      setState(() => _reorderReminders = value);
                      AppPrefs.writeBool(AppPrefs.reorderRemindersKey, value);
                    },
                    title: Text(context.l10n.reorderReminders),
                    subtitle: Text(context.l10n.reorderRemindersSubtitle),
                  ),
                ],
              ),
            ),
          ),
          if (auth.isAuthenticated) ...[
            const SizedBox(height: 24),
            CenteredBox(
              maxWidth: 760,
              child: SectionTitle(context.l10n.privacySection),
            ),
            CenteredBox(
              maxWidth: 760,
              child: Container(
                margin: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      enabled: !_busy,
                      onTap: _export,
                      leading: const Icon(
                        Icons.download_outlined,
                        color: AppColors.violet,
                      ),
                      title: Text(context.l10n.downloadData),
                      subtitle: Text(context.l10n.downloadDataSubtitle),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.textLight,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      enabled: !_busy,
                      onTap: _deleteAccount,
                      leading: const Icon(
                        Icons.delete_forever_outlined,
                        color: AppColors.sale,
                      ),
                      title: Text(
                        context.l10n.deleteAccount,
                        style: const TextStyle(color: AppColors.sale),
                      ),
                      subtitle: Text(context.l10n.deleteAccountSubtitle),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.textLight,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const InfoScreen(page: InfoPage.cookies),
                        ),
                      ),
                      leading: const Icon(
                        Icons.cookie_outlined,
                        color: AppColors.violet,
                      ),
                      title: Text(context.l10n.cookiesTitle),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.textLight,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const InfoScreen(page: InfoPage.privacy),
                        ),
                      ),
                      leading: const Icon(
                        Icons.privacy_tip_outlined,
                        color: AppColors.violet,
                      ),
                      title: Text(context.l10n.privacyTitle),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          CenteredBox(
            maxWidth: 760,
            child: SectionTitle(context.l10n.applicationSection),
          ),
          CenteredBox(
            maxWidth: 760,
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoLine(
                    label: context.l10n.versionLabel,
                    value: context.l10n.versionValue,
                  ),
                  const SizedBox(height: 10),
                  _InfoLine(
                    label: context.l10n.serverLabel,
                    value: AppConfig.apiBaseUrl,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    context.l10n.languageLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: languages
                        .map(
                          (item) => ChoiceChip(
                            label: Text(item.$2),
                            selected: market.languageCode == item.$1,
                            onSelected: (_) => _setLanguage(item.$1),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    context.l10n.marketLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: markets
                        .map(
                          (item) => ChoiceChip(
                            label: Text(item.$2),
                            selected: market.market == item.$1,
                            onSelected: (_) => _setMarket(item.$1),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.l10n.deliveryFeeShort(
                      config.money(CartProvider.deliveryFee),
                      config.money(market.market.freeDeliveryThreshold),
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          CenteredBox(
            maxWidth: 760,
            child: SectionTitle(context.l10n.legalSection),
          ),
          CenteredBox(
            maxWidth: 760,
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _LegalTile(
                    title: context.l10n.faqTitle,
                    page: InfoPage.faq,
                  ),
                  const Divider(height: 1),
                  _LegalTile(
                    title: context.l10n.contactTitle,
                    page: InfoPage.contact,
                  ),
                  const Divider(height: 1),
                  _LegalTile(
                    title: context.l10n.termsTitle,
                    page: InfoPage.terms,
                  ),
                  const Divider(height: 1),
                  _LegalTile(
                    title: context.l10n.mentionsTitle,
                    page: InfoPage.mentions,
                  ),
                  const Divider(height: 1),
                  _LegalTile(
                    title: context.l10n.privacyTitle,
                    page: InfoPage.privacy,
                  ),
                  const Divider(height: 1),
                  _LegalTile(
                    title: context.l10n.storesTitle,
                    page: InfoPage.stores,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          CenteredBox(
            maxWidth: 760,
            child: SectionTitle(context.l10n.aboutSection),
          ),
          CenteredBox(
            maxWidth: 760,
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.appName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkPurple,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.aboutBody,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.demoLine(
                      config.money(CartProvider.deliveryFee),
                      config.money(market.market.freeDeliveryThreshold),
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              context.l10n.appCopyright,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textLight,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _LegalTile extends StatelessWidget {
  const _LegalTile({required this.title, required this.page});

  final String title;
  final InfoPage page;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => InfoScreen(page: page)),
      ),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textLight),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textLight),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
