import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/widgets/empty_state_card.dart';
import 'package:k_trade/features/portfolio/presentation/screens/order_ticket_sheet.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:k_trade/features/watchlist/presentation/widgets/stock_picker_sheet.dart';
import 'package:k_trade/features/watchlist/presentation/widgets/watchlist_manage_dialog.dart';
import 'package:k_trade/features/watchlist/presentation/widgets/watchlist_selector_bar.dart';
import 'package:k_trade/features/watchlist/presentation/widgets/watchlist_stock_row.dart';

/// Multi-watchlist screen supporting create, rename, delete, reorder, and remove.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  Future<void> _createWatchlist(BuildContext context) async {
    final name = await WatchlistNameDialog.show(
      context,
      title: 'Create Watchlist',
      confirmLabel: 'Create',
    );
    if (name != null && context.mounted) {
      context.read<WatchlistBloc>().add(WatchlistCreated(name));
    }
  }

  Future<void> _renameWatchlist(
    BuildContext context,
    String watchlistId,
    String currentName,
  ) async {
    final newName = await WatchlistNameDialog.show(
      context,
      title: 'Rename Watchlist',
      confirmLabel: 'Save',
      initialValue: currentName,
    );
    if (newName != null && context.mounted) {
      context.read<WatchlistBloc>().add(
            WatchlistRenamed(watchlistId: watchlistId, newName: newName),
          );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String watchlistId,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Watchlist'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<WatchlistBloc>().add(WatchlistDeleted(watchlistId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final active = state.activeWatchlist;

        return Column(
          children: [
            WatchlistSelectorBar(
              watchlists: state.watchlists,
              activeWatchlist: active,
              onSelect: (id) =>
                  context.read<WatchlistBloc>().add(WatchlistSelected(id)),
              onCreate: () => _createWatchlist(context),
              onRename: (wl) => _renameWatchlist(context, wl.id, wl.name),
              onDelete: (wl) => _confirmDelete(context, wl.id, wl.name),
              onAddStocks: (wl) =>
                  StockPickerSheet.show(context, watchlistId: wl.id),
            ),
            Expanded(
              child: active == null
                  ? EmptyStateCard(
                      icon: Icons.bookmark_border_rounded,
                      title: 'No Watchlists Yet',
                      message:
                          'Create a watchlist to track live prices for your favorite NSE stocks.',
                      actionLabel: 'Create Watchlist',
                      onAction: () => _createWatchlist(context),
                    )
                  : active.symbols.isEmpty
                      ? EmptyStateCard(
                          icon: Icons.add_chart_rounded,
                          title: '${active.name} is Empty',
                          message:
                              'Add stocks from the 10 available NSE symbols to start tracking live ticks.',
                          actionLabel: 'Add Stocks',
                          onAction: () => StockPickerSheet.show(
                            context,
                            watchlistId: active.id,
                          ),
                        )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          buildDefaultDragHandles: false,
                          itemCount: active.symbols.length,
                          onReorder: (oldIndex, newIndex) {
                            context.read<WatchlistBloc>().add(
                                  WatchlistStockReordered(
                                    watchlistId: active.id,
                                    oldIndex: oldIndex,
                                    newIndex: newIndex,
                                  ),
                                );
                          },
                          itemBuilder: (context, index) {
                            final symbol = active.symbols[index];
                            return WatchlistStockRow(
                              key: ValueKey('${active.id}_$symbol'),
                              symbol: symbol,
                              index: index,
                              onTap: () => OrderTicketSheet.show(
                                context,
                                symbol: symbol,
                              ),
                              onRemove: () => context.read<WatchlistBloc>().add(
                                    WatchlistStockRemoved(
                                      watchlistId: active.id,
                                      symbol: symbol,
                                    ),
                                  ),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }
}
