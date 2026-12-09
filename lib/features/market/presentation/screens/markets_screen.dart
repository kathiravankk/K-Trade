import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/constants/stock_universe.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/features/market/domain/entities/tick_rate_preset.dart';
import 'package:k_trade/features/market/presentation/bloc/market_bloc.dart';
import 'package:k_trade/features/market/presentation/bloc/market_state.dart';
import 'package:k_trade/features/market/presentation/widgets/market_stock_row.dart';
import 'package:k_trade/features/market/presentation/widgets/tick_rate_sheet.dart';
import 'package:k_trade/features/portfolio/presentation/screens/order_ticket_sheet.dart';

/// Live Prices Mimic screen displaying all 10 NSE stocks updating in real time.
class MarketsScreen extends StatelessWidget {
  const MarketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: BlocSelector<MarketBloc, MarketState,
              ({TickRatePreset preset, int ticks})>(
            selector: (state) => (
              preset: state.tickRatePreset,
              ticks: state.totalTicks,
            ),
            builder: (context, meta) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.gain,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LIVE NSE FEED • ${meta.preset.totalTicksPerSecond} ticks/s',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${meta.ticks} ticks processed',
                            style: AppTextStyles.numericSmall.copyWith(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => TickRateSheet.show(
                        context,
                        currentPreset: meta.preset,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.speed_rounded, size: 16),
                      label: Text(meta.preset.label),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: StockUniverse.symbols.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final symbol = StockUniverse.symbols[index];
              return MarketStockRow(
                key: ValueKey('market_$symbol'),
                symbol: symbol,
                onTap: () => OrderTicketSheet.show(context, symbol: symbol),
              );
            },
          ),
        ),
      ],
    );
  }
}
