import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';
import 'package:k_trade/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_side.dart';

sealed class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

final class PortfolioLoaded extends PortfolioEvent {
  const PortfolioLoaded();
}

final class PortfolioOrderSubmitted extends PortfolioEvent {
  const PortfolioOrderSubmitted({
    required this.symbol,
    required this.side,
    required this.quantity,
    this.executionPriceOverride,
  });

  final String symbol;
  final OrderSide side;
  final int quantity;

  /// Optional price override used in deterministic tests; production reads
  /// live LTP from [MarketRepository] at submission time.
  final Decimal? executionPriceOverride;

  @override
  List<Object?> get props => [symbol, side, quantity, executionPriceOverride];
}

final class PortfolioHoldingsSortChanged extends PortfolioEvent {
  const PortfolioHoldingsSortChanged(this.sortOption);

  final HoldingsSortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}

final class PortfolioOrderFeedbackCleared extends PortfolioEvent {
  const PortfolioOrderFeedbackCleared();
}

final class PortfolioResetRequested extends PortfolioEvent {
  const PortfolioResetRequested();
}
