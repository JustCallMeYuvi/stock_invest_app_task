import 'package:flutter/material.dart';
import 'package:stock_invest_app/services/YahooSearchService%20.dart';

import 'package:stock_invest_app/services/esg_api_service.dart';
import 'package:stock_invest_app/services/stock_api_service.dart';

class AddStockScreen extends StatefulWidget {
  final Function(
    String symbol,
    int shares,
    double price,
    double co2,
    double esgScore,
    String rating,
    List<dynamic> trend,
  ) onAddStock;

  const AddStockScreen({super.key, required this.onAddStock});

  @override
  State<AddStockScreen> createState() => _AddStockScreenState();
}

class _AddStockScreenState extends State<AddStockScreen> {
  final TextEditingController stockController = TextEditingController();
  final TextEditingController sharesController = TextEditingController();
  TextEditingController? autoCompleteController;

  List<Map<String, dynamic>> searchResults = [];
  String? selectedAlternative; // alternative high-emission investments.
  bool isLoading = false;
  bool stockError = false;
  bool sharesError = false;
  String? stockErrorMessage;

  // -------------------------------------
  // STOCK SEARCH (Yahoo Finance)
  // -------------------------------------
  // void searchStocks(String query) async {
  //   if (query.isEmpty) {
  //     setState(() => searchResults = []);
  //     return;
  //   }

  //   var results = await YahooSearchService().searchSymbols(query);

  //   setState(() => searchResults = results);

  //   // ❌ If no results → show alert dialog
  //   if (results.isEmpty) {
  //     showDialog(
  //       context: context,
  //       builder: (_) => AlertDialog(
  //         title: const Text("Invalid Stock"),
  //         content: const Text("Please enter a valid stock."),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: const Text("OK"),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }

  void searchStocks(String query) async {
  if (query.isEmpty) {
    setState(() {
      searchResults = [];
      stockError = true;
      stockErrorMessage = "Please enter a stock name";  // 🔥 EMPTY FIELD
    });
    return;
  }

  var results = await YahooSearchService().searchSymbols(query);

  setState(() {
    searchResults = results;

    if (results.isEmpty) {
      stockError = true;
      stockErrorMessage = "Invalid stock name";  // 🔥 INVALID SYMBOL
    } else {
      stockError = false;
      stockErrorMessage = null;                    // 🔥 CLEAR ERROR
    }
  });
}



  void addStockFunction() async {
    String symbol = stockController.text.trim();
    String sharesText = sharesController.text.trim();

    // 1️⃣ Validations
    // if (symbol.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text("Please enter a stock")),
    //   );
    //   return;
    // }

    if (symbol.isEmpty) {
      setState(() => stockError = true);
      return;
    }

    // if (sharesText.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text("Please enter number of shares")),
    //   );
    //   return;
    // }

    if (sharesText.isEmpty) {
      setState(() => sharesError = true);
      return;
    }

    // int shares = int.tryParse(sharesText) ?? 0;
    // if (shares <= 0) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text("Shares must be greater than 0")),
    //   );
    //   return;
    // }

    // Validation for ZERO or NEGATIVE shares
    int shares = int.tryParse(sharesText) ?? 0;
    if (shares <= 0) {
      setState(() => sharesError = true);
      return;
    }

    // 2️⃣ Check if valid stock symbol
    bool isValid = true;
    try {
      await StockApiService().fetchStockPrice(symbol);
    } catch (e) {
      isValid = false;
    }

    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PLease enter valid stock !")),
      );
      return;
    }
    // 2️⃣ Start loading and disable edits
    setState(() => isLoading = true);

    try {
      // 3️⃣ Fetch Stock Price
      double price = await StockApiService().fetchStockPrice(symbol);

      // 4️⃣ Fetch ESG + CO2
      var esg = await EsgApiService().fetchEsg(symbol);

      // 5️⃣ Add to portfolio
      widget.onAddStock(
        symbol,
        shares,
        price,
        esg["co2"],
        esg["esg"],
        esg["rating"], esg["trend"], // ⭐ ADD THIS
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }

    // 6️⃣ End loading
    setState(() => isLoading = false);
  }

  // -------------------------------------
  // UI
  // -------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightGreen,
        title: const Text("Add Stock"),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Search Stock",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                // TextField(
                //   controller: stockController,
                //   enabled: !isLoading,
                //   decoration: InputDecoration(
                //     hintText: "Enter Stock (ex: AAPL)",
                //     prefixIcon: const Icon(Icons.search),
                //     border: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(12),
                //     ),
                //   ),
                //   onChanged: searchStocks,
                // ),

                Autocomplete<Map<String, dynamic>>(
                  displayStringForOption: (item) => item["symbol"],
                  optionsBuilder: (TextEditingValue value) async {
                    if (value.text.isEmpty) {
                      return const Iterable<Map<String, dynamic>>.empty();
                    }

                    var results =
                        await YahooSearchService().searchSymbols(value.text);

                    return results;
                  },
                  onSelected: (item) {
                    stockController.text = item["symbol"];

                    List<String> highEmission = [
                      "XOM",
                      "CVX",
                      "BP",
                      "AMZN",
                      "WMT"
                    ];
                    Map<String, List<String>> alternatives = {
                      "XOM": ["TSLA", "NIO", "ENPH"],
                      "CVX": ["TSLA", "FSLR"],
                      "BP": ["NEE", "PLUG"],
                      "AMZN": ["AAPL", "MSFT"],
                      "WMT": ["COST", "TGT"],
                    };

                    String symbol = item["symbol"];

                    Future.delayed(const Duration(milliseconds: 200), () {
                      if (!mounted) return;

                      if (highEmission.contains(symbol)) {
                        _showHighEmissionSheet(symbol, alternatives[symbol]!);
                      }
                    });
                  },
                  // fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                  //   autoCompleteController =
                  //       controller; // 👈 STORE UI controller
                  //   return TextField(
                  //     controller: controller,
                  //     focusNode: focusNode,
                  //     decoration: InputDecoration(
                  //       hintText: "Search Stocks (AAPL, TSLA...)",
                  //       prefixIcon: const Icon(Icons.search),
                  //       border: OutlineInputBorder(
                  //         borderRadius: BorderRadius.circular(12),
                  //       ),
                  //     ),
                  //     // 👇 THIS IS THE MAIN FIX YOU ASKED
                  //     onChanged: (value) {
                  //       searchStocks(value); // <– your function works here
                  //     },
                  //   );
                  // },

                  fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                    autoCompleteController = controller;

                    return StatefulBuilder(
                      builder: (context, setInner) {
                        // return TextField(
                        //   controller: controller,
                        //   focusNode: focusNode,
                        //   decoration: InputDecoration(
                        //     hintText: "Search Stocks (AAPL, TSLA...)",
                        //     prefixIcon: const Icon(Icons.search),

                        //     // 🔥 ERROR MESSAGE
                        //     errorText:
                        //         stockError ? "Please enter a stock name" : null,

                        //     // 🔥 Borders
                        //     enabledBorder: OutlineInputBorder(
                        //       borderRadius: BorderRadius.circular(12),
                        //       borderSide: BorderSide(
                        //         color: stockError ? Colors.red : Colors.grey,
                        //         width: 1.5,
                        //       ),
                        //     ),
                        //     focusedBorder: OutlineInputBorder(
                        //       borderRadius: BorderRadius.circular(12),
                        //       borderSide: BorderSide(
                        //         color: stockError ? Colors.red : Colors.green,
                        //         width: 2,
                        //       ),
                        //     ),
                        //     errorBorder: OutlineInputBorder(
                        //       borderRadius: BorderRadius.circular(12),
                        //       borderSide:
                        //           const BorderSide(color: Colors.red, width: 2),
                        //     ),
                        //     focusedErrorBorder: OutlineInputBorder(
                        //       borderRadius: BorderRadius.circular(12),
                        //       borderSide:
                        //           const BorderSide(color: Colors.red, width: 2),
                        //     ),
                        //   ),
                        //   onChanged: (value) {
                        //     setState(() {
                        //       stockError = value.isEmpty;
                        //     });

                        //     setInner(() {}); // 🔥 VERY IMPORTANT
                        //     searchStocks(value);
                        //   },
                        // );

                        return TextField(
  controller: controller,
  focusNode: focusNode,
  decoration: InputDecoration(
    hintText: "Search Stocks (AAPL, TSLA...)",
    prefixIcon: const Icon(Icons.search),

    errorText: stockError ? stockErrorMessage : null,

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: stockError ? Colors.red : Colors.grey,
        width: 1.5,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: stockError ? Colors.red : Colors.green,
        width: 2,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 2),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 2),
    ),
  ),

  onChanged: (value) {
    stockError = false;        // remove error when typing
    stockErrorMessage = null;
    searchStocks(value);
  },
);

                      },
                    );
                  },

                  optionsViewBuilder: (context, onSelected, options) {
                    List<String> highEmission = [
                      "XOM",
                      "CVX",
                      "BP",
                      "AMZN",
                      "WMT"
                    ];

                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.92,
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final item = options.elementAt(index);
                              final symbol = item["symbol"];

                              bool isHigh = highEmission.contains(symbol);

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      isHigh ? Colors.red : Colors.green,
                                  child: Text(
                                    symbol[0],
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Text(
                                      symbol,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isHigh
                                            ? Colors.red
                                            : Colors.green.shade800,
                                      ),
                                    ),
                                    const SizedBox(width: 6),

                                    // ⚠ High Emission Badge
                                    if (isHigh)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade100,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          "⚠ High CO₂",
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),

                                    // 🍃 Low emission badge
                                    if (!isHigh)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade100,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          "🍃 Eco",
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                subtitle: Text(
                                  item["name"] ?? "",
                                  style: const TextStyle(fontSize: 13),
                                ),
                                onTap: () => onSelected(item),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 10),
                if (searchResults.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      itemCount: searchResults.length,
                      itemBuilder: (context, index) {
                        final item = searchResults[index];

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.green,
                              child: Text(item["symbol"][0],
                                  style: const TextStyle(color: Colors.white)),
                            ),
                            title: Text(item["symbol"],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(item["name"] ?? "",
                                style: const TextStyle(fontSize: 13)),
                            trailing:
                                const Icon(Icons.add, color: Colors.green),
                            onTap: () {
                              stockController.text = item["symbol"];
                              setState(() => searchResults = []);
                              List<String> highEmission = [
                                "XOM",
                                "CVX",
                                "BP",
                                "AMZN",
                                "WMT"
                              ];

                              Map<String, List<String>> alternatives = {
                                "XOM": ["TSLA", "NIO", "ENPH"],
                                "CVX": ["TSLA", "FSLR"],
                                "BP": ["NEE", "PLUG"],
                                "AMZN": ["AAPL", "MSFT"],
                                "WMT": ["COST", "TGT"]
                              };

                              String symbol = item["symbol"];

                              // 🚀 Delay bottom sheet to avoid widget disposal crash
                              Future.delayed(const Duration(milliseconds: 200),
                                  () {
                                if (!mounted) return;

                                if (highEmission.contains(symbol)) {
                                  _showHighEmissionSheet(
                                      symbol, alternatives[symbol]!);
                                }
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 20),
                const Text("Number of Shares",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: sharesController,
                  enabled: !isLoading,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "Enter Shares (ex: 10)",
                    prefixIcon: const Icon(Icons.numbers),
                    errorText: sharesError ? "Enter number of shares" : null,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: sharesError ? Colors.red : Colors.grey,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: sharesError ? Colors.red : Colors.green,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      sharesError = value.isEmpty;
                    });
                  },
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : addStockFunction,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child:
                        const Text("Add Stock", style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  void _showHighEmissionSheet(String symbol, List<String> alternatives) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 5,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 5,
                  width: 55,
                  decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.warning_amber_rounded,
                        color: Colors.red, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "$symbol is a High-Emission Stock",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                "Eco-Friendly Alternatives",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: alternatives.map((alt) {
                  return GestureDetector(
                    onTap: () {
                      selectedAlternative = alt; // 🔥 store selected alt
                      setState(() {}); // refresh highlight
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        // color: Colors.green.withOpacity(0.12),
                        color: selectedAlternative == alt
                            ? Colors.green.withOpacity(0.25)
                            : Colors.green.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selectedAlternative == alt
                              ? Colors.green
                              : Colors.green.shade300,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.eco, color: Colors.green, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            alt,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  // onPressed: () {
                  //   // 1️⃣ If user selected an alternative → replace symbol
                  //   if (selectedAlternative != null) {
                  //     stockController.text = selectedAlternative!;
                  //   }

                  //   // 2️⃣ Clear selection
                  //   selectedAlternative = null;

                  //   // 3️⃣ Close bottom sheet
                  //   Navigator.of(context).maybePop();
                  // },

                  onPressed: () {
                    final selected = selectedAlternative;
                    selectedAlternative = null;

                    Navigator.of(context).maybePop().then((_) {
                      if (selected != null) {
                        setState(() {
                          stockController.text = selected;
                          if (autoCompleteController != null) {
                            autoCompleteController!.text =
                                selected; // 👈 UPDATE UI ALSO
                          }
                        });
                      }
                    });
                  },
                  child: const Text(
                    "OK, Continue",
                    style: TextStyle(fontSize: 17, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
