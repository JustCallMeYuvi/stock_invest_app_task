import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:stock_invest_app/screens/stock_details_screen.dart';
import 'add_stock_screen.dart';

class PortfolioScreen extends StatefulWidget {
  final Function onPortfolioUpdated;
  const PortfolioScreen({super.key, required this.onPortfolioUpdated});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  late Box portfolioBox;
  List<Map<String, dynamic>> portfolio = [];

  @override
  void initState() {
    super.initState();
    portfolioBox = Hive.box('portfolioBox');
    loadPortfolio();
  }

  // void loadPortfolio() {
  //   portfolio = List<Map<String, dynamic>>.from(
  //     portfolioBox.get('stocks', defaultValue: []),
  //   );
  //   setState(() {});
  // }

  void loadPortfolio() {
    final rawList = portfolioBox.get('stocks', defaultValue: []);

    portfolio = rawList.map<Map<String, dynamic>>((item) {
      return Map<String, dynamic>.from(item);
    }).toList();

    setState(() {});
  }

  void savePortfolio() {
    portfolioBox.put('stocks', portfolio);
  }

  double get totalValue {
    double sum = 0;
    for (var stock in portfolio) {
      sum += stock['price'] * stock['shares'];
    }
    return sum;
  }


  void addStockToPortfolio(
    String symbol,
    int shares,
    double price,
    double co2,
    double esg,
    String rating,
    List<dynamic> trend, // ⭐ ADD THIS FOR TREND CHARTS
  ) {
    portfolio.add({
      "symbol": symbol,
      "shares": shares,
      "price": price,
      "co2": co2, // DOUBLE
      "esg": esg, // DOUBLE
      "rating": rating,
      "trend": trend, // ⭐ SAVE TREND
    });

    portfolioBox.put('stocks', portfolio);
    widget.onPortfolioUpdated();
    setState(() {});
  }


  void deleteStock(int index) {
    portfolio.removeAt(index);
    savePortfolio();

    widget.onPortfolioUpdated(); // 🔥 notify parent → Dashboard reload
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightGreen,
        title: const Text("My Portfolio"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddStockScreen(
                onAddStock: addStockToPortfolio,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Total value card
            Card(
              child: Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                child: Column(
                  children: [
                    const Text("Total Portfolio Value",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Text(
                      "\$${totalValue.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: portfolio.isEmpty
                  ? const Center(
                      child: Text(
                      "No stocks added yet.\nClick + to add.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ))
                  : ListView.builder(
                      itemCount: portfolio.length,
                      itemBuilder: (context, index) {
                        final stock = portfolio[index];

                        return Dismissible(
                          key: UniqueKey(),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Delete Stock"),
                                content: Text(
                                    "Are you sure you want to delete ${stock['symbol']}?"),
                                actions: [
                                  TextButton(
                                    child: const Text("NO"),
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                  ),
                                  TextButton(
                                    child: const Text("YES"),
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (direction) {
                            deleteStock(index);
                          },
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete,
                                color: Colors.white, size: 30),
                          ),
                          child: Card(
                            elevation: 3,
                            child: ListTile(
                              title: Text(stock['symbol'],
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                  "Shares: ${stock['shares']} • Price: \$${stock['price']}"),
                              trailing: Text(
                                "\$${(stock['shares'] * stock['price']).toStringAsFixed(2)}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => StockDetailsScreen(
                                      stockName: stock['symbol'],
                                      price: (stock['price'] as num).toDouble(),
                                      co2: (stock['co2'] as num).toDouble(),
                                      esgScore:
                                          (stock['esg'] as num).toDouble(),
                                      rating: stock['rating'].toString(),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
