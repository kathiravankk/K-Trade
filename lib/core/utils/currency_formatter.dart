import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

/// Formats [Decimal] monetary values and percentages cleanly in Indian Rupee style.
abstract final class CurrencyFormatter {
  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _inrCompactNumber = NumberFormat.decimalPatternDigits(
    locale: 'en_IN',
    decimalDigits: 2,
  );

  /// Formats a [Decimal] amount as ₹X,XX,XXX.XX.
  static String formatInr(Decimal amount) {
    return _inrFormat.format(amount.toDouble());
  }

  /// Formats a signed currency delta like +₹1,234.50 or -₹420.10.
  static String formatSignedInr(Decimal amount) {
    if (amount > Decimal.zero) {
      return '+₹${_inrCompactNumber.format(amount.toDouble())}';
    }
    if (amount < Decimal.zero) {
      return '-₹${_inrCompactNumber.format(amount.abs().toDouble())}';
    }
    return '₹0.00';
  }

  /// Formats a signed percentage like +2.45% or -1.10%.
  static String formatSignedPercent(Decimal percent) {
    final absVal = percent.abs().toStringAsFixed(2);
    if (percent > Decimal.zero) return '+$absVal%';
    if (percent < Decimal.zero) return '-$absVal%';
    return '0.00%';
  }

  /// Formats a plain price without the currency symbol (e.g. 2,945.50).
  static String formatPrice(Decimal price) {
    return _inrCompactNumber.format(price.toDouble());
  }
}
