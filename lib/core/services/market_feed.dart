import 'dart:async';
import 'dart:math';
import '../constants/market_constants.dart';
import '../models/stock.dart';

class MarketFeed {
  MarketFeed({this.stressMode = false}) {
    _prices.addAll(MarketConstants.startingPricesPaise);
  }

  final bool stressMode;
  final _random = Random(021);
  final _controller = StreamController<Stock>.broadcast();
  final Map<String, int> _prices = {};
  Timer? _timer;
  int _version = 0;

  Stream<Stock> get ticks => _controller.stream;
  Map<String, int> get snapshot => Map.unmodifiable(_prices);

  void start() {
    if (_timer != null) return;
    _timer = Timer.periodic(
      stressMode ? MarketConstants.stressTickInterval : MarketConstants.tickInterval,
      (_) => _emitTick(),
    );
  }

  void _emitTick() {
    final symbol = MarketConstants.stocks[_random.nextInt(MarketConstants.stocks.length)];
    final current = _prices[symbol]!;
    final maxMove = max(50, (current * 0.0015).round());
    var delta = _random.nextInt(maxMove * 2 + 1) - maxMove;
    if (delta == 0) delta = 1;

    final next = max(100, current + delta);
    _prices[symbol] = next;
    _version++;

    _controller.add(
      Stock(
        symbol: symbol,
        pricePaise: next,
        previousClosePaise: MarketConstants.startingPricesPaise[symbol]!,
        version: _version,
      ),
    );
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}
