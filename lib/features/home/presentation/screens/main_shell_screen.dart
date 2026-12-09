import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/features/market/presentation/screens/markets_screen.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:k_trade/features/portfolio/presentation/screens/holdings_screen.dart';
import 'package:k_trade/features/portfolio/presentation/screens/order_history_screen.dart';
import 'package:k_trade/features/watchlist/presentation/screens/watchlist_screen.dart';

/// Root navigation shell hosting Watchlist, Live Markets, and Holdings tabs.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  static const List<String> _titles = <String>[
    'Watchlist',
    'Live Markets',
    'Holdings',
  ];

  Future<void> _confirmResetPortfolio(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Demo Portfolio'),
        content: const Text(
          'This will clear all holdings and order history and restore your wallet balance to ₹5,00,000.00.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<PortfolioBloc>().add(const PortfolioResetRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.candlestick_chart_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _titles[_currentIndex],
                style: AppTextStyles.headline.copyWith(fontSize: 19),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          BlocSelector<PortfolioBloc, PortfolioState, Decimal>(
            selector: (state) => state.walletBalance,
            builder: (context, balance) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 14,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      CurrencyFormatter.formatInr(balance),
                      style: AppTextStyles.numericSmall.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Order History',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OrderHistoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            color: AppColors.surfaceElevated,
            onSelected: (value) {
              if (value == 'reset') _confirmResetPortfolio(context);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded, size: 18),
                    SizedBox(width: 10),
                    Text('Reset Demo Portfolio', style: AppTextStyles.subtitle),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            const WatchlistScreen(),
            const MarketsScreen(),
            HoldingsScreen(
              onExploreMarkets: () => setState(() => _currentIndex = 1),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            selectedIcon: Icon(Icons.show_chart_rounded),
            label: 'Markets',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: 'Holdings',
          ),
        ],
      ),
    );
  }
}
