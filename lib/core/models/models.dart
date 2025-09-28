class CoinInfo {
  final String id;
  final String symbol;
  final String name;

  CoinInfo({required this.id, required this.symbol, required this.name});

  factory CoinInfo.fromJson(Map<String, dynamic> json) {
    return CoinInfo(
      id: json['id'] ?? '',
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'symbol': symbol, 'name': name};
  }
}

class PortfolioAsset {
  final String coinId;
  final String coinName;
  final String coinSymbol;
  final double quantity;
  double currentPrice;
  double totalValue;

  PortfolioAsset({
    required this.coinId,
    required this.coinName,
    required this.coinSymbol,
    required this.quantity,
    this.currentPrice = 0.0,
    this.totalValue = 0.0,
  });

  factory PortfolioAsset.fromJson(Map<String, dynamic> json) {
    return PortfolioAsset(
      coinId: json['coinId'] ?? '',
      coinName: json['coinName'] ?? '',
      coinSymbol: json['coinSymbol'] ?? '',
      quantity: (json['quantity'] ?? 0.0).toDouble(),
      currentPrice: (json['currentPrice'] ?? 0.0).toDouble(),
      totalValue: (json['totalValue'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coinId': coinId,
      'coinName': coinName,
      'coinSymbol': coinSymbol,
      'quantity': quantity,
      'currentPrice': currentPrice,
      'totalValue': totalValue,
    };
  }

  void updatePrice(double price) {
    currentPrice = price;
    totalValue = quantity * price;
  }
}
