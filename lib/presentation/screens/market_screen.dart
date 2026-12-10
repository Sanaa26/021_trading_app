import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/utils/money.dart';
import '../widgets/stock_row.dart';
import 'ticket_screen.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final stocks = controller.marketStocks;
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 20),
          itemCount: stocks.length + 1,
          itemBuilder: (_, index) {
            if (index == 0) {
              return const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Live Market', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Single shared mock feed • ticks every 200 ms'),
                  ],
                ),
              );
            }
            final stock = stocks[index - 1];
            return StockRow(
              stock: stock,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TicketScreen(symbol: stock.symbol)),
              ),
            );
          },
        );
      },
    );
  }
}
