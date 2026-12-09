import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/core/utils/currency_formatter.dart';
import 'package:k_trade/core/utils/decimal_math.dart';
import 'package:k_trade/core/widgets/price_flash_badge.dart';
import 'package:k_trade/core/widgets/stock_avatar.dart';
import 'package:k_trade/features/market/domain/entities/stock_quote.dart';
import 'package:k_trade/features/market/presentation/bloc/market_bloc.dart';
import 'package:k_trade/features/market/presentation/bloc/market_state.dart';
import 'package:k_trade/features/portfolio/domain/entities/order_side.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:k_trade/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:k_trade/features/portfolio/presentation/screens/order_confirmation_screen.dart';

/// Simulated market Buy/Sell order ticket with live LTP, real-time order value,
/// and inline margin/quantity validation.
class OrderTicketSheet extends StatefulWidget {
  const OrderTicketSheet({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });

  final String symbol;
  final OrderSide initialSide;

  static Future<void> show(
    BuildContext context, {
    required String symbol,
    OrderSide initialSide = OrderSide.buy,
  }) {
    final marketBloc = context.read<MarketBloc>();
    final portfolioBloc = context.read<PortfolioBloc>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: marketBloc),
          BlocProvider.value(value: portfolioBloc),
        ],
        child: OrderTicketSheet(
          symbol: symbol,
          initialSide: initialSide,
        ),
      ),
    );
  }

  @override
  State<OrderTicketSheet> createState() => _OrderTicketSheetState();
}

class _OrderTicketSheetState extends State<OrderTicketSheet> {
  late OrderSide _side;
  late final TextEditingController _qtyController;
  String _rawQty = '1';

  @override
  void initState() {
    super.initState();
    _side = widget.initialSide;
    _qtyController = TextEditingController(text: _rawQty);
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int? _parseValidPositiveInt(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  String? _validateInput({
    required String rawInput,
    required Decimal ltp,
    required Decimal walletBalance,
    required int heldQty,
  }) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return 'Enter quantity to place an order.';
    }
    if (trimmed.contains('.') || trimmed.contains(',')) {
      return 'Fractional quantities are not allowed. Enter a whole number.';
    }
    if (trimmed.startsWith('-')) {
      return 'Quantity cannot be negative.';
    }
    final qty = int.tryParse(trimmed);
    if (qty == null || qty <= 0) {
      return 'Quantity must be greater than zero.';
    }

    final orderValue = DecimalMath.round2(ltp * Decimal.fromInt(qty));
    if (_side == OrderSide.buy && orderValue > walletBalance) {
      return 'Insufficient balance. Need ${CurrencyFormatter.formatInr(orderValue)}, available ${CurrencyFormatter.formatInr(walletBalance)}.';
    }
    if (_side == OrderSide.sell && qty > heldQty) {
      return heldQty == 0
          ? 'You do not hold any shares of ${widget.symbol} to sell.'
          : 'Insufficient holdings. You hold $heldQty shares of ${widget.symbol}.';
    }
    return null;
  }

  void _setQuickQty(int qty) {
    final text = qty.toString();
    _qtyController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _rawQty = text);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocListener<PortfolioBloc, PortfolioState>(
      listenWhen: (prev, curr) =>
          curr.lastExecutedOrder != null &&
          curr.lastExecutedOrder != prev.lastExecutedOrder,
      listener: (context, portfolioState) {
        final order = portfolioState.lastExecutedOrder!;
        final balance = portfolioState.walletBalance;
        context.read<PortfolioBloc>().add(const PortfolioOrderFeedbackCleared());
        Navigator.of(context).pop();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderConfirmationScreen(
              order: order,
              remainingBalance: balance,
            ),
          ),
        );
      },
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
          child: SingleChildScrollView(
            child: BlocSelector<MarketBloc, MarketState, StockQuote?>(
              selector: (state) => state.quotes[widget.symbol],
              builder: (context, quote) {
                if (quote == null) {
                  return const SizedBox(
                    height: 160,
                    child: Center(child: Text('Quote unavailable')),
                  );
                }

                return BlocBuilder<PortfolioBloc, PortfolioState>(
                  builder: (context, portfolio) {
                    final heldQty = portfolio.quantityHeld(widget.symbol);
                    final parsedQty = _parseValidPositiveInt(_rawQty);
                    final projectedValue = parsedQty != null
                        ? DecimalMath.round2(
                            quote.ltp * Decimal.fromInt(parsedQty),
                          )
                        : Decimal.zero;

                    final inlineError = _validateInput(
                      rawInput: _rawQty,
                      ltp: quote.ltp,
                      walletBalance: portfolio.walletBalance,
                      heldQty: heldQty,
                    );

                    final isBuy = _side == OrderSide.buy;
                    final actionColor = isBuy ? AppColors.gain : AppColors.loss;
                    final canSubmit = inlineError == null && parsedQty != null;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            StockAvatar(symbol: quote.symbol, size: 42),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    quote.symbol,
                                    style: AppTextStyles.headline,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    quote.companyName,
                                    style: AppTextStyles.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                PriceFlashContainer(
                                  priceKey: quote.ltp,
                                  direction: quote.lastTickDirection,
                                  child: Text(
                                    CurrencyFormatter.formatInr(quote.ltp),
                                    style: AppTextStyles.priceLarge.copyWith(
                                      fontSize: 19,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Live LTP',
                                  style: AppTextStyles.label,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _SideButton(
                                  label: 'BUY',
                                  selected: isBuy,
                                  activeColor: AppColors.gain,
                                  onTap: () =>
                                      setState(() => _side = OrderSide.buy),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: _SideButton(
                                  label: 'SELL',
                                  selected: !isBuy,
                                  activeColor: AppColors.loss,
                                  onTap: () =>
                                      setState(() => _side = OrderSide.sell),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _qtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: false,
                            decimal: false,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Quantity (Shares)',
                            hintText: 'Enter whole number',
                            errorText: inlineError,
                            errorMaxLines: 2,
                            suffixText: 'SHARES',
                          ),
                          onChanged: (value) =>
                              setState(() => _rawQty = value),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final q in const [1, 5, 10, 25])
                              ActionChip(
                                label: Text('$q'),
                                onPressed: () => _setQuickQty(q),
                                backgroundColor: AppColors.surfaceElevated,
                                side: const BorderSide(color: AppColors.border),
                                labelStyle: AppTextStyles.numericSmall.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            if (!isBuy && heldQty > 0)
                              ActionChip(
                                label: Text('Max ($heldQty)'),
                                onPressed: () => _setQuickQty(heldQty),
                                backgroundColor: AppColors.lossSoft,
                                side: BorderSide(
                                  color: AppColors.loss.withValues(alpha: 0.4),
                                ),
                                labelStyle: AppTextStyles.numericSmall.copyWith(
                                  color: AppColors.loss,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              _SummaryRow(
                                label: 'Projected Order Value',
                                value: CurrencyFormatter.formatInr(
                                  projectedValue,
                                ),
                                valueStyle: AppTextStyles.price,
                              ),
                              const SizedBox(height: 8),
                              _SummaryRow(
                                label: 'Available Balance',
                                value: CurrencyFormatter.formatInr(
                                  portfolio.walletBalance,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _SummaryRow(
                                label: 'Shares Held (${widget.symbol})',
                                value: '$heldQty',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: canSubmit
                              ? () {
                                  context.read<PortfolioBloc>().add(
                                        PortfolioOrderSubmitted(
                                          symbol: widget.symbol,
                                          side: _side,
                                          quantity: parsedQty,
                                        ),
                                      );
                                }
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: actionColor,
                            disabledBackgroundColor: AppColors.surfaceElevated,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            '${_side.label} ${widget.symbol} • ${CurrencyFormatter.formatInr(projectedValue)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : AppColors.textSecondary,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: valueStyle ??
              AppTextStyles.numericSmall.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
