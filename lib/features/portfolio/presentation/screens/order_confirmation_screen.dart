import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_record.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_side.dart';

/// Confirmation screen displayed immediately after an order executes.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.order,
    required this.remainingBalance,
  });

  final OrderRecord order;
  final Decimal remainingBalance;

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;
    final accent = isBuy ? AppColors.gain : AppColors.loss;
    final timeFormatted = DateFormat('dd MMM yyyy, hh:mm:ss a')
        .format(order.executedAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: accent.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: accent,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${order.side.label} Order Executed',
                          style: AppTextStyles.headline,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${order.quantity} shares of ${order.symbol}',
                          style: AppTextStyles.title.copyWith(color: accent),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        const Divider(),
                        const SizedBox(height: 16),
                        _DetailRow(label: 'Order ID', value: order.id),
                        _DetailRow(label: 'Symbol', value: order.symbol),
                        _DetailRow(
                          label: 'Side',
                          value: order.side.label,
                          valueColor: accent,
                        ),
                        _DetailRow(
                          label: 'Quantity',
                          value: '${order.quantity}',
                        ),
                        _DetailRow(
                          label: 'Execution LTP',
                          value: CurrencyFormatter.formatInr(
                            order.executionPrice,
                          ),
                        ),
                        _DetailRow(
                          label: 'Total Value',
                          value: CurrencyFormatter.formatInr(order.totalValue),
                        ),
                        _DetailRow(
                          label: 'Wallet Balance',
                          value: CurrencyFormatter.formatInr(remainingBalance),
                        ),
                        _DetailRow(label: 'Executed At', value: timeFormatted),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.subtitle.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              style: AppTextStyles.numericSmall.copyWith(
                fontSize: 13,
                color: valueColor ?? AppColors.textPrimary,
              ),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
