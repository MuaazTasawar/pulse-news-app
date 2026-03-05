// lib/features/news/services/news_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';
import '../../../core/constants/app_constants.dart';

class NewsService {
  static final NewsService _instance = NewsService._internal();
  factory NewsService() => _instance;
  NewsService._internal();

  // ─── Top Headlines ──────────────────────────────────────────────────────────
  Future<List<Article>> getTopHeadlines({String? category, String? country = 'us'}) async {
    try {
      final params = {
        'apiKey': AppConstants.newsApiKey,
        if (category != null && category != 'world') 'category': category,
        'country': country ?? 'us',
        'pageSize': '20',
      };

      final uri = Uri.parse('${AppConstants.newsApiBaseUrl}/top-headlines')
          .replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final articles = (data['articles'] as List)
            .map((a) => Article.fromNewsApi(a))
            .where((a) => a.title != '[Removed]')
            .toList();
        return articles;
      }
      return _getMockArticles(category ?? 'general');
    } catch (e) {
      return _getMockArticles(category ?? 'general');
    }
  }

  // ─── Search by keyword / country ───────────────────────────────────────────
  Future<List<Article>> searchNews(String query, {String? countryCode}) async {
    try {
      final searchQuery = countryCode != null ? '$query $countryCode' : query;
      final params = {
        'apiKey': AppConstants.newsApiKey,
        'q': searchQuery,
        'sortBy': 'publishedAt',
        'pageSize': '20',
        'language': 'en',
      };

      final uri = Uri.parse('${AppConstants.newsApiBaseUrl}/everything')
          .replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['articles'] as List)
            .map((a) => Article.fromNewsApi(a))
            .where((a) => a.title != '[Removed]')
            .toList();
      }
      return _getMockArticles(query);
    } catch (e) {
      return _getMockArticles(query);
    }
  }

  // ─── Country-specific news ──────────────────────────────────────────────────
  Future<List<Article>> getCountryNews(String countryName, String countryCode) async {
    return await searchNews(countryName, countryCode: countryCode);
  }

  // ─── Trending / Breaking ────────────────────────────────────────────────────
  Future<List<Article>> getBreakingNews() async {
    return await getTopHeadlines(country: 'us');
  }

  // ─── Mock Data (when API key not set) ──────────────────────────────────────
  List<Article> _getMockArticles(String topic) {
    return [
      Article(
        id: '1',
        title: 'Global Markets React to Geopolitical Tensions in Eastern Europe',
        description:
            'Stock markets worldwide experienced volatility as diplomatic tensions escalated between major powers.',
        imageUrl: null,
        sourceName: 'Reuters',
        publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
        category: topic,
        url: 'https://reuters.com',
      ),
      Article(
        id: '2',
        title: 'UN Security Council Convenes Emergency Session on Climate Crisis',
        description:
            'World leaders gathered to discuss unprecedented measures to combat accelerating climate change.',
        imageUrl: null,
        sourceName: 'Associated Press',
        publishedAt: DateTime.now().subtract(const Duration(hours: 4)),
        category: topic,
        url: 'https://apnews.com',
      ),
      Article(
        id: '3',
        title: 'Tech Giants Face New Antitrust Regulations Across Multiple Continents',
        description:
            'Regulators in the EU, US and Asia simultaneously announce sweeping new rules for big tech companies.',
        imageUrl: null,
        sourceName: 'Financial Times',
        publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
        category: topic,
        url: 'https://ft.com',
      ),
      Article(
        id: '4',
        title: 'Crude Oil Prices Surge Amid Supply Chain Disruptions',
        description:
            'Brent crude reached its highest level in months as OPEC+ announced production cuts.',
        imageUrl: null,
        sourceName: 'Bloomberg',
        publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
        category: topic,
        url: 'https://bloomberg.com',
      ),
      Article(
        id: '5',
        title: 'Central Banks Signal Policy Shifts as Inflation Cools',
        description:
            'The Federal Reserve and ECB hint at potential rate adjustments in upcoming meetings.',
        imageUrl: null,
        sourceName: 'Wall Street Journal',
        publishedAt: DateTime.now().subtract(const Duration(hours: 10)),
        category: topic,
        url: 'https://wsj.com',
      ),
    ];
  }
}
