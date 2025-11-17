import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';

import 'package:stock_invest_app/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  await Hive.openBox('portfolioBox');
  runApp(const StockPortfolioApp());
}

class StockPortfolioApp extends StatefulWidget {
  const StockPortfolioApp({super.key});

  @override
  State<StockPortfolioApp> createState() => _StockPortfolioAppState();
}

class _StockPortfolioAppState extends State<StockPortfolioApp> {
  bool isDark = false; // 👈 user toggle state

  void toggleTheme(bool value) {
    setState(() {
      isDark = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "EcoPortfolio",
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light, // 👈 manual toggle

      theme: ThemeData(
        primarySwatch: Colors.green,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.green,
      ),

      // 👉 Main entry page
      // home: HomePage(
      //   isDark: isDark,
      //   onThemeChanged: toggleTheme, // 👈 pass down callback
      // ),

      home: SplashScreen(
        // isDark: isDark,
        onThemeChanged: toggleTheme,
      ),
    );
  }
}
