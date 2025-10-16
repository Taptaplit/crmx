import 'dart:convert';
import 'package:http/http.dart' as http;
import 'globals.dart';

class ApiService {
  static const String baseUrl = "https://developers.comparemedsrx.com/api";

  /// POST autocomplete request
  /// Pass the search query as a parameter
  static Future<List<String>> autocomplete(String query) async {
    final url = Uri.parse("$baseUrl/drugs/autocomplete");

    try {
      final response = await http.post(
        url,
        headers: {"accept": "*/*", "Content-Type": "application/json"},
        body: jsonEncode({"query": query}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results = data['result'] as List<dynamic>; // extract result key
        return results
            .map((item) => item.toString())
            .take(10)
            .toList(); // convert to List<String>
      } else {
        throw Exception("Failed to fetch autocomplete: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  static Future<Map<String, dynamic>> searchDrug(String query) async {
    final url = Uri.parse("$baseUrl/drugs/search");

    try {
      final response = await http.post(
        url,
        headers: {"accept": "*/*", "Content-Type": "application/json"},
        body: jsonEncode({"query": query}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results =
            data['result'] as Map<String, dynamic>; // extract result key
        return results; // convert to List<String>
      } else {
        throw Exception("Failed to fetch autocomplete: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  static Future<String> createAccount(String firstName, String lastName, String email, String phone, String password) async {
    final url = Uri.parse("$baseUrl/account/create");

    try {
      final response = await http.post(
        url,
        headers: {"accept": "*/*", "Content-Type": "application/json"},
        body: jsonEncode({"first_name": firstName, "last_name": lastName,"email": email, "phone": phone, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results =
            data['token'] as String; // extract result key
        authToken = results;
        return results; // convert to List<String>
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<String> logIn( String email, String password) async {
    final url = Uri.parse("$baseUrl/account/token");

    try {
      final response = await http.post(
        url,
        headers: {"accept": "*/*", "Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results =
            data['token'] as String; // extract result key
        authToken = results;
        return results; // convert to List<String>
      } else {
        throw Exception("Failed to fetch autocomplete: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  static Future<Map<String, dynamic>> getCard(Map<String, dynamic> body) async {
    final url = Uri.parse("$baseUrl/cards/get");

    try {
      final response = await http.post(
        url,
        headers: {"accept": "*/*", "Content-Type": "application/json", "Authorization": "Bearer ${authToken}"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results =
            data as Map<String, dynamic>; // extract result key
        return results; // convert to List<String>
      } else {
        throw Exception("Failed to fetch autocomplete: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  static Future<String> getUserName() async {
    final url = Uri.parse("$baseUrl/account/me");

    try {
      final response = await http.get(
        url,
        headers: {"accept": "*/*", "Content-Type": "application/json", "Authorization": "Bearer ${authToken}"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results =
            data["account"]["first_name"] + " " + data["account"]["last_name"] as String; // extract result key
        return results; // convert to List<String>
      } else {
        throw Exception("Failed to fetch autocomplete: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }


  static Future<List<Map<String, dynamic>>> searchPrices(
    String dosage,
    int quantity,
    double lat,
    double lang,
    String ndc,
    String zipCode,
  ) async {
    final url = Uri.parse("$baseUrl/prices/search");
    http.Response response;
    try {
      if (zipCode.length == 5) {
        response = await http.post(
          url,
          headers: {"accept": "*/*", "Content-Type": "application/json"},
          body: jsonEncode({
            "dosage": dosage,
            "ndc": ndc,
            "quantity": quantity.toString(),
            "zip": zipCode,
          }),
        );
      } else {
        response = await http.post(
          url,
          headers: {"accept": "*/*", "Content-Type": "application/json"},
          body: jsonEncode({
            "dosage": dosage,
            "ndc": ndc,
            "quantity": quantity.toString(),
            "latlng": [lat, lang],
          }),
        );
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final items = data['items'] as List<dynamic>? ?? [];

        // Safely cast each element to Map<String, dynamic>
        final results = items
            .whereType<Map>() // ensure it's actually a map
            .map((e) => e as Map<String, dynamic>)
            .toList();

        return results;
      } else {
        throw Exception(
          "Failed to fetch search results: ${response.statusCode}",
        );
      }
    } catch (e) {
      throw Exception("Error fetching prices: $e");
    }
  }
}