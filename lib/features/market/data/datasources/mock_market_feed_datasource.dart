import 'dart:async';
import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:k_trade/core/constants/stock_universe.dart';
import 'package:k_trade/core/utils/decimal_math.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/domain/entities/tick_rate_preset.dart';

/// Generates realistic, continuous NSE-style price ticks in 0.05 increments
/// using exact [Decimal] math.
class MockMarketFeedDataSource {
  MockMarketFeedDataSource({Random? random}) : _random = random ?? Random() {
    final now = DateTime.now();
    for (final stock in StockUniverse.stocks) {
      _quotes[stock.symbol] = StockQuote(
        symbol: stock.symbol,
        companyName: stock.companyName,
        sector: stock.sector,
        ltp: stock.initialPrice,
        previousClose: stock.initialPrice,
        previousLtp: stock.initialPrice,
        lastUpdated: now,
      );
    }
  }

  final Random _random;
  final Map<String, StockQuote> _quotes = <String, StockQuote>{};
  final StreamController<StockQuote> _controller =
      StreamController<StockQuote>.broadcast();

  Timer? _timer;
  TickRatePreset _preset = TickRatePreset.normal;
  int _cursor = 0;

  Map<String, StockQuote> get currentQuotes =>
      Map<String, StockQuote>.unmodifiable(_quotes);

  Stream<StockQuote> get quoteUpdates => _controller.stream;

  TickRatePreset get currentPreset => _preset;

  void start({TickRatePreset? preset}) {
    if (preset != null) {
      _preset = preset;
    }
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(milliseconds: _preset.tickIntervalMs),
      (_) => _emitNextTick(),
    );
  }

  void setTickRate(TickRatePreset preset) {
    if (_preset == preset && (_timer?.isActive ?? false)) return;
    _preset = preset;
    start(preset: preset);
  }

  void _emitNextTick() {
    if (_controller.isClosed) return;

    final symbols = StockUniverse.symbols;
    final symbol = symbols[_cursor % symbols.length];
    _cursor = (_cursor + 1) % symbols.length;

    final current = _quotes[symbol]!;
    final nextPrice = _computeNextPrice(current.ltp);
    final updated = current.copyWith(
      ltp: nextPrice,
      previousLtp: current.ltp,
      lastUpdated: DateTime.now(),
    );

    _quotes[symbol] = updated;
    _controller.add(updated);
  }

  Decimal _computeNextPrice(Decimal currentPrice) {
    // Random move between -0.40% and +0.40%, with slight non-zero bias so ticks
    // visibly move up/down.
    final pctMove = (_random.nextDouble() * 0.80 - 0.40) / 100.0;
    final rawDelta = currentPrice.toDouble() * pctMove;
    // Snap to 0.05 NSE tick size; ensure at least +/- 0.05 when non-zero.
    var ticks = (rawDelta / 0.05).round();
    if (ticks == 0) {
      ticks = _random.nextBool() ? 1 : -1;
    }
    final snappedDelta = Decimal.parse((ticks * 0.05).toStringAsFixed(2));
    final candidate = DecimalMath.round2(currentPrice + snappedDelta);
    final floorPrice = Decimal.one;
    return candidate < floorPrice ? floorPrice : candidate;
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    if (!_controller.isClosed) {
      _controller.close();
    }
  }
}
