import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/l10n/l10n.dart';
import 'core/l10n/runtime_l10n.dart';
import 'core/prefs/app_prefs.dart';
import 'core/prefs/consent.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/main_shell.dart';
import 'features/info/info_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/splash/splash_screen.dart';
import 'l10n/app_localizations.dart';
import 'providers/address_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalogue_provider.dart';
import 'providers/history_provider.dart';
import 'providers/home_provider.dart';
import 'providers/loyalty_provider.dart';
import 'providers/market_provider.dart';
import 'providers/nav_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/pickup_provider.dart';
import 'providers/promo_provider.dart';
import 'providers/wishlist_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  runApp(const ParaBloomApp());
}

class ParaBloomApp extends StatefulWidget {
  const ParaBloomApp({super.key});

  @override
  State<ParaBloomApp> createState() => _ParaBloomAppState();
}

class _ParaBloomAppState extends State<ParaBloomApp> {
  final ApiClient _api = ApiClient();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: _api),
        ChangeNotifierProvider(create: (_) => MarketProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(_api)),
        ChangeNotifierProvider(create: (_) => CatalogueProvider(_api)),
        ChangeNotifierProvider(create: (_) => HomeProvider(_api)),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => PromoProvider(_api)),
        ChangeNotifierProvider(create: (_) => WishlistProvider(_api)),
        ChangeNotifierProvider(create: (_) => OrdersProvider(_api)),
        ChangeNotifierProvider(create: (_) => AddressProvider(_api)),
        ChangeNotifierProvider(create: (_) => NotificationsProvider(_api)),
        ChangeNotifierProvider(create: (_) => LoyaltyProvider(_api)),
        ChangeNotifierProvider(create: (_) => PickupProvider(_api)),
        ChangeNotifierProvider(create: (_) => NavProvider()),
      ],
      child: Consumer<MarketProvider>(
        builder: (context, market, _) {
          // Provider-level strings (network errors, promo validation) are
          // resolved through RuntimeL10n, so keep it in sync with the market.
          RuntimeL10n.locale = market.locale;
          return MaterialApp(
            onGenerateTitle: (context) => context.l10n.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: market.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) {
              // Respect the system text size while keeping layouts usable on
              // small phones; the app supports scaling from 90 % to 140 %.
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: media.textScaler.clamp(
                    minScaleFactor: 0.9,
                    maxScaleFactor: 1.4,
                  ),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const AppRoot(),
          );
        },
      ),
    );
  }
}

/// Boots the session, then shows onboarding once, the main shell, and the
/// cookie banner until the visitor makes a choice.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _prefsChecked = false;
  bool _showOnboarding = false;
  bool _showCookieBanner = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final seen = await AppPrefs.readBool(AppPrefs.onboardingSeenKey);
      final consent = await readConsent();
      if (!mounted) {
        return;
      }
      setState(() {
        _showOnboarding = !seen;
        _showCookieBanner = consent == null;
        _prefsChecked = true;
      });
      if (mounted) {
        context.read<AuthProvider>().bootstrap();
      }
    });
  }

  Future<void> _finishOnboarding() async {
    await AppPrefs.writeBool(AppPrefs.onboardingSeenKey, true);
    if (mounted) {
      setState(() => _showOnboarding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initializing = context.watch<AuthProvider>().initializing;
    if (!_prefsChecked || initializing) {
      return const SplashScreen();
    }
    if (_showOnboarding) {
      return OnboardingScreen(onDone: _finishOnboarding);
    }
    return Stack(
      children: [
        const MainShell(),
        if (_showCookieBanner)
          Align(
            alignment: Alignment.bottomCenter,
            child: CookieBanner(
              onDecided: () => setState(() => _showCookieBanner = false),
            ),
          ),
      ],
    );
  }
}
