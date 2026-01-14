import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../viewmodels/feed_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/news_card.dart';
import '../widgets/empty_state_widget.dart';

class FeedView extends ConsumerStatefulWidget {
  final VoidCallback? onNavigateToSettings;

  const FeedView({super.key, this.onNavigateToSettings});

  @override
  ConsumerState<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends ConsumerState<FeedView> {
  @override
  void initState() {
    super.initState();
    // Load news when view initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user != null) {
        ref.read(feedViewModelProvider(user.id).notifier).loadNews();
      }
    });
  }

  Future<void> _handleRefresh() async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user != null) {
      await ref.read(feedViewModelProvider(user.id).notifier).refreshNews();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authRepositoryProvider).currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            'NOT AUTHENTICATED',
            style: TextStyle(color: AppColors.matrixGreen),
          ),
        ),
      );
    }

    final newsStream = ref.watch(newsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '> ${AppStrings.appName.toUpperCase()}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.matrixGreen,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '> PERSONALIZED NEWS FEED',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                  ),
                ],
              ),
            ),

            // News List
            Expanded(
              child: newsStream.when(
                data: (newsList) {
                  if (newsList.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.article_outlined,
                      title: 'NO NEWS AVAILABLE',
                      message:
                          'Check your preferences in Settings\nor wait for new articles to arrive',
                      actionLabel: widget.onNavigateToSettings != null
                          ? 'GO TO SETTINGS'
                          : null,
                      onAction: widget.onNavigateToSettings,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _handleRefresh,
                    color: AppColors.matrixGreen,
                    backgroundColor: AppColors.surface,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      itemCount: newsList.length,
                      itemBuilder: (context, index) {
                        final newsItem = newsList[index];
                        return NewsCard(
                          newsItem: newsItem,
                          onTap: () {
                            ref
                                .read(feedViewModelProvider(user.id).notifier)
                                .openArticle(newsItem.url);
                          },
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.matrixGreen,
                  ),
                ),
                error: (error, stack) => EmptyStateWidget(
                  icon: Icons.error_outline,
                  title: 'ERROR LOADING NEWS',
                  message: error.toString(),
                  actionLabel: 'RETRY',
                  onAction: _handleRefresh,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
