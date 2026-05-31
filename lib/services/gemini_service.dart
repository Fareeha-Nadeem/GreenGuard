import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // API KEY
  static const String apiKey = "AIzaSyBBNixF5FzLwCdiVhQXIMoMirGWr5FJsMg";

  static Future<Map<String, dynamic>> diagnosePlant({
    required File imageFile,
    String? plantName,
  }) async {
    try {
      String plantText = (plantName != null && plantName.isNotEmpty) ? plantName : "the plant";
      print('🌐 Calling Gemini API for $plantText...');

      // Convert image to base64
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      // Using stable gemini-2.5-flash model
      String url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey";

      String prompt = """
      You are a plant disease expert. Analyze this ${plantText} plant leaf image.
      
      IMPORTANT: Look carefully at the leaf in the image and identify:
      1. Plant type (what plant is this?)
      2. Health condition (Healthy or Unhealthy)
      3. If unhealthy, what disease/infection?
      
      Respond in EXACTLY this JSON format (no extra text, only JSON):
      {
        "plantName": "Name of the plant you identified",
        "condition": "Healthy or Unhealthy",
        "diseaseName": "Name of disease (if unhealthy, else 'None')",
        "confidence": 85,
        "cause": "What caused this issue (if unhealthy, else 'N/A')",
        "treatment": "Step by step treatment (if unhealthy, else 'No treatment needed')",
        "watering": "Watering advice for this plant",
        "fertilizer": "Fertilizer advice for this plant",
        "sunlight": "Sunlight requirement for this plant"
      }
      
      Confidence should be between 70-99.
      """;

      var requestBody = {
        "contents": [
          {
            "parts": [
              {"text": prompt},
              {
                "inlineData": {
                  "mimeType": "image/jpeg",
                  "data": base64Image
                }
              }
            ]
          }
        ]
      };

      var response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📡 API Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        var text = data['candidates'][0]['content']['parts'][0]['text'];

        // Extract JSON
        String jsonStr = text;
        if (text.contains('{') && text.contains('}')) {
          jsonStr = text.substring(text.indexOf('{'), text.lastIndexOf('}') + 1);
        }

        var result = jsonDecode(jsonStr);

        // Get plantName from Gemini response or use provided one
        String detectedPlantName = result['plantName'] ?? plantText;

        print('✅ Gemini diagnosis for: $detectedPlantName');
        print('   Condition: ${result['condition']}');
        print('   Confidence: ${result['confidence']}%');

        return {
          'success': true,
          'plantName': detectedPlantName,
          'condition': result['condition'],
          'diseaseName': result['diseaseName'] ?? 'None',
          'confidence': (result['confidence'] ?? 85) / 100,
          'confidencePercent': (result['confidence'] ?? 85).toString(),
          'cause': result['cause'] ?? 'Not specified',
          'treatment': result['treatment'] ?? 'Not specified',
          'watering': result['watering'] ?? 'Water when soil is dry',
          'fertilizer': result['fertilizer'] ?? 'Balanced fertilizer monthly',
          'sunlight': result['sunlight'] ?? '6-8 hours indirect sunlight',
          'source': 'gemini'
        };
      } else {
        print('❌ API error: ${response.statusCode}');
        print('Response: ${response.body}');
        return {'success': false, 'error': 'API error: ${response.statusCode}'};
      }
    } catch (e) {
      print('❌ Gemini error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }
}