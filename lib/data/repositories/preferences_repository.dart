import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_preferences.dart';

/// Repository for managing user preferences in Supabase
class PreferencesRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get user preferences by user ID
  Future<UserPreferences?> getPreferences(String userId) async {
    try {
      final response = await _supabase
          .from('user_preferences')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return UserPreferences.fromJson(response);
    } catch (e) {
      print('Error fetching preferences: $e');
      rethrow;
    }
  }

  /// Update or insert user preferences (categories and keywords only)
  Future<void> updatePreferences(UserPreferences preferences) async {
    try {
      // Only update categories, keywords, and updated_at
      // Do NOT overwrite fcm_token
      await _supabase.from('user_preferences').upsert({
        'id': preferences.userId,
        'categories': preferences.categories,
        'keywords': preferences.keywords,
        'updated_at': preferences.updatedAt.toIso8601String(),
        // fcm_token is intentionally NOT included to preserve existing value
      }, onConflict: 'id');
    } catch (e) {
      print('Error updating preferences: $e');
      rethrow;
    }
  }

  /// Update only the FCM token
  Future<void> updateFcmToken(String userId, String token) async {
    try {
      await _supabase.from('user_preferences').upsert({
        'id': userId,
        'fcm_token': token,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id');
    } catch (e) {
      print('Error updating FCM token: $e');
      rethrow;
    }
  }

  /// Stream of preferences changes for a user
  Stream<UserPreferences?> preferencesStream(String userId) {
    return _supabase
        .from('user_preferences')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map((data) {
          if (data.isEmpty) return null;
          return UserPreferences.fromJson(data.first);
        });
  }
}
