import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/utils/money.dart';

void main() {
  test('formats paise correctly', () {
    expect(Money.formatPaise(123456), '₹1,234.56');
    expect(Money.formatPaise(-250), '-₹2.50');
  });
}
