import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'RD\$',
  );

  static String format(double amount) => _currencyFormat.format(amount);

  static String formatNullable(double? amount) {
    if (amount == null) return '—';
    return format(amount);
  }

  static double? parse(String value) {
    final cleaned = value
        .replaceAll('RD\$', '')
        .replaceAll('\$', '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();
    return double.tryParse(cleaned);
  }
}
