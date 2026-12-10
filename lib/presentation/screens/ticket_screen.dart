import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/models/order.dart';
import '../../core/utils/money.dart';

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.symbol});
  final String symbol;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  OrderSide side = OrderSide.buy;
  final quantityController = TextEditingController();
  String? error;
  bool submitting = false;

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final stock = controller.priceFor(widget.symbol);
        final price = stock?.pricePaise ?? 0;
        final quantity = double.tryParse(quantityController.text.trim()) ?? 0;
        final projected = (quantity * price).round();

        return Scaffold(
          appBar: AppBar(title: Text('${side == OrderSide.buy ? 'Buy' : 'Sell'} ${widget.symbol}')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.symbol, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Live LTP', style: Theme.of(context).textTheme.labelLarge),
                      Text(
                        Money.formatPaise(price),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text('Available balance: ${Money.formatPaise(controller.balancePaise)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SegmentedButton<OrderSide>(
                segments: const [
                  ButtonSegment(value: OrderSide.buy, label: Text('BUY')),
                  ButtonSegment(value: OrderSide.sell, label: Text('SELL')),
                ],
                selected: {side},
                onSelectionChanged: (value) => setState(() {
                  side = value.first;
                  error = null;
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  hintText: 'e.g. 2 or 0.5',
                  errorText: error,
                ),
                onChanged: (_) => setState(() => error = null),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  title: const Text('Order value'),
                  subtitle: Text('Calculated at submission using current LTP'),
                  trailing: Text(
                    Money.formatPaise(projected),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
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
                child: Text(submitting ? 'Submitting…' : 'Place ${side == OrderSide.buy ? 'Buy' : 'Sell'} Order'),
              ),
            ],
          ),
        );
      },
    );
  }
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
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmed')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 72, color: Colors.green),
              const SizedBox(height: 18),
              Text(
                '${side == OrderSide.buy ? 'BUY' : 'SELL'} $symbol',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('${Money.formatDouble(quantity)} units @ ${Money.formatPaise(pricePaise)}'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
