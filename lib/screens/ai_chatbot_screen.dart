import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/navigation/bottom_nav_bar.dart';
import 'home_screen.dart';
import '../widgets/scan/scan_page.dart';
import 'profile_screen.dart';

class AiChatbotScreen extends StatefulWidget {
  const AiChatbotScreen({super.key});

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';

    if (isUrdu) {
      _messages.add(ChatMessage(
        text: '🌿 **گرین گارڈ اے آئی اسسٹنٹ میں خوش آمدید!** 🌿\n\n'
            'میں آپ کی پودوں کی دیکھ بھال اور اس ایپ کے بارے میں ہر چیز میں مدد کے لیے حاضر ہوں۔\n\n'
            '**آپ انگریزی میں سوال پوچھ سکتے ہیں:**\n\n'
            '• **How to scan a plant** - پودے کو اسکین کرنے کا طریقہ\n'
            '• **Disease detection** - بیماری کا پتہ لگانا\n'
            '• **Water tracker** - پانی ٹریکر\n'
            '• **Set reminder** - یاد دہانی لگانا\n'
            '• **Edit profile** - پروفائل میں ترمیم\n'
            '• **Plant insights** - پودوں کی بصیرت\n'
            '• **Database management** - ڈیٹا بیس مینجمنٹ\n'
            '• **Logout** - لاگ آؤٹ کرنا\n\n'
            '**کوئی بھی سوال انگریزی میں ٹائپ کریں!**',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } else {
      _messages.add(ChatMessage(
        text: '🌿 **Welcome to GreenGuard AI Assistant!** 🌿\n\n'
            'I\'m here to help you with everything about plant care and this app.\n\n'
            '**You can ask me:**\n\n'
            '• **How to scan a plant**\n'
            '• **Disease detection**\n'
            '• **Water tracker**\n'
            '• **Care calendar & reminders**\n'
            '• **Profile & settings**\n'
            '• **Saved plants**\n'
            '• **Plant insights**\n'
            '• **Database management**\n'
            '• **Troubleshooting**\n\n'
            '**Ask me anything!**',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    }
  }

  String t(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'ai_assistant': return 'AI Assistant';
        case 'type_message': return 'Type your message...';
        default: return key;
      }
    } else {
      switch (key) {
        case 'ai_assistant': return 'اے آئی اسسٹنٹ';
        case 'type_message': return 'انگریزی میں اپنا سوال لکھیں...';
        default: return key;
      }
    }
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text.trim();
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';

    setState(() {
      _messages.add(ChatMessage(text: userMessage, isUser: true, timestamp: DateTime.now()));
      _messageController.clear();
      _isTyping = true;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        _isTyping = false;
        _messages.add(ChatMessage(text: _getAIResponse(userMessage, isUrdu), isUser: false, timestamp: DateTime.now()));
      });
    });
  }

  String _getAIResponse(String message, bool isUrdu) {
    final msg = message.toLowerCase();

    if (!isUrdu) {
      return _getEnglishResponse(msg);
    }

    // ========== URDU RESPONSES ==========

    if (msg.contains('scan plant') || msg.contains('how to scan')) {
      return '**پودے کو اسکین کرنے کا طریقہ**\n\n'
          '**مرحلہ 1: اسکینر تک رسائی**\n'
          'نیچے نیویگیشن بار میں مرکز والے اسکین آئیکن پر تھپتھپائیں\n\n'
          '**مرحلہ 2: تصویر کا ذریعہ منتخب کریں**\n'
          'کیمرہ سے نئی تصویر لیں یا گیلری سے موجودہ تصویر منتخب کریں\n\n'
          '**مرحلہ 3: اچھی تصویر لیں**\n'
          'قدرتی روشنی میں، پتے کو مرکز میں رکھیں، سایہ یا دھندلاہٹ سے بچیں\n\n'
          '**مرحلہ 4: اے آئی تجزیہ**\n'
          '2-3 سیکنڈ انتظار کریں، اے آئی پودے اور بیماری کی شناخت کرتا ہے\n\n'
          '**مرحلہ 5: نتائج دیکھیں**\n'
          'پودے کا نام، صحت کی حالت، اور دیکھ بھال کی تجاویز ملیں گی\n\n'
          '💡 **پرو ٹپ:** بہترین درستگی کے لیے متعدد زاویوں سے تصاویر لیں!';
    }

    if (msg.contains('profile') || msg.contains('edit profile')) {
      return '**پروفائل اور ترتیبات**\n\n'
          '**پروفائل تک رسائی:**\n'
          'نیویگیشن بار میں آخری آئیکن (پروفائل) پر تھپتھپائیں\n\n'
          '**پروفائل تصویر تبدیل کریں:**\n'
          '1. ایوٹار پر کیمرہ آئیکن تھپتھپائیں\n'
          '2. کیمرہ یا گیلری منتخب کریں\n'
          '3. تصویر منتخب کر کے کراپ کریں\n'
          '4. خودکار طور پر کلاؤڈ میں محفوظ\n\n'
          '**نام تبدیل کریں:**\n'
          '1. "پروفائل میں ترمیم کریں" بٹن دبائیں\n'
          '2. اپنا نام تبدیل کریں\n'
          '3. محفوظ کریں دبائیں\n\n'
          '**ترتیبات کی سکرین:**\n'
          'ڈارک/لائٹ موڈ ٹوگل، زبان (انگریزی/اردو)، اطلاعات کی ترجیحات\n\n'
          '💡 **تبدیلیاں تمام ڈیوائسز پر مطابقت پذیر ہوتی ہیں!**';
    }

    if (msg.contains('reminder') || msg.contains('set reminder')) {
      return '**یاد دہانیاں لگانے کا طریقہ**\n\n'
          '**مقام 1: کیئر کیلنڈر سے**\n'
          'سائڈبار مینو → کیئر کیلنڈر → + بٹن\n'
          'عنوان، تاریخ اور وقت منتخب کریں → محفوظ کریں\n\n'
          '**مقام 2: کیئر سفارشات سے**\n'
          'پودے کو اسکین کرنے کے بعد "یاد دہانی مقرر کریں" بٹن دبائیں\n\n'
          '**مقام 3: واٹر ٹریکر سے**\n'
          'مینو سے واٹر ٹریکر کھولیں → "یاد دہانی سیٹ کریں" دبائیں\n\n'
          '🔔 **آگے کیا ہوتا ہے؟**\n'
          'فون پر لوکل نوٹیفکیشن اور ای میل یاد دہانی بھیجی جاتی ہے\n\n'
          '💡 **آپ دنوں یا ہفتوں پہلے کی یاد دہانیاں سیٹ کر سکتے ہیں!**';
    }

    if (msg.contains('water tracker')) {
      return '**واٹر ٹریکر - مکمل گائیڈ**\n\n'
          '**رسائی کا طریقہ:**\n'
          'سائڈبار مینو → واٹر ٹریکر\n\n'
          '**مرحلہ 1: پودا منتخب کریں**\n'
          '10+ پودوں میں سے کسی بھی پودے کے دائرے کو تھپتھپائیں\n\n'
          '**مرحلہ 2: آخری پانی دینے کی تاریخ سیٹ کریں**\n'
          'کیلنڈر آئیکن تھپتھپائیں → تاریخ منتخب کریں\n\n'
          '**مرحلہ 3: پانی دینے کا شیڈول دیکھیں**\n'
          'اگلی 5 تاریخیں اور اگلے پانی تک کا حساب دکھاتا ہے\n\n'
          '**مرحلہ 4: یاد دہانیاں سیٹ کریں**\n'
          '"یاد دہانی سیٹ کریں" دبائیں → وقت منتخب کریں\n\n'
          '💡 **اطلاعات آپ کو بالکل وقت پر پانی دینے کی یاد دلائیں گی!**';
    }

    if (msg.contains('database') || msg.contains('my garden')) {
      return '**ڈیٹا بیس مینجمنٹ (میرا باغ)**\n\n'
          '**رسائی کا طریقہ:**\n'
          'سائڈبار مینو → ڈیٹا بیس مینجمنٹ\n\n'
          '**جائزہ ٹیب:**\n'
          'کل تشخیصات، محفوظ پودوں کی تعداد، یاد دہانیوں کی تاریخ، رکنیت از\n\n'
          '**تشخیصات ٹیب:**\n'
          'آپ کے تمام اسکین کیے گئے پودے، صحت کی حالت، اسکین کی تاریخ\n\n'
          '**محفوظ پودے ٹیب:**\n'
          'وہ پودے جو آپ نے محفوظ کیے، محفوظ کرنے کی تاریخ\n\n'
          '**یاد دہانیاں ٹیب:**\n'
          'زیر التواء اور مکمل شدہ یاد دہانیوں کی تاریخ\n\n'
          '💡 **آپ کے پودوں کے سفر کے بارے میں سب کچھ ایک جگہ!**';
    }

    if (msg.contains('insights') || msg.contains('plant insights')) {
      return '**پلانٹ انسائٹس**\n\n'
          '**رسائی کا طریقہ:**\n'
          'سائڈبار مینو → پلانٹ انسائٹس\n\n'
          '**اعدادوشمار:**\n'
          'اوسط صحت، کل فعال پودے، پانی استعمال کا تخمینہ\n\n'
          '**چارٹس کی اقسام:**\n'
          'نشوونما چارٹ - وقت کے ساتھ پودوں کی نشوونما\n'
          'پانی دینے کا چارٹ - ہفتہ وار پانی دینے کی فریکوئنسی\n'
          'صحت کا چارٹ - مجموعی پودوں کی صحت کی تقسیم\n\n'
          '**ڈاؤن لوڈ فیچر:**\n'
          'ڈاؤن لوڈ آئیکن تھپتھپائیں → TXT فائل کے طور پر مکمل تجزیہ محفوظ کریں\n\n'
          '💡 **مختلف پودوں کو تھپتھپائیں اور میٹرکس دیکھیں!**';
    }

    if (msg.contains('disease') || msg.contains('detection')) {
      return '**بیماری کا پتہ لگانا**\n\n'
          '**یہ کیسے کام کرتا ہے:**\n'
          'اسکین کرنے کے بعد، اے آئی تجزیہ کرتی ہے:\n'
          'پتے کا رنگ اور دھبے، بناوٹ کی غیر معمولیات، کیڑوں کے نقصان کے نشانات\n\n'
          '**کیا پتہ لگا سکتا ہوں:**\n'
          'صحت مند پودے، پتوں کے دھبوں کی بیماریاں، فنگل انفیکشن، غذائی کمی، زیادہ/کم پانی دینا\n\n'
          '**تشخیص کے بعد:**\n'
          'کیئر تجاویز سکرین کھلتی ہے، فوری علاج کا منصوبہ، پانی دینے کے شیڈول میں تبدیلی\n\n'
          '💡 **ابتدائی پتہ لگانے سے آپ کا پودا بچ جاتا ہے!**';
    }

    if (msg.contains('hello') || msg.contains('hi') || msg.contains('salam')) {
      return '**السلام علیکم! گرین گارڈ میں خوش آمدید!**\n\n'
          'میں آپ کا اے آئی پلانٹ کیئر اسسٹنٹ ہوں۔\n\n'
          '**آپ مجھ سے یہ سوال انگریزی میں پوچھ سکتے ہیں:**\n\n'
          'How to scan a plant?\n'
          'Disease detection\n'
          'Water tracker guide\n'
          'How to set reminders?\n'
          'How to update profile?\n'
          'Plant insights\n'
          'Database management\n'
          'How to logout?\n\n'
          '💬 **انگریزی میں اپنا سوال ٹائپ کریں!**';
    }

    if (msg.contains('logout') || msg.contains('sign out')) {
      return '**لاگ آؤٹ کرنے کا طریقہ**\n\n'
          '**طریقہ 1: پروفائل سکرین سے**\n'
          '1. پروفائل ٹیب پر جائیں\n'
          '2. نیچے سکرول کریں\n'
          '3. سرخ "لاگ آؤٹ" بٹن تھپتھپائیں\n'
          '4. ڈائیلاگ میں تصدیق کریں\n\n'
          '**طریقہ 2: سائڈبار مینو سے**\n'
          '1. مینو آئیکن تھپتھپائیں\n'
          '2. نیچے سکرول کریں\n'
          '3. "لاگ آؤٹ" آپشن تھپتھپائیں\n'
          '4. تصدیق کریں\n\n'
          '⚠️ **اہم:** آپ کا ڈیٹا کلاؤڈ میں محفوظ رہتا ہے، دوبارہ لاگ ان کریں تو واپس آجائے گا';
    }

    return '**میرے پاس اس سوال کا جواب نہیں ہے**\n\n'
        '**آپ مجھ سے یہ سوال انگریزی میں پوچھ سکتے ہیں:**\n\n'
        'How to scan a plant?\n'
        'Disease detection\n'
        'Water tracker guide\n'
        'How to set reminders?\n'
        'How to update profile?\n'
        'Plant insights\n'
        'Database management\n'
        'How to logout?\n\n'
        '💬 **براہ کرم انگریزی میں اپنا سوال لکھیں!**';
  }

  String _getEnglishResponse(String msg) {
    if (msg.contains('scan plant') || msg.contains('how to scan')) {
      return '**HOW TO SCAN A PLANT**\n\n'
          '**Step 1: Access Scanner**\n'
          'Bottom navigation bar → Tap Scan icon (center)\n\n'
          '**Step 2: Choose Image Source**\n'
          'Camera - Take a fresh photo OR Gallery - Select existing photo\n\n'
          '**Step 3: Capture Good Photo**\n'
          'Natural light, leaf in center, no shadows or blur\n\n'
          '**Step 4: AI Analysis**\n'
          'Wait 2-3 seconds, AI identifies plant & disease\n\n'
          '**Step 5: View Results**\n'
          'Plant name, health condition, and care tips\n\n'
          '💡 **Pro Tip:** Capture multiple angles for best accuracy!';
    }

    if (msg.contains('profile') || msg.contains('edit profile')) {
      return '**PROFILE & SETTINGS**\n\n'
          '**Access Profile:**\n'
          'Bottom navigation bar → Tap Profile (last icon)\n\n'
          '**Change Profile Picture:**\n'
          '1. Tap camera icon on avatar\n'
          '2. Choose Camera or Gallery\n'
          '3. Select and crop photo\n'
          '4. Auto-saves to cloud\n\n'
          '**Edit Name:**\n'
          '1. Tap "Edit Profile" button\n'
          '2. Change your display name\n'
          '3. Tap Save\n\n'
          '**Settings Screen:**\n'
          'Dark/Light Mode, Language, Notification preferences\n\n'
          '💡 **Changes sync across all devices!**';
    }

    if (msg.contains('reminder') || msg.contains('set reminder')) {
      return '**HOW TO SET REMINDERS**\n\n'
          '**From Care Calendar:**\n'
          'Sidebar → Care Calendar → + button\n'
          'Enter title, date, time → Save\n\n'
          '**From Care Suggestions:**\n'
          'After scanning a plant, tap "Set Reminder" button\n\n'
          '**From Water Tracker:**\n'
          'Open Water Tracker → Tap "Set Reminder"\n\n'
          '🔔 **What happens next?**\n'
          'Local notification + Email reminder\n\n'
          '💡 **Set reminders days or weeks in advance!**';
    }

    if (msg.contains('water tracker')) {
      return '**WATER TRACKER**\n\n'
          '**How to Access:**\n'
          'Sidebar Menu → Water Tracker\n\n'
          '**Step 1: Select a Plant**\n'
          'Tap on any plant circle\n\n'
          '**Step 2: Set Last Watered Date**\n'
          'Tap calendar icon → Select date\n\n'
          '**Step 3: View Schedule**\n'
          'Shows next 5 watering dates\n\n'
          '**Step 4: Set Reminders**\n'
          'Tap "Set Reminder" → Choose time\n\n'
          '💡 **Get notifications exactly when to water!**';
    }

    if (msg.contains('database') || msg.contains('my garden')) {
      return '**DATABASE MANAGEMENT (My Garden)**\n\n'
          '**Access:**\n'
          'Sidebar Menu → Database Management\n\n'
          '**Overview Tab:**\n'
          'Total diagnoses, saved plants, reminders, member since\n\n'
          '**Diagnoses Tab:**\n'
          'All scanned plants, health condition, scan date\n\n'
          '**Saved Plants Tab:**\n'
          'Plants you saved, save date\n\n'
          '**Reminders Tab:**\n'
          'Pending and completed reminders history\n\n'
          '💡 **Everything about your plant journey in one place!**';
    }

    if (msg.contains('insights') || msg.contains('plant insights')) {
      return '**PLANT INSIGHTS**\n\n'
          '**Access:**\n'
          'Sidebar Menu → Plant Insights\n\n'
          '**Statistics:**\n'
          'Average health, total active plants, estimated water usage\n\n'
          '**Charts:**\n'
          'Growth Chart - Plant growth over time\n'
          'Watering Chart - Weekly watering frequency\n'
          'Health Chart - Overall plant health distribution\n\n'
          '**Download Feature:**\n'
          'Tap download icon → Save complete analysis as TXT file\n\n'
          '💡 **Tap different plants to see their metrics!**';
    }

    if (msg.contains('disease') || msg.contains('detection')) {
      return '**DISEASE DETECTION**\n\n'
          '**How it works:**\n'
          'After scanning, AI analyzes:\n'
          'Leaf color and spots, texture abnormalities, pest damage signs\n\n'
          '**What can I detect:**\n'
          'Healthy plants, leaf spot diseases, fungal infections, nutrient deficiency, over/under watering\n\n'
          '**After Diagnosis:**\n'
          'Care suggestions screen opens, immediate treatment plan, adjust watering schedule\n\n'
          '💡 **Early detection saves your plant!**';
    }

    if (msg.contains('hello') || msg.contains('hi') || msg.contains('hey')) {
      return '**Welcome to GreenGuard AI Assistant!**\n\n'
          'I\'m your AI plant care assistant.\n\n'
          '**You can ask me:**\n\n'
          'How to scan a plant?\n'
          'Disease detection\n'
          'Water tracker guide\n'
          'How to set reminders?\n'
          'How to update profile?\n'
          'Plant insights\n'
          'Database management\n'
          'How to logout?\n\n'
          '💬 **Just type your question!**';
    }

    if (msg.contains('logout') || msg.contains('sign out')) {
      return '**HOW TO LOGOUT**\n\n'
          '**Method 1: From Profile Screen**\n'
          '1. Go to Profile tab\n'
          '2. Scroll down\n'
          '3. Tap red "Logout" button\n'
          '4. Confirm in dialog\n\n'
          '**Method 2: From Sidebar Menu**\n'
          '1. Tap menu icon\n'
          '2. Scroll down\n'
          '3. Tap "Logout" option\n'
          '4. Confirm\n\n'
          '⚠️ **Note:** Your data stays in cloud, will return when you login again';
    }

    return '**I don\'t have an answer for that**\n\n'
        '**You can ask me:**\n\n'
        'How to scan a plant?\n'
        'Disease detection\n'
        'Water tracker guide\n'
        'How to set reminders?\n'
        'How to update profile?\n'
        'Plant insights\n'
        'Database management\n'
        'How to logout?\n\n'
        '💬 **Please rephrase your question!**';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F9F5),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              t('ai_assistant', isUrdu),
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 20),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              reverse: true,
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator(isDark);
                }
                final message = _messages.reversed.toList()[index];
                return _buildMessageBubble(message, isDark);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              border: Border(
                top: BorderSide(color: isDark ? Colors.grey[800]! : Colors.grey[200]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      hintText: t('type_message', isUrdu),
                      hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.grey[500] : Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send, color: Colors.white, size: 22),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ScanPage()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isDark) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
        decoration: BoxDecoration(
          gradient: message.isUser
              ? const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)])
              : null,
          color: message.isUser
              ? null
              : (isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE8F5E9)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          message.text,
          style: GoogleFonts.poppins(
            color: message.isUser ? Colors.white : (isDark ? Colors.white : Colors.black87),
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator(bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTypingDot(0, isDark),
            const SizedBox(width: 4),
            _buildTypingDot(1, isDark),
            const SizedBox(width: 4),
            _buildTypingDot(2, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingDot(int delay, bool isDark) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 400 * (delay + 1)),
      curve: Curves.easeInOut,
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[400] : Colors.grey[600],
        shape: BoxShape.circle,
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  ChatMessage({required this.text, required this.isUser, required this.timestamp});
}