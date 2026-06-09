import 'package:cloud_firestore/cloud_firestore.dart';

/// User's basic information collected during onboarding
class UserBasicInfo {
  final String gender;
  final DateTime birthdate;
  final String units; // 'metric' or 'imperial'
  final double height; // in cm or ft
  final double weight; // in kg or lb

  UserBasicInfo({
    required this.gender,
    required this.birthdate,
    required this.units,
    required this.height,
    required this.weight,
  });

  Map<String, dynamic> toMap() {
    return {
      'gender': gender,
      'birthdate': Timestamp.fromDate(birthdate),
      'units': units,
      'height': height,
      'weight': weight,
    };
  }

  factory UserBasicInfo.fromMap(Map<String, dynamic> map) {
    return UserBasicInfo(
      gender: map['gender'] ?? 'prefer-not-to-say',
      birthdate: (map['birthdate'] as Timestamp).toDate(),
      units: map['units'] ?? 'metric',
      height: (map['height'] ?? 0).toDouble(),
      weight: (map['weight'] ?? 0).toDouble(),
    );
  }

  int get age {
    final now = DateTime.now();
    int age = now.year - birthdate.year;
    if (now.month < birthdate.month ||
        (now.month == birthdate.month && now.day < birthdate.day)) {
      age--;
    }
    return age;
  }

  double get bmi {
    if (units == 'metric') {
      // BMI = weight(kg) / height(m)^2
      final heightInMeters = height / 100;
      return weight / (heightInMeters * heightInMeters);
    } else {
      // BMI = (weight(lb) / height(in)^2) * 703
      final heightInInches = height * 12;
      return (weight / (heightInInches * heightInInches)) * 703;
    }
  }
}

/// Dosha question with options
class DoshaQuestion {
  final int id;
  final String question;
  final List<DoshaOption> options;
  final String category; // 'physical', 'mental', 'digestive', 'sleep', etc.

  DoshaQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.category,
  });
}

/// Option for each dosha question
class DoshaOption {
  final String text;
  final String dosha; // 'vata', 'pitta', or 'kapha'
  final int score; // Weight of this answer (1-3)

  DoshaOption({
    required this.text,
    required this.dosha,
    this.score = 1,
  });
}

/// User's dosha assessment results
class DoshaAssessment {
  final Map<String, double> prakriti; // Birth constitution (doesn't change)
  final Map<String, double> vikriti; // Current state (can change)
  final String primaryDosha;
  final String secondaryDosha;
  final String doshaType; // 'single', 'dual', or 'tri-dosha'
  final DateTime assessmentDate;
  final Map<int, String> answers; // Question ID -> Selected dosha

  DoshaAssessment({
    required this.prakriti,
    required this.vikriti,
    required this.primaryDosha,
    required this.secondaryDosha,
    required this.doshaType,
    required this.assessmentDate,
    required this.answers,
  });

  Map<String, dynamic> toMap() {
    // Convert int keys to strings for Firestore compatibility
    final answersAsStrings =
        answers.map((key, value) => MapEntry(key.toString(), value));

    return {
      'prakriti': prakriti,
      'vikriti': vikriti,
      'primaryDosha': primaryDosha,
      'secondaryDosha': secondaryDosha,
      'doshaType': doshaType,
      'assessmentDate': Timestamp.fromDate(assessmentDate),
      'answers': answersAsStrings,
    };
  }

  factory DoshaAssessment.fromMap(Map<String, dynamic> map) {
    // Convert string keys back to int keys
    final answersMap = <int, String>{};
    if (map['answers'] != null) {
      (map['answers'] as Map<dynamic, dynamic>).forEach((key, value) {
        answersMap[int.parse(key.toString())] = value.toString();
      });
    }

    return DoshaAssessment(
      prakriti: Map<String, double>.from(map['prakriti'] ?? {}),
      vikriti: Map<String, double>.from(map['vikriti'] ?? {}),
      primaryDosha: map['primaryDosha'] ?? 'balanced',
      secondaryDosha: map['secondaryDosha'] ?? '',
      doshaType: map['doshaType'] ?? 'tri-dosha',
      assessmentDate: (map['assessmentDate'] as Timestamp).toDate(),
      answers: answersMap,
    );
  }

}

/// Personal recommendations based on dosha
class DoshaRecommendations {
  final List<String> dietary;
  final List<String> lifestyle;
  final List<String> exercise;
  final List<String> seasonalTips;

  DoshaRecommendations({
    required this.dietary,
    required this.lifestyle,
    required this.exercise,
    required this.seasonalTips,
  });

  Map<String, dynamic> toMap() {
    return {
      'dietary': dietary,
      'lifestyle': lifestyle,
      'exercise': exercise,
      'seasonalTips': seasonalTips,
    };
  }

  factory DoshaRecommendations.fromMap(Map<String, dynamic> map) {
    return DoshaRecommendations(
      dietary: List<String>.from(map['dietary'] ?? []),
      lifestyle: List<String>.from(map['lifestyle'] ?? []),
      exercise: List<String>.from(map['exercise'] ?? []),
      seasonalTips: List<String>.from(map['seasonalTips'] ?? []),
    );
  }
}
