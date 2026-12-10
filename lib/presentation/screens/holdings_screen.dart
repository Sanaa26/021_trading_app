import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/models/holding.dart';
import '../../core/utils/money.dart';
import '../controllers/trading_controller.dart';
import 'ticket_screen.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final holdings = controller.sortedHoldings;

        if (holdings.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance_wallet_outlined, size: 60),
                SizedBox(height: 12),
                Text('No holdings yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Place a buy order to build your portfolio.'),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            _SummaryCard(controller: controller),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  const Text('Holdings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  DropdownButton<HoldingSort>(
                    value: controller.holdingSort,
                    onChanged: (value) {
                      if (value != null) controller.setHoldingSort(value);
                    },
                    items: const [
                      DropdownMenuItem(value: HoldingSort.pnl, child: Text('P&L')),
                      DropdownMenuItem(value: HoldingSort.symbol, child: Text('Symbol')),
                      DropdownMenuItem(value: HoldingSort.value, child: Text('Value')),
                    ],
                  ),
                ],
              ),
            ),
            for (final holding in holdings)
              _HoldingRow(
                holding: holding,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => TicketScreen(symbol: holding.symbol)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.controller});
  final TradingController controller;

  @override
  Widget build(BuildContext context) {
    final pnl = controller.totalPnl;
    final positive = pnl >= 0;
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Portfolio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _Metric('Invested', controller.totalInvested)),
                Expanded(child: _Metric('Current', controller.currentValue)),
                Expanded(child: _Metric('P&L', pnl, positive: positive)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${positive ? '+' : ''}${Money.formatPaise(pnl.round())} • ${positive ? '+' : ''}${controller.totalPnlPercent.toStringAsFixed(2)}%',
              style: TextStyle(color: positive ? Colors.green : Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.paise, {this.positive});
  final String label;
  final double paise;
  final bool? positive;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(
            Money.formatPaise(paise.round()),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: positive == null ? null : (positive! ? Colors.green : Colors.red),
            ),
          ),
        ],
      );
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({required this.holding, required this.onTap});
  final Holding holding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final ltp = controller.priceFor(holding.symbol)?.pricePaise ?? holding.avgCostPaise;
    final current = holding.quantity * ltp;
    final invested = holding.quantity * holding.avgCostPaise;
    final pnl = current - invested;
    final pnlPercent = invested == 0 ? 0 : pnl / invested * 100;
    final positive = pnl >= 0;

    return Card(
      child: ListTile(
        onTap: onTap,
        title: Row(
          children: [
            Text(holding.symbol, style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            Text(
              '${positive ? '+' : ''}${Money.formatPaise(pnl.round())}',
              style: TextStyle(color: positive ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        subtitle: Text(
          'Qty ${holding.quantity} • Avg ${Money.formatPaise(holding.avgCostPaise)} • LTP ${Money.formatPaise(ltp)}',
        ),
        trailing: Text(
          '${positive ? '+' : ''}${pnlPercent.toStringAsFixed(2)}%',
          style: TextStyle(color: positive ? Colors.green : Colors.red),
        ),
      ),
    );
  }
}
