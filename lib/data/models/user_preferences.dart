/// Model for user preferences including categories, keywords, and FCM token
class UserPreferences {
  final String userId;
  final List<String> categories;
  final List<String> keywords;
  final String? fcmToken;
  final DateTime updatedAt;

  const UserPreferences({
    required this.userId,
    required this.categories,
    required this.keywords,
    this.fcmToken,
    required this.updatedAt,
  });

  /// Create UserPreferences from JSON
  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      userId: json['id']?.toString() ?? '', // Use 'id' not 'user_id'
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      keywords: (json['keywords'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      fcmToken: json['fcm_token'] as String?,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  /// Convert UserPreferences to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': userId, // Use 'id' not 'user_id'
      'categories': categories,
      'keywords': keywords,
      'fcm_token': fcmToken,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  UserPreferences copyWith({
    String? userId,
    List<String>? categories,
    List<String>? keywords,
    String? fcmToken,
    DateTime? updatedAt,
  }) {
    return UserPreferences(
      userId: userId ?? this.userId,
      categories: categories ?? this.categories,
      keywords: keywords ?? this.keywords,
      fcmToken: fcmToken ?? this.fcmToken,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Create empty preferences for a user
  factory UserPreferences.empty(String userId) {
    return UserPreferences(
      userId: userId,
      categories: [],
      keywords: [],
      fcmToken: null,
      updatedAt: DateTime.now(),
    );
  }
}
