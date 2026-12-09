enum HoldingsSortOption {
  pnlDesc('P&L (High-Low)'),
  valueDesc('Value (High-Low)'),
  symbolAsc('Symbol (A-Z)');

  const HoldingsSortOption(this.label);

  final String label;
}
