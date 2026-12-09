import 'package:decimal/decimal.dart';

/// Metadata for a tradeable stock in the K-Trade universe.
class StockInfo {
  const StockInfo({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.initialPrice,
  });

  final String symbol;
  final String companyName;
  final String sector;
  final Decimal initialPrice;
}

/// Static universe of the 10 supported NSE blue-chip stocks and wallet defaults.
abstract final class StockUniverse {
  static final Decimal initialWalletBalance = Decimal.parse('500000.00');

  static final List<StockInfo> stocks = <StockInfo>[
    StockInfo(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd',
      sector: 'Energy & Retail',
      initialPrice: Decimal.parse('2945.50'),
    ),
    StockInfo(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      sector: 'IT Services',
      initialPrice: Decimal.parse('4120.75'),
    ),
    StockInfo(
      symbol: 'INFY',
      companyName: 'Infosys Ltd',
      sector: 'IT Services',
      initialPrice: Decimal.parse('1865.25'),
    ),
    StockInfo(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Ltd',
      sector: 'Banking',
      initialPrice: Decimal.parse('1742.80'),
    ),
    StockInfo(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Ltd',
      sector: 'Banking',
      initialPrice: Decimal.parse('1298.40'),
    ),
    StockInfo(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      sector: 'Banking',
      initialPrice: Decimal.parse('834.60'),
    ),
    StockInfo(
      symbol: 'ITC',
      companyName: 'ITC Ltd',
      sector: 'FMCG',
      initialPrice: Decimal.parse('478.90'),
    ),
    StockInfo(
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd',
      sector: 'Infrastructure',
      initialPrice: Decimal.parse('3615.00'),
    ),
    StockInfo(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Ltd',
      sector: 'Telecom',
      initialPrice: Decimal.parse('1624.35'),
    ),
    StockInfo(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Ltd',
      sector: 'Banking',
      initialPrice: Decimal.parse('1168.50'),
    ),
  ];

  static final Map<String, StockInfo> bySymbol = <String, StockInfo>{
    for (final stock in stocks) stock.symbol: stock,
  };

  static final List<String> symbols =
      stocks.map((s) => s.symbol).toList(growable: false);
}
