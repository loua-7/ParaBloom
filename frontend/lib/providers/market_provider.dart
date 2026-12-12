import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../core/market/market_config.dart';

/// Holds the active market and language.
///
/// The initial market comes from the single `MARKET` configuration value
/// (default `FR`). The language can be switched independently from Settings,
/// while changing the market resets the language to that market's default.
class MarketProvider extends ChangeNotifier {
  MarketProvider({Market? market})
      : _market = market ?? MarketFromCode.parse(AppConfig.market),
        _locale = (market ?? MarketFromCode.parse(AppConfig.market)).locale;

  Market _market;
  Locale _locale;

  Market get market => _market;
  Locale get locale => _locale;
  MarketConfig get config => MarketConfig(_market);
  String get languageCode => _locale.languageCode;

  void setMarket(Market market) {
    if (_market == market) {
      return;
    }
    _market = market;
    _locale = market.locale;
    notifyListeners();
  }

  void setLanguage(String languageCode) {
    if (_locale.languageCode == languageCode || languageCode.isEmpty) {
      return;
    }
    final countryCode = switch (languageCode) {
      'fr' => _market == Market.tn ? 'TN' : 'FR',
      'en' => 'GB',
      'ar' => 'TN',
      _ => _market.locale.countryCode,
    };
    _locale = Locale(languageCode, countryCode);
    notifyListeners();
  }
}
