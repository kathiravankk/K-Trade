import 'package:k_trade/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:k_trade/features/portfolio/domain/repositories/portfolio_repository.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl({required PortfolioLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  final PortfolioLocalDataSource _localDataSource;

  @override
  Future<PortfolioSnapshot> loadPortfolio() => _localDataSource.loadPortfolio();

  @override
  Future<void> savePortfolio(PortfolioSnapshot snapshot) =>
      _localDataSource.savePortfolio(snapshot);

  @override
  Future<PortfolioSnapshot> resetPortfolio() =>
      _localDataSource.resetPortfolio();
}
