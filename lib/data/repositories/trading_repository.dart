import 'dart:convert';
import '../../core/constants/market_constants.dart';
import '../../core/models/holding.dart';
import '../../core/models/order.dart';
import '../../core/models/watchlist.dart';
import '../../core/services/local_storage.dart';

class TradingRepository {
  TradingRepository(this.storage);

  final LocalStorage storage;

  static const _watchlistsKey = 'watchlists';
  static const _holdingsKey = 'holdings';
  static const _ordersKey = 'orders';
  static const _balanceKey = 'balancePaise';

  List<Watchlist> loadWatchlists() {
    final rows = storage.getJsonList(_watchlistsKey);
    return rows.map(Watchlist.fromJson).toList();
  }

  Future<void> saveWatchlists(List<Watchlist> value) {
    return storage.setJsonList(
      _watchlistsKey,
      value.map((e) => e.toJson()).toList(),
    );
  }

  List<Holding> loadHoldings() {
    final rows = storage.getJsonList(_holdingsKey);
    return rows.map(Holding.fromJson).toList();
  }

  Future<void> saveHoldings(List<Holding> value) {
    return storage.setJsonList(
      _holdingsKey,
      value.map((e) => e.toJson()).toList(),
    );
  }

  List<Order> loadOrders() {
    final rows = storage.getJsonList(_ordersKey);
    return rows.map(Order.fromJson).toList();
  }

  Future<void> saveOrders(List<Order> value) {
    return storage.setJsonList(
      _ordersKey,
      value.map((e) => e.toJson()).toList(),
    );
  }

  int loadBalancePaise() =>
      storage.getInt(_balanceKey) ?? MarketConstants.defaultWalletPaise;

  Future<void> saveBalancePaise(int value) => storage.setInt(_balanceKey, value);
}
