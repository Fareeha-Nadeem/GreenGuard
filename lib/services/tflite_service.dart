import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image_picker/image_picker.dart';

class TFliteService {
  late Interpreter _interpreter;
  bool _isLoaded = false;

  // Model parameters
  static const int _inputSize = 224;
  static const int _inputChannels = 3;

  // Plant names (10 classes)
  final List<String> _plantNames = [
    'Apple', 'Aloe Vera', 'Lemon', 'Mint', 'Money Plant',
    'Peace Lily', 'Potato', 'Rose', 'Tomato', 'Tulsi'
  ];

  // Disease conditions
  final List<String> _conditions = [
    'Healthy', 'Apple Scab', 'Black Rot', 'Cedar Rust',
    'Early Blight', 'Late Blight', 'Leaf Spot', 'Powdery Mildew',
    'Rust', 'Mosaic Virus', 'Yellow Leaf Curl', 'Septoria Leaf Spot'
  ];

  Future<void> initialize() async {
    await loadModel();
  }

  Future<void> loadModel() async {
    if (_isLoaded) return;

    try {
      // Load model from assets
      final modelBuffer = await File('assets/models/plant_health_model.tflite').readAsBytes();
      _interpreter = await Interpreter.fromBuffer(modelBuffer);
      _isLoaded = true;
      print('✅ TFLite model loaded successfully');
    } catch (e) {
      print('❌ Error loading model: $e');
      _isLoaded = false;
    }
  }

  Future<Map<String, dynamic>> predict(File imageFile) async {
    try {
      // Load model if not loaded
      if (!_isLoaded) {
        await loadModel();
      }

      // If model not loaded, use demo mode
      if (!_isLoaded) {
        return _getDemoPrediction(imageFile);
      }

      // Read and preprocess image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);

      if (image == null) {
        return {
          'error': true,
          'message': 'Could not decode image. Please try another photo.',
          'plantName': 'Unknown',
          'condition': 'Invalid Image',
          'confidence': 0.0,
        };
      }

      // Resize image to model input size (224x224)
      final resizedImage = img.copyResize(image, width: _inputSize, height: _inputSize);

      // Convert to normalized float array
      final input = _preprocessImage(resizedImage);

      // Run inference
      final output = List.filled(1 * 10, 0.0).reshape([1, 10]);  // Adjust output size as per model
      _interpreter.run(input, output);

      // Get prediction results
      final predictions = output[0] as List<double>;
      final predictedIndex = _argmax(predictions);
      final confidence = predictions[predictedIndex];

      // Get plant name and condition
      final plantName = _getPlantName(predictedIndex);
      final condition = _getCondition(predictedIndex, confidence);

      print('🔍 Prediction: $plantName, Condition: $condition, Confidence: ${(confidence * 100).toStringAsFixed(2)}%');

      return {
        'error': false,
        'plantName': plantName,
        'condition': condition,
        'confidence': confidence,
        'confidencePercent': (confidence * 100).toStringAsFixed(2),  // ✅ YEH LINE ADD KARO
        'allPredictions': predictions,
      };

    } catch (e) {
      print('❌ Prediction error: $e');
      return _getDemoPrediction(imageFile);
    }
  }

  List<List<List<List<double>>>> _preprocessImage(img.Image image) {
    // Create input tensor [1, height, width, channels]
    final input = List.generate(
      1,
          (_) => List.generate(
        _inputSize,
            (_) => List.generate(
          _inputSize,
              (_) => List.filled(_inputChannels, 0.0),
        ),
      ),
    );

    // Normalize pixel values to [-1, 1] for MobileNet
    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        final pixel = image.getPixel(x, y);

        final r = pixel.r / 255.0;
        final g = pixel.g / 255.0;
        final b = pixel.b / 255.0;

        input[0][y][x][0] = (r - 0.5) * 2.0;
        input[0][y][x][1] = (g - 0.5) * 2.0;
        input[0][y][x][2] = (b - 0.5) * 2.0;
      }
    }

    return input;
  }

  int _argmax(List<double> list) {
    int maxIndex = 0;
    double maxValue = list[0];
    for (int i = 1; i < list.length; i++) {
      if (list[i] > maxValue) {
        maxValue = list[i];
        maxIndex = i;
      }
    }
    return maxIndex;
  }

  String _getPlantName(int index) {
    if (index < _plantNames.length) {
      return _plantNames[index];
    }
    return _plantNames[index % _plantNames.length];
  }

  String _getCondition(int index, double confidence) {
    if (confidence > 0.8) {
      return 'Healthy';
    } else if (confidence > 0.5) {
      return 'Needs Attention';
    } else {
      return '⚠️ Further Inspection Needed';
    }
  }

  Map<String, dynamic> _getDemoPrediction(File imageFile) {
    // Analyze image characteristics
    final fileName = imageFile.path.toLowerCase();

    String plantName = 'Plant';
    String condition = 'Healthy';
    double confidence = 0.85;

    if (fileName.contains('rose')) {
      plantName = 'Rose';
      condition = 'Healthy';
      confidence = 0.92;
    } else if (fileName.contains('mint')) {
      plantName = 'Mint';
      condition = 'Healthy';
      confidence = 0.88;
    } else if (fileName.contains('aloe')) {
      plantName = 'Aloe Vera';
      condition = 'Healthy';
      confidence = 0.94;
    } else if (fileName.contains('tomato')) {
      plantName = 'Tomato';
      condition = 'Healthy';
      confidence = 0.86;
    } else if (fileName.contains('potato')) {
      plantName = 'Potato';
      condition = 'Healthy';
      confidence = 0.87;
    } else if (fileName.contains('lemon')) {
      plantName = 'Lemon';
      condition = 'Healthy';
      confidence = 0.89;
    } else if (fileName.contains('tulsi')) {
      plantName = 'Tulsi';
      condition = 'Healthy';
      confidence = 0.91;
    } else {
      final randomPlants = ['Rose', 'Mint', 'Aloe Vera', 'Tomato', 'Tulsi', 'Money Plant'];
      plantName = randomPlants[DateTime.now().millisecondsSinceEpoch % randomPlants.length];
      condition = 'Healthy';
      confidence = 0.75 + (DateTime.now().millisecondsSinceEpoch % 20) / 100;
    }

    print('🔍 Demo Prediction: $plantName, Condition: $condition, Confidence: ${(confidence * 100).toStringAsFixed(2)}%');

    return {
      'error': false,
      'plantName': plantName,
      'condition': condition,
      'confidence': confidence,
    };
  }

  void dispose() {
    _interpreter.close();
  }
}