import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';

class PlantHealthAnalysisScreen extends StatelessWidget {
  final String plantName;
  final String condition;
  final double confidence;

  const PlantHealthAnalysisScreen({
    super.key,
    required this.plantName,
    required this.condition,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    final isHealthy = condition.toLowerCase().contains('healthy');

    String t(String key) {
      if (!isUrdu) {
        switch (key) {
          case 'aiHealthAnalysis': return 'AI Health Analysis';
          case 'overallHealthScore': return 'Overall Health Score';
          case 'diseaseRisk': return 'Disease Risk';
          case 'nutrientLevel': return 'Nutrient Level';
          case 'waterStress': return 'Water Stress';
          case 'low': return 'Low';
          case 'high': return 'High';
          case 'optimal': return 'Optimal';
          case 'needsAttention': return 'Needs Attention';
          case 'none': return 'None';
          case 'moderate': return 'Moderate';
          case 'excellentCondition': return 'Your plant is in excellent condition!';
          case 'needsImmediateCare': return 'Your plant needs immediate care attention.';
          case 'noMajorDiseases': return 'No major diseases detected';
          case 'immediateActionRequired': return 'Immediate action required';
          case 'allNutrientsBalanced': return 'All nutrients balanced';
          case 'fertilizerRecommended': return 'Fertilizer recommended';
          case 'hydrationPerfect': return 'Hydration level perfect';
          case 'checkSoilMoisture': return 'Check soil moisture';
          case 'recommendation': return 'Recommendation';
          case 'healthyRecommendation': return '✓ Keep maintaining regular care schedule';
          case 'unhealthyRecommendation': return '⚠️ Follow care suggestions immediately to help your plant recover';
          default: return key;
        }
      } else {
        switch (key) {
          case 'aiHealthAnalysis': return 'اے آئی ہیلتھ تجزیہ';
          case 'overallHealthScore': return 'مجموعی صحت سکور';
          case 'diseaseRisk': return 'بیماری کا خطرہ';
          case 'nutrientLevel': return 'غذائیت کی سطح';
          case 'waterStress': return 'پانی کا دباؤ';
          case 'low': return 'کم';
          case 'high': return 'زیادہ';
          case 'optimal': return 'بہترین';
          case 'needsAttention': return 'توجہ کی ضرورت';
          case 'none': return 'کوئی نہیں';
          case 'moderate': return 'معتدل';
          case 'excellentCondition': return 'آپ کا پودا بہترین حالت میں ہے!';
          case 'needsImmediateCare': return 'آپ کے پودے کو فوری دیکھ بھال کی ضرورت ہے۔';
          case 'noMajorDiseases': return 'کوئی بڑی بیماری نہیں پائی گئی';
          case 'immediateActionRequired': return 'فوری کارروائی ضروری ہے';
          case 'allNutrientsBalanced': return 'تمام غذائی اجزاء متوازن ہیں';
          case 'fertilizerRecommended': return 'کھاد ڈالنے کی سفارش ہے';
          case 'hydrationPerfect': return 'پانی کی سطح بہترین ہے';
          case 'checkSoilMoisture': return 'مٹی کی نمی چیک کریں';
          case 'recommendation': return 'سفارش';
          case 'healthyRecommendation': return '✓ باقاعدہ دیکھ بھال کا شیڈول برقرار رکھیں';
          case 'unhealthyRecommendation': return '⚠️ اپنے پودے کو بحال کرنے میں مدد کے لیے فوری طور پر دیکھ بھال کی تجاویز پر عمل کریں';
          default: return key;
        }
      }
    }

    // Calculate dynamic values based on model confidence
    final healthScore = (confidence * 100).toStringAsFixed(1);
    final diseaseRisk = isHealthy ? t('low') : t('high');
    final nutrientLevel = isHealthy ? t('optimal') : t('needsAttention');
    final waterStress = isHealthy ? t('none') : t('moderate');
    final overallStatus = isHealthy ? t('excellentCondition') : t('needsImmediateCare');

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: Text(
          t('aiHealthAnalysis'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Plant Name Header
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [const Color(0xFF0C5F2C), const Color(0xFF4CAF50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  plantName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    condition,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          _buildHealthCard(
            context,
            t('overallHealthScore'),
            '$healthScore%',
            Icons.health_and_safety,
            isHealthy ? Colors.green : Colors.orange,
            overallStatus,
            isDark,
          ),
          _buildHealthCard(
            context,
            t('diseaseRisk'),
            diseaseRisk,
            Icons.bug_report,
            isHealthy ? Colors.green : Colors.red,
            isHealthy ? t('noMajorDiseases') : t('immediateActionRequired'),
            isDark,
          ),
          _buildHealthCard(
            context,
            t('nutrientLevel'),
            nutrientLevel,
            Icons.eco,
            isHealthy ? Colors.blue : Colors.orange,
            isHealthy ? t('allNutrientsBalanced') : t('fertilizerRecommended'),
            isDark,
          ),
          _buildHealthCard(
            context,
            t('waterStress'),
            waterStress,
            Icons.water_drop,
            isHealthy ? Colors.lightBlue : Colors.red,
            isHealthy ? t('hydrationPerfect') : t('checkSoilMoisture'),
            isDark,
          ),

          const SizedBox(height: 20),

          // Recommendation based on condition
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (isHealthy ? Colors.green : Colors.orange).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: (isHealthy ? Colors.green : Colors.orange).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(isHealthy ? Icons.thumb_up : Icons.warning,
                    color: isHealthy ? Colors.green : Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('recommendation'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isHealthy ? Colors.green : Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isHealthy ? t('healthyRecommendation') : t('unhealthyRecommendation'),
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black87,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthCard(
      BuildContext context,
      String title,
      String value,
      IconData icon,
      Color color,
      String subtitle,
      bool isDark,
      ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              fontSize: 13,
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}