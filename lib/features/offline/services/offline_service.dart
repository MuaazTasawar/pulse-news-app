// lib/features/offline/services/offline_service.dart
import '../../../core/database/db_helper.dart';
import '../../news/models/article_model.dart';
import 'package:sqflite/sqflite.dart';

class OfflineService {
  static final OfflineService _i = OfflineService._internal();
  factory OfflineService() => _i;
  OfflineService._internal();

  Future<void> cacheArticles(List<Article> articles, String category) async {
    final db = await DbHelper().db;
    final batch = db.batch();
    for (final a in articles) {
      batch.insert(
        'offline_articles',
        {
          ...a.toJson(),
          'category': category,
          'cachedAt': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
    await _pruneOld(db);
  }

  Future<List<Article>> getCached({String? category}) async {
    final db = await DbHelper().db;
    final rows = await db.query(
      'offline_articles',
      where: category != null ? 'category = ?' : null,
      whereArgs: category != null ? [category] : null,
      orderBy: 'cachedAt DESC',
      limit: 100,
    );
    return rows.map(_rowToArticle).toList();
  }

  Future<void> _pruneOld(db) async {
    // Keep only last 200 articles
    await db.execute('''
      DELETE FROM offline_articles 
      WHERE id NOT IN (
        SELECT id FROM offline_articles ORDER BY cachedAt DESC LIMIT 200
      )
    ''');
  }

  Future<int> getCachedCount() async {
    final db = await DbHelper().db;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM offline_articles');
    return result.first['count'] as int;
  }

  Future<void> clearCache() async {
    final db = await DbHelper().db;
    await db.delete('offline_articles');
  }

  Article _rowToArticle(Map<String, dynamic> row) {
    return Article(
      id: row['id'],
      title: row['title'],
      description: row['description'],
      content: row['content'],
      imageUrl: row['imageUrl'],
      url: row['url'],
      sourceName: row['sourceName'],
      publishedAt: DateTime.parse(row['publishedAt']),
      author: row['author'],
      category: row['category'],
      countryCode: row['countryCode'],
    );
  }
}

// ignore: depend_on_referenced_packages

