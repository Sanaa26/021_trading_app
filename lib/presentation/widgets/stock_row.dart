import 'package:flutter/material.dart';
import '../../core/constants/market_constants.dart';
import '../../core/models/stock.dart';
import '../../core/utils/money.dart';
import 'sparkline_chart.dart';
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
    final companyName = MarketConstants.companyNames[stock.symbol] ?? stock.symbol;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SparklineChart(
                  data: stock.priceHistory,
                  isPositive: up,
                  width: 54,
                  height: 22,
                ),
              ),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        UpdateFlash(up: stock.version == 0 ? true : up),
                        const SizedBox(width: 6),
                        Text(
                          Money.formatPaise(stock.pricePaise),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${up ? '+' : ''}${(stock.changePaise / 100.0).toStringAsFixed(2)} (${up ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%)',
                      style: TextStyle(
                        fontSize: 12,
                        color: up ? const Color(0xFF00C853) : const Color(0xFFFF3B30),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
