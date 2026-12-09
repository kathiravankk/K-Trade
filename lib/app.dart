import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/di/service_locator.dart';
import 'package:k_trade/core/theme/app_theme.dart';
import 'package:k_trade/features/home/presentation/screens/main_shell_screen.dart';
import 'package:k_trade/features/market/presentation/bloc/market_bloc.dart';
import 'package:k_trade/features/market/presentation/bloc/market_event.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:k_trade/features/watchlist/presentation/bloc/watchlist_event.dart';

class KTradeApp extends StatelessWidget {
  const KTradeApp({super.key, required this.locator});

  final ServiceLocator locator;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MarketBloc>(
          create: (_) => MarketBloc(marketRepository: locator.marketRepository)
            ..add(const MarketFeedStarted()),
        ),
        BlocProvider<WatchlistBloc>(
          create: (_) =>
              WatchlistBloc(watchlistRepository: locator.watchlistRepository)
                ..add(const WatchlistsLoaded()),
        ),
        BlocProvider<PortfolioBloc>(
          create: (_) => PortfolioBloc(
            portfolioRepository: locator.portfolioRepository,
            marketRepository: locator.marketRepository,
          )..add(const PortfolioLoaded()),
        ),
      ],
      child: MaterialApp(
        title: 'K-Trade',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const MainShellScreen(),
      ),
    );
  }
}
