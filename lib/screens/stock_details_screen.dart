import 'package:flutter/material.dart';

class StockDetailsScreen extends StatelessWidget {
  final String stockName;
  final double price;
  final double co2;
  // final int esgScore;
  final double esgScore;

  final String rating;

  const StockDetailsScreen({
    super.key,
    required this.stockName,
    required this.price,
    required this.co2,
    required this.esgScore,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightGreen,
        title: Text("Stock Details"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // =============================
            // STOCK BASIC INFO CARD
            // =============================
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        stockName,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Current Price: \$$price",
                        style: const TextStyle(
                          fontSize: 22,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // =============================
            // CARBON FOOTPRINT CARD
            // =============================
            _stockinfoCard(
              title: "CO₂ Emission",
              value: "$co2 tons / year",
              icon: Icons.cloud_outlined,
            ),

            const SizedBox(height: 20),

            // =============================
            // ESG SCORE CARD
            // =============================
            _stockinfoCard(
              title: "ESG Score",
              value: "${esgScore.toStringAsFixed(1)} / 100",
              icon: Icons.eco,
            ),

            const SizedBox(height: 20),

            // =============================
            // SUSTAINABILITY RATING
            // =============================
            _stockinfoCard(
              title: "Sustainability Rating",
              value: rating,
              icon: Icons.energy_savings_leaf,
            ),

            const SizedBox(height: 30),

            // =============================
            // SUGGESTIONS SECTION
            // =============================
            if (co2 > 4.0)
              Card(
                color:
                    isDark ? Colors.red.withOpacity(0.20) : Colors.red.shade50,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        "⚠ High Emission Stock",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.red.shade300 : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Consider replacing this with more eco-friendly alternatives like TSLA, NIO, or ADBE.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // COMMON CARD WIDGET
  Widget _stockinfoCard(
      {required String title, required String value, required IconData icon}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.green.shade700),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
