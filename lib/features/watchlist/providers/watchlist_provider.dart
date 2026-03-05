// lib/features/watchlist/providers/watchlist_provider.dart
import 'package:flutter/material.dart';
import '../services/watchlist_service.dart';
import '../../map/data/country_data.dart';

class WatchlistProvider extends ChangeNotifier {
  final WatchlistService _service = WatchlistService();

  List<CountryInfo> _watchlist = [];
  final Set<String> _codes = {};

  List<CountryInfo> get watchlist => _watchlist;
  bool isWatching(String code) => _codes.contains(code);

  Future<void> load() async {
    _watchlist = await _service.getAll();
    _codes.clear();
    _codes.addAll(_watchlist.map((c) => c.code));
    notifyListeners();
  }

  Future<void> toggle(CountryInfo country) async {
    if (isWatching(country.code)) {
      await _service.remove(country.code);
      _codes.remove(country.code);
      _watchlist.removeWhere((c) => c.code == country.code);
    } else {
      await _service.add(country);
      _codes.add(country.code);
      _watchlist.insert(0, country);
    }
    notifyListeners();
  }
}
