import 'package:flutter/material.dart';

/// Deterministic, compact symbol monogram badge for stock rows.
class StockAvatar extends StatelessWidget {
  const StockAvatar({
    super.key,
    required this.symbol,
    this.size = 40,
  });

  final String symbol;
  final double size;

  static const List<Color> _palette = <Color>[
    Color(0xFF3B82F6),
    Color(0xFF00D09C),
    Color(0xFF8B5CF6),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF06B6D4),
    Color(0xFF10B981),
    Color(0xFF6366F1),
  ];

  @override
  Widget build(BuildContext context) {
    final colorIndex = symbol.codeUnits.fold<int>(0, (a, b) => a + b) %
        _palette.length;
    final accent = _palette[colorIndex];
    final label = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: accent,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
