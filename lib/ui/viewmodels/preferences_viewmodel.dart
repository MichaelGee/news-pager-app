import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_preferences.dart';
import '../../data/repositories/preferences_repository.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../../data/repositories/auth_repository.dart';

/// Provider for PreferencesRepository
final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  return PreferencesRepository();
});

/// Provider for current user preferences
final userPreferencesProvider = StreamProvider<UserPreferences?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final prefsRepo = ref.watch(preferencesRepositoryProvider);

  final user = authRepo.currentUser;
  if (user == null) {
    return Stream.value(null);
  }

  return prefsRepo.preferencesStream(user.id);
});

/// ViewModel for managing user preferences
class PreferencesViewModel extends StateNotifier<PreferencesState> {
  final PreferencesRepository _preferencesRepository;
  final String _userId;

  PreferencesViewModel(this._preferencesRepository, this._userId)
      : super(const PreferencesState());

  /// Load user preferences
  Future<void> loadPreferences() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final prefs = await _preferencesRepository.getPreferences(_userId);

      if (prefs != null) {
        state = state.copyWith(
          categories: prefs.categories,
          keywords: prefs.keywords,
          isLoading: false,
        );
      } else {
        // No preferences yet, use empty lists
        state = state.copyWith(
          categories: [],
          keywords: [],
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load preferences',
      );
    }
  }

  /// Toggle a category selection
  void toggleCategory(String category) {
    final currentCategories = List<String>.from(state.categories);

    if (currentCategories.contains(category)) {
      currentCategories.remove(category);
    } else {
      currentCategories.add(category);
    }

    state = state.copyWith(categories: currentCategories);
  }

  /// Update keywords from comma-separated string
  void updateKeywords(String keywordsText) {
    final keywordsList = keywordsText
        .split(',')
        .map((k) => k.trim())
        .where((k) => k.isNotEmpty)
        .toList();

    state = state.copyWith(keywords: keywordsList);
  }

  /// Save preferences to Supabase
  Future<void> savePreferences() async {
    state = state.copyWith(isSaving: true, error: null);

    try {
      // Ensure at least one category is selected (Default to 'Politics' and 'Finance')
      var categoriesToSave = state.categories;
      if (categoriesToSave.isEmpty) {
        categoriesToSave = ['Politics', 'Finance'];
        // Update state to reflect the default selection
        state = state.copyWith(categories: categoriesToSave);
      }

      final preferences = UserPreferences(
        userId: _userId,
        categories: categoriesToSave,
        keywords: state.keywords,
        fcmToken: null, // FCM token is managed separately
        updatedAt: DateTime.now(),
      );

      await _preferencesRepository.updatePreferences(preferences);

      state = state.copyWith(
        isSaving: false,
        saveSuccess: true,
      );

      // Reset success flag after a delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          state = state.copyWith(saveSuccess: false);
        }
      });
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to save preferences',
      );
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for PreferencesViewModel
final preferencesViewModelProvider = StateNotifierProvider.family<
    PreferencesViewModel, PreferencesState, String>(
  (ref, userId) {
    final prefsRepo = ref.watch(preferencesRepositoryProvider);
    return PreferencesViewModel(prefsRepo, userId);
  },
);

/// State class for preferences
class PreferencesState {
  final List<String> categories;
  final List<String> keywords;
  final bool isLoading;
  final bool isSaving;
  final bool saveSuccess;
  final String? error;

  const PreferencesState({
    this.categories = const [],
    this.keywords = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.saveSuccess = false,
    this.error,
  });

  PreferencesState copyWith({
    List<String>? categories,
    List<String>? keywords,
    bool? isLoading,
    bool? isSaving,
    bool? saveSuccess,
    String? error,
  }) {
    return PreferencesState(
      categories: categories ?? this.categories,
      keywords: keywords ?? this.keywords,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      saveSuccess: saveSuccess ?? this.saveSuccess,
      error: error,
    );
  }
}
