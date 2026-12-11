import 'dart:math';
import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/market_constants.dart';
import '../../core/models/holding.dart';
import '../../core/utils/money.dart';
import '../controllers/trading_controller.dart';
import 'ticket_screen.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final holdings = controller.sortedHoldings;

        if (holdings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.pie_chart_outline,
                  size: 64,
                  color: theme.hintColor.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Portfolio is Empty',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Place a buy order on any stock to build your portfolio.',
                  style: TextStyle(color: theme.hintColor),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 30),
          children: [
            _SummaryCard(controller: controller),
            _AllocationBar(controller: controller),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Text(
                    'Positions (${holdings.length})',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text('Sort: ', style: TextStyle(fontSize: 12, color: theme.hintColor)),
                      DropdownButton<HoldingSort>(
                        value: controller.holdingSort,
                        underline: const SizedBox.shrink(),
                        isDense: true,
                        onChanged: (value) {
                          if (value != null) controller.setHoldingSort(value);
                        },
                        items: const [
                          DropdownMenuItem(value: HoldingSort.pnl, child: Text('P&L', style: TextStyle(fontSize: 13))),
                          DropdownMenuItem(value: HoldingSort.symbol, child: Text('Symbol', style: TextStyle(fontSize: 13))),
                          DropdownMenuItem(value: HoldingSort.value, child: Text('Value', style: TextStyle(fontSize: 13))),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            for (final holding in holdings)
              _HoldingCard(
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
    final pnlColor = positive ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Portfolio Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: pnlColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${positive ? '+' : ''}${controller.totalPnlPercent.toStringAsFixed(2)}%',
                    style: TextStyle(color: pnlColor, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _Metric('Total Invested', controller.totalInvested)),
                Expanded(child: _Metric('Current Value', controller.currentValue)),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Profit & Loss', style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  '${positive ? '+' : ''}${Money.formatPaise(pnl.round())}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: pnlColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AllocationBar extends StatelessWidget {
  const _AllocationBar({required this.controller});
  final TradingController controller;

  static const colors = [
    Color(0xFF6366F1),
    Color(0xFF06B6D4),
    Color(0xFF10B981),
    Color(0xFFA855F7),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
  ];

  @override
  Widget build(BuildContext context) {
    final holdings = controller.holdings;
    final totalVal = controller.currentValue;

    if (totalVal <= 0 || holdings.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Asset Allocation',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    for (var i = 0; i < holdings.length; i++) ...[
                      Builder(builder: (_) {
                        final h = holdings[i];
                        final ltp = controller.priceFor(h.symbol)?.pricePaise ?? h.avgCostPaise;
                        final val = h.quantity * ltp;
                        final flex = max(1, ((val / totalVal) * 100).round());
                        return Expanded(
                          flex: flex,
                          child: Container(color: colors[i % colors.length]),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (var i = 0; i < holdings.length; i++) ...[
                  Builder(builder: (_) {
                    final h = holdings[i];
                    final ltp = controller.priceFor(h.symbol)?.pricePaise ?? h.avgCostPaise;
                    final val = h.quantity * ltp;
                    final pct = (val / totalVal * 100).toStringAsFixed(1);
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: colors[i % colors.length],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${h.symbol} ($pct%)',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    );
                  }),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.paise);
  final String label;
  final double paise;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(
            Money.formatPaise(paise.round()),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      );
}

class _HoldingCard extends StatelessWidget {
  const _HoldingCard({required this.holding, required this.onTap});
  final Holding holding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final stock = controller.priceFor(holding.symbol);
    final ltp = stock?.pricePaise ?? holding.avgCostPaise;
    final companyName = MarketConstants.companyNames[holding.symbol] ?? holding.symbol;

    final current = holding.quantity * ltp;
    final invested = holding.quantity * holding.avgCostPaise;
    final pnl = current - invested;
    final pnlPercent = invested == 0 ? 0 : pnl / invested * 100;
    final positive = pnl >= 0;
    final pnlColor = positive ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        holding.symbol,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        companyName,
                        style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${positive ? '+' : ''}${Money.formatPaise(pnl.round())}',
                        style: TextStyle(color: pnlColor, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${positive ? '+' : ''}${pnlPercent.toStringAsFixed(2)}%',
                        style: TextStyle(color: pnlColor, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _HoldingDetail('Quantity', Money.formatDouble(holding.quantity)),
                  _HoldingDetail('Avg Price', Money.formatPaise(holding.avgCostPaise)),
                  _HoldingDetail('LTP', Money.formatPaise(ltp)),
                  _HoldingDetail('Current Value', Money.formatPaise(current.round())),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoldingDetail extends StatelessWidget {
  const _HoldingDetail(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      );
}
