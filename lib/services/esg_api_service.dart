// 

// class EsgApiService {
//   final String url =
//       "https://raw.githubusercontent.com/JustCallMeYuvi/free-esg-api/main/esg.json";

//   Future<Map<String, dynamic>> fetchEsg(String symbol) async {
//     final response = await http.get(Uri.parse(url));

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       print("ESG Body: ${response.body}");

//       if (data[symbol] != null) {
//         return {
//           "co2": (data[symbol]["co2"] as num).toDouble(),
//           "esg": (data[symbol]["esg"] as num).toDouble(),
//           "rating": data[symbol]["rating"],
          
//         };
//       } else {
//         return {
//           "co2": 3.5,
//           "esg": 60.0,
//           "rating": "B",
//         };
//       }
//     } else {
//       throw Exception("ESG API failed");
//     }
//   }
// }
// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class EsgApiService {
//   final String url =
//       "https://raw.githubusercontent.com/JustCallMeYuvi/free-esg-api/main/esg.json";

//   Future<Map<String, dynamic>> fetchEsg(String symbol) async {
//     final response = await http.get(Uri.parse(url));

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);

//       if (data.containsKey(symbol)) {
//         return {
//           "co2": data[symbol]["co2"],
//           "esg": data[symbol]["esg"],
//           "rating": data[symbol]["rating"],
//           "trend": data[symbol]["trend"] ?? [],   // ⭐ NEW
//         };
//       }
//     }

//     return {"co2": 0.0, "esg": 0, "rating": "N/A", "trend": []};
//   }
// }



import 'dart:convert';
import 'package:http/http.dart' as http;

class EsgApiService {
  final String url =
      "https://raw.githubusercontent.com/JustCallMeYuvi/free-esg-api/main/esg.json";

  Future<Map<String, dynamic>> fetchEsg(String symbol) async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data.containsKey(symbol)) {
        return {
          "co2": (data[symbol]["co2"] as num).toDouble(),
          "esg": (data[symbol]["esg"] as num).toDouble(),
          "rating": data[symbol]["rating"],
          "trend": data[symbol]["trend"] ?? [],
        };
      }
    }

    return {"co2": 0.0, "esg": 0.0, "rating": "N/A", "trend": []};
  }
}
