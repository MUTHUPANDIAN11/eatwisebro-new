import 'package:get/get.dart';
import '../utils/app_logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/dosha_assessment_model.dart';

class HomeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Dosha data - Prakriti (birth constitution)
  RxMap<String, double> prakriti = <String, double>{
    'vata': 33.0,
    'pitta': 33.0,
    'kapha': 34.0,
  }.obs;

  // Dosha data - Vikriti (current state)
  RxMap<String, double> vikriti = <String, double>{
    'vata': 33.0,
    'pitta': 33.0,
    'kapha': 34.0,
  }.obs;

  RxString primaryDosha = 'balanced'.obs;
  RxString secondaryDosha = ''.obs;
  RxBool isLoadingDosha = false.obs;

  // Assessment completion status
  RxBool hasCompletedAssessment = false.obs;

  // User basic info
  Rx<UserBasicInfo?> userBasicInfo = Rx<UserBasicInfo?>(null);

  RxString get dominantDosha => primaryDosha;

  @override
  void onInit() {
    super.onInit();
    loadDoshaData();
  }

  /// Load dosha data from Firestore
  Future<void> loadDoshaData() async {
    try {
      isLoadingDosha.value = true;

      final user = _auth.currentUser;
      if (user == null) {
        isLoadingDosha.value = false;
        return;
      }

      // Guest/anonymous users should not show dosha results
      if (user.isAnonymous) {
        hasCompletedAssessment.value = false;
        isLoadingDosha.value = false;
        return;
      }

      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (userDoc.exists) {
        final data = userDoc.data();

        // Check if assessment completed
        hasCompletedAssessment.value = data?['hasCompletedAssessment'] ?? false;

        // Load basic info if available
        if (data?['basicInfo'] != null) {
          userBasicInfo.value = UserBasicInfo.fromMap(data!['basicInfo']);
        }

        // Load dosha assessment data
        if (data?['doshaAssessment'] != null) {
          final assessmentData = data!['doshaAssessment'];
          
          // Load Prakriti (birth constitution)
          if (assessmentData['prakriti'] != null) {
            final Map<String, dynamic> prakritiData = assessmentData['prakriti'];
            prakriti.value = _normalizeTo100({
              'vata': (prakritiData['vata'] ?? 33.0).toDouble(),
              'pitta': (prakritiData['pitta'] ?? 33.0).toDouble(),
              'kapha': (prakritiData['kapha'] ?? 34.0).toDouble(),
            });
          }

          // Load Vikriti (current state)
          if (assessmentData['vikriti'] != null) {
            final Map<String, dynamic> vikritiData = assessmentData['vikriti'];
            vikriti.value = _normalizeTo100({
              'vata': (vikritiData['vata'] ?? 33.0).toDouble(),
              'pitta': (vikritiData['pitta'] ?? 33.0).toDouble(),
              'kapha': (vikritiData['kapha'] ?? 34.0).toDouble(),
            });
          }

          // Load primary and secondary doshas
          primaryDosha.value = assessmentData['primaryDosha'] ?? 'balanced';
          secondaryDosha.value = assessmentData['secondaryDosha'] ?? '';

          hasCompletedAssessment.value = true;
        } else if (data?['doshaPercentages'] != null) {
          // Backward compatibility - old format
          final Map<String, dynamic> doshaData = data!['doshaPercentages'];
          prakriti.value = _normalizeTo100({
            'vata': (doshaData['vata'] ?? 33.0).toDouble(),
            'pitta': (doshaData['pitta'] ?? 33.0).toDouble(),
            'kapha': (doshaData['kapha'] ?? 34.0).toDouble(),
          });
          vikriti.value = Map.from(prakriti);
          primaryDosha.value = _calculatePrimaryDosha();
          hasCompletedAssessment.value = true;
        }
      }

      isLoadingDosha.value = false;
    } catch (e) {
      isLoadingDosha.value = false;
      AppLogger.info('Error loading dosha data: $e');
    }
  }

  /// Calculate primary dosha based on percentages
  String _calculatePrimaryDosha() {
    double vata = prakriti['vata'] ?? 0;
    double pitta = prakriti['pitta'] ?? 0;
    double kapha = prakriti['kapha'] ?? 0;

    if (vata > pitta && vata > kapha) {
      return 'vata';
    } else if (pitta > vata && pitta > kapha) {
      return 'pitta';
    } else if (kapha > vata && kapha > pitta) {
      return 'kapha';
    } else {
      return 'balanced';
    }
  }

  /// Normalize a set of dosha percentages to non-negative values summing to 100.
  Map<String, double> _normalizeTo100(Map<String, double> input) {
    final vata = (input['vata'] ?? 0.0).clamp(0.0, double.infinity);
    final pitta = (input['pitta'] ?? 0.0).clamp(0.0, double.infinity);
    final kapha = (input['kapha'] ?? 0.0).clamp(0.0, double.infinity);
    final total = vata + pitta + kapha;
    if (total <= 0) return {'vata': 33.0, 'pitta': 33.0, 'kapha': 34.0};
    return {
      'vata': double.parse((vata / total * 100).toStringAsFixed(1)),
      'pitta': double.parse((pitta / total * 100).toStringAsFixed(1)),
      'kapha': double.parse((kapha / total * 100).toStringAsFixed(1)),
    };
  }
}
