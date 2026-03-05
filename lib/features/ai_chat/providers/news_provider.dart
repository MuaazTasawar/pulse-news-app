// lib/features/news/providers/news_provider.dart
import 'package:flutter/material.dart';
import 'package:newsai_app/features/news/models/article_model.dart';
import 'package:newsai_app/features/news/services/news_service.dart';

class NewsProvider extends ChangeNotifier {
  final NewsService _service = NewsService();

  List<Article> _breakingNews = [];
  List<Article> _topStories = [];
  Map<String, List<Article>> _categoryNews = {};

  bool _isLoading = false;
  bool _isLoadingCategory = false;
  String? _error;
  String _selectedCategory = 'general';

  List<Article> get breakingNews => _breakingNews;
  List<Article> get topStories => _topStories;
  List<Article> get currentCategoryNews => _categoryNews[_selectedCategory] ?? [];
  bool get isLoading => _isLoading;
  bool get isLoadingCategory => _isLoadingCategory;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;

  Future<void> loadHomeNews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.getBreakingNews(),
        _service.getTopHeadlines(category: 'world'),
      ]);
      _breakingNews = results[0].take(5).toList();
      _topStories = results[1];
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectCategory(String category) async {
    _selectedCategory = category;
    notifyListeners();

    if (_categoryNews.containsKey(category)) return;

    _isLoadingCategory = true;
    notifyListeners();

    try {
      final articles = await _service.getTopHeadlines(category: category);
      _categoryNews[category] = articles;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingCategory = false;
      notifyListeners();
    }
  }

  Future<List<Article>> getCountryNews(String country, String code) async {
    return await _service.getCountryNews(country, code);
  }

  Future<List<Article>> searchNews(String query) async {
    return await _service.searchNews(query);
  }
}
