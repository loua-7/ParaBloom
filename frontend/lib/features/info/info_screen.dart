import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/l10n.dart';
import '../../core/market/market_config.dart';
import '../../core/prefs/consent.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../providers/market_provider.dart';
import '../../providers/pickup_provider.dart';

enum InfoPage { about, faq, contact, terms, mentions, privacy, cookies, stores }

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.page});

  final InfoPage page;

  String _title(BuildContext context) {
    return switch (page) {
      InfoPage.about => context.l10n.aboutSection,
      InfoPage.faq => context.l10n.faqTitle,
      InfoPage.contact => context.l10n.contactTitle,
      InfoPage.terms => context.l10n.termsTitle,
      InfoPage.mentions => context.l10n.mentionsTitle,
      InfoPage.privacy => context.l10n.privacyTitle,
      InfoPage.cookies => context.l10n.cookiesTitle,
      InfoPage.stores => context.l10n.storesTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title(context))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: CenteredBox(
          maxWidth: 760,
          child: switch (page) {
            InfoPage.about => _LegalText(context.l10n.aboutBody),
            InfoPage.faq => const _Faq(),
            InfoPage.contact => const _Contact(),
            InfoPage.terms => _LegalText(context.l10n.termsBody),
            InfoPage.mentions => _LegalText(context.l10n.mentionsBody),
            InfoPage.privacy => const _Privacy(),
            InfoPage.cookies => const CookieSettings(),
            InfoPage.stores => const _Stores(),
          },
        ),
      ),
    );
  }
}

class _LegalText extends StatelessWidget {
  const _LegalText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: AppColors.cardBorder,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: const TextStyle(height: 1.6, color: AppColors.textDark),
      ),
    );
  }
}

class _Faq extends StatelessWidget {
  const _Faq();

  @override
  Widget build(BuildContext context) {
    final config = context.watch<MarketProvider>().config;
    final items = [
      (context.l10n.faqQ1, context.l10n.faqA1),
      (
        context.l10n.faqQ2,
        context.l10n.faqA2(
          config.money(config.market.freeDeliveryThreshold),
        ),
      ),
      (context.l10n.faqQ3, context.l10n.faqA3),
      (context.l10n.faqQ4, context.l10n.faqA4),
      (context.l10n.faqQ5, context.l10n.faqA5),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.faqSubtitle,
          style: const TextStyle(color: AppColors.textLight),
        ),
        const SizedBox(height: 14),
        ...items.map(
          (item) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text(
                item.$1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    item.$2,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Contact extends StatefulWidget {
  const _Contact();

  @override
  State<_Contact> createState() => _ContactState();
}

class _ContactState extends State<_Contact> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _open(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: AppColors.cardBorder,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.support_agent_outlined, color: AppColors.violet),
              const SizedBox(width: 12),
              Expanded(child: Text(context.l10n.contactIntro)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _open(Uri.parse('mailto:contact@parabloom.fr')),
                icon: const Icon(Icons.mail_outline),
                label: Text(
                  context.l10n.contactEmailUs('contact@parabloom.fr'),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _open(Uri.parse('tel:+33184600000')),
                icon: const Icon(Icons.call_outlined),
                label: Text(
                  context.l10n.contactCallUs('+33 1 84 60 00 00'),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_sent)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: AppColors.violet),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.contactSent,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )
        else
          Form(
            key: _formKey,
            child: Column(
              children: [
                AppField(controller: _name, label: context.l10n.contactName),
                AppField(
                  controller: _email,
                  label: context.l10n.contactEmail,
                  keyboard: TextInputType.emailAddress,
                ),
                AppField(
                  controller: _message,
                  label: context.l10n.contactMessage,
                  maxLines: 5,
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) {
                        return;
                      }
                      setState(() => _sent = true);
                    },
                    child: Text(context.l10n.contactSend),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Privacy extends StatelessWidget {
  const _Privacy();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LegalText(context.l10n.privacyBody),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.cookiesTitle,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.cookiesBody,
                style: const TextStyle(color: AppColors.textLight, height: 1.5),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InfoScreen(page: InfoPage.cookies),
                  ),
                ),
                child: Text(context.l10n.cookieManage),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stores extends StatefulWidget {
  const _Stores();

  @override
  State<_Stores> createState() => _StoresState();
}

class _StoresState extends State<_Stores> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PickupProvider>();
      if (!provider.loaded) {
        provider.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pickup = context.watch<PickupProvider>();
    if (pickup.loading && pickup.points.isEmpty) {
      return LoadingState(label: context.l10n.loading);
    }
    if (pickup.points.isEmpty) {
      return EmptyState(
        icon: Icons.storefront_outlined,
        title: context.l10n.storesTitle,
        subtitle: pickup.error,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.storesSubtitle,
          style: const TextStyle(color: AppColors.textLight),
        ),
        const SizedBox(height: 12),
        ...pickup.points.map(
          (point) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.storefront_outlined, color: AppColors.violet),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        point.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        point.fullAddress,
                        style: const TextStyle(color: AppColors.textLight),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.pickupHoursLabel(point.hours),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Persistent cookie choice screen, also reachable from the banner.
class CookieSettings extends StatefulWidget {
  const CookieSettings({super.key});

  @override
  State<CookieSettings> createState() => _CookieSettingsState();
}

class _CookieSettingsState extends State<CookieSettings> {
  bool _analytics = false;
  bool _marketing = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stored = await readConsent();
    if (!mounted) {
      return;
    }
    setState(() {
      _analytics = stored?.analytics ?? false;
      _marketing = stored?.marketing ?? false;
      _loaded = true;
    });
  }

  Future<void> _save({required bool analytics, required bool marketing}) async {
    await saveConsent(analytics: analytics, marketing: marketing);
    if (!mounted) {
      return;
    }
    setState(() {
      _analytics = analytics;
      _marketing = marketing;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.cookieConsentSaved)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return LoadingState(label: context.l10n.loading);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.cookiesBody,
          style: const TextStyle(height: 1.5, color: AppColors.textLight),
        ),
        const SizedBox(height: 16),
        _CookieSwitch(
          title: context.l10n.cookieEssential,
          subtitle: context.l10n.cookieEssentialBody,
          value: true,
          onChanged: null,
        ),
        _CookieSwitch(
          title: context.l10n.cookieAnalytics,
          subtitle: context.l10n.cookieAnalyticsBody,
          value: _analytics,
          onChanged: (value) => setState(() => _analytics = value),
        ),
        _CookieSwitch(
          title: context.l10n.cookieMarketing,
          subtitle: context.l10n.cookieMarketingBody,
          value: _marketing,
          onChanged: (value) => setState(() => _marketing = value),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _save(analytics: false, marketing: false),
                child: Text(context.l10n.rejectOptional),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _save(analytics: _analytics, marketing: _marketing),
                child: Text(context.l10n.savePreferences),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CookieSwitch extends StatelessWidget {
  const _CookieSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
      ),
    );
  }
}

/// Bottom banner shown until the visitor makes a cookie choice.
class CookieBanner extends StatelessWidget {
  const CookieBanner({super.key, required this.onDecided});

  final VoidCallback onDecided;

  Future<void> _choose(
    BuildContext context, {
    required bool analytics,
    required bool marketing,
  }) async {
    await saveConsent(analytics: analytics, marketing: marketing);
    onDecided();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Material(
          color: AppColors.darkPurple,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.cookie_outlined, color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.cookiesTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.cookieBannerBody,
                  style: const TextStyle(color: AppColors.onDarkSubtle, height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const InfoScreen(page: InfoPage.cookies),
                          ),
                        ).then((_) => onDecided()),
                        child: Text(
                          context.l10n.cookieManage,
                          style: const TextStyle(color: AppColors.onDarkSubtle),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                        ),
                        onPressed: () =>
                            _choose(context, analytics: false, marketing: false),
                        child: Text(context.l10n.rejectOptional),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.darkPurple,
                        ),
                        onPressed: () =>
                            _choose(context, analytics: true, marketing: true),
                        child: Text(context.l10n.cookieAccept),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
