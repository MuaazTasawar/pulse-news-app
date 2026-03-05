// lib/features/news/models/article_model.dart

class Article {
  final String id;
  final String title;
  final String? description;
  final String? content;
  final String? imageUrl;
  final String? url;
  final String sourceName;
  final DateTime publishedAt;
  final String? author;
  final String? category;
  final String? countryCode;

  Article({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.imageUrl,
    this.url,
    required this.sourceName,
    required this.publishedAt,
    this.author,
    this.category,
    this.countryCode,
  });

  factory Article.fromNewsApi(Map<String, dynamic> json) {
    return Article(
      id: json['url'] ?? DateTime.now().toIso8601String(),
      title: json['title'] ?? 'No Title',
      description: json['description'],
      content: json['content'],
      imageUrl: json['urlToImage'],
      url: json['url'],
      sourceName: json['source']?['name'] ?? 'Unknown',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
      author: json['author'],
    );
  }

  factory Article.fromGNews(Map<String, dynamic> json) {
    return Article(
      id: json['url'] ?? DateTime.now().toIso8601String(),
      title: json['title'] ?? 'No Title',
      description: json['description'],
      content: json['content'],
      imageUrl: json['image'],
      url: json['url'],
      sourceName: json['source']?['name'] ?? 'Unknown',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'imageUrl': imageUrl,
        'url': url,
        'sourceName': sourceName,
        'publishedAt': publishedAt.toIso8601String(),
        'author': author,
        'category': category,
        'countryCode': countryCode,
      };
}
