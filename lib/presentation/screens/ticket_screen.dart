import 'dart:math';
import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/market_constants.dart';
import '../../core/models/order.dart';
import '../../core/models/stock.dart';
import '../../core/utils/money.dart';
import '../widgets/price_chart.dart';

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.symbol});
  final String symbol;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  OrderSide side = OrderSide.buy;
  final quantityController = TextEditingController(text: '1');
  String? error;
  bool submitting = false;

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  void _setQuantity(double qty) {
    quantityController.text = qty % 1 == 0 ? qty.toInt().toString() : qty.toString();
    setState(() => error = null);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    final companyName = MarketConstants.companyNames[widget.symbol] ?? widget.symbol;

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final stock = controller.priceFor(widget.symbol) ??
            Stock(symbol: widget.symbol, pricePaise: 0, previousClosePaise: 0);
        final price = stock.pricePaise;
        final up = stock.changePaise >= 0;
        final holding = controller.holdingFor(widget.symbol);

        final quantity = double.tryParse(quantityController.text.trim()) ?? 0;
        final projectedValue = (quantity * price).round();

        final isBuy = side == OrderSide.buy;
        final actionColor = isBuy ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text(companyName, style: TextStyle(fontSize: 12, color: theme.hintColor)),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            children: [
              // Interactive Stock Price Chart
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: PriceChart(
                    livePricePaise: price,
                    previousClosePaise: stock.previousClosePaise,
                    recentHistory: stock.priceHistory,
                    isPositive: up,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Existing Position Card (if held in portfolio)
              if (holding != null) ...[
                Card(
                  color: theme.colorScheme.primaryContainer.withOpacity(0.2),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.pie_chart, size: 18, color: Colors.indigo),
                            const SizedBox(width: 8),
                            const Text('Your Position', style: TextStyle(fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Text(
                              '${(holding.quantity * (price - holding.avgCostPaise)) >= 0 ? '+' : ''}${Money.formatPaise((holding.quantity * (price - holding.avgCostPaise)).round())}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: (price >= holding.avgCostPaise)
                                    ? const Color(0xFF00C853)
                                    : const Color(0xFFFF3B30),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _PosStat('Quantity', Money.formatDouble(holding.quantity)),
                            _PosStat('Avg Price', Money.formatPaise(holding.avgCostPaise)),
                            _PosStat('Current Val', Money.formatPaise((holding.quantity * price).round())),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Key Market Statistics Grid
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Key Performance Stats',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _StatTile('Day High', Money.formatPaise(stock.dayHighPaise))),
                          Expanded(child: _StatTile('Day Low', Money.formatPaise(stock.dayLowPaise))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _StatTile('52W High', Money.formatPaise(stock.high52w))),
                          Expanded(child: _StatTile('52W Low', Money.formatPaise(stock.low52w))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _StatTile('Prev Close', Money.formatPaise(stock.previousClosePaise))),
                          Expanded(child: _StatTile('Volume', Money.formatDouble(stock.volume.toDouble()).replaceAll('.00', ''))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Buy/Sell Order Execution Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Order Ticket', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                            'Balance: ${Money.formatPaise(controller.balancePaise)}',
                            style: TextStyle(fontSize: 12, color: theme.hintColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SegmentedButton<OrderSide>(
                        segments: const [
                          ButtonSegment(value: OrderSide.buy, label: Text('BUY STOCK')),
                          ButtonSegment(value: OrderSide.sell, label: Text('SELL STOCK')),
                        ],
                        selected: {side},
                        onSelectionChanged: (val) => setState(() {
                          side = val.first;
                          error = null;
                        }),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: quantityController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Quantity (shares)',
                          hintText: 'Enter quantity',
                          suffixIcon: const Icon(Icons.numbers, size: 20),
                          errorText: error,
                        ),
                        onChanged: (_) => setState(() => error = null),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [1, 5, 10, 50].map((q) {
                          return ActionChip(
                            label: Text('+$q'),
                            onPressed: () {
                              final curr = double.tryParse(quantityController.text) ?? 0;
                              _setQuantity(curr + q);
                            },
                          );
                        }).toList()
                          ..add(
                            ActionChip(
                              label: Text(isBuy ? 'Max Buy' : 'Max Sell'),
                              onPressed: () {
                                if (isBuy) {
                                  if (price > 0) {
                                    final maxShares = (controller.balancePaise / price).floorToDouble();
                                    _setQuantity(max(1.0, maxShares));
                                  }
                                } else {
                                  if (holding != null) {
                                    _setQuantity(holding.quantity);
                                  }
                                }
                              },
                            ),
                          ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Estimated Order Value', style: TextStyle(fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(
                                  Money.formatPaise(projectedValue),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ],
                            ),
                            Icon(
                              isBuy ? Icons.shopping_bag_outlined : Icons.sell_outlined,
                              color: actionColor,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: actionColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: submitting
                              ? null
                              : () async {
                                  final qty = double.tryParse(quantityController.text.trim());
                                  if (qty == null || !qty.isFinite || qty <= 0) {
                                    setState(() => error = 'Enter a valid quantity greater than zero.');
                                    return;
                                  }

                                  setState(() => submitting = true);
                                  final result = await controller.placeOrder(
                                    symbol: widget.symbol,
                                    side: side,
                                    quantity: qty,
                                  );

                                  if (!mounted) return;
                                  setState(() {
                                    submitting = false;
                                    error = result;
                                  });

                                  if (result == null) {
                                    await Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => _ConfirmationScreen(
                                          symbol: widget.symbol,
                                          side: side,
                                          quantity: qty,
                                          pricePaise: controller.priceFor(widget.symbol)!.pricePaise,
                                        ),
                                      ),
                                    );
                                  }
                                },
                          child: Text(
                            submitting ? 'Executing Trade…' : 'CONFIRM ${isBuy ? 'BUY' : 'SELL'} ORDER',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PosStat extends StatelessWidget {
  const _PosStat(this.label, this.val);
  final String label;
  final String val;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(val, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      );
}

class _ConfirmationScreen extends StatelessWidget {
  const _ConfirmationScreen({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
  });

  final String symbol;
  final OrderSide side;
  final double quantity;
  final int pricePaise;

  @override
  Widget build(BuildContext context) {
    final isBuy = side == OrderSide.buy;
    final total = (quantity * pricePaise).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Trade Executed')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 72, color: Color(0xFF00C853)),
                  const SizedBox(height: 18),
                  Text(
                    '${isBuy ? 'BUY' : 'SELL'} ORDER EXECUTED',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    symbol,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Executed Units:'),
                      Text(Money.formatDouble(quantity), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Execution Price:'),
                      Text(Money.formatPaise(pricePaise), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Value:'),
                      Text(Money.formatPaise(total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Trading'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
