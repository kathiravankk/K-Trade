import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:k_trade/core/constants/stock_universe.dart';
import 'package:k_trade/features/portfolio/domain/entities/holding.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_record.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_side.dart';
import 'package:k_trade/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists wallet balance, holdings, and order history in [SharedPreferences].
class PortfolioLocalDataSource {
  PortfolioLocalDataSource({required SharedPreferences prefs}) : _prefs = prefs;

  static const String _storageKey = 'k_trade_portfolio_v1';
  final SharedPreferences _prefs;

  Future<PortfolioSnapshot> loadPortfolio() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      final initial = _initialSnapshot();
      await savePortfolio(initial);
      return initial;
    }

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final balance = Decimal.parse(map['walletBalance'] as String);

      final holdingsList = (map['holdings'] as List<dynamic>? ?? []);
      final holdings = <String, Holding>{};
      for (final item in holdingsList) {
        final h = item as Map<String, dynamic>;
        final holding = Holding(
          symbol: h['symbol'] as String,
          quantity: h['quantity'] as int,
          averageCost: Decimal.parse(h['averageCost'] as String),
        );
        if (holding.quantity > 0) {
          holdings[holding.symbol] = holding;
        }
      }

      final ordersList = (map['orders'] as List<dynamic>? ?? []);
      final orders = ordersList.map((item) {
        final o = item as Map<String, dynamic>;
        return OrderRecord(
          id: o['id'] as String,
          symbol: o['symbol'] as String,
          side: (o['side'] as String) == 'sell'
              ? OrderSide.sell
              : OrderSide.buy,
          quantity: o['quantity'] as int,
          executionPrice: Decimal.parse(o['executionPrice'] as String),
          totalValue: Decimal.parse(o['totalValue'] as String),
          executedAt: DateTime.parse(o['executedAt'] as String),
        );
      }).toList();

      return PortfolioSnapshot(
        walletBalance: balance,
        holdings: Map<String, Holding>.unmodifiable(holdings),
        orders: List<OrderRecord>.unmodifiable(orders),
      );
    } catch (_) {
      final initial = _initialSnapshot();
      await savePortfolio(initial);
      return initial;
    }
  }

  Future<void> savePortfolio(PortfolioSnapshot snapshot) async {
    final payload = <String, dynamic>{
      'walletBalance': snapshot.walletBalance.toString(),
      'holdings': snapshot.holdings.values
          .map(
            (h) => <String, dynamic>{
              'symbol': h.symbol,
              'quantity': h.quantity,
              'averageCost': h.averageCost.toString(),
            },
          )
          .toList(),
      'orders': snapshot.orders
          .map(
            (o) => <String, dynamic>{
              'id': o.id,
              'symbol': o.symbol,
              'side': o.side.name,
              'quantity': o.quantity,
              'executionPrice': o.executionPrice.toString(),
              'totalValue': o.totalValue.toString(),
              'executedAt': o.executedAt.toIso8601String(),
            },
          )
          .toList(),
    };
    await _prefs.setString(_storageKey, jsonEncode(payload));
  }

  Future<PortfolioSnapshot> resetPortfolio() async {
    final initial = _initialSnapshot();
    await savePortfolio(initial);
    return initial;
  }

  PortfolioSnapshot _initialSnapshot() {
    return PortfolioSnapshot(
      walletBalance: StockUniverse.initialWalletBalance,
      holdings: const <String, Holding>{},
      orders: const <OrderRecord>[],
    );
  }
}
