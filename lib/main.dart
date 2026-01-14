import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'core/constants.dart';
import 'data/services/notification_service.dart';
import 'ui/viewmodels/auth_viewmodel.dart';
import 'ui/views/login_view.dart';
import 'ui/views/settings_view.dart';
import 'ui/views/feed_view.dart';
import 'ui/views/splash_screen.dart';

/// Top-level background message handler
/// This function must be top-level to handle notifications when app is terminated
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if not already initialized
  await Firebase.initializeApp();

  print('Background message received: ${message.messageId}');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Data: ${message.data}');

  // The notification will be displayed by the system
  // Custom sound will play if configured in the notification payload
}

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Supabase
  await Supabase.initialize(
    url: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: '',
    ),
    anonKey: const String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: '',
    ),
  );

  // Register background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize notification service
  await NotificationService.instance.initialize();

  // Check for initial message (app opened from terminated state via notification)
  final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    print('App opened from notification: ${initialMessage.messageId}');
    // TODO: Handle navigation based on initial message
  }

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: currentUser.when(
        data: (user) => user != null ? const HomePage() : const LoginView(),
        loading: () => const SplashScreen(),
        error: (_, __) => const LoginView(),
      ),
    );
  }

  /// Build the Matrix-themed dark theme
  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // Color scheme
      colorScheme: const ColorScheme.dark(
        primary: AppColors.matrixGreen,
        secondary: AppColors.matrixGreen,
        surface: AppColors.surface,
        background: AppColors.background,
        onPrimary: AppColors.background,
        onSecondary: AppColors.background,
        onSurface: AppColors.matrixGreen,
        onBackground: AppColors.matrixGreen,
      ),

      // Scaffold background
      scaffoldBackgroundColor: AppColors.background,

      // App bar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.matrixGreen,
        elevation: 0,
        centerTitle: true,
      ),

      // Text theme with monospaced font using Google Fonts
      textTheme: GoogleFonts.robotoMonoTextTheme(
        ThemeData.dark().textTheme.apply(
              bodyColor: AppColors.matrixGreen,
              displayColor: AppColors.matrixGreen,
            ),
      ).copyWith(
        bodySmall: GoogleFonts.robotoMono(
          color: AppColors.secondaryText,
        ),
        labelSmall: GoogleFonts.robotoMono(
          color: AppColors.secondaryText,
        ),
      ),

      // Card theme
      cardTheme: const CardTheme(
        color: AppColors.surface,
        elevation: 2,
      ),

      // Icon theme
      iconTheme: const IconThemeData(
        color: AppColors.matrixGreen,
      ),
    );
  }
}

/// Temporary home page - will be replaced with actual UI implementation
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String? _fcmToken;
  bool _isLoading = true;
  int _selectedIndex = 0; // 0 = Feed, 1 = Settings

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Get FCM token
    final token = await NotificationService.instance.getToken();

    // Listen to token updates
    NotificationService.instance.tokenStream.listen((newToken) {
      if (mounted && newToken != null) {
        setState(() {
          _fcmToken = newToken;
        });
        _syncTokenToSupabase(newToken);
      }
    });

    if (mounted) {
      setState(() {
        _fcmToken = token;
        _isLoading = false;
      });
    }

    // Sync token to Supabase if user is logged in
    if (token != null) {
      await _syncTokenToSupabase(token);
    }
  }

  /// Sync FCM token to Supabase user_preferences table
  Future<void> _syncTokenToSupabase(String token) async {
    try {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user != null) {
        final supabase = Supabase.instance.client;

        // Check if preferences already exist
        final existingPrefs = await supabase
            .from('user_preferences')
            .select()
            .eq('id', user.id)
            .maybeSingle();

        if (existingPrefs != null) {
          // Row exists, ONLY update the FCM token
          await supabase.from('user_preferences').update({
            'fcm_token': token,
            'updated_at': DateTime.now().toIso8601String(),
          }).eq('id', user.id);
        } else {
          // Row doesn't exist, create it with defaults
          await supabase.from('user_preferences').insert({
            'id': user.id,
            'fcm_token': token,
            'categories': [
              'Politics',
              'Finance'
            ], // Default to Politics and Finance
            'keywords': [], // Default empty array
            'updated_at': DateTime.now().toIso8601String(),
          });
        }

        print('FCM token synced to Supabase');
      } else {
        print('No user logged in, skipping token sync');
      }
    } catch (e) {
      print('Error syncing token to Supabase: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      FeedView(
        onNavigateToSettings: () {
          setState(() {
            _selectedIndex = 1; // Switch to settings tab
          });
        },
      ),
      const SettingsView(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.matrixGreen,
        unselectedItemColor: AppColors.secondaryText,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.article),
            label: 'FEED',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'SETTINGS',
          ),
        ],
      ),
    );
  }

  Widget _buildFeedPlaceholder() {
    return SafeArea(
      child: Padding(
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
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.matrixGreen),
                color: AppColors.surface,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '> SYSTEM STATUS',
                    style: TextStyle(
                      color: AppColors.matrixGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'SYSTEM INITIALIZED',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                  const Text(
                    'NOTIFICATION SERVICE: ACTIVE',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '> FCM TOKEN',
                    style: TextStyle(
                      color: AppColors.matrixGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_isLoading)
                    const CircularProgressIndicator(
                      color: AppColors.matrixGreen,
                    )
                  else if (_fcmToken != null)
                    SelectableText(
                      _fcmToken!,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    )
                  else
                    const Text(
                      'NO TOKEN AVAILABLE',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Expanded(
              child: Center(
                child: Text(
                  '> AWAITING NEWS FEED IMPLEMENTATION...',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
