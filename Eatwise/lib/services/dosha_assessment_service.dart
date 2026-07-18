import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/dosha_assessment_model.dart';
import '../utils/app_logger.dart';

/// Service for managing dosha assessments and calculations
class DoshaAssessmentService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get all 20 dosha questions
  static List<DoshaQuestion> getDoshaQuestions() {
    return [
      // CATEGORY 1: Physical Characteristics (Questions 1-6)
      DoshaQuestion(
        id: 1,
        question: 'Which option best describes your body type since adulthood?',
        category: 'physical',
        options: [
          DoshaOption(
            text: 'I am lean or thin and find it difficult to gain weight even if I eat well',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'My body is average to fit, I gain muscle easily and look athletic',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'I have a broad or heavy body and gain weight easily',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      DoshaQuestion(
        id: 2,
        question: 'How does your skin usually feel without applying any products?',
        category: 'physical',
        options: [
          DoshaOption(
            text: 'Dry or rough, especially in winter',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'Oily or sweaty, often get pimples or rashes',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'Soft, smooth, slightly oily but rarely irritated',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      DoshaQuestion(
        id: 3,
        question: 'How would you describe your natural hair?',
        category: 'physical',
        options: [
          DoshaOption(
            text: 'Dry, thin, breaks or falls easily',
            dosha: 'vata',
            score: 1,
          ),
          DoshaOption(
            text: 'Fine hair, gets oily quickly or greys early',
            dosha: 'pitta',
            score: 1,
          ),
          DoshaOption(
            text: 'Thick, strong, shiny hair',
            dosha: 'kapha',
            score: 1,
          ),
        ],
      ),

      DoshaQuestion(
        id: 4,
        question: 'What do you notice about your joints (knees, fingers, shoulders)?',
        category: 'physical',
        options: [
          DoshaOption(
            text: 'They crack often or feel weak',
            dosha: 'vata',
            score: 1,
          ),
          DoshaOption(
            text: 'They move easily and feel flexible',
            dosha: 'pitta',
            score: 1,
          ),
          DoshaOption(
            text: 'They feel strong, stable, and well-supported',
            dosha: 'kapha',
            score: 1,
          ),
        ],
      ),

      DoshaQuestion(
        id: 5,
        question: 'How do you usually feel compared to people around you?',
        category: 'physical',
        options: [
          DoshaOption(
            text: 'I feel cold easily, especially my hands and feet',
            dosha: 'vata',
            score: 3,
          ),
          DoshaOption(
            text: 'I feel hot easily and dislike heat or hot weather',
            dosha: 'pitta',
            score: 3,
          ),
          DoshaOption(
            text: 'I feel cold and heavy, dislike cold or damp weather, and prefer warmth',
            dosha: 'kapha',
            score: 3,
          ),
        ],
      ),

      DoshaQuestion(
        id: 6,
        question: 'How is your physical energy during the day?',
        category: 'physical',
        options: [
          DoshaOption(
            text: 'I get sudden bursts of energy but feel tired quickly afterward',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'I have strong, steady energy and can work for long hours',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'I feel slow or heavy at the start, but once I begin, I can keep going steadily',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      // CATEGORY 2: Digestion & Appetite (most important) (Questions 7-10)
      DoshaQuestion(
        id: 7,
        question: 'How is your hunger pattern?',
        category: 'digestive',
        options: [
          DoshaOption(
            text: 'Sometimes very hungry, sometimes not hungry at all',
            dosha: 'vata',
            score: 3,
          ),
          DoshaOption(
            text: 'I feel very hungry and get irritated if I miss meals',
            dosha: 'pitta',
            score: 3,
          ),
          DoshaOption(
            text: 'I feel hungry at regular times and can skip meals',
            dosha: 'kapha',
            score: 3,
          ),
        ],
      ),

      DoshaQuestion(
        id: 8,
        question: 'After eating food, how does your stomach usually feel?',
        category: 'digestive',
        options: [
          DoshaOption(
            text: 'Gas, bloating, discomfort',
            dosha: 'vata',
            score: 3,
          ),
          DoshaOption(
            text: 'Burning, acidity, sour burps',
            dosha: 'pitta',
            score: 3,
          ),
          DoshaOption(
            text: 'Heavy, sleepy, slow digestion',
            dosha: 'kapha',
            score: 3,
          ),
        ],
      ),

      DoshaQuestion(
        id: 9,
        question: 'What type of food do you naturally enjoy the most?',
        category: 'digestive',
        options: [
          DoshaOption(
            text: 'Hot, freshly cooked, soft or slightly oily home food',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'Cooling foods like curd, milk-based items, sweet fruits',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'Spicy, dry, roasted or light foods (less oily, less sweet)',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      DoshaQuestion(
        id: 10,
        question: 'How often do you feel thirsty?',
        category: 'digestive',
        options: [
          DoshaOption(
            text: 'I often forget to drink water and feel thirsty at irregular times',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'I feel thirsty very often and need water frequently',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'I rarely feel very thirsty and can go long without drinking water',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      // CATEGORY 3: Sleep & Energy (Questions 11-13)
      DoshaQuestion(
        id: 11,
        question: 'How is your sleep most days?',
        category: 'sleep',
        options: [
          DoshaOption(
            text: 'Light sleep, wake up easily or have trouble sleeping',
            dosha: 'vata',
            score: 3,
          ),
          DoshaOption(
            text: 'Good sleep, wake up fresh',
            dosha: 'pitta',
            score: 3,
          ),
          DoshaOption(
            text: 'Deep sleep, love sleeping long hours',
            dosha: 'kapha',
            score: 3,
          ),
        ],
      ),

      DoshaQuestion(
        id: 12,
        question: 'How does your energy change through the day?',
        category: 'sleep',
        options: [
          DoshaOption(
            text: 'High energy sometimes, then suddenly tired',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'Good energy throughout the day',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'Slow in the morning, better later in the day',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      DoshaQuestion(
        id: 13,
        question: 'When you are stressed, how do you usually react?',
        category: 'mental',
        options: [
          DoshaOption(
            text: 'I feel anxious, overthink, or worry',
            dosha: 'vata',
            score: 3,
          ),
          DoshaOption(
            text: 'I feel angry, irritated, or impatient',
            dosha: 'pitta',
            score: 3,
          ),
          DoshaOption(
            text: 'I withdraw, feel dull, or low',
            dosha: 'kapha',
            score: 3,
          ),
        ],
      ),

      // CATEGORY 4: Mental & Emotional (Questions 14-17)
      DoshaQuestion(
        id: 14,
        question: 'How does your mind usually work?',
        category: 'mental',
        options: [
          DoshaOption(
            text: 'My thoughts keep changing; many ideas at once',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'I think clearly and stay focused on one thing',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'I think slowly and calmly, without rushing',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      DoshaQuestion(
        id: 15,
        question: 'How is your memory?',
        category: 'mental',
        options: [
          DoshaOption(
            text: 'I learn fast but forget fast',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'I remember things clearly',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'I take time to learn but rarely forget',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      DoshaQuestion(
        id: 16,
        question: 'How do you usually make decisions?',
        category: 'mental',
        options: [
          DoshaOption(
            text: 'I decide quickly but often rethink later',
            dosha: 'vata',
            score: 1,
          ),
          DoshaOption(
            text: 'I decide confidently and stick to it',
            dosha: 'pitta',
            score: 1,
          ),
          DoshaOption(
            text: 'I take time and decide slowly',
            dosha: 'kapha',
            score: 1,
          ),
        ],
      ),

      DoshaQuestion(
        id: 17,
        question: 'How are your emotions generally?',
        category: 'mental',
        options: [
          DoshaOption(
            text: 'Mood changes quickly',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'Strong emotions, intense reactions',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'Calm and emotionally steady',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      // CATEGORY 5: Lifestyle & Habits (Questions 18-20)
      DoshaQuestion(
        id: 18,
        question: 'How is your daily routine?',
        category: 'lifestyle',
        options: [
          DoshaOption(
            text: 'No fixed routine, days vary a lot',
            dosha: 'vata',
            score: 2,
          ),
          DoshaOption(
            text: 'Planned and well-organized',
            dosha: 'pitta',
            score: 2,
          ),
          DoshaOption(
            text: 'Fixed routine, dislike change',
            dosha: 'kapha',
            score: 2,
          ),
        ],
      ),

      DoshaQuestion(
        id: 19,
        question: 'What kind of physical activity do you enjoy?',
        category: 'lifestyle',
        options: [
          DoshaOption(
            text: 'Slow, relaxing activities like yoga or walking',
            dosha: 'vata',
            score: 1,
          ),
          DoshaOption(
            text: 'Competitive or goal-based workouts',
            dosha: 'pitta',
            score: 1,
          ),
          DoshaOption(
            text: 'Intense workouts like cardio or dance',
            dosha: 'kapha',
            score: 1,
          ),
        ],
      ),

      DoshaQuestion(
        id: 20,
        question: 'How do you usually handle money?',
        category: 'lifestyle',
        options: [
          DoshaOption(
            text: 'I spend impulsively and don\'t plan much',
            dosha: 'vata',
            score: 1,
          ),
          DoshaOption(
            text: 'I spend confidently on quality and comfort',
            dosha: 'pitta',
            score: 1,
          ),
          DoshaOption(
            text: 'I spend carefully and prefer saving for security',
            dosha: 'kapha',
            score: 1,
          ),
        ],
      ),
    ];
  }

  /// Calculate dosha percentages from answers
  static DoshaAssessment calculateDoshaScores(
    Map<int, String> answers, {
    UserBasicInfo? basicInfo,
  }) {
    final questions = getDoshaQuestions();
    final scores = <String, double>{
      'vata': 0,
      'pitta': 0,
      'kapha': 0,
    };

    int totalScore = 0;

    // Calculate raw scores from answers
    for (final entry in answers.entries) {
      final questionId = entry.key;
      final selectedDosha = entry.value;

      final question = questions.firstWhere((q) => q.id == questionId);
      final option =
          question.options.firstWhere((opt) => opt.dosha == selectedDosha);

      scores[selectedDosha] = scores[selectedDosha]! + option.score;
      totalScore += option.score;
    }

    // Convert to percentages summing to 100%
    final percentages = <String, double>{};

    if (totalScore == 0) {
      // No answers: evenly distribute
      percentages['vata'] = 33.33;
      percentages['pitta'] = 33.33;
      percentages['kapha'] = 33.34; // ensure sum 100
    } else {
      // Compute raw percentages
      scores.forEach((dosha, score) {
        percentages[dosha] = (score / totalScore) * 100;
      });

      // Round to 2 decimals for consistency and ensure total equals 100.0 by adjusting largest
      final rounded = <String, double>{};
      percentages.forEach((dosha, value) {
        rounded[dosha] = double.parse(value.toStringAsFixed(2));
      });
      double sumRounded = rounded.values.fold(0.0, (a, b) => a + b);
      double delta = double.parse((100.0 - sumRounded).toStringAsFixed(2));
      if (delta != 0.0) {
        // Find largest dosha and apply delta
        String largest = rounded.keys.first;
        for (final entry in rounded.entries) {
          if (entry.value > rounded[largest]!) largest = entry.key;
        }
        rounded[largest] = double.parse((rounded[largest]! + delta).toStringAsFixed(2));
      }

      percentages.clear();
      percentages.addAll(rounded);
    }

    // Sort doshas by percentage (D1 = highest, D2 = second highest, D3 = lowest)
    final sortedDoshas = percentages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final d1 = sortedDoshas[0]; // Highest dosha
    final d2 = sortedDoshas[1]; // Second highest
    final d3 = sortedDoshas[2]; // Lowest dosha

    // Determine dosha type using difference-based logic
    String primaryDosha;
    String secondaryDosha;
    String doshaType; // 'single', 'dual', or 'tri-dosha'

    final d1d2Diff = d1.value - d2.value;
    final d2d3Diff = d2.value - d3.value;

    if (d1d2Diff >= 15) {
      // Case 1: Single-dosha dominant (D1 - D2 ≥ 15%)
      primaryDosha = d1.key;
      secondaryDosha = '';
      doshaType = 'single';
    } else if (d1d2Diff < 15 && d2d3Diff >= 10) {
      // Case 2: Dual-dosha dominant (D1 - D2 < 15% AND D2 - D3 ≥ 8-10%)
      primaryDosha = d1.key;
      secondaryDosha = d2.key;
      doshaType = 'dual';
    } else {
      // Case 3: Near tri-doshic (D1 - D2 < 15% AND D2 - D3 < 8-10%)
      primaryDosha = d1.key; // Still mention slight dominance
      secondaryDosha = d2.key;
      doshaType = 'tri-dosha';
    }

    // Detect imbalances (significant deviation from balance)
    final imbalances = <String>[];
    final avgPercentage = 33.33;
    const imbalanceThreshold = 10.0; // 10% deviation

    percentages.forEach((dosha, percentage) {
      if (percentage > avgPercentage + imbalanceThreshold) {
        imbalances.add('elevated_$dosha');
      } else if (percentage < avgPercentage - imbalanceThreshold) {
        imbalances.add('low_$dosha');
      }
    });

    return DoshaAssessment(
      prakriti: Map.from(percentages), // Birth constitution
      vikriti: Map.from(percentages), // Current state (same initially)
      primaryDosha: primaryDosha,
      secondaryDosha: secondaryDosha,
      doshaType: doshaType,
      assessmentDate: DateTime.now(),
      answers: answers,
    );
  }

  /// Save assessment to Firestore
  static Future<void> saveAssessment({
    required DoshaAssessment assessment,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      final assessmentMap = assessment.toMap();

      AppLogger.info('💾 Saving assessment for user: ${user.uid}');
      AppLogger.debug('📊 Assessment data: ${assessmentMap.keys}');

      await _firestore.collection('users').doc(user.uid).set({
        'doshaAssessment': assessmentMap,
        'hasCompletedAssessment': true,
        'assessmentCompletedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      AppLogger.info('✅ Assessment saved successfully');
    } catch (e, stackTrace) {
      AppLogger.error('❌ Error saving assessment: $e', e, stackTrace);
      rethrow;
    }
  }

  /// Load assessment from Firestore
  static Future<DoshaAssessment?> loadAssessment() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      AppLogger.info('📥 Loading assessment for user: ${user.uid}');

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) {
        AppLogger.warning('⚠️ No user document found');
        return null;
      }

      final data = doc.data();
      if (data == null || !data.containsKey('doshaAssessment')) {
        AppLogger.warning('⚠️ No assessment data found');
        return null;
      }

      final assessmentData = data['doshaAssessment'] as Map<String, dynamic>;
      final assessment = DoshaAssessment.fromMap(assessmentData);

      AppLogger.info('✅ Assessment loaded successfully');
      return assessment;
    } catch (e, stackTrace) {
      AppLogger.error('❌ Error loading assessment: $e', e, stackTrace);
      return null;
    }
  }

  /// Get recommendations for a specific dosha
  static DoshaRecommendations getRecommendations(String primaryDosha) {
    switch (primaryDosha.toLowerCase()) {
      case 'vata':
        return DoshaRecommendations(
          dietary: [
            'Favor warm, cooked, moist foods',
            'Eat regular meals at consistent times',
            'Include healthy fats and oils',
            'Choose sweet, sour, and salty tastes',
            'Avoid raw, cold, dry foods',
            'Stay hydrated with warm beverages',
          ],
          lifestyle: [
            'Maintain regular daily routine',
            'Get adequate rest (7-8 hours)',
            'Stay warm and avoid cold',
            'Practice calming activities',
            'Avoid overstimulation',
            'Create a peaceful environment',
          ],
          exercise: [
            'Gentle, grounding exercises',
            'Yoga (slow, mindful)',
            'Walking in nature',
            'Swimming in warm water',
            'Avoid excessive intense exercise',
          ],
          seasonalTips: [
            'Fall/Winter: Increase warming foods',
            'Use ginger, cinnamon, cardamom',
            'Protect from cold and wind',
            'Practice oil massage (abhyanga)',
          ],
        );

      case 'pitta':
        return DoshaRecommendations(
          dietary: [
            'Choose cooling, refreshing foods',
            'Favor sweet, bitter, and astringent tastes',
            'Include salads and raw vegetables',
            'Avoid spicy, fried, acidic foods',
            'Limit caffeine and alcohol',
            'Stay cool and hydrated',
          ],
          lifestyle: [
            'Avoid excessive heat',
            'Practice moderation in work',
            'Take time to relax and play',
            'Avoid unnecessary competition',
            'Stay cool in hot weather',
            'Practice patience and forgiveness',
          ],
          exercise: [
            'Moderate, cooling exercises',
            'Swimming',
            'Walking in moonlight',
            'Yoga (cooling poses)',
            'Avoid competitive sports in heat',
          ],
          seasonalTips: [
            'Summer: Increase cooling foods',
            'Use mint, coconut, cucumber',
            'Protect from excessive sun',
            'Practice cooling breathing (shitali)',
          ],
        );

      case 'kapha':
        return DoshaRecommendations(
          dietary: [
            'Favor light, warm, dry foods',
            'Include more spices in diet',
            'Choose pungent, bitter, astringent tastes',
            'Avoid heavy, oily, sweet foods',
            'Eat larger meals earlier in day',
            'Reduce dairy intake',
          ],
          lifestyle: [
            'Stay active and energized',
            'Wake up early (before 6 AM)',
            'Avoid excessive sleep',
            'Embrace new experiences',
            'Keep environment stimulating',
            'Practice invigorating activities',
          ],
          exercise: [
            'Vigorous, energizing exercises',
            'Running, aerobics, dance',
            'Competitive sports',
            'Yoga (energizing flow)',
            'Exercise daily, ideally morning',
          ],
          seasonalTips: [
            'Spring: Increase light, warming foods',
            'Use ginger, black pepper, turmeric',
            'Stay active during wet weather',
            'Practice detoxifying practices',
          ],
        );

      default:
        return DoshaRecommendations(
          dietary: [
            'Eat balanced, wholesome meals',
            'Choose fresh, seasonal foods',
            'Maintain regular meal times',
            'Listen to your body\'s needs',
          ],
          lifestyle: [
            'Maintain balanced routine',
            'Get adequate rest',
            'Practice stress management',
            'Stay physically active',
          ],
          exercise: [
            'Mix of gentle and vigorous',
            'Listen to your energy levels',
            'Practice variety of activities',
          ],
          seasonalTips: [
            'Adjust diet with seasons',
            'Stay balanced year-round',
          ],
        );
    }
  }
}
