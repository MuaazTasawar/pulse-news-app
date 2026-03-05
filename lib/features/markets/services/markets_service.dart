// lib/features/markets/services/markets_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/market_model.dart';
import '../../../core/constants/app_constants.dart';

class MarketsService {
  static final MarketsService _instance = MarketsService._internal();
  factory MarketsService() => _instance;
  MarketsService._internal();

  Future<List<MarketQuote>> getAllQuotes() async {
    final List<MarketQuote> quotes = [];

    for (final symbolInfo in AppConstants.marketSymbols) {
      try {
        final quote = await _fetchQuote(
          symbolInfo['symbol']!,
          symbolInfo['name']!,
          symbolInfo['type']!,
        );
        quotes.add(quote);
      } catch (_) {
        quotes.add(MarketQuote.mock(
          symbolInfo['symbol']!,
          symbolInfo['name']!,
          symbolInfo['type']!,
        ));
      }
    }
    return quotes;
  }

  Future<MarketQuote> _fetchQuote(String symbol, String name, String type) async {
    if (AppConstants.finnhubApiKey == 'YOUR_FINNHUB_API_KEY') {
      return MarketQuote.mock(symbol, name, type);
    }

    final uri = Uri.parse('${AppConstants.finnhubBaseUrl}/quote')
        .replace(queryParameters: {'symbol': symbol, 'token': AppConstants.finnhubApiKey});

    final response = await http.get(uri).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['c'] != null && data['c'] != 0) {
        return MarketQuote.fromFinnhub(data, symbol, name, type);
      }
    }
    return MarketQuote.mock(symbol, name, type);
  }
}
