import 'package:intl/intl.dart';

class AppFormatters {
  static String currency(double value) {
    return NumberFormat.currency(symbol: r'$').format(value);
  }

  static String compactDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }
}
