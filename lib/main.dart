import 'package:athar_portfolio/app/portfolio_app.dart';
import 'package:athar_portfolio/core/di/injection_container.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const PortfolioApp());
}
