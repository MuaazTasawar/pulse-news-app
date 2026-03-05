// lib/core/database/db_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pulse_v2.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // ── Bookmarks ────────────────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE bookmarks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        content TEXT,
        imageUrl TEXT,
        url TEXT,
        sourceName TEXT NOT NULL,
        publishedAt TEXT NOT NULL,
        author TEXT,
        category TEXT,
        countryCode TEXT,
        savedAt TEXT NOT NULL
      )
    ''');

    // ── Offline Articles ─────────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE offline_articles (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        content TEXT,
        imageUrl TEXT,
        url TEXT,
        sourceName TEXT NOT NULL,
        publishedAt TEXT NOT NULL,
        author TEXT,
        category TEXT,
        cachedAt TEXT NOT NULL
      )
    ''');

    // ── Stock Alerts ─────────────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE stock_alerts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        symbol TEXT NOT NULL,
        name TEXT NOT NULL,
        targetPrice REAL NOT NULL,
        condition TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL,
        triggeredAt TEXT
      )
    ''');

    // ── Country Watchlist ────────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE country_watchlist (
        code TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        flag TEXT NOT NULL,
        addedAt TEXT NOT NULL
      )
    ''');
  }
}
