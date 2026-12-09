import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/domain/repositories/market_repository.dart';
import 'package:k_trade/features/market/presentation/bloc/market_event.dart';
import 'package:k_trade/features/market/presentation/bloc/market_state.dart';

/// App-scoped BLoC broadcasting live price ticks from [MarketRepository].
class MarketBloc extends Bloc<MarketEvent, MarketState> {
  MarketBloc({required MarketRepository marketRepository})
      : _marketRepository = marketRepository,
        super(
          MarketState(
            quotes: marketRepository.currentQuotes,
            tickRatePreset: marketRepository.currentPreset,
          ),
        ) {
    on<MarketFeedStarted>(_onStarted);
    on<MarketTickRateChanged>(_onTickRateChanged);
    on<MarketQuoteReceived>(_onQuoteReceived);
  }

  final MarketRepository _marketRepository;
  StreamSubscription<StockQuote>? _subscription;

  Future<void> _onStarted(
    MarketFeedStarted event,
    Emitter<MarketState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = _marketRepository.quoteUpdates.listen(
      (quote) => add(MarketQuoteReceived(quote)),
    );
    _marketRepository.startFeed();
    emit(
      state.copyWith(
        quotes: _marketRepository.currentQuotes,
        tickRatePreset: _marketRepository.currentPreset,
        isStreaming: true,
      ),
    );
  }

  void _onTickRateChanged(
    MarketTickRateChanged event,
    Emitter<MarketState> emit,
  ) {
    _marketRepository.setTickRate(event.preset);
    emit(state.copyWith(tickRatePreset: event.preset));
  }

  void _onQuoteReceived(
    MarketQuoteReceived event,
    Emitter<MarketState> emit,
  ) {
    final updated = Map<String, StockQuote>.of(state.quotes)
      ..[event.quote.symbol] = event.quote;
    emit(
      state.copyWith(
        quotes: Map<String, StockQuote>.unmodifiable(updated),
        totalTicks: state.totalTicks + 1,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
