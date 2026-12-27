import 'package:intl/intl.dart';

final _currency =
    NumberFormat.currency(locale: 'en_IE', symbol: '€', decimalDigits: 2);
final _orderDate = DateFormat('d MMM yyyy, HH:mm');

String formatPrice(double value) => _currency.format(value);

String formatOrderDate(DateTime value) => _orderDate.format(value);
