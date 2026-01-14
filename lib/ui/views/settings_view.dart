import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../viewmodels/preferences_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/category_chip.dart';

class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  final _keywordsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load preferences when view initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user != null) {
        ref
            .read(preferencesViewModelProvider(user.id).notifier)
            .loadPreferences();
      }
    });
  }

  @override
  void dispose() {
    _keywordsController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user != null) {
      // Update keywords from text field
      ref
          .read(preferencesViewModelProvider(user.id).notifier)
          .updateKeywords(_keywordsController.text);

      // Save to Supabase
      await ref
          .read(preferencesViewModelProvider(user.id).notifier)
          .savePreferences();
    }
  }

  Future<void> _handleLogout() async {
    await ref.read(authViewModelProvider.notifier).signOut();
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

    final prefsState = ref.watch(preferencesViewModelProvider(user.id));
    final prefsNotifier =
        ref.read(preferencesViewModelProvider(user.id).notifier);

    // Update keywords text field when preferences load
    if (prefsState.keywords.isNotEmpty && _keywordsController.text.isEmpty) {
      _keywordsController.text = prefsState.keywords.join(', ');
    }

    // Show success/error messages
    ref.listen<PreferencesState>(preferencesViewModelProvider(user.id),
        (previous, next) {
      if (next.saveSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preferences saved successfully'),
            backgroundColor: AppColors.matrixGreen,
            duration: Duration(seconds: 2),
          ),
        );
      }
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
          ),
        );
        prefsNotifier.clearError();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          '> SETTINGS',
          style: TextStyle(
            color: AppColors.matrixGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.matrixGreen),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: prefsState.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.matrixGreen,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // User Email
                  Text(
                    '> USER: ${user.email?.toUpperCase() ?? "UNKNOWN"}',
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Categories Section
                  const Text(
                    '> SELECT CATEGORIES',
                    style: TextStyle(
                      color: AppColors.matrixGreen,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: NewsCategories.uiLabels.map((uiLabel) {
                      final backendValue = NewsCategories.toBackend(uiLabel);
                      final isSelected =
                          prefsState.categories.contains(backendValue);
                      return CategoryChip(
                        category: uiLabel,
                        isSelected: isSelected,
                        onTap: () => prefsNotifier.toggleCategory(backendValue),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),

                  // Keywords Section
                  const Text(
                    '> KEYWORDS (COMMA-SEPARATED)',
                    style: TextStyle(
                      color: AppColors.matrixGreen,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _keywordsController,
                    maxLines: 3,
                    style: const TextStyle(color: AppColors.matrixGreen),
                    decoration: InputDecoration(
                      hintText: 'e.g., AI, blockchain, climate change',
                      hintStyle: TextStyle(
                        color: AppColors.secondaryText.withOpacity(0.5),
                      ),
                      enabledBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.secondaryText),
                        borderRadius: BorderRadius.zero,
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide:
                            BorderSide(color: AppColors.matrixGreen, width: 2),
                        borderRadius: BorderRadius.zero,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: prefsState.isSaving ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: AppColors.matrixGreen,
                        side: const BorderSide(
                            color: AppColors.matrixGreen, width: 2),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: prefsState.isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.matrixGreen,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              '> SAVE PREFERENCES',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
