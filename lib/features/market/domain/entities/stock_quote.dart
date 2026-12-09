import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';
import 'package:k_trade/core/utils/decimal_math.dart';
import 'package:k_trade/core/widgets/price_flash_badge.dart';

/// Immutable live quote snapshot for a single stock.
class StockQuote extends Equatable {
  const StockQuote({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.ltp,
    required this.previousClose,
    required this.previousLtp,
    required this.lastUpdated,
  });

  final String symbol;
  final String companyName;
  final String sector;
  final Decimal ltp;
  final Decimal previousClose;
  final Decimal previousLtp;
  final DateTime lastUpdated;

  /// Net price change from day's reference close.
  Decimal get change => DecimalMath.round2(ltp - previousClose);

  /// Percentage change from day's reference close.
  Decimal get changePercent => DecimalMath.percentChange(ltp, previousClose);

  /// Direction of the most recent tick for flash animation.
  TickDirection get lastTickDirection {
    if (ltp > previousLtp) return TickDirection.up;
    if (ltp < previousLtp) return TickDirection.down;
    return TickDirection.neutral;
  }

  bool get isDayPositive => ltp >= previousClose;

  StockQuote copyWith({
    Decimal? ltp,
    Decimal? previousLtp,
    DateTime? lastUpdated,
  }) {
    return StockQuote(
      symbol: symbol,
      companyName: companyName,
      sector: sector,
      ltp: ltp ?? this.ltp,
      previousClose: previousClose,
      previousLtp: previousLtp ?? this.previousLtp,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
        symbol,
        companyName,
        sector,
        ltp,
        previousClose,
        previousLtp,
        lastUpdated,
      ];
}
