import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/features/market/domain/entities/tick_rate_preset.dart';
import 'package:k_trade/features/market/presentation/bloc/market_bloc.dart';
import 'package:k_trade/features/market/presentation/bloc/market_event.dart';

/// Bottom sheet allowing the user to configure the mock feed tick rate.
class TickRateSheet extends StatelessWidget {
  const TickRateSheet({super.key, required this.currentPreset});

  final TickRatePreset currentPreset;

  static Future<void> show(
    BuildContext context, {
    required TickRatePreset currentPreset,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<MarketBloc>(),
        child: TickRateSheet(currentPreset: currentPreset),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Market Feed Tick Rate', style: AppTextStyles.headline),
            const SizedBox(height: 4),
            const Text(
              'Adjust how fast mock prices tick across all screens. Use Stress or Extreme to test UI smoothness.',
              style: AppTextStyles.subtitle,
            ),
            const SizedBox(height: 16),
            ...TickRatePreset.values.map((preset) {
              final selected = preset == currentPreset;
              final isStress = preset == TickRatePreset.stress ||
                  preset == TickRatePreset.extreme;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    context
                        .read<MarketBloc>()
                        .add(MarketTickRateChanged(preset));
                    Navigator.of(context).pop();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primarySoft
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    preset.label,
                                    style: AppTextStyles.title.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (isStress) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.warning
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'LOAD TEST',
                                        style: TextStyle(
                                          color: AppColors.warning,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                preset.description,
                                style: AppTextStyles.subtitle,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
