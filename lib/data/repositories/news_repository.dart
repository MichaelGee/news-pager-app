import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/news_item.dart';

/// Repository for fetching news from Supabase
class NewsRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get news items, optionally filtered by categories and keywords
  Future<List<NewsItem>> getNews({
    List<String>? categories,
    List<String>? keywords,
    int limit = 50,
  }) async {
    try {
      var query = _supabase
          .from('processed_news')
          .select()
          .order('published_at', ascending: false)
          .limit(limit);

      final response = await query;
      var newsList = (response as List)
          .map((json) => NewsItem.fromJson(json as Map<String, dynamic>))
          .toList();

      // Filter by categories if provided (client-side)
      if (categories != null && categories.isNotEmpty) {
        newsList = newsList
            .where((news) => categories.contains(news.category))
            .toList();
      }

      // Filter by keywords if provided (client-side filtering)
      if (keywords != null && keywords.isNotEmpty) {
        newsList = newsList.where((news) {
          // Check if any of the user's keywords match the news keywords
          return news.keywords.any((newsKeyword) => keywords.any(
              (userKeyword) => newsKeyword
                  .toLowerCase()
                  .contains(userKeyword.toLowerCase())));
        }).toList();
      }

      return newsList;
    } catch (e) {
      print('Error fetching news: $e');
      rethrow;
    }
  }

  /// Stream of news updates
  Stream<List<NewsItem>> newsStream({
    List<String>? categories,
    List<String>? keywords,
  }) {
    try {
      var stream = _supabase
          .from('processed_news')
          .stream(primaryKey: ['id']).order('published_at', ascending: false);

      return stream.map((data) {
        var newsList = data
            .map((json) => NewsItem.fromJson(json as Map<String, dynamic>))
            .toList();

        // Filter by categories
        if (categories != null && categories.isNotEmpty) {
          newsList = newsList
              .where((news) => categories.contains(news.category))
              .toList();
        }

        // Filter by keywords
        if (keywords != null && keywords.isNotEmpty) {
          newsList = newsList.where((news) {
            return news.keywords.any((newsKeyword) => keywords.any(
                (userKeyword) => newsKeyword
                    .toLowerCase()
                    .contains(userKeyword.toLowerCase())));
          }).toList();
        }

        return newsList;
      });
    } catch (e) {
      print('Error creating news stream: $e');
      return Stream.value([]);
    }
  }

  /// Refresh news (for pull-to-refresh)
  Future<List<NewsItem>> refreshNews({
    List<String>? categories,
    List<String>? keywords,
  }) async {
    return getNews(categories: categories, keywords: keywords);
  }
}
