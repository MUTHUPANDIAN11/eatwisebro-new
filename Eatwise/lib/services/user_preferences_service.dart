import '../utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';

/// Service for managing user preferences including allergens, dark mode, etc.
class UserPreferencesService {
  static const String _allergensKey = 'user_allergens';
  static const String _darkModeKey = 'dark_mode_enabled';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _onboardingKey = 'onboarding_completed';

  // Common allergens list
  static const List<String> commonAllergens = [
    'Milk',
    'Eggs',
    'Fish',
    'Shellfish',
    'Tree Nuts',
    'Peanuts',
    'Wheat',
    'Soybeans',
    'Sesame',
    'Mustard',
    'Celery',
    'Lupin',
    'Molluscs',
    'Sulphites',
    'Gluten',
  ];

  /// Get user allergens
  static Future<List<String>> getUserAllergens() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // For authenticated non-anonymous users, try Firebase first
      if (user != null && !user.isAnonymous) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (doc.exists && doc.data()?['allergens'] != null) {
            final allergens = List<String>.from(doc.data()!['allergens']);
            AppLogger.debug(
                '✅ Retrieved ${allergens.length} allergens from Firebase');
            return allergens;
          }
        } catch (e) {
          AppLogger.debug('❌ CRITICAL: Failed to read allergens from Firestore: $e');
        }

        // Fallback to user-specific local storage
        final prefs = await SharedPreferences.getInstance();
        final allergensJson = prefs.getString('${_allergensKey}_${user.uid}');
        if (allergensJson != null) {
          final allergens = List<String>.from(json.decode(allergensJson));
          AppLogger.debug(
              '✅ Retrieved ${allergens.length} allergens from local storage (user-specific)');
          return allergens;
        }
      } else if (user != null && user.isAnonymous) {
        // For anonymous users, use guest-specific local storage
        final prefs = await SharedPreferences.getInstance();
        final allergensJson =
            prefs.getString('${_allergensKey}_guest_${user.uid}');
        if (allergensJson != null) {
          final allergens = List<String>.from(json.decode(allergensJson));
          AppLogger.debug(
              '✅ Retrieved ${allergens.length} allergens from local storage (guest)');
          return allergens;
        }
      } else {
        // No user logged in, use general local storage
        final prefs = await SharedPreferences.getInstance();
        final allergensJson = prefs.getString(_allergensKey);
        if (allergensJson != null) {
          final allergens = List<String>.from(json.decode(allergensJson));
          AppLogger.debug(
              '✅ Retrieved ${allergens.length} allergens from local storage (general)');
          return allergens;
        }
      }

      return [];
    } catch (e) {
      AppLogger.debug('❌ Error getting user allergens: $e');
      return [];
    }
  }

  /// Save user allergens
  static Future<bool> saveUserAllergens(List<String> allergens) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // For authenticated non-anonymous users, save to Firebase
      if (user != null && !user.isAnonymous) {
        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
            'allergens': allergens,
            'allergensUpdatedAt': FieldValue.serverTimestamp(),
            'email': user.email,
            'displayName': user.displayName,
            'lastActiveAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

          AppLogger.debug(
              '✅ User allergens saved to Firebase for: ${user.email ?? user.displayName}');
        } catch (e) {
          AppLogger.debug('❌ CRITICAL: Failed to save allergens to Firestore: $e');
          // Still continue to save locally as backup
        }

        // Also save to user-specific local storage as backup
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
            '${_allergensKey}_${user.uid}', json.encode(allergens));
        AppLogger.debug(
            '✅ User allergens saved locally (user-specific): ${allergens.join(', ')}');
      } else if (user != null && user.isAnonymous) {
        // For anonymous users, save to guest-specific local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
            '${_allergensKey}_guest_${user.uid}', json.encode(allergens));
        AppLogger.debug('✅ Guest allergens saved locally: ${allergens.join(', ')}');
      } else {
        // No user logged in, save to general local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_allergensKey, json.encode(allergens));
        AppLogger.debug(
            '✅ Allergens saved locally (general): ${allergens.join(', ')}');
      }

      return true;
    } catch (e) {
      AppLogger.debug('❌ Error saving user allergens: $e');
      return false;
    }
  }

  /// Get dark mode preference
  static Future<bool> isDarkModeEnabled() async {
    try {
      // Try to get from Firebase first
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.isAnonymous) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists && doc.data()?['darkMode'] != null) {
          return doc.data()!['darkMode'] as bool;
        }
      }

      // Fallback to local storage
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_darkModeKey) ?? false;
    } catch (e) {
      AppLogger.debug('❌ Error getting dark mode preference: $e');
      return false;
    }
  }

  /// Save dark mode preference
  static Future<bool> setDarkMode(bool enabled) async {
    try {
      // Save to Firebase if user is authenticated
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.isAnonymous) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'darkMode': enabled,
          'darkModeUpdatedAt': FieldValue.serverTimestamp(),
          'email': user.email,
          'displayName': user.displayName,
          'lastActiveAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        AppLogger.debug(
            '✅ Dark mode preference saved to Firebase for: ${user.email ?? user.displayName ?? 'Anonymous'}');
      }

      // Always save to local storage as backup
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkModeKey, enabled);

      AppLogger.debug('✅ Dark mode preference saved locally: $enabled');
      return true;
    } catch (e) {
      AppLogger.debug('❌ Error saving dark mode preference: $e');
      return false;
    }
  }

  /// Get notifications preference
  static Future<bool> areNotificationsEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_notificationsKey) ?? true;
    } catch (e) {
      AppLogger.debug('❌ Error getting notifications preference: $e');
      return true;
    }
  }

  /// Save notifications preference
  static Future<bool> setNotifications(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notificationsKey, enabled);
      return true;
    } catch (e) {
      AppLogger.debug('❌ Error saving notifications preference: $e');
      return false;
    }
  }

  /// Check if onboarding is completed
  static Future<bool> isOnboardingCompleted() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Anonymous users don't need onboarding
      if (user == null || user.isAnonymous) {
        return true;
      }

      // Check Firebase first for authenticated users
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists && doc.data()?['onboardingCompleted'] != null) {
          return doc.data()!['onboardingCompleted'] as bool;
        }
      } catch (e) {
        AppLogger.debug('Error checking onboarding status from Firebase: $e');
      }

      // Fallback to local storage
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('${_onboardingKey}_${user.uid}') ?? false;
    } catch (e) {
      AppLogger.debug('❌ Error checking onboarding status: $e');
      return false;
    }
  }

  /// Mark onboarding as completed
  static Future<bool> completeOnboarding() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.isAnonymous) {
        return true; // Anonymous users don't need onboarding
      }

      // Save to Firebase for authenticated users
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'onboardingCompleted': true,
          'onboardingCompletedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        AppLogger.debug(
            '✅ Onboarding completed in Firebase for: ${user.email ?? user.displayName}');
      } catch (e) {
        AppLogger.debug('Error saving onboarding to Firebase: $e');
      }

      // Also save locally as backup
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('${_onboardingKey}_${user.uid}', true);
      return true;
    } catch (e) {
      AppLogger.debug('❌ Error completing onboarding: $e');
      return false;
    }
  }

  /// Get all user preferences
  static Future<Map<String, dynamic>> getAllPreferences() async {
    try {
      return {
        'allergens': await getUserAllergens(),
        'darkMode': await isDarkModeEnabled(),
        'notifications': await areNotificationsEnabled(),
        'onboardingCompleted': await isOnboardingCompleted(),
      };
    } catch (e) {
      AppLogger.debug('❌ Error getting all preferences: $e');
      return {};
    }
  }

  /// Sync local preferences to Firebase when user logs in
  static Future<void> syncPreferencesToFirebase() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.isAnonymous) return;

      final prefs = await SharedPreferences.getInstance();
      final userDoc =
          FirebaseFirestore.instance.collection('users').doc(user.uid);

      // Get local preferences
      final localAllergens = prefs.getString(_allergensKey);
      final localDarkMode = prefs.getBool(_darkModeKey);

      Map<String, dynamic> dataToSync = {
        'syncedAt': FieldValue.serverTimestamp(),
      };

      if (localAllergens != null) {
        dataToSync['allergens'] = json.decode(localAllergens);
      }

      if (localDarkMode != null) {
        dataToSync['darkMode'] = localDarkMode;
      }

      await userDoc.set(dataToSync, SetOptions(merge: true));
      AppLogger.debug('✅ Preferences synced to Firebase');
    } catch (e) {
      AppLogger.debug('❌ Error syncing preferences to Firebase: $e');
    }
  }

  /// Check if a product contains user's allergens
  static Future<List<String>> checkForAllergens(
      List<String> ingredients) async {
    try {
      final userAllergens = await getUserAllergens();
      final foundAllergens = <String>[];

      for (final allergen in userAllergens) {
        for (final ingredient in ingredients) {
          if (ingredient.toLowerCase().contains(allergen.toLowerCase())) {
            foundAllergens.add(allergen);
            break;
          }
        }
      }

      return foundAllergens;
    } catch (e) {
      AppLogger.debug('❌ Error checking for allergens: $e');
      return [];
    }
  }

  /// Clear all user preferences
  static Future<void> clearAllPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_allergensKey);
      await prefs.remove(_darkModeKey);
      await prefs.remove(_notificationsKey);
      await prefs.remove(_onboardingKey);

      AppLogger.debug('✅ All preferences cleared');
    } catch (e) {
      AppLogger.debug('❌ Error clearing preferences: $e');
    }
  }

  /// Get user profile data from Firebase (for debugging/display)
  static Future<Map<String, dynamic>?> getUserProfileFromFirebase() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.isAnonymous) return null;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        return data;
      }

      return null;
    } catch (e) {
      AppLogger.debug('❌ Error getting user profile from Firebase: $e');
      return null;
    }
  }

  /// Check if tutorial is completed
  static Future<bool> isTutorialCompleted() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Check Firebase first for authenticated users
      if (user != null && !user.isAnonymous) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (doc.exists && doc.data()?['tutorialCompleted'] != null) {
            return doc.data()!['tutorialCompleted'] as bool;
          }
        } catch (e) {
          AppLogger.debug('Error checking tutorial status from Firebase: $e');
        }

        // Fallback to user-specific local storage
        final prefs = await SharedPreferences.getInstance();
        return prefs.getBool('tutorial_completed_${user.uid}') ?? false;
      } else if (user != null && user.isAnonymous) {
        // For anonymous users, use guest-specific local storage
        final prefs = await SharedPreferences.getInstance();
        return prefs.getBool('tutorial_completed_guest_${user.uid}') ?? false;
      } else {
        // No user logged in, use general local storage
        final prefs = await SharedPreferences.getInstance();
        return prefs.getBool('tutorial_completed') ?? false;
      }
    } catch (e) {
      AppLogger.debug('❌ Error checking tutorial status: $e');
      return false;
    }
  }

  /// Mark tutorial as completed
  static Future<bool> completeTutorial() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Save to Firebase for authenticated users
      if (user != null && !user.isAnonymous) {
        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
            'tutorialCompleted': true,
            'tutorialCompletedAt': FieldValue.serverTimestamp(),
            'email': user.email,
            'displayName': user.displayName,
            'lastActiveAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

          AppLogger.debug(
              '✅ Tutorial completed in Firebase for: ${user.email ?? user.displayName}');
        } catch (e) {
          AppLogger.debug('Error saving tutorial completion to Firebase: $e');
        }

        // Also save to user-specific local storage as backup
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('tutorial_completed_${user.uid}', true);
        AppLogger.debug('✅ Tutorial completion saved locally (user-specific)');
      } else if (user != null && user.isAnonymous) {
        // For anonymous users, save to guest-specific local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('tutorial_completed_guest_${user.uid}', true);
        AppLogger.debug('✅ Tutorial completion saved locally (guest)');
      } else {
        // No user logged in, save to general local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('tutorial_completed', true);
        AppLogger.debug('✅ Tutorial completion saved locally (general)');
      }

      return true;
    } catch (e) {
      AppLogger.debug('❌ Error completing tutorial: $e');
      return false;
    }
  }

  // DOSHA MANAGEMENT METHODS

  /// Get Prakriti (constitutional) dosha profile
  static Future<Map<String, double>?> getPrakriti() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Try Firebase first for authenticated users
      if (user != null && !user.isAnonymous) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (doc.exists && doc.data()?['prakriti'] != null) {
            final prakriti = Map<String, dynamic>.from(doc.data()!['prakriti']);
            return Map<String, double>.from(prakriti
                .map((key, value) => MapEntry(key, (value as num).toDouble())));
          }
        } catch (e) {
          AppLogger.debug('Error fetching prakriti from Firebase: $e');
        }

        // Fallback to user-specific local storage
        final prefs = await SharedPreferences.getInstance();
        final prakritiJson = prefs.getString('prakriti_${user.uid}');
        if (prakritiJson != null) {
          final prakriti = Map<String, dynamic>.from(json.decode(prakritiJson));
          return Map<String, double>.from(prakriti
              .map((key, value) => MapEntry(key, (value as num).toDouble())));
        }
      }

      return null;
    } catch (e) {
      AppLogger.debug('❌ Error getting prakriti: $e');
      return null;
    }
  }

  /// Save Prakriti (constitutional) dosha profile
  static Future<bool> savePrakriti(Map<String, double> prakriti) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Save to Firebase for authenticated users
      if (user != null && !user.isAnonymous) {
        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
            'prakriti': prakriti,
            'prakritiUpdatedAt': FieldValue.serverTimestamp(),
            'email': user.email,
            'displayName': user.displayName,
            'lastActiveAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

          AppLogger.debug('✅ Prakriti saved to Firebase');
        } catch (e) {
          AppLogger.debug('Error saving prakriti to Firebase: $e');
        }

        // Also save to user-specific local storage as backup
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('prakriti_${user.uid}', json.encode(prakriti));
        AppLogger.debug('✅ Prakriti saved locally');
      }

      return true;
    } catch (e) {
      AppLogger.debug('❌ Error saving prakriti: $e');
      return false;
    }
  }

  /// Get Vikriti (current state) dosha profile
  static Future<Map<String, double>?> getVikriti() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Try Firebase first for authenticated users
      if (user != null && !user.isAnonymous) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (doc.exists && doc.data()?['vikriti'] != null) {
            final vikriti = Map<String, dynamic>.from(doc.data()!['vikriti']);
            return Map<String, double>.from(vikriti
                .map((key, value) => MapEntry(key, (value as num).toDouble())));
          }
        } catch (e) {
          AppLogger.debug('Error fetching vikriti from Firebase: $e');
        }

        // Fallback to user-specific local storage
        final prefs = await SharedPreferences.getInstance();
        final vikritiJson = prefs.getString('vikriti_${user.uid}');
        if (vikritiJson != null) {
          final vikriti = Map<String, dynamic>.from(json.decode(vikritiJson));
          return Map<String, double>.from(vikriti
              .map((key, value) => MapEntry(key, (value as num).toDouble())));
        }
      }

      return null;
    } catch (e) {
      AppLogger.debug('❌ Error getting vikriti: $e');
      return null;
    }
  }

  /// Save Vikriti (current state) dosha profile
  static Future<bool> saveVikriti(Map<String, double> vikriti) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Save to Firebase for authenticated users
      if (user != null && !user.isAnonymous) {
        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
            'vikriti': vikriti,
            'vikritiUpdatedAt': FieldValue.serverTimestamp(),
            'email': user.email,
            'displayName': user.displayName,
            'lastActiveAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

          AppLogger.debug('✅ Vikriti saved to Firebase');
        } catch (e) {
          AppLogger.debug('Error saving vikriti to Firebase: $e');
        }

        // Also save to user-specific local storage as backup
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('vikriti_${user.uid}', json.encode(vikriti));
        AppLogger.debug('✅ Vikriti saved locally');
      }

      return true;
    } catch (e) {
      AppLogger.debug('❌ Error saving vikriti: $e');
      return false;
    }
  }

  /// Get dominant dosha
  static Future<String?> getDominantDosha() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && !user.isAnonymous) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (doc.exists && doc.data()?['dominant_dosha'] != null) {
            return doc.data()!['dominant_dosha'] as String;
          }
        } catch (e) {
          AppLogger.debug('Error fetching dominant dosha from Firebase: $e');
        }
      }

      // Calculate from prakriti if not stored
      final prakriti = await getPrakriti();
      if (prakriti != null) {
        return _calculateDominantDosha(prakriti);
      }

      return null;
    } catch (e) {
      AppLogger.debug('❌ Error getting dominant dosha: $e');
      return null;
    }
  }

  /// ✅ BUILD 15.9: Save dominant dosha to Firestore
  static Future<bool> saveDominantDosha(String dominantDosha) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && !user.isAnonymous) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'dominant_dosha': dominantDosha,
          'dominant_dosha_updated_at': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        AppLogger.debug('✅ Saved dominant dosha to Firestore: $dominantDosha');
        return true;
      }

      AppLogger.debug('⚠️ Cannot save dominant dosha - no authenticated user');
      return false;
    } catch (e) {
      AppLogger.debug('❌ Error saving dominant dosha: $e');
      return false;
    }
  }

  /// Get current imbalances
  static Future<List<String>> getCurrentImbalances() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && !user.isAnonymous) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (doc.exists && doc.data()?['current_imbalances'] != null) {
            return List<String>.from(doc.data()!['current_imbalances']);
          }
        } catch (e) {
          AppLogger.debug('Error fetching imbalances from Firebase: $e');
        }
      }

      return [];
    } catch (e) {
      AppLogger.debug('❌ Error getting current imbalances: $e');
      return [];
    }
  }

  /// Helper method to calculate dominant dosha
  static String _calculateDominantDosha(Map<String, double> doshaScores) {
    final sortedDoshas = doshaScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final highest = sortedDoshas[0];
    final secondHighest = sortedDoshas[1];

    // If difference is less than 10%, it's a dual-dosha type
    if ((highest.value - secondHighest.value) < 10) {
      return '${highest.key}_${secondHighest.key}';
    }

    return highest.key;
  }
}
