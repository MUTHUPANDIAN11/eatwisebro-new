import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_logger.dart';
import 'dart:convert';
import 'dart:math';

/// Fallback authentication service for when Firebase is not accessible
/// This provides basic authentication functionality using local storage
class FallbackAuthService {
  static const String _userKey = 'fallback_user';
  static const String _sessionKey = 'fallback_session';
  
  /// Create a mock user session when Firebase is not available
  static Future<Map<String, dynamic>?> createAnonymousSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Generate a mock user ID
      final userId = 'anonymous_${_generateRandomId()}';
      final sessionId = 'session_${_generateRandomId()}';
      
      final userData = {
        'uid': userId,
        'sessionId': sessionId,
        'isAnonymous': true,
        'createdAt': DateTime.now().toIso8601String(),
        'provider': 'fallback',
        'displayName': 'Anonymous User',
        'email': null,
      };
      
      // Store user data locally
      await prefs.setString(_userKey, json.encode(userData));
      await prefs.setString(_sessionKey, sessionId);
      
      AppLogger.info('✅ Fallback anonymous session created: $userId');
      return userData;
      
    } catch (e) {
      AppLogger.info('❌ Failed to create fallback session: $e');
      return null;
    }
  }
  
  /// Get current fallback user session
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString(_userKey);

      if (userDataString != null) {
        final userData = json.decode(userDataString) as Map<String, dynamic>;

        // Keep the fallback session by default (do not expire automatically).
        // This ensures users stay logged in even if the app is closed or removed from recent apps.
        return userData;
      }

      return null;
    } catch (e) {
      AppLogger.info('❌ Failed to get current fallback user: $e');
      return null;
    }
  }

  /// Save the fallback user session to shared preferences
  static Future<void> saveUserSession(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, json.encode(userData));
      AppLogger.info('✅ Fallback session persisted to local storage');
    } catch (e) {
      AppLogger.info('❌ Failed to save fallback session: $e');
    }
  }
  
  /// Sign out from fallback session
  static Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      await prefs.remove(_sessionKey);
      AppLogger.info('✅ Fallback session signed out');
    } catch (e) {
      AppLogger.info('❌ Failed to sign out from fallback session: $e');
    }
  }
  
  /// Check if user is signed in with fallback auth
  static Future<bool> isSignedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }
  
  /// Save scan history locally when Firebase is not available
  static Future<bool> saveScanHistory({
    required String productName,
    required Map<String, dynamic> analysisResult,
    String? imagePath,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = await getCurrentUser();
      
      if (user == null) {
        AppLogger.info('❌ No fallback user session found');
        return false;
      }
      
      // Get existing scan history
      final historyKey = 'scan_history_${user['uid']}';
      final existingHistoryString = prefs.getString(historyKey) ?? '[]';
      final existingHistory = json.decode(existingHistoryString) as List;
      
      // Create new scan entry
      final scanEntry = {
        'id': 'scan_${_generateRandomId()}',
        'productName': productName,
        'analysisResult': analysisResult,
        'imagePath': imagePath,
        'timestamp': DateTime.now().toIso8601String(),
        'userId': user['uid'],
        'source': 'fallback',
      };
      
      // Add to history
      existingHistory.insert(0, scanEntry); // Add to beginning
      
      // Keep only last 50 scans to avoid storage issues
      if (existingHistory.length > 50) {
        existingHistory.removeRange(50, existingHistory.length);
      }
      
      // Save updated history
      await prefs.setString(historyKey, json.encode(existingHistory));
      
      AppLogger.info('✅ Scan history saved locally: $productName');
      return true;
      
    } catch (e) {
      AppLogger.info('❌ Failed to save scan history locally: $e');
      return false;
    }
  }
  
  /// Get scan history from local storage
  static Future<List<Map<String, dynamic>>> getScanHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = await getCurrentUser();
      
      if (user == null) {
        return [];
      }
      
      final historyKey = 'scan_history_${user['uid']}';
      final historyString = prefs.getString(historyKey) ?? '[]';
      final history = json.decode(historyString) as List;
      
      // Filter out expired entries (older than 24 hours)
      final now = DateTime.now();
      final validHistory = history.where((entry) {
        try {
          final timestamp = DateTime.parse(entry['timestamp']);
          final difference = now.difference(timestamp);
          return difference.inHours < 24;
        } catch (e) {
          return false; // Remove invalid entries
        }
      }).toList();
      
      // Update storage with filtered history
      if (validHistory.length != history.length) {
        await prefs.setString(historyKey, json.encode(validHistory));
      }
      
      return validHistory.cast<Map<String, dynamic>>();
      
    } catch (e) {
      AppLogger.info('❌ Failed to get scan history: $e');
      return [];
    }
  }
  
  /// Get scan statistics
  static Future<Map<String, dynamic>> getScanStatistics() async {
    try {
      final history = await getScanHistory();
      final now = DateTime.now();
      
      // Count scans by time period
      int todayCount = 0;
      int weekCount = 0;
      int monthCount = 0;
      
      for (final scan in history) {
        try {
          final timestamp = DateTime.parse(scan['timestamp']);
          final difference = now.difference(timestamp);
          
          if (difference.inDays == 0) todayCount++;
          if (difference.inDays <= 7) weekCount++;
          if (difference.inDays <= 30) monthCount++;
        } catch (e) {
          // Skip invalid timestamps
        }
      }
      
      return {
        'totalScans': history.length,
        'todayScans': todayCount,
        'weekScans': weekCount,
        'monthScans': monthCount,
        'lastScanTime': history.isNotEmpty ? history.first['timestamp'] : null,
      };
      
    } catch (e) {
      AppLogger.info('❌ Failed to get scan statistics: $e');
      return {
        'totalScans': 0,
        'todayScans': 0,
        'weekScans': 0,
        'monthScans': 0,
        'lastScanTime': null,
      };
    }
  }
  
  /// Generate a random ID for users and sessions
  static String _generateRandomId() {
    final random = Random();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(16, (index) => chars[random.nextInt(chars.length)]).join();
  }
  
  /// Clear all fallback data (for testing/debugging)
  static Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((key) => 
        key.startsWith('fallback_') || 
        key.startsWith('scan_history_')
      ).toList();
      
      for (final key in keys) {
        await prefs.remove(key);
      }
      
      AppLogger.info('✅ All fallback data cleared');
    } catch (e) {
      AppLogger.info('❌ Failed to clear fallback data: $e');
    }
  }
} 
