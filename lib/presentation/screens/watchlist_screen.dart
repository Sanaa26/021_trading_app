import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/models/watchlist.dart';
import '../widgets/stock_row.dart';
import 'ticket_screen.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final controller = AppControllerScope.of(context);
    final text = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New watchlist'),
        content: TextField(
          controller: text,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, text.text), child: const Text('Create')),
        ],
      ),
    );
    if (name != null) await controller.createWatchlist(name);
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
        return ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 30),
          children: [
            for (final watchlist in controller.watchlists)
              _WatchlistCard(watchlist: watchlist),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: () => _create(context),
                icon: const Icon(Icons.add),
                label: const Text('Create watchlist'),
              ),
            ),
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
            const Icon(Icons.visibility_outlined, size: 56),
            const SizedBox(height: 12),
            const Text('No watchlists yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: onCreate, icon: const Icon(Icons.add), label: const Text('Create watchlist')),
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
        title: const Text('Rename watchlist'),
        content: TextField(controller: text, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, text.text), child: const Text('Save')),
        ],
      ),
    );
    if (name != null) await controller.renameWatchlist(watchlist.id, name);
  }

  Future<void> _add(BuildContext context) async {
    final controller = AppControllerScope.of(context);
    final available = controller.marketStocks
        .map((s) => s.symbol)
        .where((s) => !watchlist.symbols.contains(s))
        .toList();
    final symbol = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: ListView(
          children: [
            const ListTile(title: Text('Add stock', style: TextStyle(fontWeight: FontWeight.bold))),
            for (final s in available)
              ListTile(
                title: Text(s),
                trailing: const Icon(Icons.add),
                onTap: () => Navigator.pop(context, s),
              ),
          ],
        ),
      ),
    );
    if (symbol != null) await controller.addToWatchlist(watchlist.id, symbol);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text(watchlist.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${watchlist.symbols.length} stocks'),
            trailing: PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'rename') await _rename(context);
                if (value == 'delete') await controller.deleteWatchlist(watchlist.id);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
          if (watchlist.symbols.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Empty watchlist — add stocks to start tracking.'),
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
                final stock = controller.priceFor(symbol)!;
                return Dismissible(
                  key: ValueKey('${watchlist.id}-$symbol'),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: Colors.red.shade100,
                    child: const Icon(Icons.delete),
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
          Padding(
            padding: const EdgeInsets.all(12),
            child: OutlinedButton.icon(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add),
              label: const Text('Add stock'),
            ),
          ),
        ],
      ),
    );
  }
}
