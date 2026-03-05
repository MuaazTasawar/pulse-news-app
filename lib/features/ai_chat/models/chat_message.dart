// lib/features/ai_chat/models/chat_message.dart
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isLoading;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isLoading = false,
  });
}

// lib/features/ai_chat/providers/chat_provider.dart (appended below via separate file)
