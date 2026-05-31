// lib/services/saved_plants_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SavedPlantsService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static String? get _userId => FirebaseAuth.instance.currentUser?.uid;
  static bool get _isLoggedIn => _userId != null;

  // REAL-TIME STREAM (Use this for live updates)
  static Stream<List<Map<String, dynamic>>> getSavedPlantsStream() {
    if (!_isLoggedIn) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('saved_plants')
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'plantName': data['plantName'] ?? 'Unknown Plant',
          'condition': data['condition'] ?? 'Unknown',
          'confidence': (data['confidence'] ?? 0.0).toDouble(),
          'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
          'imagePath': data['imagePath'] ?? '',
          'savedAt': data['savedAt'],
        };
      }).toList();
    });
  }

  // ADD DIAGNOSIS TO FIREBASE
  static Future<void> addDiagnosis(Map<String, dynamic> diagnosis) async {
    if (!_isLoggedIn) {
      throw Exception('User not logged in');
    }

    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('saved_plants')
        .add({
      ...diagnosis,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  // REMOVE DIAGNOSIS BY ID
  static Future<void> removeDiagnosisById(String docId) async {
    if (!_isLoggedIn || docId.isEmpty) return;

    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('saved_plants')
        .doc(docId)
        .delete();
  }

  // LOAD ALL DIAGNOSES
  static Future<List<Map<String, dynamic>>> loadDiagnoses() async {
    if (!_isLoggedIn) {
      return [];
    }

    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('saved_plants')
        .orderBy('savedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'plantName': data['plantName'] ?? 'Unknown',
        'condition': data['condition'] ?? 'Unknown',
        'confidence': data['confidence'] ?? 0.0,
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'imagePath': data['imagePath'] ?? '',
        'savedAt': data['savedAt'],
      };
    }).toList();
  }
}