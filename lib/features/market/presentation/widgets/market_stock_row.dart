import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/core/widgets/price_flash_badge.dart';
import 'package:k_trade/core/widgets/stock_avatar.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/presentation/bloc/market_bloc.dart';
import 'package:k_trade/features/market/presentation/bloc/market_state.dart';

/// Isolated live-updating stock row that rebuilds only when [symbol] ticks.
class MarketStockRow extends StatelessWidget {
  const MarketStockRow({
    super.key,
    required this.symbol,
    required this.onTap,
  });

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: BlocSelector<MarketBloc, MarketState, StockQuote?>(
        selector: (state) => state.quotes[symbol],
        builder: (context, quote) {
          if (quote == null) return const SizedBox.shrink();

          final isPositive = quote.isDayPositive;
          final deltaColor = isPositive ? AppColors.gain : AppColors.loss;
          final deltaBg = isPositive ? AppColors.gainSoft : AppColors.lossSoft;

          return Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    StockAvatar(symbol: quote.symbol),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            quote.symbol,
                            style: AppTextStyles.symbol,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            quote.companyName,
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
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PriceFlashContainer(
                          priceKey: quote.ltp,
                          direction: quote.lastTickDirection,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            CurrencyFormatter.formatInr(quote.ltp),
                            style: AppTextStyles.price,
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: deltaBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${CurrencyFormatter.formatSignedInr(quote.change)} (${CurrencyFormatter.formatSignedPercent(quote.changePercent)})',
                            style: AppTextStyles.numericSmall.copyWith(
                              color: deltaColor,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
