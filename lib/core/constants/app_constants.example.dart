// Rename this file to app_constants.dart and fill in your API keys
class AppConstants {
  static const String appName = 'PULSE+';

  // Get your key at https://newsapi.org/register
  static const String newsApiKey = 'YOUR_NEWS_API_KEY';

  // Get your key at https://aistudio.google.com/app/apikey
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';

  // Get your key at https://finnhub.io/register
  static const String finnhubApiKey = 'YOUR_FINNHUB_API_KEY';

  static const String newsApiBaseUrl = 'https://newsapi.org/v2';
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';
  static const String finnhubBaseUrl = 'https://finnhub.io/api/v1';

  static const List<String> newsCategories = [
    'general', 'world', 'business', 'technology',
    'science', 'health', 'sports', 'entertainment',
  ];
}