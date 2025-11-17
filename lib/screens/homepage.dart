import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:stock_invest_app/screens/dashboard_screen.dart';
import 'package:stock_invest_app/screens/portfolio_screen.dart';

class HomePage extends StatefulWidget {
  final Function(bool) onThemeChanged;

  const HomePage({
    super.key,
    required this.onThemeChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  List<Map<String, dynamic>> portfolio = [];
  late Box portfolioBox;

  @override
  void initState() {
    super.initState();
    loadPortfolio();
  }

  void loadPortfolio() {
    portfolioBox = Hive.box('portfolioBox');
    final rawList = portfolioBox.get('stocks', defaultValue: []);

    setState(() {
      portfolio = rawList.map<Map<String, dynamic>>((item) {
        return Map<String, dynamic>.from(item);
      }).toList();
    });
  }

  void refreshPortfolio() => loadPortfolio();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = [
      DashboardScreen(
        portfolio: portfolio,
        onThemeChanged: widget.onThemeChanged,
      ),
      PortfolioScreen(onPortfolioUpdated: refreshPortfolio),
    ];

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        selectedItemColor: isDark ? Colors.white : Colors.green,
        unselectedItemColor: isDark ? Colors.grey : Colors.black54,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: "Portfolio",
          ),
        ],
      ),
    );
  }
}
