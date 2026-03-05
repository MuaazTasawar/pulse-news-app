// lib/features/markets/models/market_model.dart

class MarketQuote {
  final String symbol;
  final String name;
  final String type; // stock, commodity, crypto
  final double currentPrice;
  final double change;
  final double changePercent;
  final double high;
  final double low;
  final double open;
  final DateTime updatedAt;

  MarketQuote({
    required this.symbol,
    required this.name,
    required this.type,
    required this.currentPrice,
    required this.change,
    required this.changePercent,
    required this.high,
    required this.low,
    required this.open,
    required this.updatedAt,
  });

  bool get isPositive => change >= 0;

  factory MarketQuote.fromFinnhub(
      Map<String, dynamic> json, String symbol, String name, String type) {
    return MarketQuote(
      symbol: symbol,
      name: name,
      type: type,
      currentPrice: (json['c'] ?? 0.0).toDouble(),
      change: (json['d'] ?? 0.0).toDouble(),
      changePercent: (json['dp'] ?? 0.0).toDouble(),
      high: (json['h'] ?? 0.0).toDouble(),
      low: (json['l'] ?? 0.0).toDouble(),
      open: (json['o'] ?? 0.0).toDouble(),
      updatedAt: DateTime.now(),
    );
  }

  // Mock for development
  factory MarketQuote.mock(String symbol, String name, String type) {
    final mockPrices = {
      'AAPL': 189.30,
      'GOOGL': 175.50,
      'TSLA': 245.80,
      'MSFT': 415.20,
      'AMZN': 198.60,
      'NVDA': 875.40,
      'GC=F': 2345.50,
      'CL=F': 78.30,
      'SI=F': 27.80,
      'BTC-USD': 68500.0,
      'ETH-USD': 3850.0,
    };
    final price = mockPrices[symbol] ?? 100.0;
    final change = (price * 0.02 * (DateTime.now().millisecond % 2 == 0 ? 1 : -1));
    return MarketQuote(
      symbol: symbol,
      name: name,
      type: type,
      currentPrice: price,
      change: change,
      changePercent: (change / price) * 100,
      high: price * 1.03,
      low: price * 0.97,
      open: price * 0.99,
      updatedAt: DateTime.now(),
    );
  }
}
