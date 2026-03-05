// lib/features/markets/providers/markets_provider.dart
import 'package:flutter/material.dart';
import '../models/market_model.dart';
import '../services/markets_service.dart';

class MarketsProvider extends ChangeNotifier {
  final MarketsService _service = MarketsService();

  List<MarketQuote> _quotes = [];
  bool _isLoading = false;
  String? _error;
  String _filter = 'all'; // all, stock, commodity, crypto

  List<MarketQuote> get quotes => _filter == 'all'
      ? _quotes
      : _quotes.where((q) => q.type == _filter).toList();

  List<MarketQuote> get allQuotes => _quotes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filter => _filter;

  Future<void> loadMarkets() async {
    if (_quotes.isNotEmpty) return;
    await refreshMarkets();
  }

  Future<void> refreshMarkets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _quotes = await _service.getAllQuotes();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }
}
