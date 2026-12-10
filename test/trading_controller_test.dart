import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/services/local_storage.dart';
import 'package:trading_app/data/repositories/trading_repository.dart';
import 'package:trading_app/presentation/controllers/trading_controller.dart';

void main() {
  test('controller exposes ten market stocks', () async {
    final storage = LocalStorage();
    await storage.init();
    final controller = TradingController(TradingRepository(storage));
    await controller.init();

    expect(controller.marketStocks.length, 10);
    expect(controller.marketStocks.map((e) => e.symbol).toSet().length, 10);

    controller.dispose();
  });
}
