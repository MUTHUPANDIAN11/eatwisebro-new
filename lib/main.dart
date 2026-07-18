import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'utils/app_logger.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '/screens/home_screen.dart';
import '/screens/landing_screen.dart';
import '/screens/tutorial_screen.dart';
import 'package:get/get.dart';
import 'firebase_config.dart';
import 'routes/app_routes.dart';
import 'services/user_preferences_service.dart';
import 'Controller/unified_auth_controller.dart';
import 'Controller/theme_controller.dart';
import 'Controller/home_controller.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await FirebaseConfig.initialize();

    // Initialize Crashlytics (disabled on web where it's not supported)
    if (!kIsWeb) {
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
      // Disable Crashlytics data collection in debug mode
      await FirebaseCrashlytics.instance
          .setCrashlyticsCollectionEnabled(!kDebugMode);
    }

    Get.put(UnifiedAuthController());
    Get.put(ThemeController());
    Get.put(HomeController());
  } catch (e, stack) {
    AppLogger.error('App initialization error: $e', e, stack);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find<ThemeController>();

    return Obx(() => GetMaterialApp(
          title: 'EatWisely Bro',
          debugShowCheckedModeBanner: false,

          // Theme configuration
          theme: ThemeController.lightTheme,
          darkTheme: ThemeController.darkTheme,
          themeMode: themeController.isDarkMode.value
              ? ThemeMode.dark
              : ThemeMode.light,

          // Routes
          initialRoute: AppRoutes.initial,
          getPages: AppRoutes.pages,
          // EasyLoading configuration
          builder: EasyLoading.init(),
        ));
  }
}

/// Wrapper to handle authentication and onboarding flow
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  AuthWrapperState createState() => AuthWrapperState();
}

class AuthWrapperState extends State<AuthWrapper> {
  // Use getters to avoid type mismatch during hot reload
  UnifiedAuthController get authController => Get.find<UnifiedAuthController>();
  ThemeController get themeController => Get.find<ThemeController>();

  bool isLoading = true;
  bool needsTutorial = false;
  bool hasValidSession = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();

    // Listen to both Firebase and fallback auth state changes
    ever(Get.find<UnifiedAuthController>().firebaseUser, (user) {
      AppLogger.info('🔄 Firebase auth state changed: ${user?.uid ?? 'null'}');
      _handleAuthStateChange();
    });

    ever(Get.find<UnifiedAuthController>().fallbackUser, (user) {
      AppLogger.info(
          '🔄 Fallback auth state changed: ${user?['uid'] ?? 'null'}');
      _handleAuthStateChange();
    });
  }

  Future<void> _initializeApp() async {
    try {
      // Wait for theme to load
      await themeController.loadThemePreference();

      // Check for valid existing session
      await _checkValidSession();

      if (hasValidSession) {
        await _checkTutorialAndSetup();
      }

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      AppLogger.info('❌ Error initializing app: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _handleAuthStateChange() async {
    if (!mounted) return;

    // Add small delay to prevent rapid state changes
    await Future.delayed(Duration(milliseconds: 100));
    if (!mounted) return;

    AppLogger.info('🔄 Handling auth state change...');

    // Reset state
    setState(() {
      isLoading = true;
      hasValidSession = false;
      needsTutorial = false;
    });

    // Add another small delay for UI stability
    await Future.delayed(Duration(milliseconds: 200));

    // Recheck session validity
    await _checkValidSession();

    if (hasValidSession) {
      await _checkTutorialAndSetup();
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _checkValidSession() async {
    try {
      hasValidSession = authController.isLoggedIn;
    } catch (e) {
      hasValidSession = false;
    }
  }

  Future<void> _checkTutorialAndSetup() async {
    try {
      if (!hasValidSession) return;

      // Check if tutorial is completed
      bool tutorialCompleted =
          await UserPreferencesService.isTutorialCompleted();
      needsTutorial = !tutorialCompleted;

      AppLogger.info('🔍 Tutorial completed: $tutorialCompleted');
    } catch (e) {
      AppLogger.info('❌ Error checking tutorial: $e');
      needsTutorial = false;
    }
  }

  void _onTutorialComplete() async {
    // Mark tutorial as completed
    await UserPreferencesService.completeTutorial();

    // Recheck what's needed next
    await _checkTutorialAndSetup();

    setState(() {
      needsTutorial = false;
    });

    // Guest users skip assessment and go straight to home
    final currentUser = authController.currentUserInfo;
    final isGuest = currentUser?['isAnonymous'] == true;
    if (isGuest) {
      Get.offAllNamed('/home');
    } else {
      // Navigate to dosha assessment after tutorial for registered users
      Get.offAllNamed('/basic-info');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Get.isDarkMode ? Color(0xFF121212) : Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: Colors.green,
                strokeWidth: 3,
              ),
              SizedBox(height: 20),
              Text(
                'Loading EatWisely Bro...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Get.isDarkMode ? Colors.white : Colors.grey[600],
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Only proceed to home if we have a valid session
    if (hasValidSession && authController.isLoggedIn) {
      // Show tutorial first for new users
      if (needsTutorial) {
        return TutorialScreen(
          onComplete: _onTutorialComplete,
        );
      }

      // User is logged in with valid session and all setup is complete
      return HomeScreen();
    }

    // No valid session, show landing page
    return LandingPage();
  }
}
