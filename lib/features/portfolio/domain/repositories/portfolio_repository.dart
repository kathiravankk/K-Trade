import 'package:decimal/decimal.dart';
import 'package:k_trade/features/portfolio/domain/entities/holding.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_record.dart';

/// Snapshot of persisted portfolio state.
class PortfolioSnapshot {
  const PortfolioSnapshot({
    required this.walletBalance,
    required this.holdings,
    required this.orders,
  });

  final Decimal walletBalance;
  final Map<String, Holding> holdings;
  final List<OrderRecord> orders;
}

/// Persistence contract for wallet balance, holdings, and order history.
abstract interface class PortfolioRepository {
  Future<PortfolioSnapshot> loadPortfolio();
  Future<void> savePortfolio(PortfolioSnapshot snapshot);
  Future<PortfolioSnapshot> resetPortfolio();
}
