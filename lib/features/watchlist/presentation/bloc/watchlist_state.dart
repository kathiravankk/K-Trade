import 'package:equatable/equatable.dart';
import 'package:k_trade/features/watchlist/domain/entities/watchlist.dart';

class WatchlistState extends Equatable {
  const WatchlistState({
    this.watchlists = const <Watchlist>[],
    this.selectedWatchlistId,
    this.isLoading = true,
  });

  final List<Watchlist> watchlists;
  final String? selectedWatchlistId;
  final bool isLoading;

  Watchlist? get activeWatchlist {
    if (watchlists.isEmpty) return null;
    if (selectedWatchlistId == null) return watchlists.first;
    for (final wl in watchlists) {
      if (wl.id == selectedWatchlistId) return wl;
    }
    return watchlists.first;
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? selectedWatchlistId,
    bool clearSelection = false,
    bool? isLoading,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      selectedWatchlistId: clearSelection
          ? null
          : (selectedWatchlistId ?? this.selectedWatchlistId),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [watchlists, selectedWatchlistId, isLoading];
}
