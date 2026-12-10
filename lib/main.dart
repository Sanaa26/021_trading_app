import 'package:flutter/material.dart';
import 'app.dart';
import 'core/services/local_storage.dart';
import 'data/repositories/trading_repository.dart';
import 'presentation/controllers/trading_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = LocalStorage();
  await storage.init();

  final repository = TradingRepository(storage);
  final controller = TradingController(repository);
  await controller.init();

  runApp(TradingApp(controller: controller));
}
