import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_trade/core/utils/decimal_math.dart';

void main() {
  group('DecimalMath', () {
    test('avoids IEEE-754 floating-point drift', () {
      final a = Decimal.parse('0.1');
      final b = Decimal.parse('0.2');
      expect(a + b, Decimal.parse('0.3'));
    });

    test('computes weighted average cost accurately', () {
      final avg = DecimalMath.weightedAverageCost(
        existingQty: 10,
        existingAvgCost: Decimal.parse('100.00'),
        buyQty: 20,
        buyPrice: Decimal.parse('115.50'),
      );
      // (1000 + 2310) / 30 = 110.3333... -> 110.33
      expect(avg, Decimal.parse('110.33'));
    });

    test('computes percentage change and handles zero base safely', () {
      expect(
        DecimalMath.percentChange(
          Decimal.parse('110.00'),
          Decimal.parse('100.00'),
        ),
        Decimal.parse('10.00'),
      );
      expect(
        DecimalMath.percentChange(Decimal.parse('100.00'), Decimal.zero),
        Decimal.zero,
      );
    });
  });
}
