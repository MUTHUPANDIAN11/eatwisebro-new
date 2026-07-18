import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../config/api_config.dart';
import '../utils/app_logger.dart';
import 'rate_limiter.dart';

/// Unified HTTP client for all API calls.
///
/// Automatically attaches the Firebase ID token as a Bearer token,
/// centralises logging via [AppLogger], enforces client-side rate
/// limits, and delegates timeout/retry configuration to [ApiConfig].
class ApiClient {
  ApiClient._();

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  static Future<String?> _getIdToken() async {
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken();
    } catch (e) {
      AppLogger.warning('Could not fetch Firebase ID token: $e');
      return null;
    }
  }

  static Map<String, String> _headers(String? idToken) => {
        'Content-Type': 'application/json',
        if (idToken != null) 'Authorization': 'Bearer $idToken',
      };

  /// Derive a short endpoint key from a URL for rate-limit bucketing.
  static String _endpointKey(String url) {
    try {
      final uri = Uri.parse(url);
      final path = uri.path.replaceAll(RegExp(r'^/'), '');
      return path.isEmpty ? 'root' : path.split('/').first;
    } catch (_) {
      return 'unknown';
    }
  }

  /// Checks the rate limiter; throws [RateLimitException] when exceeded.
  static void _enforceRateLimit(String url) {
    final key = _endpointKey(url);
    if (!RateLimiter.allow(key)) {
      AppLogger.warning('Rate limit hit for $key ($url)');
      throw RateLimitException(
        url: url,
        retryAfterSeconds: 60,
        message:
            'Too many requests. Please wait a moment before trying again.',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Returns auth-ready headers including the Firebase Bearer token (if
  /// a user is signed in). Use this in services that manage their own retry
  /// loops but still need centralised auth header injection.
  static Future<Map<String, String>> buildHeaders() async {
    final idToken = await _getIdToken();
    return _headers(idToken);
  }

  /// Performs a GET request to [url].
  ///
  /// Returns the decoded JSON body as a [Map] on success (2xx), or throws an
  /// [ApiException] on network errors or non-2xx responses.
  static Future<Map<String, dynamic>> get(
    String url, {
    Duration? timeout,
  }) async {
    _enforceRateLimit(url);
    final idToken = await _getIdToken();
    ApiConfig.logApiCall(url, method: 'GET');
    try {
      final response = await http
          .get(Uri.parse(url), headers: _headers(idToken))
          .timeout(timeout ?? ApiConfig.apiRequestTimeout);
      return _handleResponse(url, response);
    } catch (e) {
      if (e is ApiException || e is RateLimitException) rethrow;
      AppLogger.error('GET $url failed: $e');
      throw ApiException(url: url, message: e.toString());
    }
  }

  /// Performs a POST request to [url] with a JSON [body].
  ///
  /// Returns the decoded JSON body as a [Map] on success (2xx), or throws an
  /// [ApiException] on network errors or non-2xx responses.
  static Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body, {
    Duration? timeout,
  }) async {
    _enforceRateLimit(url);
    final idToken = await _getIdToken();
    ApiConfig.logApiCall(url, method: 'POST');
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: _headers(idToken),
            body: json.encode(body),
          )
          .timeout(timeout ?? ApiConfig.apiRequestTimeout);
      return _handleResponse(url, response);
    } catch (e) {
      if (e is ApiException || e is RateLimitException) rethrow;
      AppLogger.error('POST $url failed: $e');
      throw ApiException(url: url, message: e.toString());
    }
  }

  /// Performs a multipart POST (for binary uploads such as images).
  ///
  /// Returns the raw [http.Response] so callers can handle the body directly.
  static Future<http.Response> postMultipart(
    String url,
    http.MultipartRequest Function(Uri uri) buildRequest, {
    Duration? timeout,
  }) async {
    _enforceRateLimit(url);
    final idToken = await _getIdToken();
    ApiConfig.logApiCall(url, method: 'POST (multipart)');
    try {
      final uri = Uri.parse(url);
      final request = buildRequest(uri);
      if (idToken != null) {
        request.headers['Authorization'] = 'Bearer $idToken';
      }
      final streamed = await request.send().timeout(
            timeout ?? ApiConfig.apiRequestTimeout,
          );
      final response = await http.Response.fromStream(streamed);
      ApiConfig.logApiResponse(url, response.statusCode);
      return response;
    } catch (e) {
      if (e is RateLimitException) rethrow;
      AppLogger.error('Multipart POST $url failed: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Response handling
  // ---------------------------------------------------------------------------

  static Map<String, dynamic> _handleResponse(
      String url, http.Response response) {
    ApiConfig.logApiResponse(url, response.statusCode);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) return decoded;
        // Wrap non-map responses (e.g. List) under a 'data' key for consistency
        return {'data': decoded};
      } catch (e) {
        AppLogger.error('Failed to decode JSON from $url: $e');
        throw ApiException(
          url: url,
          statusCode: response.statusCode,
          message: 'Invalid JSON response',
        );
      }
    }

    // Server-side rate limiting (429)
    if (response.statusCode == 429) {
      AppLogger.warning('Server rate limit (429) from $url');
      throw RateLimitException(
        url: url,
        retryAfterSeconds: 60,
        message: 'Server rate limit exceeded. Please try again later.',
      );
    }

    AppLogger.warning(
        'API error from $url — status ${response.statusCode}: ${response.body}');
    throw ApiException(
      url: url,
      statusCode: response.statusCode,
      message: response.body,
    );
  }
}

/// Exception thrown by [ApiClient] when a request fails.
class ApiException implements Exception {
  final String url;
  final int? statusCode;
  final String message;

  const ApiException({
    required this.url,
    this.statusCode,
    required this.message,
  });

  @override
  String toString() =>
      'ApiException(url: $url, status: $statusCode, message: $message)';
}

/// Exception thrown when a rate limit (client or server) is exceeded.
class RateLimitException implements Exception {
  final String url;
  final int retryAfterSeconds;
  final String message;

  const RateLimitException({
    required this.url,
    required this.retryAfterSeconds,
    required this.message,
  });

  @override
  String toString() =>
      'RateLimitException(url: $url, retryAfter: ${retryAfterSeconds}s, message: $message)';
}
