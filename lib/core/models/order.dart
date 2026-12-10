enum OrderSide { buy, sell }

class Order {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.orderValuePaise,
    required this.createdAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final double quantity;
  final int executionPricePaise;
  final int orderValuePaise;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side.name,
        'quantity': quantity,
        'executionPricePaise': executionPricePaise,
        'orderValuePaise': orderValuePaise,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: OrderSide.values.byName(json['side'] as String),
      quantity: (json['quantity'] as num).toDouble(),
      executionPricePaise: json['executionPricePaise'] as int,
      orderValuePaise: json['orderValuePaise'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
