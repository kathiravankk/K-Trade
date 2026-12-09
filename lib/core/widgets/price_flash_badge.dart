import 'package:flutter/material.dart';
import 'package:k_trade/core/theme/app_colors.dart';

/// Direction of the latest price tick for visual flash feedback.
enum TickDirection { up, down, neutral }

/// Brief animated background flash around a price value when a tick arrives.
class PriceFlashContainer extends StatefulWidget {
  const PriceFlashContainer({
    super.key,
    required this.priceKey,
    required this.direction,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  });

  /// Changes whenever a new price tick should trigger a flash (e.g. ltp string).
  final Object priceKey;
  final TickDirection direction;
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  State<PriceFlashContainer> createState() => _PriceFlashContainerState();
}

class _PriceFlashContainerState extends State<PriceFlashContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  Color _flashColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  @override
  void didUpdateWidget(covariant PriceFlashContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.priceKey != oldWidget.priceKey &&
        widget.direction != TickDirection.neutral) {
      _flashColor = widget.direction == TickDirection.up
          ? AppColors.gain
          : AppColors.loss;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, child) {
        final alpha = (1.0 - _opacity.value) * 0.28;
        return Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            color: alpha > 0.005
                ? _flashColor.withValues(alpha: alpha)
                : Colors.transparent,
            borderRadius: widget.borderRadius,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
