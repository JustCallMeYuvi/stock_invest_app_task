import 'dart:convert';
import 'package:http/http.dart' as http;

class YahooSearchService {
  Future<List<Map<String, dynamic>>> searchSymbols(String keyword) async {
    final url = "https://query1.finance.yahoo.com/v1/finance/search?q=$keyword";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["quotes"] == null) return [];

      return data["quotes"]
          .map<Map<String, dynamic>>((item) => {
                "symbol": item["symbol"],
                "name": item["shortname"] ?? "",
                "exchange": item["exchange"] ?? "",
              })
          .toList();
    }

    return [];
  }
}
  