import 'package:bloc_test/bloc_test.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_trade/features/market/domain/repositories/market_repository.dart';
import 'package:k_trade/features/portfolio/domain/entities/holding.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_record.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_side.dart';
import 'package:k_trade/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _MockMarketRepository extends Mock implements MarketRepository {}

void main() {
  late _MockPortfolioRepository portfolioRepo;
  late _MockMarketRepository marketRepo;

  setUpAll(() {
    registerFallbackValue(
      PortfolioSnapshot(
        walletBalance: Decimal.zero,
        holdings: const {},
        orders: const [],
      ),
    );
  });

  setUp(() {
    portfolioRepo = _MockPortfolioRepository();
    marketRepo = _MockMarketRepository();
    when(() => portfolioRepo.savePortfolio(any())).thenAnswer((_) async {});
  });

  group('PortfolioBloc', () {
    blocTest<PortfolioBloc, PortfolioState>(
      'executes BUY order, deducts wallet balance, and creates holding',
      build: () => PortfolioBloc(
        portfolioRepository: portfolioRepo,
        marketRepository: marketRepo,
      ),
      seed: () => PortfolioState(
        walletBalance: Decimal.parse('10000.00'),
        isLoading: false,
      ),
      act: (bloc) => bloc.add(
        PortfolioOrderSubmitted(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 2,
          executionPriceOverride: Decimal.parse('4000.00'),
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.walletBalance, Decimal.parse('2000.00'));
        expect(bloc.state.holdings['TCS']?.quantity, 2);
        expect(
          bloc.state.holdings['TCS']?.averageCost,
          Decimal.parse('4000.00'),
        );
        expect(bloc.state.orders.length, 1);
        expect(bloc.state.orderError, isNull);
      },
    );

    blocTest<PortfolioBloc, PortfolioState>(
      'blocks BUY order when order value exceeds wallet balance',
      build: () => PortfolioBloc(
        portfolioRepository: portfolioRepo,
        marketRepository: marketRepo,
      ),
      seed: () => PortfolioState(
        walletBalance: Decimal.parse('5000.00'),
        isLoading: false,
      ),
      act: (bloc) => bloc.add(
        PortfolioOrderSubmitted(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 2,
          executionPriceOverride: Decimal.parse('4000.00'),
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.walletBalance, Decimal.parse('5000.00'));
        expect(bloc.state.holdings, isEmpty);
        expect(bloc.state.orderError, contains('Insufficient balance'));
      },
    );

    blocTest<PortfolioBloc, PortfolioState>(
      'executes SELL order for full quantity and removes holding',
      build: () => PortfolioBloc(
        portfolioRepository: portfolioRepo,
        marketRepository: marketRepo,
      ),
      seed: () => PortfolioState(
        walletBalance: Decimal.parse('2000.00'),
        holdings: {
          'TCS': Holding(
            symbol: 'TCS',
            quantity: 2,
            averageCost: Decimal.parse('4000.00'),
          ),
        },
        orders: const <OrderRecord>[],
        isLoading: false,
      ),
      act: (bloc) => bloc.add(
        PortfolioOrderSubmitted(
          symbol: 'TCS',
          side: OrderSide.sell,
          quantity: 2,
          executionPriceOverride: Decimal.parse('4200.00'),
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.walletBalance, Decimal.parse('10400.00'));
        expect(bloc.state.holdings.containsKey('TCS'), isFalse);
        expect(bloc.state.orders.length, 1);
      },
    );

    blocTest<PortfolioBloc, PortfolioState>(
      'blocks SELL order when quantity exceeds held shares',
      build: () => PortfolioBloc(
        portfolioRepository: portfolioRepo,
        marketRepository: marketRepo,
      ),
      seed: () => PortfolioState(
        walletBalance: Decimal.parse('2000.00'),
        holdings: {
          'TCS': Holding(
            symbol: 'TCS',
            quantity: 1,
            averageCost: Decimal.parse('4000.00'),
          ),
        },
        isLoading: false,
      ),
      act: (bloc) => bloc.add(
        PortfolioOrderSubmitted(
          symbol: 'TCS',
          side: OrderSide.sell,
          quantity: 5,
          executionPriceOverride: Decimal.parse('4200.00'),
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.holdings['TCS']?.quantity, 1);
        expect(bloc.state.orderError, contains('Insufficient holdings'));
      },
    );
  });
}
