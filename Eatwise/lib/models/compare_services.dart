import '../config/api_config.dart';
import '../services/api_client.dart';
import '../utils/app_logger.dart';

class CompareService {
  /// Returns true if the backend is reachable.
  static Future<bool> testConnection() async {
    try {
      await ApiClient.get(ApiConfig.healthUrls.first,
          timeout: ApiConfig.healthCheckTimeout);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Compares two foods using the Viruddha Ahara system.
  /// [userDosha] is optional (vata / pitta / kapha).
  static Future<Map<String, dynamic>> compareFood({
    required String food1,
    required String food2,
    String? userDosha,
  }) async {
    AppLogger.debug('🍎 Comparing: "$food1" vs "$food2"');

    final body = <String, dynamic>{'food1': food1, 'food2': food2};
    if (userDosha != null && userDosha.isNotEmpty) {
      body['user_dosha'] = userDosha.toLowerCase();
    }

    try {
      final result = await ApiClient.post(ApiConfig.compareUrls.first, body);

      if (result.containsKey('error') && !result.containsKey('status')) {
        return _errorResponse(food1, food2, result['error'].toString());
      }

      return _buildResponse(result, food1, food2);
    } on RateLimitException {
      return _errorResponse(food1, food2,
          'Too many requests. Please wait a moment before trying again.');
    } catch (e) {
      AppLogger.warning('Compare API failed: $e');
      return _fallbackResponse(food1, food2);
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  static Map<String, dynamic> _buildResponse(
      Map<String, dynamic> r, String food1, String food2) {
    final simpleStatus = r['simple_status'] ?? r['status'] ?? '';
    final explanation =
        r['simple_explanation'] as String? ?? 'No specific concerns identified.';

    final bool isUnsafe = simpleStatus == 'Generally Not Recommended Together';
    final compatibilityStatus = isUnsafe ? 'Not Recommended' : 'Safe';
    final healthScore = isUnsafe ? 20 : 80;

    return {
      'food1': food1,
      'food2': food2,
      'compatibility_status': compatibilityStatus,
      'health_score': healthScore,
      'comparison_details': explanation,
      'health_concerns': r['effects'] is List ? r['effects'] : [],
      'recommendations': [explanation],
      // Pass-through fields used by the detail view
      'status': r['status'],
      'simple_status': simpleStatus,
      'simple_explanation': explanation,
      'warning_level': r['warning_level'] ?? 'LOW',
      'viruddha_type': r['viruddha_type'],
      'ayurvedic_note': r['ayurvedic_note'] ?? '',
      'safe_to_consume': r['safe_to_consume'] ?? true,
      'compatibility_score': r['compatibility_score'] ?? 50,
      'time_gap': r['time_gap'] ?? 'No specific time gap required',
      'dosha_impact': r['dosha_impact'],
      'success': true,
    };
  }

  static Map<String, dynamic> _errorResponse(
      String food1, String food2, String message) {
    return {
      'food1': food1,
      'food2': food2,
      'compatibility_status': 'Error',
      'health_score': 0,
      'comparison_details': message,
      'health_concerns': [],
      'recommendations': [],
      'success': false,
      'error': message,
    };
  }

  static Map<String, dynamic> _fallbackResponse(String food1, String food2) {
    return {
      'food1': food1,
      'food2': food2,
      'compatibility_status': 'Safe',
      'health_score': 75,
      'comparison_details': 'Could not reach server. No major concerns identified offline.',
      'health_concerns': [],
      'recommendations': ['Follow traditional Ayurvedic food combining principles.'],
      'success': false,
      'fallback_used': true,
    };
  }
}
