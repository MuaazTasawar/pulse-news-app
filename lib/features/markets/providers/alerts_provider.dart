// lib/features/markets/providers/alerts_provider.dart
import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../models/market_model.dart';
import '../services/alerts_service.dart';
import '../../../core/services/notification_service.dart';

class AlertsProvider extends ChangeNotifier {
  final AlertsService _service = AlertsService();
  final NotificationService _notifications = NotificationService();

  List<StockAlert> _alerts = [];
  List<StockAlert> get alerts => _alerts;
  List<StockAlert> get activeAlerts =>
      _alerts.where((a) => a.isActive).toList();

  Future<void> load() async {
    _alerts = await _service.getAll();
    notifyListeners();
  }

  Future<void> addAlert(StockAlert alert) async {
    final id = await _service.create(alert);
    _alerts.insert(
        0,
        StockAlert(
          id: id,
          symbol: alert.symbol,
          name: alert.name,
          targetPrice: alert.targetPrice,
          condition: alert.condition,
          createdAt: alert.createdAt,
        ));
    notifyListeners();
  }

  Future<void> deleteAlert(int id) async {
    await _service.delete(id);
    _alerts.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  // Called after market data refresh to check if any alerts are triggered
  Future<void> checkAlerts(List<MarketQuote> quotes) async {
    for (final alert in activeAlerts) {
      final quote = quotes.where((q) => q.symbol == alert.symbol).toList();
      if (quote.isEmpty) continue;

      final price = quote.first.currentPrice;
      final triggered = alert.condition == 'above'
          ? price >= alert.targetPrice
          : price <= alert.targetPrice;

      if (triggered) {
        await _notifications.showStockAlert(
            alert.symbol, alert.name, price, alert.condition);
        await _service.markTriggered(alert.id!);
        final idx = _alerts.indexWhere((a) => a.id == alert.id);
        if (idx != -1) {
          _alerts[idx] = StockAlert(
            id: alert.id,
            symbol: alert.symbol,
            name: alert.name,
            targetPrice: alert.targetPrice,
            condition: alert.condition,
            isActive: false,
            createdAt: alert.createdAt,
            triggeredAt: DateTime.now(),
          );
        }
      }
    }
    notifyListeners();
  }
}
