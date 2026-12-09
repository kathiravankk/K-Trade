import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_trade/features/watchlist/domain/entities/watchlist.dart';
import 'package:k_trade/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

void main() {
  late _MockWatchlistRepository repository;

  const initialWatchlist = Watchlist(
    id: 'wl_1',
    name: 'Core',
    symbols: ['RELIANCE', 'TCS', 'INFY'],
  );

  setUp(() {
    repository = _MockWatchlistRepository();
    when(() => repository.loadWatchlists())
        .thenAnswer((_) async => [initialWatchlist]);
    when(() => repository.saveWatchlists(any())).thenAnswer((_) async {});
  });

  group('WatchlistBloc', () {
    blocTest<WatchlistBloc, WatchlistState>(
      'loads watchlists and selects the first one',
      build: () => WatchlistBloc(watchlistRepository: repository),
      act: (bloc) => bloc.add(const WatchlistsLoaded()),
      expect: () => [
        const WatchlistState(
          watchlists: [initialWatchlist],
          selectedWatchlistId: 'wl_1',
          isLoading: false,
        ),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'reorders stocks correctly when moving down (newIndex > oldIndex)',
      build: () => WatchlistBloc(watchlistRepository: repository),
      seed: () => const WatchlistState(
        watchlists: [initialWatchlist],
        selectedWatchlistId: 'wl_1',
        isLoading: false,
      ),
      act: (bloc) => bloc.add(
        const WatchlistStockReordered(
          watchlistId: 'wl_1',
          oldIndex: 0,
          newIndex: 3,
        ),
      ),
      expect: () => [
        const WatchlistState(
          watchlists: [
            Watchlist(
              id: 'wl_1',
              name: 'Core',
              symbols: ['TCS', 'INFY', 'RELIANCE'],
            ),
          ],
          selectedWatchlistId: 'wl_1',
          isLoading: false,
        ),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'removes a stock and persists',
      build: () => WatchlistBloc(watchlistRepository: repository),
      seed: () => const WatchlistState(
        watchlists: [initialWatchlist],
        selectedWatchlistId: 'wl_1',
        isLoading: false,
      ),
      act: (bloc) => bloc.add(
        const WatchlistStockRemoved(
          watchlistId: 'wl_1',
          symbol: 'TCS',
        ),
      ),
      expect: () => [
        const WatchlistState(
          watchlists: [
            Watchlist(
              id: 'wl_1',
              name: 'Core',
              symbols: ['RELIANCE', 'INFY'],
            ),
          ],
          selectedWatchlistId: 'wl_1',
          isLoading: false,
        ),
      ],
      verify: (_) => verify(() => repository.saveWatchlists(any())).called(1),
    );
  });
}
