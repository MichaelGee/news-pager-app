/// Core constants for the AI News Pager app
library;

import 'package:flutter/material.dart';

/// App-wide color constants
class AppColors {
  AppColors._();

  /// Matrix green color for text and accents
  static const Color matrixGreen = Color(0xFF00FF41);

  /// Pure black background
  static const Color background = Color(0xFF000000);

  /// Slightly lighter black for cards/surfaces
  static const Color surface = Color(0xFF0A0A0A);

  /// Dim green for secondary text
  static const Color secondaryText = Color(0xFF00AA2E);
}

/// Notification configuration constants
class NotificationConfig {
  NotificationConfig._();

  /// Android notification channel ID for pager alerts
  static const String channelId = 'pager_alerts';

  /// Android notification channel name
  static const String channelName = 'Pager Alerts';

  /// Android notification channel description
  static const String channelDescription = 'High-priority news alerts';

  /// Custom sound file name (without extension)
  static const String soundFileName = 'pager_beep';

  /// iOS sound file name (must be .aiff format)
  static const String iosSoundFile = 'pager_beep.aiff';
}

/// Supabase table names
class SupabaseTables {
  SupabaseTables._();

  /// User preferences table
  static const String userPreferences = 'user_preferences';

  /// Processed news table
  static const String processedNews = 'processed_news';
}

/// App-wide string constants
class AppStrings {
  AppStrings._();

  static const String appName = 'AI News Pager';
}

/// Available news categories
class NewsCategories {
  NewsCategories._();

  static const Map<String, String> _mapping = {
    'Technology': 'Tech',
    'Business/Economy': 'Finance',
    'Sport': 'Sports',
    'Politics': 'Politics',
    'Science': 'Science',
    'Health': 'Health',
    'Entertainment': 'Entertainment',
  };

  /// Get all UI labels for display
  static List<String> get uiLabels => _mapping.keys.toList();

  /// Convert UI label to backend value
  static String toBackend(String uiLabel) => _mapping[uiLabel] ?? uiLabel;

  /// Convert backend value to UI label
  static String toUi(String backendValue) {
    for (var entry in _mapping.entries) {
      if (entry.value == backendValue) return entry.key;
    }
    return backendValue;
  }
}
