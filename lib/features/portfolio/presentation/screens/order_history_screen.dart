import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/core/widgets/empty_state_card.dart';
import 'package:k_trade/core/widgets/stock_avatar.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_side.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_state.dart';

/// Persisted log of all executed simulated Buy/Sell orders.
class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          if (state.orders.isEmpty) {
            return const EmptyStateCard(
              icon: Icons.receipt_long_rounded,
              title: 'No Orders Yet',
              message:
                  'Place a Buy or Sell order from Markets, Watchlist, or Holdings to see your trade history.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final order = state.orders[index];
              final isBuy = order.side == OrderSide.buy;
              final sideColor = isBuy ? AppColors.gain : AppColors.loss;
              final sideBg = isBuy ? AppColors.gainSoft : AppColors.lossSoft;
              final time = DateFormat('dd MMM, hh:mm a')
                  .format(order.executedAt);

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    StockAvatar(symbol: order.symbol, size: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  order.symbol,
                                  style: AppTextStyles.symbol,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: sideBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  order.side.label,
                                  style: TextStyle(
                                    color: sideColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${order.quantity} qty @ ${CurrencyFormatter.formatInr(order.executionPrice)} • $time',
                            style: AppTextStyles.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatInr(order.totalValue),
                          style: AppTextStyles.price,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          order.id,
                          style: AppTextStyles.label,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
