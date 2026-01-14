import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/news_item.dart';
import '../../data/repositories/news_repository.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/preferences_viewmodel.dart';

/// Provider for NewsRepository
final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  return NewsRepository();
});

/// Provider for news stream based on user preferences
final newsStreamProvider = StreamProvider<List<NewsItem>>((ref) {
  final newsRepo = ref.watch(newsRepositoryProvider);
  final authRepo = ref.watch(authRepositoryProvider);
  final prefsRepo = ref.watch(preferencesRepositoryProvider);

  final user = authRepo.currentUser;
  if (user == null) {
    return Stream.value([]);
  }

  // Get user preferences to filter news
  return prefsRepo.preferencesStream(user.id).asyncExpand((prefs) {
    if (prefs == null) {
      // No preferences set, show all news
      return newsRepo.newsStream();
    }

    // Filter by user's selected categories and keywords
    return newsRepo.newsStream(
      categories: prefs.categories.isEmpty ? null : prefs.categories,
      keywords: prefs.keywords.isEmpty ? null : prefs.keywords,
    );
  });
});

/// ViewModel for news feed
class FeedViewModel extends StateNotifier<FeedState> {
  final NewsRepository _newsRepository;
  final String? _userId;
  List<String>? _categories;
  List<String>? _keywords;

  FeedViewModel(
    this._newsRepository,
    this._userId, {
    List<String>? categories,
    List<String>? keywords,
  })  : _categories = categories,
        _keywords = keywords,
        super(const FeedState());

  /// Load initial news
  Future<void> loadNews() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final news = await _newsRepository.getNews(
        categories: _categories,
        keywords: _keywords,
      );

      state = state.copyWith(
        news: news,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load news',
      );
    }
  }

  /// Refresh news (for pull-to-refresh)
  Future<void> refreshNews() async {
    state = state.copyWith(isRefreshing: true, error: null);

    try {
      final news = await _newsRepository.refreshNews(
        categories: _categories,
        keywords: _keywords,
      );

      state = state.copyWith(
        news: news,
        isRefreshing: false,
      );
    } catch (e) {
      state = state.copyWith(
        isRefreshing: false,
        error: 'Failed to refresh news',
      );
    }
  }

  /// Open article URL in browser
  Future<void> openArticle(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        state = state.copyWith(error: 'Could not open article');
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to open article');
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for FeedViewModel
final feedViewModelProvider =
    StateNotifierProvider.family<FeedViewModel, FeedState, String?>(
  (ref, userId) {
    final newsRepo = ref.watch(newsRepositoryProvider);
    return FeedViewModel(newsRepo, userId);
  },
);

/// State class for feed
class FeedState {
  final List<NewsItem> news;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;

  const FeedState({
    this.news = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
  });

  FeedState copyWith({
    List<NewsItem>? news,
    bool? isLoading,
    bool? isRefreshing,
    String? error,
  }) {
    return FeedState(
      news: news ?? this.news,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: error,
    );
  }
}
