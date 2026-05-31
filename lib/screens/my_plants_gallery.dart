import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class MyPlantsGallery extends StatelessWidget {
  const MyPlantsGallery({super.key});

  // 10 Plants with HEALTH percentage based on actual plant needs
  final List<Map<String, dynamic>> _plants = const [
    {'name': 'Rose', 'emoji': '🌹', 'health': 98, 'color': Color(0xFFE53935)},     // Excellent
    {'name': 'Lemon', 'emoji': '🍋', 'health': 95, 'color': Color(0xFFFDD835)},    // Very Good
    {'name': 'Aloe Vera', 'emoji': '🌵', 'health': 100, 'color': Color(0xFF2E7D32)}, // Perfect
    {'name': 'Tomato', 'emoji': '🍅', 'health': 92, 'color': Color(0xFFD32F2F)},    // Very Good
    {'name': 'Potato', 'emoji': '🥔', 'health': 88, 'color': Color(0xFF8D6E63)},    // Good
    {'name': 'Money Plant', 'emoji': '💰', 'health': 97, 'color': Color(0xFFFFA000)}, // Excellent
    {'name': 'Tulsi', 'emoji': '🌿', 'health': 100, 'color': Color(0xFF43A047)},     // Perfect
    {'name': 'Jasmine', 'emoji': '🌸', 'health': 85, 'color': Color(0xFFF06292)},   // Good
    {'name': 'Mint', 'emoji': '🌱', 'health': 100, 'color': Color(0xFF66BB6A)},     // Perfect
    {'name': 'Apple', 'emoji': '🍎', 'health': 85, 'color': Color(0xFFEF5350)},     // Good
  ];

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'my_plants': return 'My Plants';
        case 'water_freq': return 'Water';
        case 'light': return 'Light';
        case 'temp': return 'Temp';
        case 'fertilizer': return 'Fertilizer';
        case 'care_tips': return 'Care Tips';
        case 'diseases': return 'Common Diseases';
        case 'symptoms': return 'Symptoms';
        case 'treatment': return 'Treatment';
        case 'prevention': return 'Prevention';
        case 'close': return 'Close';
        case 'health': return 'Health';
        case 'plant_details': return 'Plant Details';
        case 'sunlight': return 'Sunlight';
        case 'temperature': return 'Temperature';
        default: return key;
      }
    } else {
      switch (key) {
        case 'my_plants': return 'میرے پودے';
        case 'water_freq': return 'پانی';
        case 'light': return 'روشنی';
        case 'temp': return 'درجہ حرارت';
        case 'fertilizer': return 'کھاد';
        case 'care_tips': return 'دیکھ بھال کی تجاویز';
        case 'diseases': return 'عام بیماریاں';
        case 'symptoms': return 'علامات';
        case 'treatment': return 'علاج';
        case 'prevention': return 'بچاؤ';
        case 'close': return 'بند کریں';
        case 'health': return 'صحت';
        case 'plant_details': return 'پودے کی تفصیلات';
        case 'sunlight': return 'روشنی';
        case 'temperature': return 'درجہ حرارت';
        default: return key;
      }
    }
  }

  List<Color> _getHealthGradient(int health) {
    if (health >= 85) return [Colors.green.shade400, Colors.green.shade700];
    if (health >= 60) return [Colors.orange.shade400, Colors.orange.shade700];
    return [Colors.red.shade400, Colors.red.shade700];
  }

  Color _getHealthColor(int health) {
    if (health >= 85) return Colors.green.shade600;
    if (health >= 60) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0C5F2C).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.forest_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  _translate('my_plants', isUrdu),
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            itemCount: _plants.length,
            itemBuilder: (context, index) {
              final plant = _plants[index];
              final plantName = plant['name'] as String;
              final plantEmoji = plant['emoji'] as String;
              final plantColor = plant['color'] as Color;
              final plantHealth = plant['health'] as int;

              return GestureDetector(
                onTap: () => _showPlantDetailsDialog(context, plant, isDark, isUrdu),
                child: Container(
                  margin: const EdgeInsets.only(right: 14),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: plantColor,
                          boxShadow: [
                            BoxShadow(
                              color: plantColor.withOpacity(0.4),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            plantEmoji,
                            style: const TextStyle(fontSize: 42),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 80,
                        child: Text(
                          plantName,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getHealthColor(plantHealth).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$plantHealth%',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: _getHealthColor(plantHealth),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showPlantDetailsDialog(BuildContext context, Map<String, dynamic> plant, bool isDark, bool isUrdu) {
    final plantName = plant['name'] as String;
    final plantEmoji = plant['emoji'] as String;
    final plantHealth = plant['health'] as int;
    final plantColor = plant['color'] as Color;

    final Map<String, dynamic> plantCare = _getPlantCare(plantName, isUrdu);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF1E1E1E), const Color(0xFF0D1B0D)]
                  : [Colors.white, const Color(0xFFE8F5E9)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[600] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  height: 220,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: plantColor.withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                    color: plantColor,
                  ),
                  child: Center(
                    child: Text(plantEmoji, style: const TextStyle(fontSize: 100)),
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          plantName,
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: _getHealthColor(plantHealth).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.favorite, size: 16, color: _getHealthColor(plantHealth)),
                              const SizedBox(width: 6),
                              Text(
                                isUrdu ? '$plantHealth% صحت' : '$plantHealth% Health',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _getHealthColor(plantHealth),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _buildQuickStat(
                              icon: Icons.water_drop,
                              label: _translate('water_freq', isUrdu),
                              value: plantCare['water'],
                              color: Colors.blue,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildQuickStat(
                              icon: Icons.light_mode,
                              label: _translate('sunlight', isUrdu),
                              value: plantCare['light'],
                              color: Colors.amber,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildQuickStat(
                              icon: Icons.thermostat,
                              label: _translate('temperature', isUrdu),
                              value: plantCare['temperature'],
                              color: Colors.red,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildSectionHeader(
                        icon: Icons.spa,
                        title: _translate('care_tips', isUrdu),
                        color: const Color(0xFF0C5F2C),
                      ),
                      const SizedBox(height: 12),
                      _buildInfoGrid(plantCare, isDark, isUrdu),
                      const SizedBox(height: 24),
                      _buildSectionHeader(
                        icon: Icons.warning_amber_rounded,
                        title: _translate('diseases', isUrdu),
                        color: Colors.deepOrange,
                      ),
                      const SizedBox(height: 12),
                      _buildDiseaseCard(plantCare, isDark, isUrdu),
                      const SizedBox(height: 30),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0C5F2C),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            elevation: 4,
                          ),
                          icon: const Icon(Icons.close),
                          label: Text(
                            _translate('close', isUrdu),
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({required IconData icon, required String title, required Color color}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoGrid(Map<String, dynamic> plantCare, bool isDark, bool isUrdu) {
    final items = [
      {'icon': Icons.water_drop, 'title': _translate('water_freq', isUrdu), 'value': plantCare['waterDetail']},
      {'icon': Icons.light_mode, 'title': _translate('sunlight', isUrdu), 'value': plantCare['light']},
      {'icon': Icons.thermostat, 'title': _translate('temperature', isUrdu), 'value': plantCare['temperature']},
      {'icon': Icons.eco, 'title': _translate('fertilizer', isUrdu), 'value': plantCare['fertilizer']},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark ? [Colors.grey[850]!, Colors.grey[800]!] : [Colors.white, const Color(0xFFF5F5F5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _getIconColor(item['icon'] as IconData).withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getIconColor(item['icon'] as IconData).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item['icon'] as IconData, color: _getIconColor(item['icon'] as IconData), size: 20),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item['title'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.grey[400] : Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item['value'] as String,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiseaseCard(Map<String, dynamic> plantCare, bool isDark, bool isUrdu) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [Colors.deepOrange.shade900.withOpacity(0.3), Colors.red.shade900.withOpacity(0.3)]
              : [Colors.deepOrange.shade50, Colors.red.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.deepOrange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.sick, color: Colors.deepOrange, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  plantCare['diseaseName'],
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.deepOrange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDiseaseDetail(
            icon: Icons.visibility,
            title: _translate('symptoms', isUrdu),
            content: plantCare['symptoms'],
            color: Colors.orange,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _buildDiseaseDetail(
            icon: Icons.medical_services,
            title: _translate('treatment', isUrdu),
            content: plantCare['treatment'],
            color: Colors.green,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _buildDiseaseDetail(
            icon: Icons.shield,
            title: _translate('prevention', isUrdu),
            content: plantCare['prevention'],
            color: Colors.blue,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildDiseaseDetail({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  content,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getIconColor(IconData icon) {
    if (icon == Icons.water_drop) return Colors.blue;
    if (icon == Icons.light_mode) return Colors.amber;
    if (icon == Icons.thermostat) return Colors.red;
    if (icon == Icons.eco) return Colors.green;
    return const Color(0xFF0C5F2C);
  }

  Map<String, dynamic> _getPlantCare(String plantName, bool isUrdu) {
    final name = plantName.toLowerCase();

    // ==================== ROSE ====================
    if (name.contains('rose')) {
      return {
        'water': isUrdu ? '2-3 بار/ہفتہ' : '2-3x/week',
        'waterDetail': isUrdu ? 'مٹی خشک ہونے پر گہرا پانی دیں' : 'Deep water when top soil is dry',
        'light': isUrdu ? 'پوری دھوپ (6-8 گھنٹے)' : 'Full sun (6-8 hours)',
        'temperature': '18-25°C (64-77°F)',
        'fertilizer': isUrdu ? 'ہر 4-6 ہفتے بعد گلاب کی خوراک' : 'Rose food every 4-6 weeks',
        'diseaseName': isUrdu ? 'سیاہ دھبہ, پاؤڈری پھپھوندی, زنگ' : 'Black Spot, Powdery Mildew, Rust',
        'symptoms': isUrdu ? 'پتوں پر سیاہ/نارنجی دھبے, سفید پاؤڈری جھلی' : 'Black/orange spots on leaves, white powdery coating',
        'treatment': isUrdu ? 'متاثرہ پتے ہٹائیں, فنگسائیڈ لگائیں' : 'Remove affected leaves, apply fungicide',
        'prevention': isUrdu ? 'بیس پر پانی دیں, ہوا کی گردش یقینی بنائیں' : 'Water at base, ensure good air circulation',
      };
    }

    // ==================== LEMON ====================
    else if (name.contains('lemon')) {
      return {
        'water': isUrdu ? 'ہفتہ وار' : 'Weekly',
        'waterDetail': isUrdu ? 'گہرا پانی, اوپر کی 2 انچ خشک ہونے پر' : 'Deep water when top 2 inches dry',
        'light': isUrdu ? 'پوری دھوپ (8-12 گھنٹے)' : 'Full sun (8-12 hours)',
        'temperature': '15-30°C (59-86°F)',
        'fertilizer': isUrdu ? 'ہر 6 ہفتے بعد لیموں کی خوراک' : 'Citrus fertilizer every 6 weeks',
        'diseaseName': isUrdu ? 'نم چٹیا, کالا پھپھوندی' : 'Citrus Canker, Sooty Mould',
        'symptoms': isUrdu ? 'پتوں پر زرد گھیرے والے دھبے, سیاہ جھلی' : 'Yellow-ringed spots on leaves, black coating',
        'treatment': isUrdu ? 'کیپر سپرے کریں, متاثرہ پتے ہٹائیں' : 'Apply copper spray, remove affected leaves',
        'prevention': isUrdu ? 'پتوں کو خشک رکھیں, اچھی ہوا کی گردش' : 'Keep leaves dry, good air circulation',
      };
    }

    // ==================== ALOE VERA ====================
    else if (name.contains('aloe')) {
      return {
        'water': isUrdu ? '2-3 ہفتے بعد' : 'Every 2-3 weeks',
        'waterDetail': isUrdu ? 'گہرا پانی, مٹی کو مکمل خشک ہونے دیں' : 'Deep water, let soil dry completely',
        'light': isUrdu ? 'روشن بالواسطہ روشنی' : 'Bright indirect light',
        'temperature': '13-27°C (55-80°F)',
        'fertilizer': isUrdu ? 'بہار/گرمی میں ایک بار کیکٹس کھاد' : 'Cactus fertilizer once in spring/summer',
        'diseaseName': isUrdu ? 'پتوں کے دھبے, زنگ, جڑوں کی سڑاند' : 'Leaf Spot, Rust, Root Rot',
        'symptoms': isUrdu ? 'پتوں پر بھورے دھبے, نرم پتے, بدبو' : 'Brown spots on leaves, soft leaves, foul smell',
        'treatment': isUrdu ? 'پانی کم کریں, متاثرہ پتے ہٹائیں' : 'Reduce watering, remove affected leaves',
        'prevention': isUrdu ? 'زیادہ پانی نہ دیں, اچھی نکاسی والی مٹی' : 'Avoid overwatering, well-draining soil',
      };
    }

    // ==================== TOMATO ====================
    else if (name.contains('tomato')) {
      return {
        'water': isUrdu ? '2-3 بار/ہفتہ' : '2-3x/week',
        'waterDetail': isUrdu ? 'مستقل نم مٹی, بیس پر پانی' : 'Consistently moist soil, water at base',
        'light': isUrdu ? 'پوری دھوپ (6-8 گھنٹے)' : 'Full sun (6-8 hours)',
        'temperature': '20-25°C (68-77°F)',
        'fertilizer': isUrdu ? 'ہر 2 ہفتے بعد ٹماٹر کھاد 5-10-10' : 'Tomato fertilizer 5-10-10 every 2 weeks',
        'diseaseName': isUrdu ? 'ابتدائی جھلساؤ, دیرینہ جھلساؤ, پتوں کا سانچہ' : 'Early Blight, Late Blight, Leaf Mold',
        'symptoms': isUrdu ? 'پتوں پر بھورے دھبے, سفید جھلی' : 'Brown spots on leaves, white mold',
        'treatment': isUrdu ? 'فنگسائیڈ لگائیں, متاثرہ پتے ہٹائیں' : 'Apply fungicide, remove affected leaves',
        'prevention': isUrdu ? 'بیس پر پانی, ملچنگ, فصل کی گردش' : 'Water at base, mulching, crop rotation',
      };
    }

    // ==================== POTATO ====================
    else if (name.contains('potato')) {
      return {
        'water': isUrdu ? 'ہفتے میں 1-2 انچ' : '1-2 inches per week',
        'waterDetail': isUrdu ? 'مٹی کو مستقل نم رکھیں' : 'Keep soil consistently moist',
        'light': isUrdu ? 'پوری دھوپ (6-8 گھنٹے)' : 'Full sun (6-8 hours)',
        'temperature': '15-20°C (59-68°F)',
        'fertilizer': isUrdu ? 'کم نائٹروجن, زیادہ فاسفورس کھاد' : 'Low nitrogen, high phosphorus fertilizer',
        'diseaseName': isUrdu ? 'دیرینہ جھلساؤ, ابتدائی جھلساؤ' : 'Late Blight, Early Blight',
        'symptoms': isUrdu ? 'پتوں پر بھورے دھبے, سفید جھلی' : 'Brown spots on leaves, white mold',
        'treatment': isUrdu ? 'متاثرہ پودے ہٹا دیں, فنگسائیڈ لگائیں' : 'Remove infected plants, apply fungicide',
        'prevention': isUrdu ? 'مصدقہ بیج استعمال کریں, فصل کی گردش' : 'Use certified seeds, crop rotation',
      };
    }

    // ==================== MONEY PLANT ====================
    else if (name.contains('money')) {
      return {
        'water': isUrdu ? 'ہر 5-7 دن' : 'Every 5-7 days',
        'waterDetail': isUrdu ? 'اوپر کی مٹی خشک ہونے پر پانی' : 'Water when top soil feels dry',
        'light': isUrdu ? 'روشن بالواسطہ روشنی' : 'Bright indirect light',
        'temperature': '18-30°C (64-86°F)',
        'fertilizer': isUrdu ? 'ماہانہ متوازن مائع کھاد' : 'Balanced liquid fertilizer monthly',
        'diseaseName': isUrdu ? 'پتوں کے دھبے, جڑوں کی سڑاند' : 'Leaf Spot, Root Rot',
        'symptoms': isUrdu ? 'پیلے پتے, بھورے دھبے' : 'Yellow leaves, brown spots',
        'treatment': isUrdu ? 'پانی کم کریں, متاثرہ پتے ہٹائیں' : 'Reduce watering, remove affected leaves',
        'prevention': isUrdu ? 'اچھی نکاسی والی مٹی, زیادہ پانی سے بچیں' : 'Well-draining soil, avoid overwatering',
      };
    }

    // ==================== TULSI (Holy Basil) ====================
    else if (name.contains('tulsi')) {
      return {
        'water': isUrdu ? '2-3 بار/ہفتہ' : '2-3x/week',
        'waterDetail': isUrdu ? 'مٹی نم رکھیں, زیادہ گیلی نہ کریں' : 'Keep soil moist, not soggy',
        'light': isUrdu ? 'پوری دھوپ (6-8 گھنٹے)' : 'Full sun (6-8 hours)',
        'temperature': '21-30°C (70-86°F)',
        'fertilizer': isUrdu ? 'ہر 4-6 ہفتے بعد نامیاتی کھاد' : 'Organic fertilizer every 4-6 weeks',
        'diseaseName': isUrdu ? 'پتوں کے دھبے, مرجھا جانا' : 'Leaf Spot, Wilting',
        'symptoms': isUrdu ? 'پتوں پر بھورے دھبے, پتے گرنا' : 'Brown spots on leaves, leaf drop',
        'treatment': isUrdu ? 'فنگسائیڈ لگائیں, ہوا کی گردش بہتر کریں' : 'Apply fungicide, improve air circulation',
        'prevention': isUrdu ? 'بیس پر پانی, پتوں کو خشک رکھیں' : 'Water at base, keep leaves dry',
      };
    }

    // ==================== JASMINE ====================
    else if (name.contains('jasmine')) {
      return {
        'water': isUrdu ? 'ہفتہ وار' : 'Weekly',
        'waterDetail': isUrdu ? 'مستقل نم مٹی' : 'Consistently moist soil',
        'light': isUrdu ? 'پوری دھوپ سے جزوی سایہ' : 'Full sun to partial shade',
        'temperature': '20-35°C (68-95°F)',
        'fertilizer': isUrdu ? 'پھولوں کے لیے زیادہ فاسفورس کھاد' : 'High phosphorus fertilizer for blooms',
        'diseaseName': isUrdu ? 'پتوں کی جھلساؤ, زنگ' : 'Leaf Blight, Rust',
        'symptoms': isUrdu ? 'پتوں پر بھورے دھبے, نارنجی دھبے' : 'Brown spots on leaves, orange spots',
        'treatment': isUrdu ? 'متاثرہ پتے ہٹائیں, فنگسائیڈ لگائیں' : 'Remove affected leaves, apply fungicide',
        'prevention': isUrdu ? 'اچھی ہوا کی گردش, پتوں کو خشک رکھیں' : 'Good air circulation, keep leaves dry',
      };
    }

    // ==================== MINT ====================
    else if (name.contains('mint')) {
      return {
        'water': isUrdu ? '2-3 بار/ہفتہ' : '2-3x/week',
        'waterDetail': isUrdu ? 'مٹی نم رکھیں' : 'Keep soil moist',
        'light': isUrdu ? 'جزوی دھوپ سے پوری دھوپ' : 'Partial to full sun',
        'temperature': '15-25°C (59-77°F)',
        'fertilizer': isUrdu ? 'ہر 2 ہفتے بعد ہلکی کھاد' : 'Light fertilizer every 2 weeks',
        'diseaseName': isUrdu ? 'پودینے کا زنگ, پاؤڈری پھپھوندی' : 'Mint Rust, Powdery Mildew',
        'symptoms': isUrdu ? 'پتوں پر نارنجی دھبے, سفید جھلی' : 'Orange spots on leaves, white coating',
        'treatment': isUrdu ? 'متاثرہ پتے تراشیں, فنگسائیڈ لگائیں' : 'Trim affected leaves, apply fungicide',
        'prevention': isUrdu ? 'بیس پر پانی, پتوں کو خشک رکھیں' : 'Water at base, keep leaves dry',
      };
    }

    // ==================== APPLE ====================
    else if (name.contains('apple')) {
      return {
        'water': isUrdu ? 'ہفتے میں ایک بار گہرا پانی' : 'Deep water once a week',
        'waterDetail': isUrdu ? 'مستقل نم مٹی, زیادہ پانی سے بچیں' : 'Consistently moist, avoid overwatering',
        'light': isUrdu ? 'پوری دھوپ (8+ گھنٹے)' : 'Full sun (8+ hours)',
        'temperature': '15-25°C (59-77°F)',
        'fertilizer': isUrdu ? 'بہار میں متوازن کھاد 10-10-10' : 'Balanced fertilizer 10-10-10 in spring',
        'diseaseName': isUrdu ? 'ایپل اسکاب, سیڈر ایپل رسٹ' : 'Apple Scab, Cedar Apple Rust',
        'symptoms': isUrdu ? 'پتوں پر زیتون کے دھبے, نارنجی دھبے' : 'Olive-green spots on leaves, orange spots',
        'treatment': isUrdu ? 'فنگسائیڈ لگائیں, متاثرہ پتے ہٹائیں' : 'Apply fungicide, remove affected leaves',
        'prevention': isUrdu ? 'مزاحم اقسام لگائیں, باغ صاف رکھیں' : 'Plant resistant varieties, keep orchard clean',
      };
    }

    // ==================== DEFAULT ====================
    return {
      'water': isUrdu ? 'ہفتہ وار' : 'Weekly',
      'waterDetail': isUrdu ? 'معمولی پانی دینا, مٹی نم رکھیں' : 'Regular watering, keep soil moist',
      'light': isUrdu ? 'روشن بالواسطہ روشنی' : 'Bright indirect light',
      'temperature': '18-25°C (64-77°F)',
      'fertilizer': isUrdu ? 'ماہانہ متوازن کھاد' : 'Balanced fertilizer monthly',
      'diseaseName': isUrdu ? 'عام پتوں کے دھبے' : 'Common leaf spot',
      'symptoms': isUrdu ? 'پتوں پر بھورے یا زرد دھبے' : 'Brown or yellow spots on leaves',
      'treatment': isUrdu ? 'متاثرہ پتے ہٹائیں, فنگسائیڈ لگائیں' : 'Remove affected leaves, apply fungicide',
      'prevention': isUrdu ? 'ہوا کی اچھی گردش, مناسب پانی' : 'Good air circulation, proper watering',
    };
  }
}