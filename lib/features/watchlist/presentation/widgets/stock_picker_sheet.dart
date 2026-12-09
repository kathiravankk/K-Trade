import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/constants/stock_universe.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/core/widgets/stock_avatar.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/presentation/bloc/market_bloc.dart';
import 'package:k_trade/features/market/presentation/bloc/market_state.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_state.dart';

/// Modal picker showing all 10 available stocks to add or remove from a watchlist.
class StockPickerSheet extends StatelessWidget {
  const StockPickerSheet({super.key, required this.watchlistId});

  final String watchlistId;

  static Future<void> show(
    BuildContext context, {
    required String watchlistId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<WatchlistBloc>()),
          BlocProvider.value(value: context.read<MarketBloc>()),
        ],
        child: StockPickerSheet(watchlistId: watchlistId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Add Stocks', style: AppTextStyles.headline),
                          SizedBox(height: 2),
                          Text(
                            'Select from the 10 available NSE stocks',
                            style: AppTextStyles.subtitle,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: BlocSelector<WatchlistBloc, WatchlistState, List<String>>(
                  selector: (state) {
                    for (final wl in state.watchlists) {
                      if (wl.id == watchlistId) return wl.symbols;
                    }
                    return const <String>[];
                  },
                  builder: (context, existingSymbols) {
                    return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: StockUniverse.stocks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final stock = StockUniverse.stocks[index];
                        final isAdded = existingSymbols.contains(stock.symbol);

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isAdded
                                  ? AppColors.primary.withValues(alpha: 0.5)
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              StockAvatar(symbol: stock.symbol, size: 36),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      stock.symbol,
                                      style: AppTextStyles.symbol,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      stock.companyName,
                                      style: AppTextStyles.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              BlocSelector<MarketBloc, MarketState, StockQuote?>(
                                selector: (s) => s.quotes[stock.symbol],
                                builder: (context, quote) {
                                  if (quote == null) {
                                    return const SizedBox.shrink();
                                  }
                                  return Text(
                                    CurrencyFormatter.formatInr(quote.ltp),
                                    style: AppTextStyles.numericSmall.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 10),
                              IconButton.filledTonal(
                                onPressed: () {
                                  final bloc = context.read<WatchlistBloc>();
                                  if (isAdded) {
                                    bloc.add(
                                      WatchlistStockRemoved(
                                        watchlistId: watchlistId,
                                        symbol: stock.symbol,
                                      ),
                                    );
                                  } else {
                                    bloc.add(
                                      WatchlistStockAdded(
                                        watchlistId: watchlistId,
                                        symbol: stock.symbol,
                                      ),
                                    );
                                  }
                                },
                                style: IconButton.styleFrom(
                                  backgroundColor: isAdded
                                      ? AppColors.gainSoft
                                      : AppColors.primarySoft,
                                  foregroundColor: isAdded
                                      ? AppColors.gain
                                      : AppColors.primary,
                                ),
                                icon: Icon(
                                  isAdded
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
