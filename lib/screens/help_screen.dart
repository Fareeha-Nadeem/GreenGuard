import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import 'ai_chatbot_screen.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final List<Map<String, String>> _tutorials = [
    {'title': '📝 How to Edit Profile', 'url': 'https://www.youtube.com/watch?v=gu17YO6iQnU'},
    {'title': '📸 How to Scan a Plant', 'url': 'https://www.youtube.com/watch?v=dhIlKisQDtU'},
    {'title': '🩺 How to Use Disease Detector', 'url': 'https://www.youtube.com/watch?v=jZ2ch5h0BhU'},
    {'title': '📅 How to Use Care Calendar', 'url': 'https://www.youtube.com/watch?v=HeO2bmY-8_Y'},
    {'title': '📊 How to Use Plant Insights', 'url': 'https://www.youtube.com/watch?v=KiW_7rpzcWw'},
    {'title': '💧 How to Use Water Tracker', 'url': 'https://www.youtube.com/watch?v=TRPW1mnwAGc'},
  ];

  List<Map<String, String>> _getTutorials(bool isUrdu) {
    if (isUrdu) {
      return [
        {'title': '📝 پروفائل میں ترمیم کیسے کریں', 'url': 'https://www.youtube.com/watch?v=gu17YO6iQnU'},
        {'title': '📸 پودے کو کیسے اسکین کریں', 'url': 'https://www.youtube.com/watch?v=dhIlKisQDtU'},
        {'title': '🩺 ڈیزیز ڈیٹیکٹر کیسے استعمال کریں', 'url': 'https://www.youtube.com/watch?v=jZ2ch5h0BhU'},
        {'title': '📅 کیئر کیلنڈر کیسے استعمال کریں', 'url': 'https://www.youtube.com/watch?v=HeO2bmY-8_Y'},
        {'title': '📊 پلانٹ انسائٹس کیسے استعمال کریں', 'url': 'https://www.youtube.com/watch?v=KiW_7rpzcWw'},
        {'title': '💧 واٹر ٹریکر کیسے استعمال کریں', 'url': 'https://www.youtube.com/watch?v=TRPW1mnwAGc'},
      ];
    }
    return _tutorials;
  }

  void _playVideo(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Could not launch URL: $url');
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  void _startLiveChat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AiChatbotScreen()),
    );
  }

  void _showTutorialDialog() {
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';
    final tutorials = _getTutorials(isUrdu);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.video_library_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isUrdu ? 'ویڈیو سبق' : 'Video Tutorials',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            isUrdu ? 'گرین گارڈ استعمال کرنے کا طریقہ سیکھیں' : 'Watch and learn how to use GreenGuard',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: tutorials.length,
                    itemBuilder: (context, index) => _buildVideoListItem(tutorials[index], index),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoListItem(Map<String, String> video, int index) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';

    final List<Color> colors = [
      Colors.blue, Colors.green, Colors.orange, Colors.purple, Colors.teal, Colors.pink
    ];
    final Color itemColor = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [itemColor.withOpacity(0.1), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: itemColor.withOpacity(0.3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [itemColor, itemColor.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: itemColor.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(Icons.play_arrow, color: Colors.white, size: 28),
        ),
        title: Text(
          video['title']!,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          isUrdu ? 'سبق دیکھنے کے لیے تھپتھپائیں' : 'Tap to watch tutorial',
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: itemColor,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: itemColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.play_circle_filled, color: itemColor, size: 28),
        ),
        onTap: () {
          Navigator.pop(context);
          _playVideo(video['url']!);
        },
      ),
    );
  }

  void _showUserGuide() {
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.menu_book_rounded, size: 50, color: Colors.white),
                    const SizedBox(height: 10),
                    Text(
                      isUrdu ? 'گرین گارڈ یوزر گائیڈ' : 'GreenGuard User Guide',
                      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      isUrdu ? 'گرین گارڈ ایپ کے لیے مکمل دستورالعمل' : 'Complete Manual for GreenGuard App',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGuideSection(
                        icon: Icons.play_circle_filled,
                        title: isUrdu ? 'شروع کرنا' : 'Getting Started',
                        color: Colors.green,
                        items: isUrdu ? [
                          '1. پلے اسٹور/ایپ اسٹور سے گرین گارڈ ڈاؤن لوڈ کریں',
                          '2. ای میل یا گوگل سائن ان کا استعمال کرتے ہوئے اکاؤنٹ بنائیں',
                          '3. آن بورڈنگ ٹیوٹوریل مکمل کریں',
                          '4. کیمرہ اور اسٹوریج کی اجازتیں دیں',
                        ] : [
                          '1. Download GreenGuard from Play Store/App Store',
                          '2. Create an account using Email or Google Sign-in',
                          '3. Complete the onboarding tutorial',
                          '4. Grant camera and storage permissions',
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildGuideSection(
                        icon: Icons.camera_alt,
                        title: isUrdu ? 'پلانٹ اسکیننگ اور\nبیماری کا پتہ لگانا' : 'Plant Scanning &\nDisease Detection',
                        color: Colors.blue,
                        items: isUrdu ? [
                          '1. "پلانٹ اسکین کریں" بٹن پر تھپتھپائیں یا اسکین ٹیب پر جائیں',
                          '2. اپنے پودے کے پتے کی واضح تصویر لیں',
                          '3. اے آئی سیکنڈوں میں تجزیہ کرے گا اور نتائج دکھائے گا',
                          '4. تشخیص دیکھیں: پودے کا نام، حالت، اعتماد کا اسکور',
                          '5. دیکھ بھال کی تجاویز حاصل کریں (پانی، کھاد، تجاویز)',
                          '6. تشخیص کو اپنے مجموعہ میں محفوظ کریں',
                        ] : [
                          '1. Tap on "Scan Plant" button or go to Scan tab',
                          '2. Take a clear photo of your plant leaf',
                          '3. AI will analyze and show results within seconds',
                          '4. View diagnosis: Plant name, condition, confidence score',
                          '5. Get care suggestions (watering, fertilizer, tips)',
                          '6. Save diagnosis to your collection',
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildGuideSection(
                        icon: Icons.calendar_today,
                        title: isUrdu ? 'کیئر کیلنڈر\nاور یاد دہانیاں' : 'Care Calendar\n& Reminders',
                        color: Colors.orange,
                        items: isUrdu ? [
                          '1. ہوم اسکرین سے کیئر کیلنڈر پر جائیں',
                          '2. نیا کام شامل کرنے کے لیے + بٹن تھپتھپائیں',
                          '3. کام کی قسم منتخب کریں: پانی دینا، کھاد ڈالنا، کٹائی وغیرہ',
                          '4. تاریخ، وقت اور یاد دہانی کی ترجیح مقرر کریں',
                          '5. کام کیلنڈر پر رنگین کوڈنگ کے ساتھ ظاہر ہوں گے',
                          '6. آنے والے کاموں کے لیے اطلاعات حاصل کریں',
                        ] : [
                          '1. Go to Care Calendar from Home screen',
                          '2. Tap + button to add a new task',
                          '3. Select task type: Watering, Fertilizing, Pruning, etc.',
                          '4. Set date, time, and reminder preference',
                          '5. Tasks will appear on calendar with color coding',
                          '6. Get notifications for upcoming tasks',
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildGuideSection(
                        icon: Icons.water_drop,
                        title: isUrdu ? 'واٹر ٹریکر' : 'Water Tracker',
                        color: Colors.blue,
                        items: isUrdu ? [
                          '1. ہوم اسکرین سے واٹر ٹریکر تک رسائی حاصل کریں',
                          '2. 10+ پودوں میں سے کوئی بھی پودا منتخب کریں',
                          '3. آخری پانی دینے کی تاریخ سیٹ کرنے کے لیے کیلنڈر آئیکن تھپتھپائیں',
                          '4. اگلی 5 پانی دینے کی تاریخیں خودکار ظاہر ہوں گی',
                          '5. کسی بھی تاریخ پر "یاد دہانی سیٹ کریں" تھپتھپائیں',
                          '6. ای میل + اطلاعات حاصل کریں',
                        ] : [
                          '1. Access Water Tracker from Home screen',
                          '2. Select any plant from 10+ plants',
                          '3. Tap calendar icon to set last watered date',
                          '4. Next 5 watering dates will appear automatically',
                          '5. Tap "Set Reminder" on any date',
                          '6. Get email + notification reminders',
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildGuideSection(
                        icon: Icons.storage,
                        title: isUrdu ? 'ڈیٹا بیس مینجمنٹ\nاور میرا باغ' : 'Database \n& My Garden',
                        color: Colors.teal,
                        items: isUrdu ? [
                          '1. سائڈبار سے ڈیٹا بیس مینجمنٹ تک رسائی حاصل کریں',
                          '2. جائزہ ٹیب: اپنے پودوں کے اعدادوشمار دیکھیں',
                          '3. تشخیصات ٹیب: تمام اسکین کیے گئے پودوں کی تاریخ دیکھیں',
                          '4. محفوظ پودے ٹیب: آپ نے جو پودے محفوظ کیے',
                          '5. یاد دہانیاں ٹیب: مکمل یاد دہانیوں کی تاریخ',
                          '6. اپنے پودوں کے مکمل سفر کو ٹریک کریں',
                        ] : [
                          '1. Access Database Management from Sidebar',
                          '2. Overview Tab: View your plant statistics',
                          '3. Diagnoses Tab: See all scanned plants history',
                          '4. Saved Plants Tab: Plants you saved',
                          '5. Reminders Tab: Complete reminder history',
                          '6. Track your complete plant journey',
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildGuideSection(
                        icon: Icons.settings,
                        title: isUrdu ? 'ترتیبات\nاور تخصیص' : 'Settings\n& Customization',
                        color: Colors.grey,
                        items: isUrdu ? [
                          '1. ڈارک/لائٹ تھیم: ترتیبات میں ٹوگل کریں',
                          '2. زبان: انگریزی یا اردو منتخب کریں',
                          '3. پروفائل: نام اور پروفائل تصویر میں ترمیم کریں',
                          '4. ترتیبات کو ڈیفالٹ پر دوبارہ سیٹ کریں',
                        ] : [
                          '1. Dark/Light Theme: Toggle in Settings',
                          '2. Language: Select English or Urdu',
                          '3. Profile: Edit name and profile picture',
                          '4. Reset Settings to default',
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildGuideSection(
                        icon: Icons.security,
                        title: isUrdu ? 'ڈیٹا سیکیورٹی\nاور بلاک چین' : 'Data Security\n& Blockchain',
                        color: Colors.teal,
                        items: isUrdu ? [
                          '1. تمام پودوں کے ریکارڈ Firebase میں محفوظ طریقے سے ذخیرہ ہیں',
                          '2. ہر تشخیص بلاک چین پر ریکارڈ کی جاتی ہے',
                          '3. آپ کا ڈیٹا انکرپٹ اور پرائیویٹ ہے',
                          '4. آپ کسی بھی وقت اپنا ڈیٹا ایکسپورٹ کر سکتے ہیں',
                          '5. اکاؤنٹ حذف کرنے سے تمام ذاتی ڈیٹا ختم ہو جاتا ہے',
                        ] : [
                          '1. All plant records are stored securely in Firebase',
                          '2. Each diagnosis is recorded on blockchain',
                          '3. Your data is encrypted and private',
                          '4. You can export your data anytime',
                          '5. Account deletion removes all personal data',
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [Colors.amber.shade50, Colors.orange.shade50]),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.tips_and_updates, color: Colors.orange.shade700),
                                const SizedBox(width: 10),
                                Text(
                                  isUrdu ? 'پرو ٹپس' : 'Pro Tips',
                                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange.shade800),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              isUrdu
                                  ? '• بہترین نتائج کے لیے قدرتی دن کی روشنی میں تصاویر لیں\n'
                                  '• اسکین کرتے وقت کیمرہ مستحکم رکھیں\n'
                                  '• تصاویر لینے سے پہلے کیمرہ لینس صاف کریں\n'
                                  '• مستقل پودوں کی دیکھ بھال کے لیے یاد دہانیاں مقرر کریں\n'
                                  '• اپنے پودے کی صحت ہفتہ وار چیک کریں\n'
                                  '• حوالہ کے لیے صحت مند پودے محفوظ کریں'
                                  : '• Take photos in natural daylight for best results\n'
                                  '• Keep camera steady when scanning\n'
                                  '• Clean camera lens before taking photos\n'
                                  '• Set reminders for consistent plant care\n'
                                  '• Check your plant\'s health weekly\n'
                                  '• Save healthy plants for reference',
                              style: GoogleFonts.poppins(fontSize: 13, color: Colors.brown.shade700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          'GreenGuard v1.0\n© 2025 All Rights Reserved',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        label: Text(isUrdu ? 'بند کریں' : 'Close'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _startLiveChat(),
                        icon: const Icon(Icons.chat, color: Colors.white),
                        label: Text(
                          isUrdu ? 'لائیو چیٹ' : 'Live Chat',
                          style: const TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0C5F2C),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuideSection({required IconData icon, required String title, required Color color, required List<String> items}) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
          Divider(color: color.withOpacity(0.2), height: 0),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, size: 16, color: color),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item, style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black87))),
                  ],
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String t(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'helpSupport': return 'Help & Support';
        case 'howCanWeHelp': return 'How can we help you today?';
        case 'findAnswers': return 'Find answers to common questions or contact our support team';
        case 'quickHelp': return 'Quick Help';
        case 'tutorials': return 'Tutorials';
        case 'watchVideos': return 'Watch how-to videos';
        case 'userGuide': return 'User Guide';
        case 'completeGuide': return 'Complete manual & guide';
        case 'faqs': return 'Frequently Asked Questions';
        case 'stillNeedHelp': return 'Still need help?';
        case 'supportTeam': return 'Our support team is available 24/7 to assist you.';
        case 'liveChat': return 'Live Chat';
        case 'q1': return 'How do I scan a plant?';
        case 'a1': return 'Go to Scan tab, take a clear photo of your plant\'s leaf. Our AI will identify it instantly.';
        case 'q2': return 'How to save plants?';
        case 'a2': return 'After scanning, tap "Save to Collection" button. Your plant will appear in Saved Plants.';
        case 'q3': return 'How to set reminders?';
        case 'a3': return 'Go to Care Calendar, tap + button, fill details and save. You will get notifications.';
        case 'q4': return 'How to track watering?';
        case 'a4': return 'Use Water Tracker from home screen. Add plants and mark when you water them.';
        case 'q5': return 'How to change language?';
        case 'a5': return 'Go to Settings → Language → Select English or Urdu.';
        case 'q6': return 'Is my data secure?';
        case 'a6': return 'Yes, all data is encrypted and stored securely in Firebase.';
        case 'q7': return 'How to contact support?';
        case 'a7': return 'Use Live Chat button below.';
        case 'q8': return 'Can I use offline?';
        case 'a8': return 'Basic features work offline. Plant scanning needs internet.';
        default: return key;
      }
    } else {
      switch (key) {
        case 'helpSupport': return 'مدد اور معاونت';
        case 'howCanWeHelp': return 'آج ہم آپ کی کس طرح مدد کر سکتے ہیں؟';
        case 'findAnswers': return 'عام سوالات کے جوابات حاصل کریں یا ہماری سپورٹ ٹیم سے رابطہ کریں';
        case 'quickHelp': return 'فوری مدد';
        case 'tutorials': return 'سبق';
        case 'watchVideos': return 'ویڈیوز دیکھیں';
        case 'userGuide': return 'صارف گائیڈ';
        case 'completeGuide': return 'مکمل گائیڈ اور دستورالعمل';
        case 'faqs': return 'اکثر پوچھے گئے سوالات';
        case 'stillNeedHelp': return 'اب بھی مدد چاہیے؟';
        case 'supportTeam': return 'ہماری سپورٹ ٹیم 24/7 آپ کی مدد کے لیے موجود ہے';
        case 'liveChat': return 'لائیو چیٹ';
        case 'q1': return 'پودے کو کیسے اسکین کروں؟';
        case 'a1': return 'اسکین ٹیب پر جائیں، اپنے پودے کے پتے کی واضح تصویر لیں۔ ہمارا AI فوری شناخت کرے گا۔';
        case 'q2': return 'پودے کیسے محفوظ کروں؟';
        case 'a2': return 'اسکین کرنے کے بعد، "مجموعہ میں محفوظ کریں" بٹن دبائیں۔ آپ کا پودا محفوظ پودوں میں ظاہر ہوگا۔';
        case 'q3': return 'یاد دہانیاں کیسے مقرر کروں؟';
        case 'a3': return 'کیئر کیلنڈر پر جائیں، + بٹن دبائیں، تفصیلات بھریں اور محفوظ کریں۔ آپ کو اطلاعات ملیں گی۔';
        case 'q4': return 'پانی دینے کو کیسے ٹریک کروں؟';
        case 'a4': return 'ہوم اسکرین سے واٹر ٹریکر استعمال کریں۔ پودے شامل کریں اور جب پانی دیں تو نشان زد کریں۔';
        case 'q5': return 'زبان کیسے بدلوں؟';
        case 'a5': return 'ترتیبات → زبان → انگریزی یا اردو منتخب کریں۔';
        case 'q6': return 'کیا میرا ڈیٹا محفوظ ہے؟';
        case 'a6': return 'جی ہاں، تمام ڈیٹا انکرپٹ ہے اور Firebase میں محفوظ طریقے سے ذخیرہ ہے۔';
        case 'q7': return 'سپورٹ سے کیسے رابطہ کروں؟';
        case 'a7': return 'نیچے لائیو چیٹ بٹن استعمال کریں۔';
        case 'q8': return 'کیا میں آف لائن استعمال کر سکتا ہوں؟';
        case 'a8': return 'بنیادی خصوصیات آف لائن کام کرتی ہیں۔ پودے کی اسکیننگ کے لیے انٹرنیٹ درکار ہے۔';
        default: return key;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    final faqs = [
      FAQItem(question: t('q1', isUrdu), answer: t('a1', isUrdu)),
      FAQItem(question: t('q2', isUrdu), answer: t('a2', isUrdu)),
      FAQItem(question: t('q3', isUrdu), answer: t('a3', isUrdu)),
      FAQItem(question: t('q4', isUrdu), answer: t('a4', isUrdu)),
      FAQItem(question: t('q5', isUrdu), answer: t('a5', isUrdu)),
      FAQItem(question: t('q6', isUrdu), answer: t('a6', isUrdu)),
      FAQItem(question: t('q7', isUrdu), answer: t('a7', isUrdu)),
      FAQItem(question: t('q8', isUrdu), answer: t('a8', isUrdu)),
    ];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: Text(t('helpSupport', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: const Color(0xFF0C5F2C),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 15, spreadRadius: 2)],
                ),
                child: Column(
                  children: [
                    Icon(Icons.help_center_rounded, size: 50, color: Colors.white),
                    const SizedBox(height: 15),
                    Text(t('howCanWeHelp', isUrdu), style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white), textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    Text(t('findAnswers', isUrdu), style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70), textAlign: TextAlign.center),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Quick Help Section
              Text(t('quickHelp', isUrdu), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF0C5F2C))),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: _buildHelpCard(
                      icon: Icons.video_library_rounded,
                      title: t('tutorials', isUrdu),
                      subtitle: t('watchVideos', isUrdu),
                      color: Colors.blue,
                      isDark: isDark,
                      onTap: _showTutorialDialog,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildHelpCard(
                      icon: Icons.menu_book_rounded,
                      title: t('userGuide', isUrdu),
                      subtitle: t('completeGuide', isUrdu),
                      color: Colors.green,
                      isDark: isDark,
                      onTap: _showUserGuide,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // FAQs
              Text(t('faqs', isUrdu), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF0C5F2C))),
              const SizedBox(height: 15),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: faqs.length,
                itemBuilder: (context, index) => _buildFAQItem(faqs[index], index, isDark),
              ),

              const SizedBox(height: 25),

              // Live Chat Button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark ? [const Color(0xFF1E3A1E), const Color(0xFF0C5F2C)] : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF0C5F2C).withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.chat_bubble_outline, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(t('stillNeedHelp', isUrdu), style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0C5F2C))),
                    const SizedBox(height: 8),
                    Text(t('supportTeam', isUrdu), style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.grey[400] : Colors.grey[600])),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _startLiveChat,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.chat, color: Color(0xFF0C5F2C), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Text(t('liveChat', isUrdu), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black87), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(subtitle, style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(FAQItem faq, int index, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FFF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF0C5F2C).withAlpha(30),
          child: Text('${index + 1}', style: GoogleFonts.poppins(color: const Color(0xFF0C5F2C), fontWeight: FontWeight.w600)),
        ),
        title: Text(faq.question, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(faq.answer, style: GoogleFonts.poppins(color: isDark ? Colors.grey[300] : Colors.grey[700])),
          ),
        ],
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;
  FAQItem({required this.question, required this.answer});
}