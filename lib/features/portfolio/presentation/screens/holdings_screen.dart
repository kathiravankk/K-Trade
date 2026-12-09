import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/utils/decimal_math.dart';
import 'package:k_trade/core/widgets/empty_state_card.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/presentation/bloc/market_bloc.dart';
import 'package:k_trade/features/market/presentation/bloc/market_state.dart';
import 'package:k_trade/features/portfolio/domain/entities/holding.dart';
import 'package:k_trade/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:k_trade/features/portfolio/presentation/screens/order_ticket_sheet.dart';
import 'package:k_trade/features/portfolio/presentation/widgets/holding_row_card.dart';
import 'package:k_trade/features/portfolio/presentation/widgets/holdings_sort_bar.dart';
import 'package:k_trade/features/portfolio/presentation/widgets/portfolio_summary_card.dart';

/// Portfolio Holdings screen with live P&L, dynamic sorting, and aggregate summary.
class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({
    super.key,
    required this.onExploreMarkets,
  });

  final VoidCallback onExploreMarkets;

  List<Holding> _sortHoldings(
    Iterable<Holding> holdings,
    Map<String, StockQuote> quotes,
    HoldingsSortOption sortOption,
  ) {
    final list = holdings.toList();
    list.sort((a, b) {
      final ltpA = quotes[a.symbol]?.ltp ?? a.averageCost;
      final ltpB = quotes[b.symbol]?.ltp ?? b.averageCost;

      return switch (sortOption) {
        HoldingsSortOption.pnlDesc => b.pnl(ltpB).compareTo(a.pnl(ltpA)),
        HoldingsSortOption.valueDesc =>
          b.currentValue(ltpB).compareTo(a.currentValue(ltpA)),
        HoldingsSortOption.symbolAsc => a.symbol.compareTo(b.symbol),
      };
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PortfolioBloc, PortfolioState>(
      builder: (context, portfolio) {
        if (portfolio.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (portfolio.holdings.isEmpty) {
          return EmptyStateCard(
            icon: Icons.account_balance_wallet_outlined,
            title: 'No Holdings Yet',
            message:
                'Buy your first NSE stock from Markets or Watchlist to track live P&L here.',
            actionLabel: 'Explore Markets',
            onAction: onExploreMarkets,
          );
        }

        return BlocSelector<MarketBloc, MarketState, Map<String, StockQuote>>(
          selector: (marketState) => marketState.quotes,
          builder: (context, quotes) {
            var totalInvested = Decimal.zero;
            var currentValue = Decimal.zero;

            for (final holding in portfolio.holdings.values) {
              final ltp = quotes[holding.symbol]?.ltp ?? holding.averageCost;
              totalInvested += holding.investedValue;
              currentValue += holding.currentValue(ltp);
            }
            totalInvested = DecimalMath.round2(totalInvested);
            currentValue = DecimalMath.round2(currentValue);

            final sortedHoldings = _sortHoldings(
              portfolio.holdings.values,
              quotes,
              portfolio.sortOption,
            );

            return Column(
              children: [
                PortfolioSummaryCard(
                  totalInvested: totalInvested,
                  currentValue: currentValue,
                ),
                HoldingsSortBar(
                  selectedSort: portfolio.sortOption,
                  onSelected: (opt) => context
                      .read<PortfolioBloc>()
                      .add(PortfolioHoldingsSortChanged(opt)),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: sortedHoldings.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final holding = sortedHoldings[index];
                      final quote = quotes[holding.symbol];
                      if (quote == null) return const SizedBox.shrink();

                      return HoldingRowCard(
                        key: ValueKey('holding_${holding.symbol}'),
                        holding: holding,
                        quote: quote,
                        onTap: () => OrderTicketSheet.show(
                          context,
                          symbol: holding.symbol,
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
