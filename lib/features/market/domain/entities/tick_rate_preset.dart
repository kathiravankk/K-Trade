/// Configurable tick rates for the mock market data feed.
enum TickRatePreset {
  slow(
    label: 'Slow',
    ticksPerSecondPerStock: 0.5,
    tickIntervalMs: 200,
    description: '0.5/s per stock (5 ticks/s)',
  ),
  normal(
    label: 'Normal',
    ticksPerSecondPerStock: 1.0,
    tickIntervalMs: 100,
    description: '1/s per stock (10 ticks/s)',
  ),
  fast(
    label: 'Fast',
    ticksPerSecondPerStock: 2.0,
    tickIntervalMs: 50,
    description: '2/s per stock (20 ticks/s)',
  ),
  stress(
    label: 'Stress',
    ticksPerSecondPerStock: 5.0,
    tickIntervalMs: 20,
    description: '5/s per stock (50 ticks/s)',
  ),
  extreme(
    label: 'Extreme',
    ticksPerSecondPerStock: 10.0,
    tickIntervalMs: 10,
    description: '10/s per stock (100 ticks/s)',
  );

  const TickRatePreset({
    required this.label,
    required this.ticksPerSecondPerStock,
    required this.tickIntervalMs,
    required this.description,
  });

  final String label;
  final double ticksPerSecondPerStock;
  final int tickIntervalMs;
  final String description;

  int get totalTicksPerSecond => (ticksPerSecondPerStock * 10).round();
}
