import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Formatting helpers for currency, dates, and delivery times.
class Formatters {
  Formatters._();

  static String currency(double amount) {
    if (amount == amount.roundToDouble()) {
      return '${AppConstants.currencySymbol}${amount.toInt()}';
    }
    return '${AppConstants.currencySymbol}${amount.toStringAsFixed(2)}';
  }

  static String dateTime(DateTime dt) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
  }

  static String shortDate(DateTime dt) {
    return DateFormat('dd MMM, hh:mm a').format(dt);
  }

  static String etaRange(int mins) {
    final low = (mins - 5).clamp(10, 90);
    return '$low-$mins mins';
  }
}
