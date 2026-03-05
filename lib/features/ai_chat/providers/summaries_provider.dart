// lib/features/ai_chat/providers/summaries_provider.dart
import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import '../../news/models/article_model.dart';

class SummariesProvider extends ChangeNotifier {
  final GeminiService _gemini = GeminiService();
  final Map<String, String> _summaries = {};
  final Set<String> _loading = {};

  String? getSummary(String category) => _summaries[category];
  bool isLoading(String category) => _loading.contains(category);

  Future<void> generateSummary(
      String category, List<Article> articles) async {
    if (_summaries.containsKey(category) || _loading.contains(category)) return;
    if (articles.isEmpty) return;

    _loading.add(category);
    notifyListeners();

    final prompt =
        'Provide a concise 3-4 sentence intelligence summary of the top $category news stories '
        'based on the provided articles. Highlight the most significant developments, '
        'key actors, and potential implications. Be objective and factual.';

    try {
      final summary = await _gemini.askWithContext(prompt, articles);
      _summaries[category] = summary;
    } catch (_) {
      _summaries[category] =
          'Unable to generate summary. Check your Gemini API key.';
    } finally {
      _loading.remove(category);
      notifyListeners();
    }
  }

  void clearSummary(String category) {
    _summaries.remove(category);
    notifyListeners();
  }
}
