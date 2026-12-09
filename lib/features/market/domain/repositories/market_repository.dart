import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/domain/entities/tick_rate_preset.dart';

/// Single source of truth contract for live market quotes.
abstract interface class MarketRepository {
  /// Snapshot of all current quotes keyed by stock symbol.
  Map<String, StockQuote> get currentQuotes;

  /// Broadcast stream of individual quote updates as ticks arrive.
  Stream<StockQuote> get quoteUpdates;

  /// Active tick rate preset.
  TickRatePreset get currentPreset;

  /// Starts or restarts the feed at the configured rate.
  void startFeed({TickRatePreset? preset});

  /// Updates the feed tick rate without losing current prices.
  void setTickRate(TickRatePreset preset);

  /// Stops the feed and releases timer/stream resources.
  void dispose();
}
