import 'package:flutter/material.dart';
import 'presentation/controllers/trading_controller.dart';
import 'presentation/screens/home_screen.dart';
import 'theme/app_theme.dart';

class TradingApp extends StatelessWidget {
  const TradingApp({super.key, required this.controller});

  final TradingController controller;

  @override
  Widget build(BuildContext context) {
    return AppControllerScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: '021 Trading',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: controller.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}

class AppControllerScope extends InheritedWidget {
  const AppControllerScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final TradingController controller;

  static TradingController of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppControllerScope>()!.controller;
  }

  @override
  bool updateShouldNotify(AppControllerScope oldWidget) => controller != oldWidget.controller;
}
