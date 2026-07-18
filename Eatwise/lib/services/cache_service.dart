import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_logger.dart';

/// Caching service for API responses to improve performance
class CacheService {
  static const Duration _defaultCacheExpiry = Duration(minutes: 5);
  static const Duration _todayScansExpiry = Duration(minutes: 2);
  static const Duration _foodFactExpiry = Duration(hours: 1);
  static const Duration _scanHistoryExpiry = Duration(minutes: 10);

  /// Cache a value with a key and optional expiry duration
  static Future<bool> cacheValue({
    required String key,
    required Map<String, dynamic> value,
    Duration? expiry,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expiryTime = DateTime.now().add(expiry ?? _defaultCacheExpiry);

      final cachedData = {
        'value': value,
        'expiry': expiryTime.toIso8601String(),
        'cached_at': DateTime.now().toIso8601String(),
      };

      await prefs.setString('cache_$key', json.encode(cachedData));
      AppLogger.info(
          '✅ Cached data for key: $key (expires: ${expiryTime.toString()})');
      return true;
    } catch (e) {
      AppLogger.error('❌ Error caching value for $key: $e');
      return false;
    }
  }

  /// Get cached value if it exists and hasn't expired
  static Future<Map<String, dynamic>?> getCachedValue(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString('cache_$key');

      if (cachedJson == null) {
        AppLogger.info('ℹ️ No cache found for key: $key');
        return null;
      }

      final cachedData = json.decode(cachedJson) as Map<String, dynamic>;
      final expiryTime = DateTime.parse(cachedData['expiry'] as String);

      if (DateTime.now().isAfter(expiryTime)) {
        AppLogger.info('⏰ Cache expired for key: $key');
        await clearCache(key);
        return null;
      }

      AppLogger.info('✅ Using cached data for key: $key');
      return cachedData['value'] as Map<String, dynamic>;
    } catch (e) {
      AppLogger.error('❌ Error reading cache for $key: $e');
      return null;
    }
  }

  /// Clear specific cache entry
  static Future<bool> clearCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('cache_$key');
      AppLogger.info('🗑️ Cleared cache for key: $key');
      return true;
    } catch (e) {
      AppLogger.error('❌ Error clearing cache for $key: $e');
      return false;
    }
  }

  /// Clear all cache entries
  static Future<bool> clearAllCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((key) => key.startsWith('cache_'));

      for (final key in keys) {
        await prefs.remove(key);
      }

      AppLogger.info('🗑️ Cleared all cached data');
      return true;
    } catch (e) {
      AppLogger.error('❌ Error clearing all cache: $e');
      return false;
    }
  }

  /// Check if cache exists and is valid for a key
  static Future<bool> isCacheValid(String key) async {
    final cached = await getCachedValue(key);
    return cached != null;
  }

  // Convenience methods for specific cache types

  static Future<bool> cacheTodayScans(Map<String, dynamic> data) {
    return cacheValue(
      key: 'today_scans',
      value: data,
      expiry: _todayScansExpiry,
    );
  }

  static Future<Map<String, dynamic>?> getCachedTodayScans() {
    return getCachedValue('today_scans');
  }

  static Future<bool> cacheFoodFact(Map<String, dynamic> data) {
    return cacheValue(
      key: 'food_fact',
      value: data,
      expiry: _foodFactExpiry,
    );
  }

  static Future<Map<String, dynamic>?> getCachedFoodFact() {
    return getCachedValue('food_fact');
  }

  static Future<bool> cacheScanHistory(Map<String, dynamic> data) {
    return cacheValue(
      key: 'scan_history',
      value: data,
      expiry: _scanHistoryExpiry,
    );
  }

  static Future<Map<String, dynamic>?> getCachedScanHistory() {
    return getCachedValue('scan_history');
  }

  static Future<bool> cacheUserProfile(Map<String, dynamic> data) {
    return cacheValue(
      key: 'user_profile',
      value: data,
      expiry: Duration(hours: 24),
    );
  }

  static Future<Map<String, dynamic>?> getCachedUserProfile() {
    return getCachedValue('user_profile');
  }

  /// Invalidate cache when user performs certain actions
  static Future<void> invalidateOnNewScan() async {
    await clearCache('today_scans');
    await clearCache('scan_history');
    AppLogger.info('🔄 Invalidated caches after new scan');
  }

  static Future<void> invalidateOnUserChange() async {
    await clearAllCache();
    AppLogger.info('🔄 Cleared all caches after user change');
  }
}
