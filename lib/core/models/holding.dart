class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgCostPaise,
  });

  final String symbol;
  final double quantity;
  final int avgCostPaise;

  Holding copyWith({double? quantity, int? avgCostPaise}) {
    return Holding(
      symbol: symbol,
      quantity: quantity ?? this.quantity,
      avgCostPaise: avgCostPaise ?? this.avgCostPaise,
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'avgCostPaise': avgCostPaise,
      };

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      avgCostPaise: json['avgCostPaise'] as int,
    );
  }
}
