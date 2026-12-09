import 'package:decimal/decimal.dart';

/// Exact decimal arithmetic helpers to avoid floating-point drift in money math.
abstract final class DecimalMath {
  static final Decimal hundred = Decimal.fromInt(100);

  /// Rounds a [Decimal] to 2 decimal places (paise precision).
  static Decimal round2(Decimal value) => value.round(scale: 2);

  /// Rounds a [Decimal] to 4 decimal places (for intermediate average cost).
  static Decimal round4(Decimal value) => value.round(scale: 4);

  /// Divides [numerator] by [denominator] safely, returning [Decimal.zero] if
  /// [denominator] is zero.
  static Decimal safeDivide(
    Decimal numerator,
    Decimal denominator, {
    int scale = 4,
  }) {
    if (denominator == Decimal.zero) return Decimal.zero;
    return (numerator / denominator).toDecimal(
      scaleOnInfinitePrecision: scale,
    );
  }

  /// Calculates percentage change: ((current - base) / base) * 100.
  static Decimal percentChange(Decimal current, Decimal base) {
    if (base == Decimal.zero) return Decimal.zero;
    final diff = current - base;
    final ratio = safeDivide(diff, base, scale: 6);
    return round2(ratio * hundred);
  }

  /// Calculates weighted average cost after adding [buyQty] at [buyPrice].
  static Decimal weightedAverageCost({
    required int existingQty,
    required Decimal existingAvgCost,
    required int buyQty,
    required Decimal buyPrice,
  }) {
    final totalQty = existingQty + buyQty;
    if (totalQty <= 0) return Decimal.zero;
    final existingCost = existingAvgCost * Decimal.fromInt(existingQty);
    final newCost = buyPrice * Decimal.fromInt(buyQty);
    return round2(safeDivide(existingCost + newCost, Decimal.fromInt(totalQty)));
  }
}
