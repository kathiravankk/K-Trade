enum OrderSide {
  buy,
  sell;

  String get label => this == OrderSide.buy ? 'BUY' : 'SELL';
}
