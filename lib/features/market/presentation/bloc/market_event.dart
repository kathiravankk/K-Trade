import 'package:equatable/equatable.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/domain/entities/tick_rate_preset.dart';

sealed class MarketEvent extends Equatable {
  const MarketEvent();

  @override
  List<Object?> get props => [];
}

final class MarketFeedStarted extends MarketEvent {
  const MarketFeedStarted();
}

final class MarketTickRateChanged extends MarketEvent {
  const MarketTickRateChanged(this.preset);

  final TickRatePreset preset;

  @override
  List<Object?> get props => [preset];
}

final class MarketQuoteReceived extends MarketEvent {
  const MarketQuoteReceived(this.quote);

  final StockQuote quote;

  @override
  List<Object?> get props => [quote];
}
