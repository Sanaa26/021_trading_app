import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/utils/money.dart';
import '../controllers/trading_controller.dart';
import '../widgets/stock_row.dart';
import 'ticket_screen.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final stocks = controller.filteredMarketStocks;
        final nifty = controller.niftyIndex;
        final niftyChange = controller.niftyChangePercent;
        final sensex = controller.sensexIndex;
        final isNiftyUp = niftyChange >= 0;

        return ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 30),
          children: [
            // Market Indices Header Card
            Card(
              margin: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.show_chart, size: 20, color: Color(0xFF4F46E5)),
                        const SizedBox(width: 8),
                        const Text(
                          'Indian Market Indices',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C853).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              CircleAvatar(
                                radius: 3,
                                backgroundColor: Color(0xFF00C853),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'LIVE 200ms',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00C853),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _IndexWidget(
                            name: 'NIFTY 50',
                            value: nifty,
                            changePercent: niftyChange,
                            isUp: isNiftyUp,
                          ),
                        ),
                        Container(height: 38, width: 1, color: theme.dividerColor),
                        Expanded(
                          child: _IndexWidget(
                            name: 'SENSEX',
                            value: sensex,
                            changePercent: niftyChange,
                            isUp: isNiftyUp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar & Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: TextField(
                onChanged: controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search stocks, symbols, or companies...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: controller.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => controller.setSearchQuery(''),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Filter Pills (All, Gainers, Losers)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All Stocks',
                    selected: controller.marketFilter == MarketFilter.all,
                    onTap: () => controller.setMarketFilter(MarketFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Top Gainers',
                    icon: Icons.trending_up,
                    selectedColor: const Color(0xFF00C853),
                    selected: controller.marketFilter == MarketFilter.gainers,
                    onTap: () => controller.setMarketFilter(MarketFilter.gainers),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Top Losers',
                    icon: Icons.trending_down,
                    selectedColor: const Color(0xFFFF3B30),
                    selected: controller.marketFilter == MarketFilter.losers,
                    onTap: () => controller.setMarketFilter(MarketFilter.losers),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Stocks List Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  Text(
                    'Market Watch (${stocks.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    'Price / Chg',
                    style: TextStyle(fontSize: 12, color: theme.hintColor),
                  ),
                ],
              ),
            ),

            if (stocks.isEmpty)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 48, color: theme.hintColor),
                      const SizedBox(height: 12),
                      Text(
                        'No matching stocks found for "${controller.searchQuery}"',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.hintColor),
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final stock in stocks)
                StockRow(
                  stock: stock,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TicketScreen(symbol: stock.symbol)),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _IndexWidget extends StatelessWidget {
  const _IndexWidget({
    required this.name,
    required this.value,
    required this.changePercent,
    required this.isUp,
  });

  final String name;
  final double value;
  final double changePercent;
  final bool isUp;

  @override
  Widget build(BuildContext context) {
    final color = isUp ? const Color(0xFF00C853) : const Color(0xFFFF3B30);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 2),
          Text(
            Money.formatDouble(value),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 2),
          Text(
            '${isUp ? '+' : ''}${changePercent.toStringAsFixed(2)}%',
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = selectedColor ?? theme.colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? activeColor.withOpacity(0.18) : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? activeColor : theme.dividerColor,
            width: selected ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? activeColor : theme.hintColor,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                color: selected ? activeColor : theme.textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
