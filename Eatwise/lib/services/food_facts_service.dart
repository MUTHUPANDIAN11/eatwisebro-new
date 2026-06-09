import 'dart:math';
import '../utils/app_logger.dart';
import '../config/api_config.dart';
import 'api_client.dart';
import 'cache_service.dart';

class FoodFactsService {
  /// Get a random food fact from the backend with caching
  static Future<Map<String, dynamic>> getRandomFoodFact(
      {bool forceRefresh = false}) async {
    try {
      // Check cache first unless force refresh
      if (!forceRefresh) {
        final cached = await CacheService.getCachedFoodFact();
        if (cached != null) {
          AppLogger.info('Using cached food fact');
          return cached;
        }
      }

      AppLogger.info('Fetching random food fact from API...');

      // Use direct Cloud Function URL for food_fact
      final foodFactUrl = ApiConfig.getDirectFunctionUrl('food_fact');

      try {
        final data = await ApiClient.get(foodFactUrl);
        AppLogger.info('Food fact fetched successfully');
        // Cache the result
        await CacheService.cacheFoodFact(data);
        return data;
      } on RateLimitException {
        AppLogger.warning('Rate limited on food_fact, using fallback');
        return _getFallbackFact();
      } catch (e) {
        AppLogger.warning('Failed to fetch from $foodFactUrl: $e');
      }

      // API call failed - use a local fallback
      AppLogger.warning('API call failed, using fallback fact');
      return _getFallbackFact();
    } catch (e) {
      AppLogger.error('Error fetching food fact: $e');
      return _getFallbackFact();
    }
  }

  /// Get a fallback food fact when API is unavailable
  static Map<String, dynamic> _getFallbackFact() {
    final facts = [
      'Skipping meals increases Vata imbalance and can lead to bloating, anxiety, and poor sleep.',
      'Eating late at night can aggravate Pitta and disturb deep sleep.',
      'Ayurveda recommends eating your largest meal when the sun is strongest, around midday.',
      'Sleeping during the day increases Kapha and can make you feel dull or heavy.',
      'Dry foods and excessive fasting can increase Vata and cause joint cracking or fatigue.',
      'Heavy, oily, and sweet foods increase Kapha and can cause sluggish digestion.',
      'What you eat matters, but how you digest matters more.',
      'Honey never spoils; sealed honey jars found in ancient tombs are still edible.',
      'Turmeric contains curcumin, which helps reduce inflammation in the body.',
      'Soaked almonds are easier to digest and help improve memory, according to Ayurveda.',
      'Ghee supports digestion and helps balance Vata and Pitta doshas when used correctly.',
      'Bananas are naturally calming and help improve sleep when eaten ripe.',
      'Curd improves digestion when eaten during the day but is avoided at night in Ayurveda.',
      'Ginger helps stimulate digestive fire (Agni) and reduce bloating.',
      'Coconut is cooling in nature and helps calm excess body heat.',
      'Rice is considered easy to digest and is a staple food for gut healing in Ayurveda.',
      'Fennel seeds after meals help reduce gas and support digestion.',
      'Excess sugar intake can lead to energy crashes and increased hunger.',
      'Fiber-rich foods help keep digestion regular and support gut health.',
      'Eating at regular times helps the body maintain a healthy digestive rhythm.',
      'Seasonal fruits and vegetables are often fresher and better suited to the body\'s needs.',
      'Deep-fried foods are harder to digest compared to lightly cooked foods.',
      'Chewing food properly is an important first step of digestion.',
      'Natural foods tend to be more nutrient-dense than highly processed foods.',
      'Late-night heavy meals can disturb sleep and digestion.',
      'Fruits and vegetables get their colors from natural plant compounds that also support health.',
      'Eating slowly helps improve digestion and reduces overeating.',
      'Warm, freshly cooked food is generally easier to digest than cold or reheated food.',
      'Drinking enough water throughout the day supports digestion, circulation, and energy levels.',
      'According to Ayurveda, incompatible food combinations can create Ama (toxins) even if the food is healthy on its own.',
    ];

    final random = Random();
    final randomFact = facts[random.nextInt(facts.length)];

    return {
      'fact': randomFact,
      'source': 'fallback',
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}
