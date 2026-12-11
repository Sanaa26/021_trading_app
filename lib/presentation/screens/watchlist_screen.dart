import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/market_constants.dart';
import '../../core/models/stock.dart';
import '../../core/models/watchlist.dart';
import '../../core/utils/money.dart';
import '../widgets/stock_row.dart';
import 'ticket_screen.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  int activeIndex = 0;

  Future<void> _create(BuildContext context) async {
    final controller = AppControllerScope.of(context);
    final text = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Create New Watchlist'),
        content: TextField(
          controller: text,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Watchlist Name',
            hintText: 'e.g. Banking, Tech Stocks',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, text.text), child: const Text('Create')),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) {
      await controller.createWatchlist(name);
      setState(() => activeIndex = controller.watchlists.length - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        if (controller.watchlists.isEmpty) {
          return _EmptyWatchlists(onCreate: () => _create(context));
        }

        if (activeIndex >= controller.watchlists.length) {
          activeIndex = controller.watchlists.length - 1;
        }

        final currentWatchlist = controller.watchlists[activeIndex];

        return ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 30),
          children: [
            // Watchlists Selector Chips Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  for (var i = 0; i < controller.watchlists.length; i++) ...[
                    ChoiceChip(
                      label: Text(controller.watchlists[i].name),
                      selected: activeIndex == i,
                      onSelected: (selected) {
                        if (selected) setState(() => activeIndex = i);
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                  IconButton.filledTonal(
                    icon: const Icon(Icons.add, size: 18),
                    tooltip: 'New Watchlist',
                    onPressed: () => _create(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            _WatchlistCard(watchlist: currentWatchlist),
          ],
        );
      },
    );
  }
}

class _EmptyWatchlists extends StatelessWidget {
  const _EmptyWatchlists({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.visibility_outlined, size: 64, color: Colors.indigo),
            const SizedBox(height: 16),
            const Text('No Watchlists Found', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Create custom watchlists to track your favorite stocks.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Create Watchlist'),
            ),
          ],
        ),
      );
}

class _WatchlistCard extends StatelessWidget {
  const _WatchlistCard({required this.watchlist});
  final Watchlist watchlist;

  Future<void> _rename(BuildContext context) async {
    final controller = AppControllerScope.of(context);
    final text = TextEditingController(text: watchlist.name);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename Watchlist'),
        content: TextField(controller: text, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, text.text), child: const Text('Save')),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) {
      await controller.renameWatchlist(watchlist.id, name);
    }
  }

  Future<void> _addStock(BuildContext context) async {
    final controller = AppControllerScope.of(context);
    final availableSymbols = controller.marketStocks
        .map((s) => s.symbol)
        .where((s) => !watchlist.symbols.contains(s))
        .toList();

    if (availableSymbols.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All available market stocks are already in this watchlist.')),
      );
      return;
    }

    String searchQuery = '';

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (_, setSheetState) {
          final filtered = availableSymbols.where((sym) {
            final q = searchQuery.toLowerCase();
            final name = MarketConstants.companyNames[sym] ?? sym;
            return sym.toLowerCase().contains(q) || name.toLowerCase().contains(q);
          }).toList();

          return Container(
            height: MediaQuery.of(sheetContext).size.height * 0.7,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(sheetContext).dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Add Stock to Watchlist',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search stock symbol or company name...',
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                  onChanged: (q) => setSheetState(() => searchQuery = q),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, index) {
                      final sym = filtered[index];
                      final stock = controller.priceFor(sym);
                      final name = MarketConstants.companyNames[sym] ?? sym;
                      return ListTile(
                        title: Text(sym, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (stock != null)
                              Text(
                                Money.formatPaise(stock.pricePaise),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            const SizedBox(width: 8),
                            const Icon(Icons.add_circle_outline, color: Colors.indigo),
                          ],
                        ),
                        onTap: () => Navigator.pop(sheetContext, sym),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (selected != null) {
      await controller.addToWatchlist(watchlist.id, selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      watchlist.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${watchlist.symbols.length} tracking stocks',
                      style: TextStyle(fontSize: 12, color: theme.hintColor),
                    ),
                  ],
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: () => _addStock(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Stock'),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'rename') await _rename(context);
                    if (value == 'delete') await controller.deleteWatchlist(watchlist.id);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Rename')])),
                    PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 12),
          if (watchlist.symbols.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.playlist_add, size: 48, color: theme.hintColor),
                    const SizedBox(height: 12),
                    const Text('Watchlist is Empty'),
                    const SizedBox(height: 4),
                    Text(
                      'Tap "Add Stock" to start tracking prices.',
                      style: TextStyle(fontSize: 12, color: theme.hintColor),
                    ),
                  ],
                ),
              ),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: watchlist.symbols.length,
              onReorder: (oldIndex, newIndex) =>
                  controller.reorderWatchlist(watchlist.id, oldIndex, newIndex),
              itemBuilder: (_, index) {
                final symbol = watchlist.symbols[index];
                final stock = controller.priceFor(symbol) ??
                    Stock(symbol: symbol, pricePaise: 0, previousClosePaise: 0);

                return Dismissible(
                  key: ValueKey('${watchlist.id}-$symbol'),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: const Color(0xFFFF3B30).withValues(alpha: 0.18),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('Remove', style: TextStyle(color: Color(0xFFFF3B30), fontWeight: FontWeight.bold)),
                        SizedBox(width: 8),
                        Icon(Icons.delete_outline, color: Color(0xFFFF3B30)),
                      ],
                    ),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => controller.removeFromWatchlist(watchlist.id, symbol),
                  child: StockRow(
                    key: ValueKey('${watchlist.id}-row-$symbol'),
                    stock: stock,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TicketScreen(symbol: symbol)),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
