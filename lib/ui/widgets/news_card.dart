import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/news_item.dart';
import '../../core/constants.dart';

/// Individual news card widget with Matrix theme
class NewsCard extends StatelessWidget {
  final NewsItem newsItem;
  final VoidCallback onTap;

  const NewsCard({
    super.key,
    required this.newsItem,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(
            color: AppColors.secondaryText,
            width: 1,
          ),
          borderRadius:
              BorderRadius.circular(0), // Sharp corners for Matrix theme
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.matrixGreen),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Text(
                NewsCategories.toUi(newsItem.category).toUpperCase(),
                style: const TextStyle(
                  color: AppColors.matrixGreen,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              newsItem.title,
              style: const TextStyle(
                color: AppColors.matrixGreen,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),

            // Summary
            if (newsItem.summary.isNotEmpty) ...[
              Text(
                newsItem.summary,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 14,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
            ],

            // Keywords
            if (newsItem.keywords.isNotEmpty) ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: newsItem.keywords.take(3).map((keyword) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.secondaryText.withOpacity(0.5),
                      ),
                      borderRadius: BorderRadius.circular(0),
                    ),
                    child: Text(
                      '#${keyword.toLowerCase()}',
                      style: TextStyle(
                        color: AppColors.secondaryText.withOpacity(0.8),
                        fontSize: 10,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],

            // Date and tap indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateFormat.format(newsItem.publishedAt),
                  style: TextStyle(
                    color: AppColors.secondaryText.withOpacity(0.7),
                    fontSize: 11,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      'TAP TO READ',
                      style: TextStyle(
                        color: AppColors.matrixGreen.withOpacity(0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      color: AppColors.matrixGreen.withOpacity(0.7),
                      size: 14,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
