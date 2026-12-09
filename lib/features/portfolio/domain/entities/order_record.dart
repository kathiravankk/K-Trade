import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_side.dart';

/// Immutable record of an executed simulated market order.
class OrderRecord extends Equatable {
  const OrderRecord({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.totalValue,
    required this.executedAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final Decimal executionPrice;
  final Decimal totalValue;
  final DateTime executedAt;

  @override
  List<Object?> get props => [
        id,
        symbol,
        side,
        quantity,
        executionPrice,
        totalValue,
        executedAt,
      ];
}
