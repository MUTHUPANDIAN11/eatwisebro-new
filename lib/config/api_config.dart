import '../utils/app_logger.dart';

class ApiConfig {
  // static const String baseUrl = 'http://10.0.2.2:3000';
  static const String baseUrl = 'https://eatwise-0fge.onrender.com';  // ✅ correct

  // Endpoint URL lists
  static List<String> get healthUrls => ['$baseUrl/health'];
  static List<String> get analyzeUrls => ['$baseUrl/analyze'];
  static List<String> get compareUrls => ['$baseUrl/compare'];
  static List<String> get foodFactUrls => ['$baseUrl/food_fact'];
  static String getDirectFunctionUrl(String path) => '$baseUrl/$path';

  // Timeouts
  static const Duration healthCheckTimeout = Duration(seconds: 5);
  static const Duration apiRequestTimeout = Duration(seconds: 90);

  static const bool debugMode = true;

  // Logging
  static void logApiCall(String endpoint, {String method = 'GET'}) {
    if (debugMode) AppLogger.info('🌐 API Call: $method $endpoint');
  }

  static void logApiResponse(String endpoint, int statusCode, {String? error}) {
    if (!debugMode) return;
    if (error != null) {
      AppLogger.info('API Error: $endpoint - $error');
    } else if (statusCode >= 200 && statusCode < 300) {
      AppLogger.info('API Success: $endpoint - Status: $statusCode');
    } else {
      AppLogger.info('API Warning: $endpoint - Status: $statusCode');
    }
  }

  // User identification helpers
  static Map<String, String> getUserIdentificationParams(
      String? userId, String? deviceId) {
    return {
      if (userId != null && userId.isNotEmpty && userId != 'guest')
        'user_id': userId,
      if (deviceId != null && deviceId.isNotEmpty) 'device_id': deviceId,
    };
  }

  static Map<String, dynamic> addUserIdentificationToPayload(
      Map<String, dynamic> payload, String? userId, String? deviceId) {
    return {...payload, ...getUserIdentificationParams(userId, deviceId)};
  }

  static String buildUrlWithUserParams(
      String url, String? userId, String? deviceId) {
    final params = getUserIdentificationParams(userId, deviceId);
    if (params.isEmpty) return url;
    final uri = Uri.parse(url);
    return uri.replace(
        queryParameters: {...uri.queryParameters, ...params}).toString();
  }
}
