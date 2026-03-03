import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _rupeeFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String format(double amount) => _rupeeFormatter.format(amount);

  static String formatCompact(double amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return format(amount);
  }

  static String formatWithSign(double amount, bool isIncome) {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${format(amount.abs())}';
  }
}
