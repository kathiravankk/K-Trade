import 'package:k_trade/features/watchlist/domain/entities/watchlist.dart';

/// Persistence contract for user-managed watchlists.
abstract interface class WatchlistRepository {
  Future<List<Watchlist>> loadWatchlists();
  Future<void> saveWatchlists(List<Watchlist> watchlists);
}
