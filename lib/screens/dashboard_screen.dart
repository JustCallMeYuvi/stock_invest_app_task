import 'package:flutter/material.dart';
import 'package:stock_invest_app/models/stock_trend.dart';
import 'package:stock_invest_app/models/trend_point.dart';
import 'package:stock_invest_app/screens/stock_details_screen.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class DashboardScreen extends StatefulWidget {
  final List<Map<String, dynamic>> portfolio;
  // final bool isDark;
  final Function(bool) onThemeChanged;

  const DashboardScreen(
      {super.key,
      required this.portfolio,
      // required this.isDark,
      required this.onThemeChanged});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.portfolio != widget.portfolio) {
      setState(() {});
    }
  }

// Track historical CO₂ emissions trends for companies.
  // List<TrendPoint> get portfolioTrend {
  //   Map<int, List<double>> yearlyValues = {};

  //   for (var stock in widget.portfolio) {
  //     List<dynamic> trend = stock["trend"] ?? [];

  //     for (var entry in trend) {
  //       int year = (entry["year"] as num).toInt();
  //       double co2 = (entry["co2"] as num).toDouble();

  //       yearlyValues.putIfAbsent(year, () => []);
  //       yearlyValues[year]!.add(co2);
  //     }
  //   }

  //   List<TrendPoint> finalList = [];

  //   yearlyValues.forEach((year, values) {
  //     double avg = values.reduce((a, b) => a + b) / values.length;
  //     finalList.add(TrendPoint(year, avg)); // <-- ✔ FIXED (int year)
  //   });

  //   finalList.sort((a, b) => a.year.compareTo(b.year));

  //   return finalList;
  // }

  // All stocks trend
  //Track historical CO₂ emissions trends for companies.

  List<StockTrend> get allStockTrends {
    List<StockTrend> trends = [];

    for (var stock in widget.portfolio) {
      List<dynamic> rawTrend = stock["trend"] ?? [];

      List<TrendPoint> points = rawTrend.map<TrendPoint>((e) {
        return TrendPoint(
          (e["year"] as num).toInt(), // SAFE INT
          (e["co2"] as num).toDouble(), // SAFE DOUBLE
        );
      }).toList();

      trends.add(StockTrend(stock["symbol"], points));
    }

    return trends;
  }

  // List<Co2Data> dummyTrendList = [
  //   Co2Data("Mon", 3.5),
  //   Co2Data("Tue", 4.1),
  //   Co2Data("Wed", 3.8),
  //   Co2Data("Thu", 4.5),
  //   Co2Data("Fri", 4.0),
  //   Co2Data("Sat", 3.9),
  //   Co2Data("Sun", 4.2),
  // ];

  // =========================
  // HELPERS FOR COLORS
  // =========================

  Color getGreenScoreColor(double score) {
    if (score >= 70) return Colors.green;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  Color getCo2Color(double co2) {
    if (co2 <= 2.5) return Colors.green;
    if (co2 <= 4.0) return Colors.orange;
    return Colors.red;
  }

  // =========================
  // CALCULATIONS
  // =========================

  double get totalPortfolioValue {
    double sum = 0;
    for (var stock in widget.portfolio) {
      sum += (stock['price'] as num).toDouble() * stock['shares'];
    }
    return sum;
  }

  double get totalCo2Impact {
    double sum = 0;
    for (var stock in widget.portfolio) {
      sum += (stock['co2'] as num).toDouble();
    }
    return sum;
  }

  double get greenScore {
    if (widget.portfolio.isEmpty) return 0;

    double totalValue = totalPortfolioValue;
    if (totalValue == 0) return 0;

    double weightedCo2 = 0;

    for (var stock in widget.portfolio) {
      double price = (stock['price'] as num).toDouble();
      int shares = stock['shares'];
      double co2 = (stock['co2'] as num).toDouble();

      double stockValue = price * shares;
      double weight = stockValue / totalValue;

      weightedCo2 += co2 * weight;
    }

    double maxEmissions = 10.0;
    double score = (1 - (weightedCo2 / maxEmissions)) * 100;

    return score.clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    double chartHeight = 220 + (widget.portfolio.length * 40);

    bool isDark = Theme.of(context).brightness == Brightness.dark;
    // Sort stocks — highest CO2 first
    final sortedPortfolio = [...widget.portfolio];
    sortedPortfolio
        .sort((a, b) => (b['co2'] as num).compareTo((a['co2'] as num)));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightGreen,
        title: const Text("Dashboard"),
        centerTitle: true,
        actions: [
          Row(
            children: [
              Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                color: Colors.white,
              ),
              // Switch(
              //   value: widget.isDark,
              //   onChanged: widget.onThemeChanged, // 🔥 global theme change
              // ),
              Switch(
                value: isDark,
                onChanged: (value) {
                  widget.onThemeChanged(value); // ✔ update global theme
                },
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =========================
            // TOTAL PORTFOLIO VALUE
            // =========================
            _buildCard(
              title: "Total Portfolio Value",
              value: "\$${totalPortfolioValue.toStringAsFixed(2)}",
              icon: Icons.account_balance_wallet,
            ),
            const SizedBox(height: 16),

            // =========================
            // TOTAL CO₂ IMPACT
            // =========================
            _buildCard(
              title: "Total CO₂ Impact",
              value: "${totalCo2Impact.toStringAsFixed(2)} tons",
              icon: Icons.cloud,
            ),

            const SizedBox(height: 20),

            // =========================
            // GREEN SCORE (PREMIUM)
            // =========================
            Center(
              child: Column(
                children: [
                  const Text(
                    "Green Score",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: greenScore / 100),
                    duration: const Duration(seconds: 1),
                    builder: (context, value, child) {
                      return SizedBox(
                        height: 170,
                        width: 170,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // ⭐ Background faint ring
                            CircularProgressIndicator(
                              value: 1,
                              strokeWidth: 14,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.grey.shade300),
                            ),

                            // ⭐ Gradient Foreground Ring
                            ShaderMask(
                              shaderCallback: (rect) {
                                return const SweepGradient(
                                  startAngle: 0.0,
                                  endAngle: 3.14 * 2,
                                  colors: [
                                    Color(0xFF43A047), // dark green
                                    Color(0xFF66BB6A), // light green
                                    Color(0xFF26A69A), // teal
                                    Color(0xFF1E88E5), // eco blue
                                    Color(0xFF43A047),
                                  ],
                                  stops: [0.0, 0.25, 0.5, 0.75, 1],
                                ).createShader(rect);
                              },
                              child: CircularProgressIndicator(
                                value: value,
                                strokeWidth: 14,
                                backgroundColor: Colors.transparent,
                                valueColor:
                                    const AlwaysStoppedAnimation(Colors.white),
                              ),
                            ),

                            // ⭐ Inner circle
                            Container(
                              height: 105,
                              width: 105,
                              decoration: BoxDecoration(
                                color:
                                    Theme.of(context).scaffoldBackgroundColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.07),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  )
                                ],
                              ),
                              alignment: Alignment.center,

                              // Percentage text
                              child: Text(
                                "${greenScore.toStringAsFixed(1)}%",
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: getGreenScoreColor(greenScore),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),
            // 📊 Shows historical CO₂ emission trends for all companies added to the portfolio
            const Text(
              "Portfolio CO₂ Trend",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Container(
              height: chartHeight,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    spreadRadius: 2,
                  )
                ],
              ),
              child: SfCartesianChart(
                primaryXAxis: const CategoryAxis(),
                title: const ChartTitle(text: "5-Year CO₂ Trend"),
                legend: const Legend(
                    isVisible: true, position: LegendPosition.bottom),
                series: [
                  for (var trend in allStockTrends)
                    LineSeries<TrendPoint, String>(
                      name: trend.symbol,
                      dataSource: trend.points,
                      xValueMapper: (TrendPoint p, _) => p.year.toString(),
                      yValueMapper: (TrendPoint p, _) => p.co2,
                      width: 3,
                      markerSettings: const MarkerSettings(isVisible: true),
                    )
                ],
              ),
            ),

            const SizedBox(height: 30),

            // =========================
            // BREAKDOWN PER STOCK
            // =========================
            const Text(
              "Breakdown per Stock",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: sortedPortfolio.length,
              itemBuilder: (context, index) {
                final stock = sortedPortfolio[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor:
                          getCo2Color((stock['co2'] as num).toDouble())
                              .withOpacity(0.15),
                      child: Text(
                        stock['symbol'][0],
                        style: TextStyle(
                          fontSize: 20,
                          color: getCo2Color((stock['co2'] as num).toDouble()),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      stock['symbol'],
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            "Price: \$${stock['price']} • Shares: ${stock['shares']}"),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.cloud,
                                size: 16,
                                color: getCo2Color(
                                    (stock['co2'] as num).toDouble())),
                            const SizedBox(width: 6),
                            Text(
                              "CO₂: ${(stock['co2']).toString()} tons",
                              style: TextStyle(
                                color: getCo2Color(
                                    (stock['co2'] as num).toDouble()),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StockDetailsScreen(
                            stockName: stock['symbol'],
                            price: (stock['price'] as num).toDouble(),
                            co2: (stock['co2'] as num).toDouble(),
                            esgScore: (stock['esg'] as num).toDouble(),
                            rating: stock['rating'].toString(),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // CUSTOM CARD UI
  // =========================
  Widget _buildCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, size: 40),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                Text(value,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
