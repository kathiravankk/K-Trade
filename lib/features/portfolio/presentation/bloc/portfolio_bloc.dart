import 'package:decimal/decimal.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/constants/stock_universe.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/core/utils/decimal_math.dart';
import 'package:k_trade/features/market/domain/repositories/market_repository.dart';
import 'package:k_trade/features/portfolio/domain/entities/holding.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_record.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_side.dart';
import 'package:k_trade/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc({
    required PortfolioRepository portfolioRepository,
    required MarketRepository marketRepository,
  })  : _portfolioRepository = portfolioRepository,
        _marketRepository = marketRepository,
        super(
          PortfolioState(walletBalance: StockUniverse.initialWalletBalance),
        ) {
    on<PortfolioLoaded>(_onLoaded);
    on<PortfolioOrderSubmitted>(_onOrderSubmitted);
    on<PortfolioHoldingsSortChanged>(_onSortChanged);
    on<PortfolioOrderFeedbackCleared>(_onFeedbackCleared);
    on<PortfolioResetRequested>(_onResetRequested);
  }

  final PortfolioRepository _portfolioRepository;
  final MarketRepository _marketRepository;

  Future<void> _onLoaded(
    PortfolioLoaded event,
    Emitter<PortfolioState> emit,
  ) async {
    final snapshot = await _portfolioRepository.loadPortfolio();
    emit(
      state.copyWith(
        walletBalance: snapshot.walletBalance,
        holdings: snapshot.holdings,
        orders: snapshot.orders,
        isLoading: false,
      ),
    );
  }

  Future<void> _onOrderSubmitted(
    PortfolioOrderSubmitted event,
    Emitter<PortfolioState> emit,
  ) async {
    if (event.quantity <= 0) {
      emit(
        state.copyWith(
          orderError: 'Quantity must be a positive whole number.',
          clearLastExecutedOrder: true,
        ),
      );
      return;
    }

    final liveLtp = event.executionPriceOverride ??
        _marketRepository.currentQuotes[event.symbol]?.ltp;
    if (liveLtp == null) {
      emit(
        state.copyWith(
          orderError: 'Live price unavailable for ${event.symbol}.',
          clearLastExecutedOrder: true,
        ),
      );
      return;
    }

    final orderValue = DecimalMath.round2(
      liveLtp * Decimal.fromInt(event.quantity),
    );

    final nextHoldings = Map<String, Holding>.of(state.holdings);
    late final Decimal nextBalance;

    if (event.side == OrderSide.buy) {
      if (orderValue > state.walletBalance) {
        emit(
          state.copyWith(
            orderError:
                'Insufficient balance. Required ${CurrencyFormatter.formatInr(orderValue)}, available ${CurrencyFormatter.formatInr(state.walletBalance)}.',
            clearLastExecutedOrder: true,
          ),
        );
        return;
      }

      nextBalance = DecimalMath.round2(state.walletBalance - orderValue);
      final existing = nextHoldings[event.symbol];
      if (existing == null) {
        nextHoldings[event.symbol] = Holding(
          symbol: event.symbol,
          quantity: event.quantity,
          averageCost: DecimalMath.round2(liveLtp),
        );
      } else {
        final newAvg = DecimalMath.weightedAverageCost(
          existingQty: existing.quantity,
          existingAvgCost: existing.averageCost,
          buyQty: event.quantity,
          buyPrice: liveLtp,
        );
        nextHoldings[event.symbol] = Holding(
          symbol: event.symbol,
          quantity: existing.quantity + event.quantity,
          averageCost: newAvg,
        );
      }
    } else {
      final existing = nextHoldings[event.symbol];
      final heldQty = existing?.quantity ?? 0;
      if (heldQty < event.quantity) {
        emit(
          state.copyWith(
            orderError:
                'Insufficient holdings. You hold $heldQty shares of ${event.symbol}.',
            clearLastExecutedOrder: true,
          ),
        );
        return;
      }

      nextBalance = DecimalMath.round2(state.walletBalance + orderValue);
      final remainingQty = heldQty - event.quantity;
      if (remainingQty <= 0) {
        nextHoldings.remove(event.symbol);
      } else {
        nextHoldings[event.symbol] = existing!.copyWith(quantity: remainingQty);
      }
    }

    final now = DateTime.now();
    final order = OrderRecord(
      id: 'ORD-${now.millisecondsSinceEpoch.toString().substring(6)}',
      symbol: event.symbol,
      side: event.side,
      quantity: event.quantity,
      executionPrice: DecimalMath.round2(liveLtp),
      totalValue: orderValue,
      executedAt: now,
    );

    final nextOrders = List<OrderRecord>.unmodifiable([order, ...state.orders]);
    final immutableHoldings = Map<String, Holding>.unmodifiable(nextHoldings);

    await _portfolioRepository.savePortfolio(
      PortfolioSnapshot(
        walletBalance: nextBalance,
        holdings: immutableHoldings,
        orders: nextOrders,
      ),
    );

    emit(
      state.copyWith(
        walletBalance: nextBalance,
        holdings: immutableHoldings,
        orders: nextOrders,
        lastExecutedOrder: order,
        clearOrderError: true,
      ),
    );
  }

  void _onSortChanged(
    PortfolioHoldingsSortChanged event,
    Emitter<PortfolioState> emit,
  ) {
    emit(state.copyWith(sortOption: event.sortOption));
  }

  void _onFeedbackCleared(
    PortfolioOrderFeedbackCleared event,
    Emitter<PortfolioState> emit,
  ) {
    emit(
      state.copyWith(
        clearLastExecutedOrder: true,
        clearOrderError: true,
      ),
    );
  }

  Future<void> _onResetRequested(
    PortfolioResetRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final snapshot = await _portfolioRepository.resetPortfolio();
    emit(
      state.copyWith(
        walletBalance: snapshot.walletBalance,
        holdings: snapshot.holdings,
        orders: snapshot.orders,
        clearLastExecutedOrder: true,
        clearOrderError: true,
      ),
    );
  }
}
