import 'package:k_trade/features/market/data/datasources/mock_market_feed_datasource.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/domain/entities/tick_rate_preset.dart';
import 'package:k_trade/features/market/domain/repositories/market_repository.dart';

/// Repository wrapping [MockMarketFeedDataSource] as the app-wide price source.
class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl({required MockMarketFeedDataSource dataSource})
      : _dataSource = dataSource;

  final MockMarketFeedDataSource _dataSource;

  @override
  Map<String, StockQuote> get currentQuotes => _dataSource.currentQuotes;

  @override
  Stream<StockQuote> get quoteUpdates => _dataSource.quoteUpdates;

  @override
  TickRatePreset get currentPreset => _dataSource.currentPreset;

  @override
  void startFeed({TickRatePreset? preset}) => _dataSource.start(preset: preset);

  @override
  void setTickRate(TickRatePreset preset) => _dataSource.setTickRate(preset);

  @override
  void dispose() => _dataSource.dispose();
}
