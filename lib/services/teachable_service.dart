// lib/services/teachable_service.dart

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class TeachableService {
  Interpreter? _interpreter;
  List<String>? _labels;
  bool _isInitialized = false;

  // CONFIDENCE THRESHOLD
  static const double MIN_CONFIDENCE = 0.50;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _interpreter = await Interpreter.fromAsset('assets/models/teachable_model.tflite');

      final labelString = await rootBundle.loadString('assets/labels/teachable_labels.txt');
      _labels = labelString.split('\n').where((l) => l.trim().isNotEmpty).toList();

      _isInitialized = true;
      print('✅ Teachable Model loaded! Classes: ${_labels!.length}');

    } catch (e) {
      print('❌ Teachable Model load failed: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> predict(File imageFile) async {
    if (!_isInitialized) await initialize();

    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return _invalidImageResult(message: 'Could not read image file');

      final resized = img.copyResize(image, width: 224, height: 224);

      final input = List.generate(1, (_) => List.generate(224, (__) => List.generate(224, (___) => List.filled(3, 0.0))));

      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resized.getPixel(x, y);
          input[0][y][x][0] = pixel.r / 255.0;
          input[0][y][x][1] = pixel.g / 255.0;
          input[0][y][x][2] = pixel.b / 255.0;
        }
      }

      final output = List.filled(1, List.filled(_labels!.length, 0.0));
      _interpreter!.run(input, output);

      final scores = output[0];

      // Get Top 3 predictions for alternatives
      List<Map<String, dynamic>> top3 = [];
      List<int> indices = List.generate(scores.length, (i) => i);
      indices.sort((a, b) => scores[b].compareTo(scores[a]));

      for (int i = 0; i < 3 && i < indices.length; i++) {
        int idx = indices[i];
        String rawLabel = _labels![idx];
        rawLabel = rawLabel.replaceAll(RegExp(r'^\d+\s+'), '');
        List<String> parts = rawLabel.split('_');
        String plant = parts[0].replaceAll(RegExp(r'[0-9]'), '').trim();
        String cond = parts.length > 1 ? parts[1] : 'Unknown';

        if (cond.toLowerCase() == 'healthy') {
          cond = 'Healthy';
        } else if (cond.toLowerCase() == 'unhealthy') {
          cond = 'Unhealthy';
        }

        top3.add({
          'plantName': plant,
          'condition': cond,
          'confidence': scores[idx],
          'isTop': i == 0,
        });
      }

      int bestIndex = indices[0];
      double bestScore = scores[bestIndex];

      if (bestScore < MIN_CONFIDENCE) {
        return _invalidImageResult(confidence: bestScore, top3: top3);
      }

      String fullLabel = _labels![bestIndex];
      fullLabel = fullLabel.replaceAll(RegExp(r'^\d+\s+'), '');

      final parts = fullLabel.split('_');

      String plantName = parts[0];
      plantName = plantName.replaceAll(RegExp(r'[0-9]'), '').trim();

      String condition = parts.length > 1 ? parts[1] : 'Unknown';

      if (condition.toLowerCase() == 'healthy') {
        condition = 'Healthy';
      } else if (condition.toLowerCase() == 'unhealthy') {
        condition = 'Unhealthy';
      }

      print('🎯 FINAL PREDICTION: $plantName - $condition');
      print('   Confidence: ${(bestScore * 100).toStringAsFixed(2)}%');
      print('📊 Top 3 Predictions:');
      for (int i = 0; i < top3.length; i++) {
        print('   ${i+1}. ${top3[i]['plantName']} - ${top3[i]['condition']}: ${(top3[i]['confidence'] * 100).toStringAsFixed(2)}%');
      }

      return {
        'error': false,
        'plantName': plantName,
        'condition': condition,
        'fullLabel': fullLabel,
        'confidence': bestScore,
        'confidencePercent': (bestScore * 100).toStringAsFixed(2),
        'source': 'teachable',
        'top3': top3,
      };

    } catch (e) {
      print('❌ Prediction error: $e');
      return _errorResult('Prediction failed: $e');
    }
  }

  Map<String, dynamic> _invalidImageResult({String message = '', double confidence = 0.0, List<Map<String, dynamic>>? top3}) {
    double confPercent = confidence * 100;

    String msg = message.isNotEmpty ? message :
    '⚠️ Could not identify a plant in this image.\n\n'
        'Confidence: ${confPercent.toStringAsFixed(1)}%\n\n'
        '💡 Tips for better results:\n'
        '• Take photo of a single leaf\n'
        '• Place leaf on plain background\n'
        '• Ensure good lighting\n'
        '• Avoid shadows and blur\n'
        '• Hold camera steady';

    return {
      'error': true,
      'message': msg,
      'plantName': 'Not Detected',
      'condition': 'Invalid Image',
      'confidence': confidence,
      'source': 'invalid',
      'isInvalidImage': true,
      'top3': top3 ?? [],
    };
  }

  Map<String, dynamic> _errorResult(String message) {
    return {
      'error': true,
      'message': message,
      'plantName': 'Error',
      'condition': 'Unknown',
      'confidence': 0.0,
      'source': 'error',
      'top3': [],
    };
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}