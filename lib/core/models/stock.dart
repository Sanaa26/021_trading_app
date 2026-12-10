class Stock {
  const Stock({
    required this.symbol,
    required this.pricePaise,
    required this.previousClosePaise,
    this.version = 0,
  });

  final String symbol;
  final int pricePaise;
  final int previousClosePaise;
  final int version;

  int get changePaise => pricePaise - previousClosePaise;

  double get changePercent =>
      previousClosePaise == 0 ? 0 : (changePaise / previousClosePaise) * 100;

  Stock copyWith({
    int? pricePaise,
    int? previousClosePaise,
    int? version,
  }) {
    return Stock(
      symbol: symbol,
      pricePaise: pricePaise ?? this.pricePaise,
      previousClosePaise: previousClosePaise ?? this.previousClosePaise,
      version: version ?? this.version,
    );
  }
}
