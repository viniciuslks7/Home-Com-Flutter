import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_boer/core/utils/formatters.dart';

void main() {
  test('Money formata valores em reais', () {
    expect(Money.format(1234.5), contains('1.234,50'));
    expect(Money.format(0), contains('0,00'));
  });

  test('AppDate formata dia/mes', () {
    expect(AppDate.dayMonth(DateTime(2026, 5, 29)), '29/05');
  });
}
