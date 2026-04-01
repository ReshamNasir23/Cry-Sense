import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter._();

  static String short(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }
}
