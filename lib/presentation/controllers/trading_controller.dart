import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/market_constants.dart';
import '../../core/models/holding.dart';
import '../../core/models/order.dart';
import '../../core/models/stock.dart';
import '../../core/models/watchlist.dart';
import '../../core/services/market_feed.dart';
import '../../data/repositories/trading_repository.dart';

enum HoldingSort { pnl, symbol, value }
enum MarketFilter { all, gainers, losers }

class TradingController extends ChangeNotifier {
  TradingController(this.repository);

  final TradingRepository repository;
  final MarketFeed feed = MarketFeed();
  StreamSubscription<Stock>? _subscription;

  final Map<String, Stock> _prices = {};
  List<Watchlist> watchlists = [];
  List<Holding> holdings = [];
  List<Order> orders = [];
  int balancePaise = 0;
  HoldingSort holdingSort = HoldingSort.pnl;

  ThemeMode themeMode = ThemeMode.system;
  String searchQuery = '';
  MarketFilter marketFilter = MarketFilter.all;

  Stock? priceFor(String symbol) => _prices[symbol];

  Future<void> init() async {
    _prices.addAll(
      MarketConstants.startingPricesPaise.map(
        (key, value) => MapEntry(
          key,
          Stock(
            symbol: key,
            pricePaise: value,
            previousClosePaise: value,
          ),
        ),
      ),
    );

    watchlists = repository.loadWatchlists();
    if (watchlists.isEmpty) {
      const defaultList = Watchlist(
        id: 'default_1',
        name: 'NIFTY Top Pick',
        symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK'],
      );
      watchlists = [defaultList];
      await repository.saveWatchlists(watchlists);
    }

    holdings = repository.loadHoldings();
    orders = repository.loadOrders();
    balancePaise = repository.loadBalancePaise();

    _subscription = feed.ticks.listen((tick) {
      _prices[tick.symbol] = tick;
      notifyListeners();
    });
    feed.start();
    notifyListeners();
  }

  List<Stock> get marketStocks => MarketConstants.stocks
      .map((symbol) => _prices[symbol] ?? Stock(symbol: symbol, pricePaise: 100, previousClosePaise: 100))
      .toList(growable: false);

  List<Stock> get filteredMarketStocks {
    var stocks = marketStocks;
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      stocks = stocks.where((s) {
        final symbolMatch = s.symbol.toLowerCase().contains(q);
        final nameMatch = (MarketConstants.companyNames[s.symbol] ?? '').toLowerCase().contains(q);
        return symbolMatch || nameMatch;
      }).toList();
    }

    switch (marketFilter) {
      case MarketFilter.gainers:
        return stocks.where((s) => s.changePaise > 0).toList()
          ..sort((a, b) => b.changePercent.compareTo(a.changePercent));
      case MarketFilter.losers:
        return stocks.where((s) => s.changePaise < 0).toList()
          ..sort((a, b) => a.changePercent.compareTo(b.changePercent));
      case MarketFilter.all:
        return stocks;
    }
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void setMarketFilter(MarketFilter filter) {
    marketFilter = filter;
    notifyListeners();
  }

  void toggleTheme() {
    if (themeMode == ThemeMode.dark) {
      themeMode = ThemeMode.light;
    } else {
      themeMode = ThemeMode.dark;
    }
    notifyListeners();
  }

  // Calculated Market Indices (NIFTY 50 and SENSEX)
  double get niftyIndex {
    double base = 24200.0;
    double weightedChangeSum = 0.0;
    for (final s in marketStocks) {
      weightedChangeSum += s.changePercent;
    }
    final avgChange = marketStocks.isEmpty ? 0 : weightedChangeSum / marketStocks.length;
    return base * (1 + avgChange / 100);
  }

  double get niftyChangePercent {
    double weightedChangeSum = 0.0;
    for (final s in marketStocks) {
      weightedChangeSum += s.changePercent;
    }
    return marketStocks.isEmpty ? 0 : weightedChangeSum / marketStocks.length;
  }

  double get sensexIndex {
    double base = 79400.0;
    return base * (1 + niftyChangePercent / 100);
  }

  double get totalInvested =>
      holdings.fold(0, (sum, h) => sum + h.quantity * h.avgCostPaise);

  double get currentValue => holdings.fold(
        0,
        (sum, h) => sum + h.quantity * (_prices[h.symbol]?.pricePaise ?? h.avgCostPaise),
      );

  double get totalPnl => currentValue - totalInvested;

  double get totalPnlPercent =>
      totalInvested == 0 ? 0 : totalPnl / totalInvested * 100;

  List<Holding> get sortedHoldings {
    final list = [...holdings];
    list.sort((a, b) {
      switch (holdingSort) {
        case HoldingSort.symbol:
          return a.symbol.compareTo(b.symbol);
        case HoldingSort.value:
          final av = a.quantity * (_prices[a.symbol]?.pricePaise ?? a.avgCostPaise);
          final bv = b.quantity * (_prices[b.symbol]?.pricePaise ?? b.avgCostPaise);
          return bv.compareTo(av);
        case HoldingSort.pnl:
          final ap = a.quantity * ((_prices[a.symbol]?.pricePaise ?? a.avgCostPaise) - a.avgCostPaise);
          final bp = b.quantity * ((_prices[b.symbol]?.pricePaise ?? b.avgCostPaise) - b.avgCostPaise);
          return bp.compareTo(ap);
      }
    });
    return list;
  }

  Future<void> depositFunds(int amountPaise) async {
    if (amountPaise <= 0) return;
    balancePaise += amountPaise;
    await repository.saveBalancePaise(balancePaise);
    notifyListeners();
  }

  Future<String?> withdrawFunds(int amountPaise) async {
    if (amountPaise <= 0) return 'Invalid amount';
    if (amountPaise > balancePaise) return 'Insufficient wallet balance';
    balancePaise -= amountPaise;
    await repository.saveBalancePaise(balancePaise);
    notifyListeners();
    return null;
  }

  Future<void> createWatchlist(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    watchlists = [...watchlists, Watchlist(id: id, name: clean, symbols: [])];
    await repository.saveWatchlists(watchlists);
    notifyListeners();
  }

  Future<void> renameWatchlist(String id, String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;
    watchlists = [
      for (final w in watchlists)
        if (w.id == id) w.copyWith(name: clean) else w,
    ];
    await repository.saveWatchlists(watchlists);
    notifyListeners();
  }

  Future<void> deleteWatchlist(String id) async {
    watchlists = watchlists.where((w) => w.id != id).toList();
    await repository.saveWatchlists(watchlists);
    notifyListeners();
  }

  Future<void> addToWatchlist(String id, String symbol) async {
    watchlists = [
      for (final w in watchlists)
        if (w.id == id && !w.symbols.contains(symbol))
          w.copyWith(symbols: [...w.symbols, symbol])
        else
          w,
    ];
    await repository.saveWatchlists(watchlists);
    notifyListeners();
  }

  Future<void> removeFromWatchlist(String id, String symbol) async {
    watchlists = [
      for (final w in watchlists)
        if (w.id == id)
          w.copyWith(symbols: w.symbols.where((s) => s != symbol).toList())
        else
          w,
    ];
    await repository.saveWatchlists(watchlists);
    notifyListeners();
  }

  Future<void> reorderWatchlist(String id, int oldIndex, int newIndex) async {
    final index = watchlists.indexWhere((w) => w.id == id);
    if (index < 0) return;
    final current = [...watchlists[index].symbols];
    if (newIndex > oldIndex) newIndex -= 1;
    final item = current.removeAt(oldIndex);
    current.insert(newIndex, item);
    watchlists[index] = watchlists[index].copyWith(symbols: current);
    await repository.saveWatchlists(watchlists);
    notifyListeners();
  }

  Holding? holdingFor(String symbol) {
    for (final h in holdings) {
      if (h.symbol == symbol) return h;
    }
    return null;
  }

  Future<String?> placeOrder({
    required String symbol,
    required OrderSide side,
    required double quantity,
  }) async {
    if (!quantity.isFinite || quantity <= 0) return 'Quantity must be greater than zero.';
    final price = _prices[symbol]?.pricePaise;
    if (price == null) return 'Price is unavailable. Please try again.';

    final orderValue = (quantity * price).round();

    if (side == OrderSide.buy) {
      if (orderValue > balancePaise) {
        return 'Insufficient balance. Available balance is ${balancePaise ~/ 100}.';
      }

      final existing = holdingFor(symbol);
      if (existing == null) {
        holdings = [
          ...holdings,
          Holding(symbol: symbol, quantity: quantity, avgCostPaise: price),
        ];
      } else {
        final oldCost = existing.quantity * existing.avgCostPaise;
        final newCost = quantity * price;
        final newQty = existing.quantity + quantity;
        final avg = ((oldCost + newCost) / newQty).round();
        holdings = [
          for (final h in holdings)
            h.symbol == symbol
                ? h.copyWith(quantity: newQty, avgCostPaise: avg)
                : h,
        ];
      }
      balancePaise -= orderValue;
    } else {
      final existing = holdingFor(symbol);
      if (existing == null || quantity > existing.quantity + 0.0000001) {
        return 'Sell quantity exceeds your holding.';
      }
      final remaining = existing.quantity - quantity;
      if (remaining <= 0.0000001) {
        holdings = holdings.where((h) => h.symbol != symbol).toList();
      } else {
        holdings = [
          for (final h in holdings)
            h.symbol == symbol ? h.copyWith(quantity: remaining) : h,
        ];
      }
      balancePaise += orderValue;
    }

    final order = Order(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPricePaise: price,
      orderValuePaise: orderValue,
      createdAt: DateTime.now(),
    );
    orders = [order, ...orders];

    await Future.wait([
      repository.saveHoldings(holdings),
      repository.saveOrders(orders),
      repository.saveBalancePaise(balancePaise),
    ]);

    notifyListeners();
    return null;
  }

  void setHoldingSort(HoldingSort sort) {
    holdingSort = sort;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    feed.dispose();
    super.dispose();
  }
}
