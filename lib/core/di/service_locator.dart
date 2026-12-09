import 'package:k_trade/features/market/data/datasources/mock_market_feed_datasource.dart';
import 'package:k_trade/features/market/data/repositories/market_repository_impl.dart';
import 'package:k_trade/features/market/domain/repositories/market_repository.dart';
import 'package:k_trade/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:k_trade/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:k_trade/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:k_trade/features/watchlist/data/datasources/watchlist_local_datasource.dart';
import 'package:k_trade/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:k_trade/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight dependency container for repositories and data sources.
class ServiceLocator {
  ServiceLocator._({
    required this.marketRepository,
    required this.watchlistRepository,
    required this.portfolioRepository,
  });

  final MarketRepository marketRepository;
  final WatchlistRepository watchlistRepository;
  final PortfolioRepository portfolioRepository;

  static Future<ServiceLocator> init() async {
    final prefs = await SharedPreferences.getInstance();

    final marketDataSource = MockMarketFeedDataSource();
    final marketRepository = MarketRepositoryImpl(dataSource: marketDataSource);

    final watchlistDataSource = WatchlistLocalDataSource(prefs: prefs);
    final watchlistRepository =
        WatchlistRepositoryImpl(localDataSource: watchlistDataSource);

    final portfolioDataSource = PortfolioLocalDataSource(prefs: prefs);
    final portfolioRepository =
        PortfolioRepositoryImpl(localDataSource: portfolioDataSource);

    return ServiceLocator._(
      marketRepository: marketRepository,
      watchlistRepository: watchlistRepository,
      portfolioRepository: portfolioRepository,
    );
  }
}
