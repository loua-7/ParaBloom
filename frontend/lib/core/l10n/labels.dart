import '../../l10n/app_localizations.dart';

/// Small, language-aware helpers for backend enum values.
String orderStatusLabel(AppLocalizations l10n, String status) {
  switch (status) {
    case 'RECEIVED':
      return l10n.statusReceived;
    case 'PREPARING':
      return l10n.statusPreparing;
    case 'IN_DELIVERY':
      return l10n.statusInDelivery;
    case 'DELIVERED':
      return l10n.statusDelivered;
    case 'CANCELLED':
      return l10n.statusCancelled;
    default:
      return status;
  }
}

String paymentMethodLabel(AppLocalizations l10n, String method) {
  switch (method) {
    case 'CARD':
      return l10n.cardPayment;
    case 'WALLET':
      return l10n.walletPayment;
    case 'COD':
      return l10n.codPayment;
    default:
      return method;
  }
}

bool isValidEmail(String value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());

int gridColumns(double width) {
  if (width >= 1200) return 5;
  if (width >= 900) return 4;
  if (width >= 620) return 3;
  return 2;
}
