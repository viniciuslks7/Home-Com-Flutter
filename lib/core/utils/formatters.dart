import 'package:intl/intl.dart';

/// Formatação de moeda em Real (R$), centralizada para todo o app.
class Money {
  Money._();

  static final NumberFormat _brl = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: r'R$',
    decimalDigits: 2,
  );

  static String format(double value) => _brl.format(value);
}

/// Formatação de datas usada nos pedidos.
class AppDate {
  AppDate._();

  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _dayMonth = DateFormat('dd/MM');

  static String dateTime(DateTime value) => _dateTime.format(value);
  static String dayMonth(DateTime value) => _dayMonth.format(value);
}
