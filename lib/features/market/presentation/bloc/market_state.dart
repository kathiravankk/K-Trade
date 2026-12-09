import 'package:equatable/equatable.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/domain/entities/tick_rate_preset.dart';

class MarketState extends Equatable {
  const MarketState({
    required this.quotes,
    required this.tickRatePreset,
    this.totalTicks = 0,
    this.isStreaming = false,
  });

  final Map<String, StockQuote> quotes;
  final TickRatePreset tickRatePreset;
  final int totalTicks;
  final bool isStreaming;

  MarketState copyWith({
    Map<String, StockQuote>? quotes,
    TickRatePreset? tickRatePreset,
    int? totalTicks,
    bool? isStreaming,
  }) {
    return MarketState(
      quotes: quotes ?? this.quotes,
      tickRatePreset: tickRatePreset ?? this.tickRatePreset,
      totalTicks: totalTicks ?? this.totalTicks,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }

  @override
  List<Object?> get props => [quotes, tickRatePreset, totalTicks, isStreaming];
}
