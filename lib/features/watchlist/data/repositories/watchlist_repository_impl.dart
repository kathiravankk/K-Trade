import 'package:k_trade/features/watchlist/data/datasources/watchlist_local_datasource.dart';
import 'package:k_trade/features/watchlist/domain/entities/watchlist.dart';
import 'package:k_trade/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl({required WatchlistLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  final WatchlistLocalDataSource _localDataSource;

  @override
  Future<List<Watchlist>> loadWatchlists() => _localDataSource.loadWatchlists();

  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) =>
      _localDataSource.saveWatchlists(watchlists);
}
