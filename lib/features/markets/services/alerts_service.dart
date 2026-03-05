// lib/features/markets/services/alerts_service.dart
import 'package:sqflite/sqflite.dart';
import '../../../core/database/db_helper.dart';
import '../models/alert_model.dart';

class AlertsService {
  static final AlertsService _i = AlertsService._internal();
  factory AlertsService() => _i;
  AlertsService._internal();

  Future<int> create(StockAlert alert) async {
    final db = await DbHelper().db;
    return await db.insert('stock_alerts', alert.toMap());
  }

  Future<void> delete(int id) async {
    final db = await DbHelper().db;
    await db.delete('stock_alerts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> markTriggered(int id) async {
    final db = await DbHelper().db;
    await db.update(
      'stock_alerts',
      {'isActive': 0, 'triggeredAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<StockAlert>> getAll() async {
    final db = await DbHelper().db;
    final rows = await db.query('stock_alerts', orderBy: 'createdAt DESC');
    return rows.map(StockAlert.fromMap).toList();
  }

  Future<List<StockAlert>> getActive() async {
    final db = await DbHelper().db;
    final rows = await db.query('stock_alerts',
        where: 'isActive = 1', orderBy: 'createdAt DESC');
    return rows.map(StockAlert.fromMap).toList();
  }
}
