import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/plant_insight/plant_card.dart';
import '../widgets/plant_insight/metric_card.dart';
import '../widgets/plant_insight/insight_item.dart';
import '../widgets/plant_insight/stat_icon.dart';
import '../widgets/plant_insight/chart_selector.dart';
import 'dart:io' show Platform;

class PlantInsightsScreen extends StatefulWidget {
  const PlantInsightsScreen({super.key});

  @override
  State<PlantInsightsScreen> createState() => _PlantInsightsScreenState();
}

class _PlantInsightsScreenState extends State<PlantInsightsScreen> {
  int _selectedTimeFrame = 0;
  int _selectedChart = 0;
  final List<String> _timeFrames = ['Week', 'Month', 'Year'];
  final List<String> _chartTypes = ['Growth', 'Watering', 'Health'];
  Plant? _selectedPlant;
  bool _isDownloading = false;

  final List<Plant> _plants = [
    Plant(name: 'Rose', health: 98, growthRate: '+15%', waterNeeds: 'Moderate (2-3 times/week)', sunlight: 'Full sun (6+ hours)', fertilizer: 'Rose food every 2 weeks', lastWatered: '2 days ago', careTip: 'Prune dead heads to encourage more blooms.', emoji: '🌹', color: Colors.red.shade400),
    Plant(name: 'Lemon', health: 92, growthRate: '+10%', waterNeeds: 'Regular, keep soil moist', sunlight: 'Full sun', fertilizer: 'Citrus fertilizer monthly', lastWatered: '3 days ago', careTip: 'Protect from frost in winter.', emoji: '🍋', color: Colors.green.shade600),
    Plant(name: 'Aloe Vera', health: 100, growthRate: '+8%', waterNeeds: 'Low (every 2-3 weeks)', sunlight: 'Bright indirect light', fertilizer: 'Cactus fertilizer twice a year', lastWatered: '5 days ago', careTip: 'Allow soil to dry completely between watering.', emoji: '🌵', color: Colors.teal.shade400),
    Plant(name: 'Tomato', health: 85, growthRate: '+20%', waterNeeds: 'Frequent (daily in heat)', sunlight: 'Full sun', fertilizer: 'High potassium every week', lastWatered: '1 day ago', careTip: 'Support with stakes or cages.', emoji: '🍅', color: Colors.red.shade700),
    Plant(name: 'Potato', health: 90, growthRate: '+12%', waterNeeds: 'Even moisture', sunlight: 'Full sun', fertilizer: 'Low nitrogen, high phosphorus', lastWatered: '4 days ago', careTip: 'Hill soil around stems as they grow.', emoji: '🥔', color: Colors.brown.shade400),
    Plant(name: 'Money Plant', health: 96, growthRate: '+18%', waterNeeds: 'Low (weekly)', sunlight: 'Low to bright indirect', fertilizer: 'General purpose monthly', lastWatered: '6 days ago', careTip: 'Propagate easily in water.', emoji: '💰', color: Colors.amber.shade600),
    Plant(name: 'Tulsi', health: 99, growthRate: '+14%', waterNeeds: 'Regular, don’t overwater', sunlight: 'Sunny spot', fertilizer: 'Organic compost every 2 months', lastWatered: '2 days ago', careTip: 'Pinch top leaves for bushy growth.', emoji: '🌿', color: Colors.lightGreen.shade600),
    Plant(name: 'Jasmine', health: 88, growthRate: '+11%', waterNeeds: 'Keep soil moist', sunlight: 'Full sun to partial shade', fertilizer: 'Balanced fertilizer monthly', lastWatered: '3 days ago', careTip: 'Train on a trellis for best blooms.', emoji: '🌸', color: Colors.pink.shade400),
    Plant(name: 'Mint', health: 100, growthRate: '+25%', waterNeeds: 'Moist soil, water frequently', sunlight: 'Partial sun', fertilizer: 'Light feeding every 2 weeks', lastWatered: '1 day ago', careTip: 'Grow in a pot to control spreading.', emoji: '🌱', color: Colors.lime.shade600),
    Plant(name: 'Apple', health: 75, growthRate: '+5%', waterNeeds: 'Deep watering weekly', sunlight: 'Full sun', fertilizer: 'Fruit tree fertilizer in spring', lastWatered: '7 days ago', careTip: 'Prune in winter for better fruit.', emoji: '🍎', color: Colors.red.shade300),
  ];

  @override
  void initState() {
    super.initState();
    _selectedPlant = _plants.first;
  }

  String t(BuildContext context, String key) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      switch (key) {
        case 'plantInsights': return 'Plant Insights';
        case 'plantAnalytics': return 'Plant Analytics';
        case 'trackGrowth': return 'Track growth, health, and care patterns';
        case 'avgHealth': return 'Avg. Health';
        case 'activePlants': return 'Active Plants';
        case 'waterUsed': return 'Water Used';
        case 'timeFrame': return 'Time Frame:';
        case 'chartType': return 'Chart Type:';
        case 'week': return 'Week';
        case 'month': return 'Month';
        case 'year': return 'Year';
        case 'growth': return 'Growth';
        case 'watering': return 'Watering';
        case 'health': return 'Health';
        case 'analyticsFor': return 'Analytics for';
        case 'current': return 'Current';
        case 'previous': return 'Previous';
        case 'target': return 'Target';
        case 'keyMetricsFor': return 'Key Metrics for';
        case 'waterNeeds': return 'Water Needs';
        case 'sunlight': return 'Sunlight';
        case 'fertilizer': return 'Fertilizer';
        case 'healthStatus': return 'Health';
        case 'excellent': return 'Excellent';
        case 'needsAttention': return 'Needs attention';
        case 'myPlants': return 'My Plants';
        case 'insightsRecommendations': return 'Insights & Recommendations';
        case 'waterOptimization': return 'Water Optimization';
        case 'lightAdjustment': return 'Light Adjustment';
        case 'careTip': return 'Care Tip';
        case 'reportFor': return 'Plant Care Report for';
        case 'reportShared': return 'Report shared!';
        case 'shareFailed': return 'Share failed:';
        case 'downloadComplete': return 'Download Complete';
        case 'fileSavedIn': return 'File saved in your Downloads folder:';
        case 'youCanFindItIn': return '📁 You can find it in:';
        case 'internalStorageDownload': return 'Internal Storage > Download';
        case 'ok': return 'OK';
        case 'saved': return '✅ Saved:';
        case 'downloadFailed': return 'Download failed:';
        default: return key;
      }
    } else {
      switch (key) {
        case 'plantInsights': return 'پودوں کی بصیرت';
        case 'plantAnalytics': return 'پودوں کا تجزیہ';
        case 'trackGrowth': return 'پودوں کی نشوونما، صحت اور دیکھ بھال کے نمونوں کو ٹریک کریں';
        case 'avgHealth': return 'اوسط صحت';
        case 'activePlants': return 'فعال پودے';
        case 'waterUsed': return 'پانی استعمال شدہ';
        case 'timeFrame': return 'وقت کا دورانیہ:';
        case 'chartType': return 'چارٹ کی قسم:';
        case 'week': return 'ہفتہ';
        case 'month': return 'مہینہ';
        case 'year': return 'سال';
        case 'growth': return 'نشوونما';
        case 'watering': return 'پانی دینا';
        case 'health': return 'صحت';
        case 'analyticsFor': return 'کا تجزیہ';
        case 'current': return 'موجودہ';
        case 'previous': return 'پچھلا';
        case 'target': return 'ہدف';
        case 'keyMetricsFor': return 'کے اہم میٹرکس';
        case 'waterNeeds': return 'پانی کی ضرورت';
        case 'sunlight': return 'سورج کی روشنی';
        case 'fertilizer': return 'کھاد';
        case 'healthStatus': return 'صحت';
        case 'excellent': return 'بہترین';
        case 'needsAttention': return 'توجہ کی ضرورت';
        case 'myPlants': return 'میرے پودے';
        case 'insightsRecommendations': return 'بصیرت اور سفارشات';
        case 'waterOptimization': return 'پانی کی اصلاح';
        case 'lightAdjustment': return 'روشنی کی ایڈجسٹمنٹ';
        case 'careTip': return 'دیکھ بھال کی تجویز';
        case 'reportFor': return 'پلانٹ کیئر رپورٹ برائے';
        case 'reportShared': return 'رپورٹ شیئر ہوگئی!';
        case 'shareFailed': return 'شیئر ناکام:';
        case 'downloadComplete': return 'ڈاؤن لوڈ مکمل';
        case 'fileSavedIn': return 'فائل آپ کے ڈاؤن لوڈ فولڈر میں محفوظ ہے:';
        case 'youCanFindItIn': return '📁 آپ اسے یہاں تلاش کر سکتے ہیں:';
        case 'internalStorageDownload': return 'اندرونی اسٹوریج > ڈاؤن لوڈ';
        case 'ok': return 'ٹھیک ہے';
        case 'saved': return '✅ محفوظ:';
        case 'downloadFailed': return 'ڈاؤن لوڈ ناکام:';
        default: return key;
      }
    }
  }

  String _getHealthStatusText(int health, BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    if (health > 85) return isUrdu ? 'بہترین' : 'Excellent';
    return isUrdu ? 'توجہ کی ضرورت' : 'Needs attention';
  }


  Future<String> _generatePlantReport(Plant plant) async {
    return '''
=============================================================
                   PLANT CARE REPORT                  
=============================================================

Plant Name     : ${plant.name}
Health         : ${plant.health}% ${_getHealthEmojiEnglish(plant.health)}
Growth Rate    : ${plant.growthRate}
Water Needs    : ${plant.waterNeeds}
Sunlight       : ${plant.sunlight}
Fertilizer     : ${plant.fertilizer}
Last Watered   : ${plant.lastWatered}
Care Tip       : ${plant.careTip}

=============================================================
Generated by GreenGuard - Plant Care Assistant
${DateTime.now().toString().split(' ')[0]}
=============================================================
''';
  }

  String _getHealthEmojiEnglish(int health) {
    if (health >= 90) return 'Excellent';
    if (health >= 70) return 'Good';
    if (health >= 50) return 'Average';
    return '🔴 Needs care';
  }

  Future<void> _sharePlantReport(Plant plant, BuildContext context) async {
    try {
      final report = await _generatePlantReport(plant);
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/${plant.name}_care_report.txt';
      final file = File(filePath);
      await file.writeAsString(report);
      await Share.shareXFiles([XFile(filePath)], text: 'Plant Care Report for ${plant.name}');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t(context, 'reportShared')), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${t(context, 'shareFailed')} $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> _downloadPlantReport(Plant plant, BuildContext context) async {
    setState(() => _isDownloading = true);
    try {
      final report = await _generatePlantReport(plant);

      Directory directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getDownloadsDirectory() ?? await getTemporaryDirectory();
        }
      } else {
        directory = await getDownloadsDirectory() ?? await getTemporaryDirectory();
      }

      final fileName = 'GreenGuard_${plant.name}_${DateTime.now().millisecondsSinceEpoch}.txt';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(report);

      final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Saved: ${file.path.split('/').last}'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 10),
              Expanded(child: Text(t(context, 'downloadComplete'), style: GoogleFonts.poppins(fontWeight: FontWeight.bold))),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.folder_open, color: Colors.orange, size: 20),
                        const SizedBox(width: 8),
                        Text(isUrdu ? 'فائل محفوظ ہوگئی' : 'File saved', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      file.path,
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.blue),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      fileName,
                      style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t(context, 'ok'), style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${t(context, 'downloadFailed')} $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isDownloading = false);
    }
  }

  List<FlSpot> _getGrowthSpots(Plant plant) {
    final base = plant.health / 10;
    return [
      FlSpot(0, base * 0.8),
      FlSpot(1, base * 0.9),
      FlSpot(2, base * 0.85),
      FlSpot(3, base * 1.0),
      FlSpot(4, base * 0.95),
      FlSpot(5, base * 1.1),
      FlSpot(6, base * 1.05),
    ];
  }

  List<FlSpot> _getPreviousGrowthSpots(Plant plant) {
    final base = plant.health / 10 - 0.5;
    return [
      FlSpot(0, base * 0.7),
      FlSpot(1, base * 0.8),
      FlSpot(2, base * 0.75),
      FlSpot(3, base * 0.9),
      FlSpot(4, base * 0.85),
      FlSpot(5, base * 1.0),
      FlSpot(6, base * 0.95),
    ];
  }

  List<double> _getWateringData(Plant plant) {
    if (plant.name == 'Rose') return [8, 6, 9, 7, 8, 5, 9];
    if (plant.name == 'Aloe Vera') return [3, 2, 4, 3, 2, 1, 3];
    if (plant.name == 'Tomato') return [10, 12, 11, 13, 12, 10, 11];
    if (plant.name == 'Mint') return [9, 8, 10, 9, 8, 7, 9];
    return [8, 6, 9, 7, 8, 5, 9];
  }

  List<PieChartSectionData> _getHealthPieData(Plant plant) {
    final healthy = plant.health;
    final moderate = 100 - healthy;
    final unhealthy = 0;
    return [
      PieChartSectionData(value: healthy.toDouble(), color: Colors.green, radius: 25, title: '$healthy%', titleStyle: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
      PieChartSectionData(value: moderate.toDouble(), color: Colors.orange, radius: 25, title: '$moderate%', titleStyle: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
      PieChartSectionData(value: unhealthy.toDouble(), color: Colors.red, radius: 25, title: '', titleStyle: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    final plant = _selectedPlant!;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF4F9F4),
      appBar: AppBar(
        title: Text(t(context, 'plantInsights'), style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: const Color(0xFF0C5F2C),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.download, color: Colors.white), onPressed: () => _downloadPlantReport(plant, context)),
          IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: () => _sharePlantReport(plant, context)),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 15)],
                  ),
                  child: Column(
                    children: [
                      Row(children: [
                        const Icon(Icons.insights, size: 40, color: Colors.white),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(t(context, 'plantAnalytics'), style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                            Text(t(context, 'trackGrowth'), style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70)),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 20),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                        StatIcon(value: '95%', label: t(context, 'avgHealth'), icon: Icons.health_and_safety, color: Colors.green),
                        StatIcon(value: _plants.length.toString(), label: t(context, 'activePlants'), icon: Icons.eco, color: Colors.blue),
                        StatIcon(value: '42L', label: t(context, 'waterUsed'), icon: Icons.water_drop, color: Colors.lightBlue),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const SizedBox(height: 20),
                ChipSelector(title: t(context, 'chartType'), items: _chartTypes.map((e) => t(context, e.toLowerCase())).toList(), selectedIndex: _selectedChart, onSelected: (i) => setState(() => _selectedChart = i)),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green),
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 8)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('${t(context, _chartTypes[_selectedChart].toLowerCase())} ${t(context, 'analyticsFor')} ${plant.name}', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF0C5F2C))),
                      ]),
                      const SizedBox(height: 20),
                      SizedBox(height: 250, child: _buildChart(plant, isDark)),
                      const SizedBox(height: 20),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                        _buildChartLegend(t(context, 'current'), Colors.blue, isDark),
                        _buildChartLegend(t(context, 'previous'), Colors.grey, isDark),
                        _buildChartLegend(t(context, 'target'), Colors.green, isDark),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Text('${t(context, 'keyMetricsFor')} ${plant.name}', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF0C5F2C))),
                const SizedBox(height: 15),
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: MetricCard(
                              title: t(context, 'waterNeeds'),
                              value: plant.waterNeeds.split('(')[0].trim(),
                              subtitle: plant.waterNeeds.contains('(') ? plant.waterNeeds.split('(')[1].replaceAll(')', '') : '',
                              icon: Icons.water_drop,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: MetricCard(
                              title: t(context, 'sunlight'),
                              value: plant.sunlight.split(' ')[0],
                              subtitle: plant.sunlight,
                              icon: Icons.light_mode,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: MetricCard(
                              title: t(context, 'fertilizer'),
                              value: plant.fertilizer.split(' ')[0],
                              subtitle: plant.fertilizer,
                              icon: Icons.eco,
                              color: Colors.green,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: MetricCard(
                              title: t(context, 'healthStatus'),
                              value: '${plant.health}%',
                              subtitle: _getHealthStatusText(plant.health, context),
                              icon: Icons.health_and_safety,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                Text(t(context, 'myPlants'), style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF0C5F2C))),
                const SizedBox(height: 15),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.8),
                  itemCount: _plants.length,
                  itemBuilder: (context, index) => PlantCard(
                    name: _plants[index].name,
                    health: _plants[index].health,
                    growthRate: _plants[index].growthRate,
                    onTap: () => setState(() => _selectedPlant = _plants[index]),
                    color: _plants[index].color,
                    emoji: _plants[index].emoji,
                  ),
                ),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FFF9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [Icon(Icons.lightbulb, color: const Color(0xFF0C5F2C)), const SizedBox(width: 4), Text(t(context, 'insightsRecommendations'), style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: const Color(0xFF0C5F2C)))]),
                      const SizedBox(height: 15),
                      InsightItem(icon: Icons.water_drop, title: t(context, 'waterOptimization'), description: plant.waterNeeds, color: Colors.blue, ),
                      const SizedBox(height: 12),
                      InsightItem(icon: Icons.light_mode, title: t(context, 'lightAdjustment'), description: plant.sunlight, color: Colors.amber, ),
                      const SizedBox(height: 12),
                      InsightItem(icon: Icons.eco, title: t(context, 'careTip'), description: plant.careTip, color: Colors.green,),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
          if (_isDownloading)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildChart(Plant plant, bool isDark) {
    switch (_selectedChart) {
      case 0:
        return LineChart(LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minX: 0, maxX: 6, minY: 0, maxY: 12,
          lineBarsData: [
            LineChartBarData(spots: _getGrowthSpots(plant), isCurved: true, color: Colors.blue, barWidth: 3, dotData: const FlDotData(show: false)),
            LineChartBarData(spots: _getPreviousGrowthSpots(plant), isCurved: true, color: Colors.grey, barWidth: 2, dotData: const FlDotData(show: false)),
          ],
        ));
      case 1:
        final wateringData = _getWateringData(plant);
        return BarChart(BarChartData(
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) => Padding(padding: const EdgeInsets.only(top: 8), child: Text(['M','T','W','T','F','S','S'][v.toInt() % 7], style: GoogleFonts.poppins(fontSize: 10, color: isDark ? Colors.grey[400] : Colors.grey[600])))))),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(7, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: wateringData[i].toDouble(), color: Colors.blue, width: 16, borderRadius: BorderRadius.circular(4))])),
          alignment: BarChartAlignment.spaceAround,
          maxY: 15,
        ));
      default:
        return PieChart(PieChartData(
          sectionsSpace: 0,
          centerSpaceRadius: 50,
          sections: _getHealthPieData(plant),
        ));
    }
  }

  Widget _buildChartLegend(String text, Color color, bool isDark) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 6),
      Text(text, style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey[400] : Colors.grey[600]))
    ]);
  }
}

class Plant {
  final String name;
  final int health;
  final String growthRate;
  final String waterNeeds;
  final String sunlight;
  final String fertilizer;
  final String lastWatered;
  final String careTip;
  final String emoji;
  final Color color;

  Plant({
    required this.name,
    required this.health,
    required this.growthRate,
    required this.waterNeeds,
    required this.sunlight,
    required this.fertilizer,
    required this.lastWatered,
    required this.careTip,
    required this.emoji,
    required this.color,
  });
}