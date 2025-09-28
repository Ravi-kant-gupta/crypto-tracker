import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

class ApiService {
  static const String baseUrl = 'https://api.coingecko.com/api/v3';

  static Future<List<CoinInfo>> fetchCoinsList() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/coins/list'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => CoinInfo.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch coins list: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, double>> fetchPrices(List<String> coinIds) async {
    if (coinIds.isEmpty) return {};

    try {
      final idsString = coinIds.join(',');
      final response = await http.get(
        Uri.parse('$baseUrl/simple/price?ids=$idsString&vs_currencies=usd'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final Map<String, double> prices = {};

        data.forEach((coinId, priceData) {
          if (priceData is Map<String, dynamic> && priceData['usd'] != null) {
            prices[coinId] = (priceData['usd'] as num).toDouble();
          }
        });

        return prices;
      } else {
        throw Exception('Failed to fetch prices: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
