import 'package:intl/intl.dart';

class CurrencyUtil {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String format(double amount) => _formatter.format(amount);
}
