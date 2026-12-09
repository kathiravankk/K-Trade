import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/core/widgets/price_flash_badge.dart';
import 'package:k_trade/core/widgets/stock_avatar.dart';
import 'package:k_trade/core/widgets/trade_metric_tile.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/portfolio/domain/entities/holding.dart';

/// Overflow-safe holding card displaying quantity, avg cost, live LTP, value,
/// and live P&L (₹ and %).
class HoldingRowCard extends StatelessWidget {
  const HoldingRowCard({
    super.key,
    required this.holding,
    required this.quote,
    required this.onTap,
  });

  final Holding holding;
  final StockQuote quote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final currentVal = holding.currentValue(quote.ltp);
    final pnl = holding.pnl(quote.ltp);
    final pnlPct = holding.pnlPercent(quote.ltp);
    final isGain = pnl >= Decimal.zero;
    final pnlColor = isGain ? AppColors.gain : AppColors.loss;
    final pnlBg = isGain ? AppColors.gainSoft : AppColors.lossSoft;

    return RepaintBoundary(
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    StockAvatar(symbol: holding.symbol, size: 38),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            holding.symbol,
                            style: AppTextStyles.symbol,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${holding.quantity} shares',
                            style: AppTextStyles.subtitle,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatSignedInr(pnl),
                          style: AppTextStyles.price.copyWith(color: pnlColor),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: pnlBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            CurrencyFormatter.formatSignedPercent(pnlPct),
                            style: AppTextStyles.numericSmall.copyWith(
                              color: pnlColor,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TradeMetricTile(
                        label: 'AVG COST',
                        value: CurrencyFormatter.formatInr(
                          holding.averageCost,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('LIVE LTP', style: AppTextStyles.label),
                          const SizedBox(height: 2),
                          PriceFlashContainer(
                            priceKey: quote.ltp,
                            direction: quote.lastTickDirection,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            child: Text(
                              CurrencyFormatter.formatInr(quote.ltp),
                              style: AppTextStyles.numericSmall.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TradeMetricTile(
                        label: 'CUR. VALUE',
                        value: CurrencyFormatter.formatInr(currentVal),
                        crossAxisAlignment: CrossAxisAlignment.end,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
