import 'package:flutter/material.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';

/// Overflow-safe label/value metric column used in summary cards and holding rows.
class TradeMetricTile extends StatelessWidget {
  const TradeMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.valueStyle,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final CrossAxisAlignment crossAxisAlignment;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: crossAxisAlignment == CrossAxisAlignment.end
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Text(
            value,
            style: (valueStyle ?? AppTextStyles.numericSmall).copyWith(
              color: valueColor ?? AppTextStyles.price.color,
            ),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}
