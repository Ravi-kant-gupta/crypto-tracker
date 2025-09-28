import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class StorageService {
  static const String _portfolioKey = 'portfolio_assets';
  static const String _coinsListKey = 'coins_list';
  static const String _coinsMapKey = 'coins_map';

  static Future<void> savePortfolio(List<PortfolioAsset> portfolio) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = portfolio.map((asset) => asset.toJson()).toList();
    await prefs.setString(_portfolioKey, json.encode(jsonList));
  }

  static Future<List<PortfolioAsset>> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_portfolioKey);

    if (jsonString == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => PortfolioAsset.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveCoinsList(List<CoinInfo> coins) async {
    final prefs = await SharedPreferences.getInstance();

    final jsonList = coins.map((coin) => coin.toJson()).toList();
    await prefs.setString(_coinsListKey, json.encode(jsonList));

    final Map<String, CoinInfo> coinsMap = {};
    for (final coin in coins) {
      coinsMap[coin.id] = coin;
      coinsMap[coin.symbol.toLowerCase()] = coin;
      coinsMap[coin.name.toLowerCase()] = coin;
    }

    final mapJson = coinsMap.map((key, value) => MapEntry(key, value.toJson()));
    await prefs.setString(_coinsMapKey, json.encode(mapJson));
  }

  static Future<List<CoinInfo>> loadCoinsList() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_coinsListKey);

    if (jsonString == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => CoinInfo.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, CoinInfo>> loadCoinsMap() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_coinsMapKey);

    if (jsonString == null) return {};

    try {
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      return jsonMap.map(
        (key, value) => MapEntry(key, CoinInfo.fromJson(value)),
      );
    } catch (e) {
      return {};
    }
  }

  static Future<bool> hasCoinsData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_coinsListKey);
  }
}
