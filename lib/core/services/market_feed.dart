import 'dart:async';
import 'dart:math';
import '../constants/market_constants.dart';
import '../models/stock.dart';

class MarketFeed {
  MarketFeed({this.stressMode = false}) {
    _prices.addAll(MarketConstants.startingPricesPaise);
    for (final symbol in MarketConstants.stocks) {
      final base = MarketConstants.startingPricesPaise[symbol]!;
      _dayHighs[symbol] = base;
      _dayLows[symbol] = base;
      _volumes[symbol] = 1200000 + _random.nextInt(800000);

      // Generate 30 initial price points for sparkline/chart initialization
      final history = <int>[];
      var curr = (base * 0.992).round();
      for (var i = 0; i < 30; i++) {
        final change = _random.nextInt(160) - 75;
        curr = max(100, curr + change);
        history.add(curr);
        if (curr > _dayHighs[symbol]!) _dayHighs[symbol] = curr;
        if (curr < _dayLows[symbol]!) _dayLows[symbol] = curr;
      }
      history.add(base);
      _history[symbol] = history;
    }
  }

  final bool stressMode;
  final _random = Random(021);
  final _controller = StreamController<Stock>.broadcast();
  final Map<String, int> _prices = {};
  final Map<String, int> _dayHighs = {};
  final Map<String, int> _dayLows = {};
  final Map<String, int> _volumes = {};
  final Map<String, List<int>> _history = {};
  Timer? _timer;
  int _version = 0;

  Stream<Stock> get ticks => _controller.stream;
  Map<String, int> get snapshot => Map.unmodifiable(_prices);
  Map<String, List<int>> get historySnapshot => Map.unmodifiable(_history);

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

    if (next > (_dayHighs[symbol] ?? next)) _dayHighs[symbol] = next;
    if (next < (_dayLows[symbol] ?? next)) _dayLows[symbol] = next;
    _volumes[symbol] = (_volumes[symbol] ?? 1000000) + 15 + _random.nextInt(35);

    final historyList = _history[symbol] ?? [];
    historyList.add(next);
    if (historyList.length > 60) {
      historyList.removeAt(0);
    }
    _history[symbol] = historyList;

    _controller.add(
      Stock(
        symbol: symbol,
        pricePaise: next,
        previousClosePaise: MarketConstants.startingPricesPaise[symbol]!,
        version: _version,
        dayHighPaise: _dayHighs[symbol],
        dayLowPaise: _dayLows[symbol],
        volume: _volumes[symbol] ?? 1450000,
        priceHistory: List.unmodifiable(historyList),
      ),
    );
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}
