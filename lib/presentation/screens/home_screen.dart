import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/utils/money.dart';
import '../controllers/trading_controller.dart';
import '../widgets/wallet_dialog.dart';
import 'holdings_screen.dart';
import 'market_screen.dart';
import 'orders_screen.dart';
import 'watchlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = const [
      MarketScreen(),
      WatchlistScreen(),
      HoldingsScreen(),
      OrdersScreen(),
    ];

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.candlestick_chart, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              const Text(
                '021 Trading',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
          actions: [
            // Theme Mode Toggle
            IconButton(
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              onPressed: () => controller.toggleTheme(),
            ),
            // Wallet Interactive Badge
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                onTap: () => WalletDialog.show(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        Money.formatPaise(controller.balancePaise),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        body: IndexedStack(
          index: index,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.show_chart),
              selectedIcon: Icon(Icons.show_chart, color: Color(0xFF4F46E5)),
              label: 'Market',
            ),
            NavigationDestination(
              icon: Icon(Icons.visibility_outlined),
              selectedIcon: Icon(Icons.visibility, color: Color(0xFF4F46E5)),
              label: 'Watchlists',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet, color: Color(0xFF4F46E5)),
              label: 'Holdings',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: Color(0xFF4F46E5)),
              label: 'Orders',
            ),
          ],
        ),
      ),
    );
  }
}
