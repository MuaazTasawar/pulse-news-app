// lib/features/bookmarks/providers/bookmarks_provider.dart
import 'package:flutter/material.dart';
import '../services/bookmarks_service.dart';
import '../../news/models/article_model.dart';

class BookmarksProvider extends ChangeNotifier {
  final BookmarksService _service = BookmarksService();

  List<Article> _bookmarks = [];
  final Set<String> _bookmarkedIds = {};
  bool _isLoading = false;

  List<Article> get bookmarks => _bookmarks;
  bool get isLoading => _isLoading;

  Future<void> loadBookmarks() async {
    _isLoading = true;
    notifyListeners();
    _bookmarks = await _service.getAll();
    _bookmarkedIds.clear();
    _bookmarkedIds.addAll(_bookmarks.map((a) => a.id));
    _isLoading = false;
    notifyListeners();
  }

  bool isBookmarked(String id) => _bookmarkedIds.contains(id);

  Future<void> toggle(Article article) async {
    if (isBookmarked(article.id)) {
      await _service.remove(article.id);
      _bookmarkedIds.remove(article.id);
      _bookmarks.removeWhere((a) => a.id == article.id);
    } else {
      await _service.save(article);
      _bookmarkedIds.add(article.id);
      _bookmarks.insert(0, article);
    }
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _service.clearAll();
    _bookmarks.clear();
    _bookmarkedIds.clear();
    notifyListeners();
  }
}
