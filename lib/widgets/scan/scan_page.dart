import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../services/hybrid_plant_service.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../screens/disease_detector_screen.dart';
import '../../screens/home_screen.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';
import 'package:greenguard/screens/ai_chatbot_screen.dart';
import 'package:greenguard/screens/profile_screen.dart';
import '../../data/plant_care_data.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final ImagePicker _picker = ImagePicker();
  late HybridPlantService _plantService;

  File? _selectedImage;
  bool _isProcessing = false;
  bool _isModelReady = false;

  @override
  void initState() {
    super.initState();
    _plantService = HybridPlantService();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      await _plantService.initialize();
      setState(() => _isModelReady = true);
      print('✅ Hybrid Plant Service initialized!');
    } catch (e) {
      print('❌ Service initialization error: $e');
      setState(() => _isModelReady = false);
    }
  }

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'plant_scanner': return 'Plant Scanner';
        case 'scan_description': return 'Scan your plant – get instant health report, watering & fertilizer advice.';
        case 'no_image_selected': return 'No image selected';
        case 'tap_scan_plant': return 'Tap "Scan Plant" to analyze';
        case 'analyzing_leaf': return 'Analyzing leaf...';
        case 'scan_plant': return 'Scan Plant';
        case 'scan_another': return 'Scan Another';
        case 'healthy_plant': return 'Healthy Plant';
        case 'attention_needed': return 'Attention Needed';
        case 'confidence': return 'Confidence';
        case 'detected_disease': return 'Detected Disease';
        case 'watering_schedule': return 'Watering Schedule';
        case 'fertilizer': return 'Fertilizer';
        case 'care_tip': return 'Care Tip';
        case 'full_diagnosis': return 'Full Diagnosis →';
        case 'close': return 'Close';
        case 'take_photo': return 'Take Photo';
        case 'choose_gallery': return 'Choose from Gallery';
        case 'error': return 'Error';
        default: return key;
      }
    } else {
      switch (key) {
        case 'plant_scanner': return 'پلانٹ اسکینر';
        case 'scan_description': return 'اپنے پودے کو اسکین کریں – فوری صحت کی رپورٹ، پانی اور کھاد کی معلومات حاصل کریں۔';
        case 'no_image_selected': return 'کوئی تصویر منتخب نہیں کی گئی';
        case 'tap_scan_plant': return 'تجزیہ کرنے کے لیے "پلانٹ اسکین کریں" پر ٹیپ کریں';
        case 'analyzing_leaf': return 'پتے کا تجزیہ ہو رہا ہے...';
        case 'scan_plant': return 'پلانٹ اسکین کریں';
        case 'scan_another': return 'دوبارہ اسکین کریں';
        case 'healthy_plant': return '✨ صحت مند پودا ✨';
        case 'attention_needed': return '⚠️ توجہ کی ضرورت ہے ⚠️';
        case 'confidence': return 'اعتماد';
        case 'detected_disease': return 'پائی گئی بیماری';
        case 'watering_schedule': return 'پانی دینے کا شیڈول';
        case 'fertilizer': return 'کھاد';
        case 'care_tip': return 'دیکھ بھال کی تجویز';
        case 'full_diagnosis': return 'مکمل تشخیص →';
        case 'close': return 'بند کریں';
        case 'take_photo': return 'تصویر لیں';
        case 'choose_gallery': return 'گیلری سے منتخب کریں';
        case 'error': return 'خرابی';
        default: return key;
      }
    }
  }

  Future<void> _pickImageFromSource(ImageSource source) async {
    Navigator.pop(context);
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        _isProcessing = true;
      });
      await _analyzeImage();
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    try {
      final result = await _plantService.predict(_selectedImage!);
      setState(() => _isProcessing = false);

      if (result['error'] == true) {
        final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
        final isUrdu = localeProvider.locale.languageCode == 'ur';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_translate('error', isUrdu)}: ${result['message']}'), backgroundColor: Colors.red),
        );
        return;
      }

      _showResultDialog(result);
    } catch (e) {
      setState(() => _isProcessing = false);
      final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
      final isUrdu = localeProvider.locale.languageCode == 'ur';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_translate('error', isUrdu)}: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showResultDialog(Map<String, dynamic> result) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    final plantName = result['plantName'];

    String condition = result['condition'];
    if (condition.toLowerCase() == 'unhealthy') {
      condition = 'Unhealthy';
    } else if (condition.toLowerCase() == 'healthy') {
      condition = 'Healthy';
    }

    final confidence = (result['confidence'] * 100).toStringAsFixed(2);
    final isHealthy = condition.toLowerCase() == 'healthy';
    final care = _getCareDetails(plantName, condition);
    final top3 = result['top3'] as List<Map<String, dynamic>>? ?? [];

    final diseaseName = result['diseaseName'];
    final isGemini = result['source'] == 'gemini_api';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 8,
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isHealthy
                  ? (isDark ? [const Color(0xFF1A2E1A), const Color(0xFF1E1E1E)] : [const Color(0xFFE8F5E9), Colors.white])
                  : (isDark ? [const Color(0xFF3D1E00), const Color(0xFF1E1E1E)] : [const Color(0xFFFFF3E0), Colors.white]),
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: (isHealthy ? Colors.green : Colors.orange).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: (isHealthy ? Colors.green : Colors.orange), width: 2),
                    ),
                    child: ClipOval(
                      child: _selectedImage != null
                          ? Image.file(_selectedImage!, fit: BoxFit.cover)
                          : const Icon(Icons.image, size: 40, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    isHealthy ? _translate('healthy_plant', isUrdu) : _translate('attention_needed', isUrdu),
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: isHealthy ? Colors.green : Colors.orange),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plantName,
                    style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_translate('confidence', isUrdu)}: $confidence%',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  if (!isHealthy && isGemini && diseaseName != null && diseaseName != 'None')
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.red.shade900.withOpacity(0.2) : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.bug_report, color: Colors.red.shade700, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('🦠 Detected Issue', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red.shade800)),
                                Text(diseaseName, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.red.shade700)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  _buildCareTile(Icons.water_drop, _translate('watering_schedule', isUrdu), care['watering']!, Colors.blue, isDark),
                  const SizedBox(height: 12),
                  _buildCareTile(Icons.grass, _translate('fertilizer', isUrdu), care['fertilizer']!, Colors.brown, isDark),
                  const SizedBox(height: 12),
                  _buildCareTile(Icons.lightbulb, _translate('care_tip', isUrdu), care['tip']!, Colors.amber, isDark),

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
                          Text('Other Possibilities', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          ...top3.skip(1).map((alt) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: alt['condition'] == 'Healthy' ? Colors.green : Colors.orange)),
                                const SizedBox(width: 10),
                                Expanded(child: Text('${alt['plantName']} - ${alt['condition']}', style: GoogleFonts.poppins(fontSize: 13))),
                                Text('${(alt['confidence'] * 100).toStringAsFixed(1)}%', style: GoogleFonts.poppins(fontSize: 12)),
                              ],
                            ),
                          )),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DiseaseDetectorScreen(
                            imageFile: _selectedImage,
                            preAnalyzedResult: result,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.medical_services),
                    label: Text(_translate('full_diagnosis', isUrdu)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0C5F2C),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(_translate('close', isUrdu), style: GoogleFonts.poppins(color: isDark ? Colors.white70 : Colors.grey)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCareTile(IconData icon, String title, String value, Color color, bool isDark) {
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

  Map<String, String> _getCareDetails(String plantName, String condition) {
    final isHealthy = condition.toLowerCase().contains('healthy');
    final care = PlantCareData.getCare(plantName, condition, 0.0);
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

  void _showImageSourceDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF0C5F2C), size: 28),
              title: Text(_translate('take_photo', isUrdu), style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black)),
              onTap: () => _pickImageFromSource(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF0C5F2C), size: 28),
              title: Text(_translate('choose_gallery', isUrdu), style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black)),
              onTap: () => _pickImageFromSource(ImageSource.gallery),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!_isModelReady) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Color(0xFF0C5F2C)),
              const SizedBox(height: 20),
              Text('Loading AI Model...', style: GoogleFonts.poppins(fontSize: 16, color: isDark ? Colors.white : Colors.black87)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            border: const Border(bottom: BorderSide(color: Color(0xFF0C5F2C), width: 2)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    child: GestureDetector(
                      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : const Color(0xFF0C5F2C), size: 18),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(_translate('plant_scanner', isUrdu), style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: isDark ? Colors.white : const Color(0xFF0C5F2C))),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              alignment: Alignment.centerLeft,
              child: Text(_translate('scan_description', isUrdu), style: GoogleFonts.poppins(fontSize: 16, color: isDark ? Colors.grey[400] : Colors.grey[600])),
            ),
            const SizedBox(height: 80),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
                    ),
                    child: _selectedImage != null
                        ? ClipOval(child: Image.file(_selectedImage!, fit: BoxFit.cover))
                        : Icon(Icons.camera_alt_rounded, size: 80, color: Colors.grey),
                  ),
                  const SizedBox(height: 60),
                  if (_isProcessing)
                    Column(
                      children: [
                        const CircularProgressIndicator(color: Color(0xFF0C5F2C)),
                        const SizedBox(height: 16),
                        Text(_translate('analyzing_leaf', isUrdu), style: GoogleFonts.poppins(fontSize: 16, color: isDark ? Colors.white : Colors.black87)),
                      ],
                    )
                  else
                    Text(
                      _selectedImage == null ? _translate('no_image_selected', isUrdu) : _translate('tap_scan_plant', isUrdu),
                      style: GoogleFonts.poppins(color: isDark ? Colors.grey[400] : Colors.grey),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: _isProcessing ? null : _showImageSourceDialog,
              icon: const Icon(Icons.camera_alt),
              label: Text(_selectedImage == null ? _translate('scan_plant', isUrdu) : _translate('scan_another', isUrdu)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C5F2C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AiChatbotScreen()));
          } else if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _plantService.dispose();
    super.dispose();
  }
}