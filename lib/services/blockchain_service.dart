// lib/services/blockchain_service.dart

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:crypto/crypto.dart';

class BlockchainService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool get isEnabled => true;

  BlockchainService() {
    print('✅ Blockchain Service Ready (Firestore Persistent Mode)');
  }

  // Store diagnosis hash with full plant data
  Future<String> storeDiagnosisHash(String dataHash, [Map<String, dynamic>? plantData]) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      print('❌ User not logged in');
      return 'user_not_logged_in';
    }

    print('📦 Storing blockchain record for user: $userId');

    // Ensure plantData is not null
    final plantInfo = plantData ?? {};

    final plantName = plantInfo['plantName']?.toString() ?? 'Unknown Plant';
    final condition = plantInfo['condition']?.toString() ?? 'Unknown';

    double confidence = 0.0;
    if (plantInfo['confidence'] != null) {
      if (plantInfo['confidence'] is double) {
        confidence = plantInfo['confidence'];
      } else if (plantInfo['confidence'] is int) {
        confidence = (plantInfo['confidence'] as int).toDouble();
      } else if (plantInfo['confidence'] is String) {
        confidence = double.tryParse(plantInfo['confidence']) ?? 0.0;
      }
    }

    final imagePath = plantInfo['imagePath']?.toString() ?? '';
    final diseaseName = plantInfo['diseaseName']?.toString() ?? '';
    final cause = plantInfo['cause']?.toString() ?? '';
    final treatment = plantInfo['treatment']?.toString() ?? '';

    print('📊 Plant Data: $plantName, $condition, $confidence');

    try {
      final txHash = _generateTxHash(dataHash, userId);

      final docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('blockchain_records')
          .add({
        'dataHash': dataHash,
        'transactionHash': txHash,
        'plantName': plantName,
        'condition': condition,
        'confidence': confidence,
        'imagePath': imagePath,
        'diseaseName': diseaseName,
        'cause': cause,
        'treatment': treatment,
        'timestamp': FieldValue.serverTimestamp(),
        'recordedAt': DateTime.now().toIso8601String(),
        'createdAt': Timestamp.now(),
        'isVerified': true,
        'userId': userId,
      });

      print('✅ Blockchain record stored! ID: ${docRef.id}');
      print('🔗 TX Hash: $txHash');

      return txHash;
    } catch (e) {
      print('❌ Error storing blockchain record: $e');
      return 'error: $e';
    }
  }

  // Get user's blockchain records
  Future<List<BlockchainRecord>> getUserRecords() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      print('❌ No user logged in');
      return [];
    }

    try {
      print('🔄 Fetching blockchain records for user: $userId');

      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('blockchain_records')
          .orderBy('timestamp', descending: true)
          .get();

      print('✅ Found ${snapshot.docs.length} blockchain records');

      final records = <BlockchainRecord>[];

      for (var doc in snapshot.docs) {
        final data = doc.data();

        try {
          final record = BlockchainRecord(
            id: doc.id,
            transactionHash: data['transactionHash']?.toString() ?? 'unknown',
            dataHash: data['dataHash']?.toString() ?? '',
            plantName: data['plantName']?.toString() ?? 'Unknown Plant',
            condition: data['condition']?.toString() ?? 'Unknown',
            confidence: _toDouble(data['confidence']),
            imagePath: data['imagePath']?.toString() ?? '',
            diseaseName: data['diseaseName']?.toString() ?? '',
            cause: data['cause']?.toString() ?? '',
            treatment: data['treatment']?.toString() ?? '',
            timestamp: _toDateTime(data['timestamp']),
          );
          records.add(record);
        } catch (e) {
          print('⚠️ Error parsing record ${doc.id}: $e');
        }
      }

      return records;
    } catch (e) {
      print('❌ Error fetching blockchain records: $e');
      return [];
    }
  }

  // Helper: Convert to double safely
  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // Helper: Convert to DateTime safely
  DateTime _toDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  // Get records as list of strings (for compatibility)
  Future<List<String>> getRecordHashes() async {
    final records = await getUserRecords();
    return records.map((r) => r.transactionHash).toList();
  }

  // Generate unique TX hash using SHA256
  String _generateTxHash(String dataHash, String userId) {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final random = DateTime.now().microsecondsSinceEpoch;
      final input = '$dataHash-$userId-$timestamp-$random';

      final bytes = utf8.encode(input);
      final hash256 = sha256.convert(bytes).toString();

      print('🔐 Generated TX Hash: 0x${hash256.substring(0, 64)}');
      return '0x${hash256.substring(0, 64)}';
    } catch (e) {
      print('❌ Error generating TX hash: $e');
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      return '0x${timestamp.toRadixString(16).padLeft(64, '0')}';
    }
  }

  // Verify record integrity (check if data has been tampered)
  Future<bool> verifyRecordIntegrity(String recordId) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return false;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('blockchain_records')
          .doc(recordId)
          .get();

      if (!doc.exists) return false;

      final data = doc.data()!;
      final storedHash = data['dataHash'];

      // Recalculate hash from stored data
      final verificationData = {
        'plantName': data['plantName'],
        'condition': data['condition'],
        'confidence': data['confidence'],
        'imagePath': data['imagePath'],
        'diseaseName': data['diseaseName'],
        'cause': data['cause'],
        'treatment': data['treatment'],
        'timestamp': data['timestamp'].toString(),
      };

      final verificationString = json.encode(verificationData);
      final bytes = utf8.encode(verificationString);
      final calculatedHash = sha256.convert(bytes).toString();

      final isValid = storedHash == calculatedHash;
      print('🔍 Record integrity: ${isValid ? "VALID ✅" : "TAMPERED ❌"}');
      return isValid;
    } catch (e) {
      print('❌ Verification error: $e');
      return false;
    }
  }

  // Create new version of a record (immutable - old record remains)
  Future<String> createNewVersion(String oldRecordId, Map<String, dynamic> updatedData) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return '';

    // Generate new hash for updated data
    final dataString = json.encode(updatedData);
    final bytes = utf8.encode(dataString);
    final newHash = sha256.convert(bytes).toString();

    final newTxHash = _generateTxHash(newHash, userId);

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('blockchain_records')
        .add({
      ...updatedData,
      'dataHash': newHash,
      'transactionHash': newTxHash,
      'previousVersionId': oldRecordId,
      'version': FieldValue.increment(1),
      'timestamp': FieldValue.serverTimestamp(),
      'isVerified': true,
    });

    print('✅ New version created with TX Hash: $newTxHash');
    return newTxHash;
  }

  // Debug: Print all records for user
  Future<void> debugPrintAllRecords() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('blockchain_records')
          .get();

      print('=== BLOCKCHAIN RECORDS DEBUG ===');
      print('Total records: ${snapshot.docs.length}');
      for (var doc in snapshot.docs) {
        print('\nRecord: ${doc.id}');
        print('Data: ${doc.data()}');
      }
      print('================================');
    } catch (e) {
      print('❌ Debug error: $e');
    }
  }
}

// Blockchain Record Model with Full Plant Info
class BlockchainRecord {
  final String id;
  final String transactionHash;
  final String dataHash;
  final String plantName;
  final String condition;
  final double confidence;
  final String imagePath;
  final String diseaseName;
  final String cause;
  final String treatment;
  final DateTime timestamp;

  BlockchainRecord({
    required this.id,
    required this.transactionHash,
    required this.dataHash,
    required this.plantName,
    required this.condition,
    required this.confidence,
    required this.imagePath,
    this.diseaseName = '',
    this.cause = '',
    this.treatment = '',
    required this.timestamp,
  });

  bool get isHealthy => condition.toLowerCase().contains('healthy');

  String get shortHash {
    if (transactionHash.length <= 24) return transactionHash;
    return '${transactionHash.substring(0, 14)}...${transactionHash.substring(transactionHash.length - 14)}';
  }
}