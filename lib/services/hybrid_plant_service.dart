// lib/services/hybrid_plant_service.dart

import 'dart:io';
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'teachable_service.dart';
import 'gemini_service.dart';

class HybridPlantService {
  static final HybridPlantService _instance = HybridPlantService._internal();
  factory HybridPlantService() => _instance;
  HybridPlantService._internal();

  late TeachableService _teachableService;
  bool _initialized = false;

  // Timeout for Gemini API - 3.5 seconds
  static const Duration geminiTimeout = Duration(milliseconds: 3500);

  Future<void> initialize() async {
    if (_initialized) return;

    _teachableService = TeachableService();
    await _teachableService.initialize();
    _initialized = true;

    print('✅ Hybrid Plant Service initialized');
  }

  Future<Map<String, dynamic>> predict(File imageFile) async {
    if (!_initialized) await initialize();

    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      final hasInternet = connectivityResult != ConnectivityResult.none;

      print('🌐 Internet connection: $hasInternet');

      if (hasInternet) {
        // ONLINE MODE: Race between Gemini and Teachable
        print('🚀 ONLINE MODE: Racing Gemini (3.5s timeout) vs Teachable');

        // Start both in parallel
        final teachableFuture = _teachableService.predict(imageFile);

        final geminiFuture = GeminiService.diagnosePlant(
          imageFile: imageFile,
          plantName: '',
        ).timeout(geminiTimeout);

        try {
          // Wait for whichever completes first
          final result = await Future.any([
            geminiFuture.then((geminiResult) {
              print('🏆 GEMINI WON THE RACE! (Completed first)');
              return _processGeminiResult(geminiResult);
            }),
            teachableFuture.then((teachableResult) {
              print('🏆 TEACHABLE WON THE RACE! (Completed first)');
              return _processTeachableResult(teachableResult);
            }),
          ]);

          return result;

        } catch (e) {
          print('⚠️ Race error, falling back to Teachable');
          final teachableResult = await teachableFuture;
          return _processTeachableResult(teachableResult);
        }

      } else {
        // OFFLINE MODE: Only Teachable (very fast)
        print('📱 OFFLINE MODE: Using Teachable model only');
        var result = await _teachableService.predict(imageFile);
        return _processTeachableResult(result);
      }

    } catch (e) {
      print('❌ Prediction error: $e');
      return {
        'error': true,
        'message': 'Failed to analyze image: $e',
        'plantName': 'Error',
        'condition': 'Unknown',
        'confidence': 0.0,
        'source': 'error',
      };
    }
  }

  Map<String, dynamic> _processGeminiResult(Map<String, dynamic> geminiResult) {
    if (geminiResult['success'] == true) {
      return {
        'error': false,
        'plantName': geminiResult['plantName'] ?? 'Plant',
        'condition': geminiResult['condition'] ?? 'Unknown',
        'diseaseName': geminiResult['diseaseName'] ?? 'None',
        'confidence': geminiResult['confidence'] ?? 0.85,
        'confidencePercent': ((geminiResult['confidence'] ?? 0.85) * 100).toStringAsFixed(1),
        'cause': geminiResult['cause'] ?? 'Not specified',
        'treatment': geminiResult['treatment'] ?? 'Not specified',
        'watering': geminiResult['watering'] ?? 'Water when soil is dry',
        'fertilizer': geminiResult['fertilizer'] ?? 'Balanced fertilizer monthly',
        'sunlight': geminiResult['sunlight'] ?? '6-8 hours indirect sunlight',
        'source': 'gemini_api',
        'top3': geminiResult['top3'] ?? [],
      };
    } else {
      return {
        'error': false,
        'plantName': 'Plant',
        'condition': 'Unknown',
        'confidence': 0.7,
        'source': 'teachable_fallback',
        'top3': [],
      };
    }
  }

  Map<String, dynamic> _processTeachableResult(Map<String, dynamic> teachableResult) {
    return {
      ...teachableResult,
      'source': teachableResult['source'] == 'offline' ? 'teachable_offline' : 'teachable',
    };
  }

  void dispose() {
    _teachableService.dispose();
    _initialized = false;
  }
}