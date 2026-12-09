import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/features/watchlist/domain/entities/watchlist.dart';
import 'package:k_trade/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc({required WatchlistRepository watchlistRepository})
      : _repository = watchlistRepository,
        super(const WatchlistState()) {
    on<WatchlistsLoaded>(_onLoaded);
    on<WatchlistSelected>(_onSelected);
    on<WatchlistCreated>(_onCreated);
    on<WatchlistRenamed>(_onRenamed);
    on<WatchlistDeleted>(_onDeleted);
    on<WatchlistStockAdded>(_onStockAdded);
    on<WatchlistStockRemoved>(_onStockRemoved);
    on<WatchlistStockReordered>(_onStockReordered);
  }

  final WatchlistRepository _repository;

  Future<void> _onLoaded(
    WatchlistsLoaded event,
    Emitter<WatchlistState> emit,
  ) async {
    final watchlists = await _repository.loadWatchlists();
    emit(
      state.copyWith(
        watchlists: watchlists,
        selectedWatchlistId: watchlists.isNotEmpty ? watchlists.first.id : null,
        isLoading: false,
      ),
    );
  }

  void _onSelected(
    WatchlistSelected event,
    Emitter<WatchlistState> emit,
  ) {
    emit(state.copyWith(selectedWatchlistId: event.watchlistId));
  }

  Future<void> _onCreated(
    WatchlistCreated event,
    Emitter<WatchlistState> emit,
  ) async {
    final trimmed = event.name.trim();
    if (trimmed.isEmpty) return;

    final created = Watchlist(
      id: 'wl_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      symbols: const <String>[],
    );
    final updated = List<Watchlist>.unmodifiable([...state.watchlists, created]);
    await _repository.saveWatchlists(updated);
    emit(
      state.copyWith(
        watchlists: updated,
        selectedWatchlistId: created.id,
      ),
    );
  }

  Future<void> _onRenamed(
    WatchlistRenamed event,
    Emitter<WatchlistState> emit,
  ) async {
    final trimmed = event.newName.trim();
    if (trimmed.isEmpty) return;

    final updated = state.watchlists
        .map(
          (w) => w.id == event.watchlistId ? w.copyWith(name: trimmed) : w,
        )
        .toList(growable: false);
    await _repository.saveWatchlists(updated);
    emit(state.copyWith(watchlists: updated));
  }

  Future<void> _onDeleted(
    WatchlistDeleted event,
    Emitter<WatchlistState> emit,
  ) async {
    final updated = state.watchlists
        .where((w) => w.id != event.watchlistId)
        .toList(growable: false);
    await _repository.saveWatchlists(updated);

    final nextSelected = updated.isEmpty
        ? null
        : (state.selectedWatchlistId == event.watchlistId
            ? updated.first.id
            : state.selectedWatchlistId);

    emit(
      state.copyWith(
        watchlists: updated,
        selectedWatchlistId: nextSelected,
        clearSelection: updated.isEmpty,
      ),
    );
  }

  Future<void> _onStockAdded(
    WatchlistStockAdded event,
    Emitter<WatchlistState> emit,
  ) async {
    final updated = state.watchlists.map((w) {
      if (w.id != event.watchlistId) return w;
      if (w.symbols.contains(event.symbol)) return w;
      return w.copyWith(symbols: [...w.symbols, event.symbol]);
    }).toList(growable: false);

    await _repository.saveWatchlists(updated);
    emit(state.copyWith(watchlists: updated));
  }

  Future<void> _onStockRemoved(
    WatchlistStockRemoved event,
    Emitter<WatchlistState> emit,
  ) async {
    final updated = state.watchlists.map((w) {
      if (w.id != event.watchlistId) return w;
      return w.copyWith(
        symbols: w.symbols.where((s) => s != event.symbol).toList(),
      );
    }).toList(growable: false);

    await _repository.saveWatchlists(updated);
    emit(state.copyWith(watchlists: updated));
  }

  Future<void> _onStockReordered(
    WatchlistStockReordered event,
    Emitter<WatchlistState> emit,
  ) async {
    final updated = state.watchlists.map((w) {
      if (w.id != event.watchlistId) return w;
      final list = List<String>.of(w.symbols);
      var newIdx = event.newIndex;
      if (newIdx > event.oldIndex) {
        newIdx -= 1;
      }
      if (event.oldIndex < 0 ||
          event.oldIndex >= list.length ||
          newIdx < 0 ||
          newIdx >= list.length) {
        return w;
      }
      final moved = list.removeAt(event.oldIndex);
      list.insert(newIdx, moved);
      return w.copyWith(symbols: list);
    }).toList(growable: false);

    await _repository.saveWatchlists(updated);
    emit(state.copyWith(watchlists: updated));
  }
}
