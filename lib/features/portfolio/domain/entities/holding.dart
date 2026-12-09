import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';
import 'package:k_trade/core/utils/decimal_math.dart';

/// Represents a user's open equity position in a single stock.
class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averageCost,
  });

  final String symbol;
  final int quantity;
  final Decimal averageCost;

  Decimal get investedValue =>
      DecimalMath.round2(averageCost * Decimal.fromInt(quantity));

  Decimal currentValue(Decimal ltp) =>
      DecimalMath.round2(ltp * Decimal.fromInt(quantity));

  Decimal pnl(Decimal ltp) =>
      DecimalMath.round2(currentValue(ltp) - investedValue);

  Decimal pnlPercent(Decimal ltp) =>
      DecimalMath.percentChange(currentValue(ltp), investedValue);

  Holding copyWith({
    int? quantity,
    Decimal? averageCost,
  }) {
    return Holding(
      symbol: symbol,
      quantity: quantity ?? this.quantity,
      averageCost: averageCost ?? this.averageCost,
    );
  }

  @override
  List<Object?> get props => [symbol, quantity, averageCost];
}
