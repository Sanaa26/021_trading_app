import 'package:flutter/material.dart';
import '../controllers/trading_controller.dart';
import '../../app.dart';
import 'market_screen.dart';
import 'watchlist_screen.dart';
import 'holdings_screen.dart';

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
    final pages = [
      const MarketScreen(),
      const WatchlistScreen(),
      const HoldingsScreen(),
    ];

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Scaffold(
        appBar: AppBar(
          title: const Text('021 Trading'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: Text(
                  'Wallet ${controller.balancePaise / 100.0}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
        body: pages[index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Market'),
            NavigationDestination(icon: Icon(Icons.visibility_outlined), label: 'Watchlists'),
            NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Holdings'),
          ],
        ),
      ),
    );
  }
}
