import 'package:flutter/material.dart';
import 'package:k_trade/app.dart';
import 'package:k_trade/core/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final locator = await ServiceLocator.init();
  runApp(KTradeApp(locator: locator));
}
