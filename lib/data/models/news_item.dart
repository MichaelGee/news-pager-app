/// Model for news articles from the processed_news table
class NewsItem {
  final String id;
  final String title;
  final String summary;
  final String url;
  final String category;
  final List<String> keywords;
  final DateTime publishedAt;
  final DateTime createdAt;

  const NewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.url,
    required this.category,
    required this.keywords,
    required this.publishedAt,
    required this.createdAt,
  });

  /// Create NewsItem from JSON
  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: json['id'].toString(), // Convert to string since DB uses int
      title: json['title'] as String? ?? 'Untitled',
      summary: json['summary'] as String? ?? '',
      url: json['url'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      keywords: (json['keywords'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'] as String)
          : DateTime.now(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  /// Convert NewsItem to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'url': url,
      'category': category,
      'keywords': keywords,
      'published_at': publishedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
