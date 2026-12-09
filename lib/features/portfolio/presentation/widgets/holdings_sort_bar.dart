import 'package:flutter/material.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/features/portfolio/domain/entities/holdings_sort.dart';

/// Sort selector bar for Holdings.
class HoldingsSortBar extends StatelessWidget {
  const HoldingsSortBar({
    super.key,
    required this.selectedSort,
    required this.onSelected,
  });

  final HoldingsSortOption selectedSort;
  final ValueChanged<HoldingsSortOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: HoldingsSortOption.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = HoldingsSortOption.values[index];
          final selected = option == selectedSort;
          return ChoiceChip(
            selected: selected,
            onSelected: (_) => onSelected(option),
            label: Text(option.label),
            selectedColor: AppColors.primarySoft,
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
            labelStyle: TextStyle(
              color: selected ? AppColors.primary : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
