import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    await initializeDateFormatting('es', null);
    _initialized = true;
  }

  static String formatLong(DateTime date) {
    return DateFormat("d 'de' MMMM, yyyy", 'es').format(date);
  }

  static String formatShort(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'es').format(date);
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy', 'es').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat("d 'de' MMMM, yyyy · HH:mm", 'es').format(date);
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Hoy';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    }
    return formatShort(date);
  }
}
