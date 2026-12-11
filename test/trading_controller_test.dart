import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/core/models/order.dart';
import 'package:trading_app/core/services/local_storage.dart';
import 'package:trading_app/data/repositories/trading_repository.dart';
import 'package:trading_app/presentation/controllers/trading_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('controller exposes ten market stocks', () async {
    final storage = LocalStorage();
    await storage.init();
    final controller = TradingController(TradingRepository(storage));
    await controller.init();

    expect(controller.marketStocks.length, 10);
    expect(controller.marketStocks.map((e) => e.symbol).toSet().length, 10);

    controller.dispose();
  });

  test('deposit and withdraw funds update balance', () async {
    final storage = LocalStorage();
    await storage.init();
    final controller = TradingController(TradingRepository(storage));
    await controller.init();

    final initialBalance = controller.balancePaise;
    await controller.depositFunds(50000);
    expect(controller.balancePaise, initialBalance + 50000);

    final withdrawError = await controller.withdrawFunds(20000);
    expect(withdrawError, isNull);
    expect(controller.balancePaise, initialBalance + 30000);

    controller.dispose();
  });

  test('placing buy order updates holdings and orders history', () async {
    final storage = LocalStorage();
    await storage.init();
    final controller = TradingController(TradingRepository(storage));
    await controller.init();

    final initialOrdersCount = controller.orders.length;
    final err = await controller.placeOrder(
      symbol: 'RELIANCE',
      side: OrderSide.buy,
      quantity: 2,
    );

    expect(err, isNull);
    expect(controller.orders.length, initialOrdersCount + 1);
    expect(controller.orders.first.symbol, 'RELIANCE');
    expect(controller.orders.first.side, OrderSide.buy);
    expect(controller.holdingFor('RELIANCE')?.quantity, 2.0);

    controller.dispose();
  });
}
