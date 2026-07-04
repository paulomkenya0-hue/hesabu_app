import 'package:intl/intl.dart';

class AppFormatter {
  static final _tzs = NumberFormat.currency(
    locale: 'sw_TZ',
    symbol: 'TZS ',
    decimalDigits: 0,
  );
  static final _date = DateFormat('dd MMM yyyy');
  static final _dateShort = DateFormat('dd/MM/yyyy');

  static String currency(double amount) => _tzs.format(amount);
  static String date(DateTime date) => _date.format(date);
  static String dateShort(DateTime date) => _dateShort.format(date);
  static String invoiceNumber(int number) =>
      'INV-${DateTime.now().year}-${number.toString().padLeft(3, '0')}';
}
