import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'utils/app_logger.dart';

class FirebaseConfig {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Firebase.initializeApp(
        options: kIsWeb
            ? const FirebaseOptions(
                apiKey: 'AIzaSyApuYGBiLfgZH3_eeu5J5xgWjjDD22joH8',
                appId: '1:95265449953:web:c314c8d04278ea4b5f14a0',
                messagingSenderId: '95265449953',
                projectId: 'eatwiselybro-55a75',
                authDomain: 'eatwiselybro-55a75.firebaseapp.com',
                storageBucket: 'eatwiselybro-55a75.firebasestorage.app',
                measurementId: 'G-MZK59431L1',
              )
            : DefaultFirebaseOptions.currentPlatform,
      );
      _initialized = true;
      AppLogger.info('Firebase initialized');
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('duplicate-app') ||
          msg.contains('already exists') ||
          msg.contains('[DEFAULT]')) {
        _initialized = true;
        AppLogger.info('Firebase already initialized — reusing existing app');
      } else {
        AppLogger.error('Firebase initialization failed: $e');
      }
    }
  }

  static bool get isInitialized => _initialized;
}
