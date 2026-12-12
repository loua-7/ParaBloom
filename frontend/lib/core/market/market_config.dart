import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// The three sales markets supported by the demo application.
///
/// The catalogue is stored VAT-inclusive in euros. A market only changes how
/// those amounts are converted and displayed; it never changes what the
/// backend charges.
enum Market { fr, uk, tn }

extension MarketX on Market {
  String get code => switch (this) {
        Market.fr => 'FR',
        Market.uk => 'UK',
        Market.tn => 'TN',
      };

  String get languageCode => switch (this) {
        Market.fr => 'fr',
        Market.uk => 'en',
        Market.tn => 'fr',
      };

  Locale get locale => switch (this) {
        Market.fr => const Locale('fr', 'FR'),
        Market.uk => const Locale('en', 'GB'),
        Market.tn => const Locale('fr', 'TN'),
      };

  String get currencyCode => switch (this) {
        Market.fr => 'EUR',
        Market.uk => 'GBP',
        Market.tn => 'TND',
      };

  String get currencySymbol => switch (this) {
        Market.fr => '€',
        Market.uk => '£',
        Market.tn => 'DT',
      };

  /// Fixed demo conversion rate from the euro catalogue.
  double get rateFromEur => switch (this) {
        Market.fr => 1,
        Market.uk => 0.86,
        Market.tn => 3.35,
      };

  int get decimalDigits => switch (this) {
        Market.fr => 2,
        Market.uk => 2,
        Market.tn => 3,
      };

  double get vatRate => 20;

  /// Free delivery threshold expressed in the market currency.
  double get freeDeliveryThreshold => switch (this) {
        Market.fr => 50,
        Market.uk => 30,
        Market.tn => 150,
      };

  /// Free delivery threshold in catalogue euros, used by the cart rules.
  double get freeDeliveryThresholdEur => freeDeliveryThreshold / rateFromEur;

  String get addressExample => switch (this) {
        Market.uk => 'SW1A 1AA',
        Market.tn => '1002',
        Market.fr => '75014',
      };
}

extension MarketFromCode on Market {
  static Market parse(String? value) {
    switch (value?.trim().toUpperCase()) {
      case 'UK':
        return Market.uk;
      case 'TN':
        return Market.tn;
      default:
        return Market.fr;
    }
  }
}

/// Formatting rules shared by every widget. The market is read from a single
/// configuration value (`MARKET`) and can be changed at runtime in Settings.
class MarketConfig {
  MarketConfig(this.market);

  Market market;

  Locale get locale => market.locale;
  String get languageCode => market.languageCode;
  int get decimalDigits => market.decimalDigits;

  double convert(num eurAmount) => eurAmount * market.rateFromEur;

  String money(num eurAmount, {bool withCode = false}) {
    final value = convert(eurAmount);
    final digits = '0' * decimalDigits;
    final suffix = withCode
        ? '${market.currencySymbol} ${market.currencyCode}'
        : market.currencySymbol;
    // UK places the symbol before the amount, FR/TN follow the French
    // convention with the currency after the number.
    final pattern = market == Market.uk
        ? '${market.currencySymbol}#,##0.$digits${withCode ? ' ${market.currencyCode}' : ''}'
        : '#,##0.$digits $suffix';
    return NumberFormat(pattern, locale.toLanguageTag()).format(value);
  }

  String number(num value, {int? digits}) {
    final formatter = NumberFormat.decimalPatternDigits(
      locale: locale.toLanguageTag(),
      decimalDigits: digits ?? 0,
    );
    return formatter.format(value);
  }

  String date(DateTime value) {
    return DateFormat.yMMMMd(locale.toLanguageTag()).format(value.toLocal());
  }

  String shortDate(DateTime value) {
    return DateFormat.yMd(locale.toLanguageTag()).format(value.toLocal());
  }

  String dateTime(DateTime value) {
    final local = value.toLocal();
    return '${shortDate(local)} · ${DateFormat.Hm(locale.toLanguageTag()).format(local)}';
  }

  /// VAT contained in a VAT-inclusive amount, expressed in market currency.
  String vatAmount(num eurTotal, {double? rate}) {
    final safeRate = rate ?? market.vatRate;
    final vat = eurTotal * safeRate / (100 + safeRate);
    return money(vat);
  }
}
