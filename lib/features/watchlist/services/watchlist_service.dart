// lib/features/watchlist/services/watchlist_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/database/db_helper.dart';
import '../../map/data/country_data.dart';

class WatchlistService {
  static final WatchlistService _i = WatchlistService._internal();
  factory WatchlistService() => _i;
  WatchlistService._internal();

  Future<void> add(CountryInfo c) async {
    final db = await DbHelper().db;
    await db.insert(
      'country_watchlist',
      {
        'code': c.code,
        'name': c.name,
        'flag': c.flag,
        'addedAt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> remove(String code) async {
    final db = await DbHelper().db;
    await db.delete('country_watchlist', where: 'code = ?', whereArgs: [code]);
  }

  Future<List<CountryInfo>> getAll() async {
    final db = await DbHelper().db;
    final rows = await db.query('country_watchlist', orderBy: 'addedAt DESC');
    return rows
        .map((r) => CountryInfo(
              name: r['name'] as String,
              code: r['code'] as String,
              flag: r['flag'] as String,
              latLng: _findLatLng(r['code'] as String),
            ))
        .toList();
  }

  LatLng _findLatLng(String code) {
    final matches = CountryData.countries.where((c) => c.code == code).toList();
    return matches.isNotEmpty ? matches.first.latLng : const LatLng(0, 0);
  }
}
