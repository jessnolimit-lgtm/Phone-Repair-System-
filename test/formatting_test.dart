import 'package:flutter_test/flutter_test.dart';
import 'package:repair_shop_system/utils/formatting.dart';

void main() {
  test('formats grouped Philippine peso amounts with two decimals', () {
    expect(formatCurrency(1000), '₱1,000.00');
    expect(formatCurrency(15000.5), '₱15,000.50');
    expect(formatNumber(1000000), '1,000,000');
  });
}
