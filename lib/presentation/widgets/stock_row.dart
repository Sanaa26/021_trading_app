import 'package:flutter/material.dart';
import '../../core/models/stock.dart';
import '../../core/utils/money.dart';
import 'update_flash.dart';

class StockRow extends StatelessWidget {
  const StockRow({
    super.key,
    required this.stock,
    this.onTap,
  });

  final Stock stock;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final up = stock.changePaise >= 0;
    return Card(
      child: ListTile(
        onTap: onTap,
        dense: true,
        title: Text(
          stock.symbol,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${up ? '+' : ''}${(stock.changePaise / 100.0).toStringAsFixed(2)}  (${up ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%)',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            UpdateFlash(up: stock.version == 0 ? true : up),
            const SizedBox(width: 10),
            Text(
              Money.formatPaise(stock.pricePaise),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
