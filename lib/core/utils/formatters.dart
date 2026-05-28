import 'package:intl/intl.dart';

class Formatters {
  static final DateFormat dayMonth = DateFormat('d MMM');
  static final DateFormat fullDateTime = DateFormat('d MMM yyyy • HH:mm');
  static final NumberFormat signedEnergy = NumberFormat('+0;-0');
  static final NumberFormat oneDecimal = NumberFormat('0.0');
}
