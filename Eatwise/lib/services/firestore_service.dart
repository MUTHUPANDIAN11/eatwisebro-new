import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/app_logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Save scan result to Firestore
  Future<bool> saveScanResult({
    required String productName,
    required String barcode,
    required Map<String, dynamic> analysisResult,
    required String imagePath,
    required int qualityScore,
  }) async {
    try {
      final user = currentUser;
      if (user == null) {
        AppLogger.info('❌ No user logged in');
        return await _saveLocally(
          productName: productName,
          barcode: barcode,
          analysisResult: analysisResult,
          imagePath: imagePath,
          qualityScore: qualityScore,
        );
      }

      final scanId = DateTime.now().millisecondsSinceEpoch.toString();

      // Check for allergen warnings
      final userAllergens = await _getUserAllergens(user.uid);
      final allergenWarnings = _checkAllergens(analysisResult, userAllergens);

      // Prepare scan data
      final scanData = {
        'scanId': scanId,
        'productName': productName,
        'barcode': barcode,
        'qualityScore': qualityScore,
        'analysisResult': analysisResult,
        'imagePath': imagePath,
        'allergenWarnings': allergenWarnings,
        'hasAllergens': allergenWarnings.isNotEmpty,
        'scannedAt': FieldValue.serverTimestamp(),
        'isValid': true,
        'userId': user.uid,
        'userEmail': user.email,
        'isAnonymous': user.isAnonymous,
      };

      // Save to user's scan history subcollection
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('scanHistory')
          .doc(scanId)
          .set(scanData);

      // Update user stats
      await _updateUserStats(user.uid);

      // Save to global analytics (anonymized for anonymous users)
      await _saveToAnalytics(scanData);

      AppLogger.info('✅ Scan saved to Firestore: $productName');
      return true;
    } catch (e) {
      AppLogger.info('❌ Error saving to Firestore: $e');
      // Fallback to local storage
      return await _saveLocally(
        productName: productName,
        barcode: barcode,
        analysisResult: analysisResult,
        imagePath: imagePath,
        qualityScore: qualityScore,
      );
    }
  }

  // Get today's scans
  Future<List<Map<String, dynamic>>> getTodaysScans() async {
    try {
      final user = currentUser;
      if (user == null) {
        return await _getLocalScans();
      }

      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(Duration(days: 1));

      // Simplified query - just filter by date, then filter isValid in code
      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('scanHistory')
          .where('scannedAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('scannedAt', isLessThan: Timestamp.fromDate(endOfDay))
          .orderBy('scannedAt', descending: true)
          .get();

      // Filter for valid scans in code to avoid composite index requirement
      final scans = querySnapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .where((scan) => scan['isValid'] == true)
          .toList();

      AppLogger.info('✅ Retrieved ${scans.length} scans from Firestore');
      return scans;
    } catch (e) {
      AppLogger.info('❌ Error getting today\'s scans: $e');
      return await _getLocalScans();
    }
  }

  // Get all user scans with pagination
  Future<List<Map<String, dynamic>>> getUserScans({
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      final user = currentUser;
      if (user == null) return [];

      Query query = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('scanHistory')
          .where('isValid', isEqualTo: true)
          .orderBy('scannedAt', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final querySnapshot = await query.get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        data['documentSnapshot'] = doc; // For pagination
        return data;
      }).toList();
    } catch (e) {
      AppLogger.info('❌ Error getting user scans: $e');
      return [];
    }
  }

  // Get scan statistics
  Future<Map<String, dynamic>> getScanStatistics() async {
    try {
      final user = currentUser;
      if (user == null) return {};

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final weekAgo = today.subtract(Duration(days: 7));
      final monthAgo = DateTime(now.year, now.month - 1, now.day);

      // Get user document for total scans
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data() ?? {};
      final totalScans = userData['stats']?['totalScans'] ?? 0;

      // Get today's count
      final todayScans = await _getScanCount(today, null);

      // Get week's count
      final weekScans = await _getScanCount(weekAgo, null);

      // Get month's count
      final monthScans = await _getScanCount(monthAgo, null);

      return {
        'today': todayScans,
        'thisWeek': weekScans,
        'thisMonth': monthScans,
        'total': totalScans,
        'averageQualityScore': await _getAverageQualityScore(),
        'mostScannedProducts': await _getMostScannedProducts(),
      };
    } catch (e) {
      AppLogger.info('❌ Error getting scan statistics: $e');
      return {};
    }
  }

  // Delete a scan
  Future<bool> deleteScan(String scanId) async {
    try {
      final user = currentUser;
      if (user == null) return false;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('scanHistory')
          .doc(scanId)
          .update({
        'isValid': false,
        'deletedAt': FieldValue.serverTimestamp(),
      });

      AppLogger.info('✅ Scan deleted: $scanId');
      return true;
    } catch (e) {
      AppLogger.info('❌ Error deleting scan: $e');
      return false;
    }
  }

  // Clear all scan history
  Future<bool> clearAllHistory() async {
    try {
      final user = currentUser;
      if (user == null) return false;

      final batch = _firestore.batch();
      final scans = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('scanHistory')
          .get();

      for (var doc in scans.docs) {
        batch.update(doc.reference, {
          'isValid': false,
          'deletedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      // Reset user stats
      await _firestore.collection('users').doc(user.uid).update({
        'stats.totalScans': 0,
        'stats.lastScanAt': null,
      });

      AppLogger.info('✅ All scan history cleared');
      return true;
    } catch (e) {
      AppLogger.info('❌ Error clearing scan history: $e');
      return false;
    }
  }

  // Private helper methods

  Future<List<String>> _getUserAllergens(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final userData = userDoc.data() ?? {};
      return List<String>.from(userData['allergens'] ?? []);
    } catch (e) {
      return [];
    }
  }

  List<String> _checkAllergens(
      Map<String, dynamic> analysisResult, List<String> userAllergens) {
    final warnings = <String>[];

    try {
      // Check ingredients for allergens
      final ingredients = analysisResult['ingredients'] as List<dynamic>? ?? [];
      final concerns =
          analysisResult['concerns'] as Map<String, dynamic>? ?? {};
      final allergens = concerns['allergens'] as List<dynamic>? ?? [];

      for (String userAllergen in userAllergens) {
        // Check in detected allergens
        for (var allergen in allergens) {
          if (allergen
              .toString()
              .toLowerCase()
              .contains(userAllergen.toLowerCase())) {
            warnings.add('Contains $userAllergen');
            break;
          }
        }

        // Check in ingredients
        for (var ingredient in ingredients) {
          if (ingredient
              .toString()
              .toLowerCase()
              .contains(userAllergen.toLowerCase())) {
            warnings.add('May contain $userAllergen in ingredients');
            break;
          }
        }
      }
    } catch (e) {
      AppLogger.info('❌ Error checking allergens: $e');
    }

    return warnings;
  }

  Future<void> _updateUserStats(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'stats.totalScans': FieldValue.increment(1),
        'stats.lastScanAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      AppLogger.info('❌ Error updating user stats: $e');
    }
  }

  Future<void> _saveToAnalytics(Map<String, dynamic> scanData) async {
    try {
      final analyticsData = {
        'scanId': scanData['scanId'],
        'productName': scanData['productName'],
        'qualityScore': scanData['qualityScore'],
        'hasAllergens': scanData['hasAllergens'],
        'timestamp': FieldValue.serverTimestamp(),
        'isAnonymous': scanData['isAnonymous'],
        'userId': scanData['isAnonymous'] ? 'anonymous' : scanData['userId'],
      };

      await _firestore
          .collection('scan_analytics')
          .doc(scanData['scanId'])
          .set(analyticsData);
    } catch (e) {
      AppLogger.info('❌ Error saving to analytics: $e');
    }
  }

  Future<int> _getScanCount(DateTime? startDate, DateTime? endDate) async {
    try {
      final user = currentUser;
      if (user == null) return 0;

      Query query = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('scanHistory')
          .where('isValid', isEqualTo: true);

      if (startDate != null) {
        query = query.where('scannedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }
      if (endDate != null) {
        query =
            query.where('scannedAt', isLessThan: Timestamp.fromDate(endDate));
      }

      final snapshot = await query.get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  Future<double> _getAverageQualityScore() async {
    try {
      final user = currentUser;
      if (user == null) return 0.0;

      final scans = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('scanHistory')
          .where('isValid', isEqualTo: true)
          .limit(50) // Last 50 scans
          .get();

      if (scans.docs.isEmpty) return 0.0;

      double totalScore = 0;
      int count = 0;

      for (var doc in scans.docs) {
        final data = doc.data();
        final score = data['qualityScore'] as int? ?? 0;
        totalScore += score;
        count++;
      }

      return count > 0 ? totalScore / count : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  Future<List<Map<String, dynamic>>> _getMostScannedProducts() async {
    try {
      final user = currentUser;
      if (user == null) return [];

      final scans = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('scanHistory')
          .where('isValid', isEqualTo: true)
          .limit(100)
          .get();

      final productCounts = <String, int>{};

      for (var doc in scans.docs) {
        final data = doc.data();
        final productName = data['productName'] as String? ?? 'Unknown';
        productCounts[productName] = (productCounts[productName] ?? 0) + 1;
      }

      final sortedProducts = productCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sortedProducts
          .take(5)
          .map((entry) => {
                'productName': entry.key,
                'count': entry.value,
              })
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Local storage fallback methods

  Future<bool> _saveLocally({
    required String productName,
    required String barcode,
    required Map<String, dynamic> analysisResult,
    required String imagePath,
    required int qualityScore,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingScans = prefs.getStringList('local_scans') ?? [];

      final scanData = {
        'scanId': DateTime.now().millisecondsSinceEpoch.toString(),
        'productName': productName,
        'barcode': barcode,
        'qualityScore': qualityScore,
        'analysisResult': analysisResult,
        'imagePath': imagePath,
        'scannedAt': DateTime.now().toIso8601String(),
        'isValid': true,
        'source': 'local',
      };

      existingScans.insert(0, jsonEncode(scanData));

      // Keep only last 50 scans
      if (existingScans.length > 50) {
        existingScans.removeRange(50, existingScans.length);
      }

      await prefs.setStringList('local_scans', existingScans);
      AppLogger.info('✅ Scan saved locally: $productName');
      return true;
    } catch (e) {
      AppLogger.info('❌ Error saving locally: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> _getLocalScans() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scanStrings = prefs.getStringList('local_scans') ?? [];

      final scans = <Map<String, dynamic>>[];
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      for (String scanString in scanStrings) {
        try {
          final scan = jsonDecode(scanString) as Map<String, dynamic>;
          final scannedAt = DateTime.parse(scan['scannedAt']);

          // Only return today's scans
          if (scannedAt.isAfter(today)) {
            scans.add(scan);
          }
        } catch (e) {
          // Skip invalid records
        }
      }

      AppLogger.info('✅ Retrieved ${scans.length} local scans');
      return scans;
    } catch (e) {
      AppLogger.info('❌ Error getting local scans: $e');
      return [];
    }
  }
}
