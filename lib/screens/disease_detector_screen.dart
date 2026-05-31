import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/hybrid_plant_service.dart';
import '../services/gemini_service.dart';
import '../services/firebase_service.dart';
import '../services/blockchain_service.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../models/plant_diagnosis.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'care_suggestions_screen.dart';
import 'home_screen.dart';
import '../services/saved_plants_service.dart';
import '../data/plant_care_data.dart';

class DiseaseDetectorScreen extends StatefulWidget {
  final File? imageFile;
  final Map<String, dynamic>? preAnalyzedResult;

  const DiseaseDetectorScreen({super.key, this.imageFile, this.preAnalyzedResult});

  @override
  State<DiseaseDetectorScreen> createState() => _DiseaseDetectorScreenState();
}

class _DiseaseDetectorScreenState extends State<DiseaseDetectorScreen> {
  File? _image;
  bool _isLoading = false;
  Map<String, dynamic>? _result;
  bool _isAnalyzing = false;

  final HybridPlantService _plantService = HybridPlantService();
  final FirebaseService _firebase = FirebaseService();
  final BlockchainService _blockchain = BlockchainService();

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'disease_detector': return 'Disease Detector';
        case 'ai_plant_doctor': return 'AI Plant Doctor';
        case 'ai_description': return 'Snap a photo of any leaf and let our AI diagnose plant health instantly.';
        case 'no_image': return 'No image selected';
        case 'tap_camera': return 'Tap camera or gallery below';
        case 'camera': return 'Camera';
        case 'gallery': return 'Gallery';
        case 'analyzing': return 'Analyzing leaf...';
        case 'ai_detecting': return 'Our AI is detecting plant health';
        case 'diagnosis_result': return 'Diagnosis Result';
        case 'your_plant_great': return 'Your plant looks great!';
        case 'attention_needed': return 'Attention needed';
        case 'plant_name': return 'Plant Name';
        case 'condition': return 'Condition';
        case 'confidence': return 'Confidence';
        case 'detected_disease': return 'Detected Disease';
        case 'watering_schedule': return 'Watering Schedule';
        case 'fertilizer': return 'Fertilizer';
        case 'care_tip': return 'Care Tip';
        case 'save_diagnosis': return 'Save this diagnosis';
        case 'keep_in_collection': return 'Keep it in your collection';
        case 'save': return 'Save';
        case 'proceed_to_care': return 'Proceed to Care';
        case 'diagnosis_saved': return '✅ Diagnosis saved successfully!';
        case 'saved_to_collection': return '💾 Diagnosis saved to your collection!';
        case 'invalid_image': return 'Invalid Image';
        case 'how_to_scan': return 'How to Scan';
        case 'got_it': return 'Got it';
        case 'plant_needs_attention': return 'Plant Needs Attention';
        case 'diagnosed_with': return 'Your plant has been diagnosed with';
        case 'what_would_you_like': return 'What would you like to do?';
        case 'view_care_tips': return 'View Care Tips';
        case 'track_growth': return 'Track Growth';
        case 'close': return 'Close';
        case 'scan_info': return 'Place a single leaf on a plain background with good lighting. Avoid shadows and blur.';
        case 'cause': return 'Cause';
        case 'treatment': return 'Treatment';
        case 'sunlight': return 'Sunlight';
        default: return key;
      }
    } else {
      switch (key) {
        case 'disease_detector': return ' بیماری کا پتہ لگانے والا';
        case 'ai_plant_doctor': return 'اے آئی پلانٹ ڈاکٹر';
        case 'ai_description': return 'کسی بھی پتے کی تصویر لیں اور ہماری اے آئی فوری طور پر پودے کی صحت کی تشخیص کرے گی۔';
        case 'no_image': return 'کوئی تصویر منتخب نہیں کی گئی';
        case 'tap_camera': return 'نیچے کیمرہ یا گیلری پر ٹیپ کریں';
        case 'camera': return 'کیمرہ';
        case 'gallery': return 'گیلری';
        case 'analyzing': return 'پتے کا تجزیہ ہو رہا ہے...';
        case 'ai_detecting': return 'ہماری اے آئی پودے کی صحت کا پتہ لگا رہی ہے';
        case 'diagnosis_result': return 'تشخیص کا نتیجہ';
        case 'your_plant_great': return 'آپ کا پودا بہترین حالت میں ہے!';
        case 'attention_needed': return 'توجہ کی ضرورت ہے';
        case 'plant_name': return 'پودے کا نام';
        case 'condition': return 'حالت';
        case 'confidence': return 'اعتماد';
        case 'detected_disease': return 'پائی گئی بیماری';
        case 'watering_schedule': return 'پانی دینے کا شیڈول';
        case 'fertilizer': return 'کھاد';
        case 'care_tip': return 'دیکھ بھال کی تجویز';
        case 'save_diagnosis': return 'یہ تشخیص محفوظ کریں';
        case 'keep_in_collection': return 'اپنے مجموعہ میں رکھیں';
        case 'save': return 'محفوظ کریں';
        case 'proceed_to_care': return 'دیکھ بھال پر جائیں';
        case 'diagnosis_saved': return '✅ تشخیص کامیابی سے محفوظ ہوگئی!';
        case 'saved_to_collection': return '💾 تشخیص آپ کے مجموعہ میں محفوظ ہوگئی!';
        case 'invalid_image': return 'غلط تصویر';
        case 'how_to_scan': return 'اسکین کرنے کا طریقہ';
        case 'got_it': return 'سمجھ گئے';
        case 'plant_needs_attention': return 'پودے کو توجہ کی ضرورت ہے';
        case 'diagnosed_with': return 'آپ کے پودے میں تشخیص ہوئی ہے';
        case 'what_would_you_like': return 'آپ کیا کرنا چاہیں گے؟';
        case 'view_care_tips': return 'دیکھ بھال کی تجاویز دیکھیں';
        case 'track_growth': return 'نشوونما ٹریک کریں';
        case 'close': return 'بند کریں';
        case 'scan_info': return 'ایک سادہ پس منظر پر ایک پتہ رکھیں۔ سایوں اور دھندلاپن سے بچیں۔';
        case 'cause': return 'وجہ';
        case 'treatment': return 'علاج';
        case 'sunlight': return 'سورج کی روشنی';
        default: return key;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _image = widget.imageFile;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _plantService.initialize();
    });

    if (widget.preAnalyzedResult != null) {
      _result = widget.preAnalyzedResult;
      _isLoading = false;
      _isAnalyzing = false;
    } else if (_image != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _analyzeImage());
    }
  }

  @override
  void dispose() {
    _plantService.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
        _result = null;
        _isLoading = false;
        _isAnalyzing = false;
      });
      _analyzeImage();
    }
  }

  Future<void> _analyzeImage() async {
    if (_image == null || _isAnalyzing) return;
    _isAnalyzing = true;
    setState(() => _isLoading = true);

    try {
      final result = await _plantService.predict(_image!);

      print('==================== MODEL OUTPUT ====================');
      print('Source: ${result['source']}');
      print('Plant: ${result['plantName']}');
      print('Condition: ${result['condition']}');
      final confidencePercent = (result['confidence'] * 100).toStringAsFixed(2);
      print('Confidence: $confidencePercent%');
      if (result['source'] == 'gemini_api') {
        print('Disease: ${result['diseaseName']}');
        print('Cause: ${result['cause']}');
        print('Treatment: ${result['treatment']}');
      }
      print('======================================================');

      if (result['error'] == true) {
        setState(() {
          _isLoading = false;
          _result = null;
        });
        _showInvalidImageDialog(result['message']);
        return;
      }

      setState(() {
        _result = result;
        _isLoading = false;
      });

      // Save to Firebase
      final diagnosis = PlantDiagnosis(
        plantName: result['plantName'],
        condition: result['condition'],
        confidence: result['confidence'],
        timestamp: DateTime.now(),
        imagePath: _image!.path,
      );

      await _firebase.saveDiagnosis(diagnosis);

      final blockchainData = {
        'plantName': result['plantName'],
        'condition': result['condition'],
        'confidence': result['confidence'],
        'timestamp': DateTime.now().toIso8601String(),
        'imagePath': _image!.path,
      };
      if (result['source'] == 'gemini_api') {
        blockchainData['diseaseName'] = result['diseaseName'];
        blockchainData['cause'] = result['cause'];
        blockchainData['treatment'] = result['treatment'];
      }
      final dataString = jsonEncode(blockchainData);
      final fullHash = sha256.convert(utf8.encode(dataString)).toString();
      await _blockchain.storeDiagnosisHash(fullHash, blockchainData);
      print('🔗 Blockchain TX Hash: $fullHash');

    } catch (e) {
      setState(() {
        _isLoading = false;
        _result = null;
      });
      _showInvalidImageDialog('Error analyzing image: $e');
      print('❌ Analysis error: $e');
    } finally {
      _isAnalyzing = false;
    }
  }

  void _showInvalidImageDialog(String message) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            const SizedBox(width: 10),
            Text(_translate('invalid_image', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
          ],
        ),
        content: Text(message, style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white70 : Colors.black87)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_translate('got_it', isUrdu), style: GoogleFonts.poppins(color: const Color(0xFF0C5F2C))),
          ),
        ],
      ),
    );
  }

  Future<void> _manualSave() async {
    if (_result == null) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            SizedBox(width: 12),
            Expanded(child: Text('Saving to collection...')),
          ],
        ),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 1),
      ),
    );

    try {
      final diagnosis = {
        'plantName': _result!['plantName'],
        'condition': _result!['condition'],
        'confidence': _result!['confidence'],
        'timestamp': DateTime.now().toIso8601String(),
        'imagePath': _image?.path ?? '',
      };
      await SavedPlantsService.addDiagnosis(diagnosis);

      final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
      final isUrdu = localeProvider.locale.languageCode == 'ur';

      scaffoldMessenger.clearSnackBars();
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(_translate('saved_to_collection', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w500))),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          elevation: 10,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
      );
    } catch (e) {
      scaffoldMessenger.clearSnackBars();
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red, duration: const Duration(seconds: 2)),
      );
    }
  }

  void _navigateToCare() {
    if (_result == null) return;

    final condition = _result!['condition'];
    final plantName = _result!['plantName'];
    final imageFile = _image;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CareSuggestionsScreen(
          plantName: plantName,
          condition: condition,
          imageFile: imageFile,
          plantData: {
            'plantName': plantName,
            'condition': condition,
            'imagePath': imageFile?.path,
            'isGeminiResult': _result!['source'] == 'gemini_api',
            'diseaseName': _result!['diseaseName'],
            'cause': _result!['cause'],
            'treatment': _result!['treatment'],
            'watering': _result!['watering'],
            'fertilizer': _result!['fertilizer'],
            'sunlight': _result!['sunlight'],
          },
        ),
      ),
    );
  }

  Map<String, String> _getCareDetails(String plantName, String condition) {
    final isHealthy = condition.toLowerCase().contains('healthy');
    final confidence = _result?['confidence'] ?? 0.0;
    final care = PlantCareData.getCare(plantName, condition, confidence);

    if (isHealthy) {
      return {
        'watering': care['watering'],
        'fertilizer': care['fertilizer'],
        'tip': '${care['careTip']}\n\n☀️ ${care['sunlight']}\n🌡️ ${care['temperature']}',
      };
    } else {
      return {
        'watering': care['watering'],
        'fertilizer': care['fertilizer'],
        'tip': '⚠️ ${care['careTip']}\n\n📈 Recovery: ${care['recoveryTime']}\n⚡ Severity: ${care['severity']}\n\n☀️ ${care['sunlight']}',
      };
    }
  }

  Widget _buildCareTile(IconData icon, String title, String value, Color color) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? color.withOpacity(0.15) : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: color)),
                const SizedBox(height: 2),
                Text(value, style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedResultCard(Map<String, dynamic> result, File image) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    final plantName = result['plantName'];
    final isGemini = result['source'] == 'gemini_api';

    String condition = result['condition'];
    if (condition.toLowerCase() == 'unhealthy') condition = 'Unhealthy';
    else if (condition.toLowerCase() == 'healthy') condition = 'Healthy';

    final confidence = (result['confidence'] * 100).toStringAsFixed(1);
    final isHealthy = condition.toLowerCase() == 'healthy';
    final care = _getCareDetails(plantName, condition);
    final top3 = result['top3'] as List<Map<String, dynamic>>? ?? [];

    // Gemini-specific fields
    final diseaseName = isGemini ? (result['diseaseName'] ?? 'None') : (isHealthy ? 'None' : condition);
    final watering = isGemini ? (result['watering'] ?? care['watering']) : care['watering'];
    final fertilizer = isGemini ? (result['fertilizer'] ?? care['fertilizer']) : care['fertilizer'];
    final sunlight = isGemini ? (result['sunlight'] ?? '6-8 hours indirect sunlight') : care['tip']?.split('☀️').last.trim();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isHealthy
              ? (isDark ? [const Color(0xFF1A2E1A), const Color(0xFF1E3A1E)] : [const Color(0xFFE8F5E9), Colors.white])
              : (isDark ? [const Color(0xFF3D1E00), const Color(0xFF2A1500)] : [const Color(0xFFFFF3E0), Colors.white]),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (isHealthy ? Colors.green : Colors.orange).withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: (isHealthy ? Colors.green : Colors.orange).withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (isHealthy ? Colors.green : Colors.orange).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(isHealthy ? Icons.eco_rounded : Icons.healing_rounded, color: isHealthy ? Colors.green : Colors.orange, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_translate('diagnosis_result', isUrdu), style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text(isHealthy ? _translate('your_plant_great', isUrdu) : _translate('attention_needed', isUrdu),
                        style: GoogleFonts.poppins(fontSize: 14, color: isHealthy ? Colors.green : Colors.orange)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),

          _buildInfoRow(Icons.spa_rounded, _translate('plant_name', isUrdu), plantName, const Color(0xFF0C5F2C), isDark),
          _buildInfoRow(Icons.health_and_safety_rounded, _translate('condition', isUrdu), condition, isHealthy ? Colors.green : Colors.orange, isDark),
          _buildInfoRow(Icons.analytics_rounded, _translate('confidence', isUrdu), '$confidence%', Colors.blue, isDark),

          // DISEASE NAME (only if unhealthy)
          if (!isHealthy && diseaseName != 'None') ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.red.shade900.withOpacity(0.2) : Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.bug_report, color: Colors.red.shade700, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      diseaseName,
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.red.shade800),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 8),

          // SIMPLE CARE TIPS
          _buildSimpleCareTile(Icons.water_drop, _translate('watering_schedule', isUrdu), watering, Colors.blue, isDark),
          const SizedBox(height: 10),
          _buildSimpleCareTile(Icons.grass, _translate('fertilizer', isUrdu), fertilizer, Colors.brown, isDark),
          const SizedBox(height: 10),
          _buildSimpleCareTile(Icons.lightbulb, _translate('sunlight', isUrdu), sunlight, Colors.amber, isDark),

          // OTHER POSSIBILITIES SECTION
          if (top3.length > 1) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.trending_up, size: 16, color: isDark ? Colors.white70 : Colors.grey[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Other Possibilities',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.grey[700]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...top3.skip(1).map((alt) {
                    double altConf = (alt['confidence'] * 100).toDouble();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: alt['condition'].toLowerCase() == 'healthy' ? Colors.green : Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${alt['plantName']}',
                              style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                          Text(
                            '${altConf.toStringAsFixed(1)}%',
                            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Save Button
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark ? [const Color(0xFF1A3A3A), const Color(0xFF1E2A2A)] : [const Color(0xFFE0F7FA), Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? Colors.teal.shade700 : Colors.teal, width: 1.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Image.file(image, width: 40, height: 40, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_translate('save_diagnosis', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white : Colors.black87)),
                      const SizedBox(height: 4),
                      ElevatedButton.icon(
                        onPressed: _manualSave,
                        icon: const Icon(Icons.favorite, size: 14),
                        label: Text(_translate('save', isUrdu), style: GoogleFonts.poppins(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Proceed to Care Button
          ElevatedButton(
            onPressed: _navigateToCare,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0C5F2C),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_translate('proceed_to_care', isUrdu), style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSimpleCareTile(IconData icon, String title, String value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? color.withOpacity(0.15) : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12, color: color)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white70 : Colors.black87),
                  softWrap: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F9F5),
      appBar: AppBar(
        title: Text(_translate('disease_detector', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.info_outline_rounded), onPressed: _showInfoDialog),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              boxShadow: [BoxShadow(color: const Color(0xFF0C5F2C).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(_translate('ai_plant_doctor', isUrdu), style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(_translate('ai_description', isUrdu), style: GoogleFonts.poppins(fontSize: 15, color: Colors.white.withOpacity(0.9), height: 1.4)),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    height: 280,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 8))],
                      border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE0E0E0), width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: _image != null
                          ? Image.file(_image!, fit: BoxFit.cover)
                          : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_rounded, size: 70, color: isDark ? Colors.grey[600] : Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(_translate('no_image', isUrdu), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500, color: isDark ? Colors.grey[400] : Colors.grey[600])),
                          const SizedBox(height: 8),
                          Text(_translate('tap_camera', isUrdu), style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.grey[500] : Colors.grey[500])),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.camera_alt_rounded,
                          label: _translate('camera', isUrdu),
                          onPressed: () => _pickImage(ImageSource.camera),
                          color: const Color(0xFF0C5F2C),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.photo_library_rounded,
                          label: _translate('gallery', isUrdu),
                          onPressed: () => _pickImage(ImageSource.gallery),
                          color: const Color(0xFF2196F3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (_isLoading)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Column(
                        children: [
                          const CircularProgressIndicator(color: Color(0xFF0C5F2C), strokeWidth: 4),
                          const SizedBox(height: 16),
                          Text(_translate('analyzing', isUrdu), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
                          const SizedBox(height: 8),
                          Text(_translate('ai_detecting', isUrdu), style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
                        ],
                      ),
                    )
                  else if (_result != null && _image != null)
                    _buildDetailedResultCard(_result!, _image!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: isDark ? color.withOpacity(0.2) : color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.grey[400] : Colors.grey[600])),
              Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      label: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
      ),
    );
  }

  void _showInfoDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text(_translate('how_to_scan', isUrdu), style: GoogleFonts.poppins(color: isDark ? Colors.white : const Color(0xFF0C5F2C))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt_rounded, size: 48, color: Color(0xFF0C5F2C)),
            const SizedBox(height: 16),
            Text(_translate('scan_info', isUrdu), style: GoogleFonts.poppins(color: isDark ? Colors.white70 : Colors.black87), textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_translate('got_it', isUrdu), style: GoogleFonts.poppins(color: const Color(0xFF0C5F2C))),
          ),
        ],
      ),
    );
  }
}