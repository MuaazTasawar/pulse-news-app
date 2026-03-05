// lib/features/ai_chat/services/gemini_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../news/models/article_model.dart';
import '../../../core/constants/app_constants.dart';

class GeminiService {
  static final GeminiService _instance = GeminiService._internal();
  factory GeminiService() => _instance;
  GeminiService._internal();

  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  // ─── RAG: Build context from articles ──────────────────────────────────────
  String _buildContext(List<Article> articles) {
    final buffer = StringBuffer();
    buffer.writeln('CURRENT NEWS CONTEXT (use these to answer accurately):');
    buffer.writeln('---');
    for (int i = 0; i < articles.length && i < 10; i++) {
      final a = articles[i];
      buffer.writeln('Article ${i + 1}:');
      buffer.writeln('Title: ${a.title}');
      buffer.writeln('Source: ${a.sourceName}');
      buffer.writeln('Published: ${a.publishedAt.toLocal()}');
      if (a.description != null) buffer.writeln('Summary: ${a.description}');
      if (a.content != null) buffer.writeln('Content: ${a.content}');
      buffer.writeln('---');
    }
    return buffer.toString();
  }

  // ─── Ask a question with news context (RAG) ─────────────────────────────────
  Future<String> askWithContext(String question, List<Article> articles) async {
    if (AppConstants.geminiApiKey == 'YOUR_GEMINI_API_KEY') {
      return _getMockResponse(question);
    }

    final context = _buildContext(articles);

    final systemPrompt = '''You are PULSE AI, an expert geopolitical and financial news analyst. 
You have access to the latest news articles provided in the context below.
Answer questions accurately based on the provided news context. 
If the information is not in the context, say so clearly and provide your best general knowledge.
Be concise, factual, and cite the news sources when relevant.
Format your response in a clear, readable way.

$context''';

    final body = json.encode({
      'contents': [
        {
          'parts': [
            {'text': '$systemPrompt\n\nUser Question: $question'}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.3,
        'maxOutputTokens': 1024,
        'topP': 0.8,
      },
      'safetySettings': [
        {'category': 'HARM_CATEGORY_HARASSMENT', 'threshold': 'BLOCK_MEDIUM_AND_ABOVE'},
        {'category': 'HARM_CATEGORY_HATE_SPEECH', 'threshold': 'BLOCK_MEDIUM_AND_ABOVE'},
      ]
    });

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=${AppConstants.geminiApiKey}'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'] ??
            'No response generated.';
      } else {
        return 'Error: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      return 'Connection error: $e. Please check your API key and internet connection.';
    }
  }

  // ─── Simple ask (no RAG) ─────────────────────────────────────────────────
  Future<String> ask(String question) async {
    if (AppConstants.geminiApiKey == 'AIzaSyDoDKo3TKEhDsFJKdsG1EJHDfg84ddYA8M') {
      return _getMockResponse(question);
    }

    final body = json.encode({
      'contents': [
        {
          'parts': [
            {
              'text':
              'You are PULSE AI, an expert geopolitical and financial news analyst. Answer this question: $question'
            }
          ]
        }
      ],
      'generationConfig': {'temperature': 0.4, 'maxOutputTokens': 512},
    });

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=${AppConstants.geminiApiKey}'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'] ?? 'No response.';
      }
      return 'API Error: ${response.statusCode}';
    } catch (e) {
      return 'Error: $e';
    }
  }

  String _getMockResponse(String question) {
    return '''**PULSE AI** (Demo Mode - Add your Gemini API key to enable full AI)

Your question: "$question"

This is where the RAG-powered Gemini AI would provide an accurate, sourced answer based on the latest news articles loaded in the app. 

**To enable full AI:**
1. Get your free Gemini API key at aistudio.google.com
2. Open `lib/core/constants/app_constants.dart`
3. Replace `YOUR_GEMINI_API_KEY` with your actual key

The AI will then:
• Analyze current news in real-time
• Provide fact-checked answers with source citations
• Answer geopolitical, financial, and world events questions
• Cross-reference multiple news sources for accuracy''';
  }
}