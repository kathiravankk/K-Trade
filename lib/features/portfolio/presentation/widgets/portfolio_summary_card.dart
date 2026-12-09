import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/core/utils/decimal_math.dart';
import 'package:k_trade/core/widgets/trade_metric_tile.dart';

/// Aggregate portfolio summary card at the top of Holdings.
class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({
    super.key,
    required this.totalInvested,
    required this.currentValue,
  });

  final Decimal totalInvested;
  final Decimal currentValue;

  @override
  Widget build(BuildContext context) {
    final totalPnl = DecimalMath.round2(currentValue - totalInvested);
    final totalPnlPct = DecimalMath.percentChange(currentValue, totalInvested);
    final isPositive = totalPnl >= Decimal.zero;
    final pnlColor = isPositive ? AppColors.gain : AppColors.loss;
    final pnlBg = isPositive ? AppColors.gainSoft : AppColors.lossSoft;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF141D2F), Color(0xFF101624)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'TOTAL P&L',
                  style: AppTextStyles.label,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: pnlBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  CurrencyFormatter.formatSignedPercent(totalPnlPct),
                  style: AppTextStyles.numericSmall.copyWith(
                    color: pnlColor,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.formatSignedInr(totalPnl),
              style: AppTextStyles.priceLarge.copyWith(
                color: pnlColor,
                fontSize: 26,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TradeMetricTile(
                  label: 'INVESTED',
                  value: CurrencyFormatter.formatInr(totalInvested),
                  valueStyle: AppTextStyles.price,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TradeMetricTile(
                  label: 'CURRENT VALUE',
                  value: CurrencyFormatter.formatInr(currentValue),
                  valueStyle: AppTextStyles.price,
                  crossAxisAlignment: CrossAxisAlignment.end,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
