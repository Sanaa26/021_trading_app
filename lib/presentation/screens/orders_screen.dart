import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/models/order.dart';
import '../../core/utils/money.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String selectedFilter = 'ALL'; // 'ALL', 'BUY', 'SELL'

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final allOrders = controller.orders;

        final filteredOrders = switch (selectedFilter) {
          'BUY' => allOrders.where((o) => o.side == OrderSide.buy).toList(),
          'SELL' => allOrders.where((o) => o.side == OrderSide.sell).toList(),
          _ => allOrders,
        };

        final buyCount = allOrders.where((o) => o.side == OrderSide.buy).length;
        final sellCount = allOrders.where((o) => o.side == OrderSide.sell).length;

        if (allOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 64,
                  color: theme.hintColor.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No orders executed yet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your buy and sell trade executions will appear here.',
                  style: TextStyle(color: theme.hintColor),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 30),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Executed Orders',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total ${allOrders.length} trades recorded',
                        style: TextStyle(fontSize: 13, color: theme.hintColor),
                      ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'ALL', label: Text('All (${allOrders.length})')),
                  ButtonSegment(value: 'BUY', label: Text('Buy ($buyCount)')),
                  ButtonSegment(value: 'SELL', label: Text('Sell ($sellCount)')),
                ],
                selected: {selectedFilter},
                onSelectionChanged: (val) => setState(() => selectedFilter = val.first),
              ),
            ),
            const SizedBox(height: 12),
            if (filteredOrders.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No $selectedFilter orders found.',
                    style: TextStyle(color: theme.hintColor),
                  ),
                ),
              )
            else
              for (final order in filteredOrders)
                _OrderCard(order: order),
          ],
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  String _formatDate(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final second = date.second.toString().padLeft(2, '0');
    return '${date.day}/${date.month}/${date.year} $hour:$minute:$second';
  }

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: sideColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isBuy ? 'BUY' : 'SELL',
                    style: TextStyle(
                      color: sideColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  order.symbol,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'EXECUTED',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quantity', style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 2),
                    Text(
                      Money.formatDouble(order.quantity),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('Exec. Price', style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 2),
                    Text(
                      Money.formatPaise(order.executionPricePaise),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Order Value', style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 2),
                    Text(
                      Money.formatPaise(order.orderValuePaise),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: Theme.of(context).hintColor),
                const SizedBox(width: 6),
                Text(
                  _formatDate(order.createdAt),
                  style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
                ),
                const Spacer(),
                Text(
                  'ID: #${order.id.substring(order.id.length - 6)}',
                  style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
