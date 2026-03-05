// lib/features/ai_chat/providers/chat_provider.dart
import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/gemini_service.dart';
import '../../news/services/news_service.dart';
import '../../news/models/article_model.dart';

class ChatProvider extends ChangeNotifier {
  final GeminiService _gemini = GeminiService();
  final NewsService _newsService = NewsService();

  List<ChatMessage> _messages = [];
  bool _isTyping = false;
  List<Article> _cachedArticles = [];

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;

  ChatProvider() {
    _addWelcomeMessage();
    _preloadArticles();
  }

  void _addWelcomeMessage() {
    _messages.add(ChatMessage(
      id: 'welcome',
      text:
          '''Hello! I'm **PULSE AI** 🌐

I'm your AI-powered geopolitical and financial analyst. I have access to the latest news and can help you with:

• **Breaking news** analysis and context
• **Geopolitical** situation assessments  
• **Market** movements and their causes
• **Country-specific** news and events
• **Historical context** for current events

Ask me anything about what's happening in the world right now.''',
      isUser: false,
      timestamp: DateTime.now(),
    ));
  }

  Future<void> _preloadArticles() async {
    try {
      _cachedArticles = await _newsService.getTopHeadlines();
    } catch (_) {}
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    _messages.add(userMessage);
    _isTyping = true;
    notifyListeners();

    try {
      // Refresh articles if cache is old
      if (_cachedArticles.isEmpty) {
        await _preloadArticles();
      }

      // Use RAG if we have articles, otherwise direct query
      final response = _cachedArticles.isNotEmpty
          ? await _gemini.askWithContext(text, _cachedArticles)
          : await _gemini.ask(text);

      final aiMessage = ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_ai',
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
      );

      _messages.add(aiMessage);
    } catch (e) {
      _messages.add(ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_err',
        text: 'Sorry, I encountered an error: $e',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages.clear();
    _addWelcomeMessage();
    notifyListeners();
  }
}
