// lib/features/bookmarks/services/bookmarks_service.dart
import 'package:sqflite/sqflite.dart';
import '../../../core/database/db_helper.dart';
import '../../news/models/article_model.dart';

class BookmarksService {
  static final BookmarksService _instance = BookmarksService._internal();
  factory BookmarksService() => _instance;
  BookmarksService._internal();

  Future<void> save(Article article) async {
    final db = await DbHelper().db;
    await db.insert(
      'bookmarks',
      {...article.toJson(), 'savedAt': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> remove(String id) async {
    final db = await DbHelper().db;
    await db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Article>> getAll() async {
    final db = await DbHelper().db;
    final rows = await db.query('bookmarks', orderBy: 'savedAt DESC');
    return rows.map(_rowToArticle).toList();
  }

  Future<bool> isBookmarked(String id) async {
    final db = await DbHelper().db;
    final result = await db.query('bookmarks', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty;
  }

  Future<void> clearAll() async {
    final db = await DbHelper().db;
    await db.delete('bookmarks');
  }

  Article _rowToArticle(Map<String, dynamic> row) => Article(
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
