import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';
import 'package:k_trade/features/portfolio/domain/entities/holding.dart';
import 'package:k_trade/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_record.dart';

class PortfolioState extends Equatable {
  const PortfolioState({
    required this.walletBalance,
    this.holdings = const <String, Holding>{},
    this.orders = const <OrderRecord>[],
    this.sortOption = HoldingsSortOption.pnlDesc,
    this.isLoading = true,
    this.lastExecutedOrder,
    this.orderError,
  });

  final Decimal walletBalance;
  final Map<String, Holding> holdings;
  final List<OrderRecord> orders;
  final HoldingsSortOption sortOption;
  final bool isLoading;
  final OrderRecord? lastExecutedOrder;
  final String? orderError;

  int quantityHeld(String symbol) => holdings[symbol]?.quantity ?? 0;

  PortfolioState copyWith({
    Decimal? walletBalance,
    Map<String, Holding>? holdings,
    List<OrderRecord>? orders,
    HoldingsSortOption? sortOption,
    bool? isLoading,
    OrderRecord? lastExecutedOrder,
    bool clearLastExecutedOrder = false,
    String? orderError,
    bool clearOrderError = false,
  }) {
    return PortfolioState(
      walletBalance: walletBalance ?? this.walletBalance,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
      sortOption: sortOption ?? this.sortOption,
      isLoading: isLoading ?? this.isLoading,
      lastExecutedOrder: clearLastExecutedOrder
          ? null
          : (lastExecutedOrder ?? this.lastExecutedOrder),
      orderError: clearOrderError ? null : (orderError ?? this.orderError),
    );
  }

  @override
  List<Object?> get props => [
        walletBalance,
        holdings,
        orders,
        sortOption,
        isLoading,
        lastExecutedOrder,
        orderError,
      ];
}
