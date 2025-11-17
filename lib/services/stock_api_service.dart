import 'dart:convert';
import 'package:http/http.dart' as http;

class StockApiServiceAlphaVantage {
  final String apiKey = "6X81IHVXSB53NF0R";

  Future<double> fetchStockPrice(String symbol) async {
    final url =
        "https://www.alphavantage.co/query?function=GLOBAL_QUOTE&symbol=$symbol&apikey=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["Global Quote"] != null &&
          data["Global Quote"]["05. price"] != null) {
        return double.tryParse(data["Global Quote"]["05. price"]) ?? 0.0;
      }
    }

    throw Exception("Failed to fetch price");
  }
}


// class StockApiService {
//   Future<double> fetchStockPrice(String symbol) async {
//     final url = "https://query1.finance.yahoo.com/v8/finance/chart/$symbol";

//     final response = await http.get(Uri.parse(url));

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);

//       // ❌ Check if Yahoo returned error for invalid stock
//       if (data["chart"]["error"] != null) {
//         throw Exception("Invalid stock symbol.");
//       }

//       // ❌ Check if result is empty
//       if (data["chart"]["result"] == null ||
//           data["chart"]["result"].isEmpty) {
//         throw Exception("Invalid stock symbol.");
//       }

//       try {
//         double price =
//             data["chart"]["result"][0]["meta"]["regularMarketPrice"].toDouble();
//         return price;
//       } catch (e) {
//         throw Exception("Invalid stock symbol.");
//       }
//     } else {
//       throw Exception("Yahoo API failed with status ${response.statusCode}");
//     }
//   }
// }
class StockApiService {
  Future<double> fetchStockPrice(String symbol) async {
    final url = "https://query1.finance.yahoo.com/v8/finance/chart/$symbol";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        throw Exception("Yahoo API failed (${response.statusCode})");
      }

      final data = jsonDecode(response.body);

      if (data["chart"]["error"] != null) {
        throw Exception("Invalid stock symbol.");
      }

      var result = data["chart"]["result"];
      if (result == null || result.isEmpty) {
        throw Exception("Invalid stock symbol.");
      }

      var rawPrice = result[0]["meta"]["regularMarketPrice"];

      // SAFE CONVERSION
      if (rawPrice == null) {
        throw Exception("Price not found.");
      }

      if (rawPrice is int) return rawPrice.toDouble();
      if (rawPrice is double) return rawPrice;

      // Sometimes API sends string "276.50"
      if (rawPrice is String) {
        return double.tryParse(rawPrice) ??
            (throw Exception("Invalid price format."));
      }

      throw Exception("Unknown price format.");
    } catch (e) {
      //  PRINT EXACT ERROR (your debugging)
      print("FETCH PRICE ERROR → $e");

      throw Exception("Failed to fetch price: $e");
    }
  }
}



