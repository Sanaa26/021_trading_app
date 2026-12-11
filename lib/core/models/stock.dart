class Stock {
  const Stock({
    required this.symbol,
    required this.pricePaise,
    required this.previousClosePaise,
    this.version = 0,
    int? dayHighPaise,
    int? dayLowPaise,
    this.volume = 1250480,
    this.priceHistory = const [],
  })  : dayHighPaise = dayHighPaise ?? pricePaise,
        dayLowPaise = dayLowPaise ?? pricePaise;

  final String symbol;
  final int pricePaise;
  final int previousClosePaise;
  final int version;
  final int dayHighPaise;
  final int dayLowPaise;
  final int volume;
  final List<int> priceHistory;

  int get changePaise => pricePaise - previousClosePaise;

  double get changePercent =>
      previousClosePaise == 0 ? 0 : (changePaise / previousClosePaise) * 100;

  int get high52w => (previousClosePaise * 1.25).round();
  int get low52w => (previousClosePaise * 0.82).round();

  Stock copyWith({
    int? pricePaise,
    int? previousClosePaise,
    int? version,
    int? dayHighPaise,
    int? dayLowPaise,
    int? volume,
    List<int>? priceHistory,
  }) {
    final newPrice = pricePaise ?? this.pricePaise;
    return Stock(
      symbol: symbol,
      pricePaise: newPrice,
      previousClosePaise: previousClosePaise ?? this.previousClosePaise,
      version: version ?? this.version,
      dayHighPaise: dayHighPaise ?? (newPrice > this.dayHighPaise ? newPrice : this.dayHighPaise),
      dayLowPaise: dayLowPaise ?? (newPrice < this.dayLowPaise ? newPrice : this.dayLowPaise),
      volume: volume ?? (this.volume + 10),
      priceHistory: priceHistory ?? this.priceHistory,
    );
  }
}
