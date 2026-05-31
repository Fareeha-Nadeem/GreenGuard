import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import 'privacy_details_page.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'privacy_policy': return 'Privacy Policy';
        case 'last_updated': return 'Last Updated';
        case 'green_guard_privacy': return 'GreenGuard Privacy Policy';
        case 'privacy_intro': return 'Your privacy is important to us. This Privacy Policy explains how GreenGuard collects, uses, and protects your information.';
        case 'info_collect': return '1. Information We Collect';
        case 'info_collect_content': return 'a. Plant Data:\n• Plant images for identification\n• Plant health information\n• Care schedules and history\n\nb. Device Information:\n• Device type and model\n• Operating system version\n• App usage statistics\n\nc. Personal Information (Optional):\n• Email address (for account creation)\n• Username\n• Location data (for plant zone recommendations)';
        case 'how_we_use': return '2. How We Use Your Information';
        case 'how_we_use_content': return '• Improve AI models for better plant identification\n• Provide personalized care recommendations\n• Send plant care reminders\n• Enhance app features and user experience\n• Conduct research on plant health patterns\n• Communicate app updates and news';
        case 'data_security': return '3. Data Security';
        case 'data_security_content': return 'We implement industry-standard security measures:\n\n• End-to-end encryption for plant images\n• Secure data storage on AWS servers\n• Regular security audits\n• Access controls and authentication\n• Data anonymization for research purposes';
        case 'third_party': return '4. Third-Party Services';
        case 'third_party_content': return 'We use trusted third-party services:\n\n• Google Firebase (analytics and authentication)\n• AWS Cloud Services (data storage)\n• TensorFlow (AI/ML processing)\n• Sentry (error monitoring)\n\nAll third parties comply with data protection regulations.';
        case 'your_rights': return '5. Your Rights';
        case 'your_rights_content': return 'You have the right to:\n\n• Access your personal data\n• Correct inaccurate information\n• Delete your account and data\n• Opt-out of data collection\n• Export your plant care data\n• Withdraw consent at any time';
        case 'children_privacy': return '6. Children\'s Privacy';
        case 'children_privacy_content': return 'GreenGuard is not intended for children under 13. We do not knowingly collect personal information from children. If we discover such data, we will delete it immediately.';
        case 'data_retention': return '7. Data Retention';
        case 'data_retention_content': return 'We retain your data:\n\n• As long as your account is active\n• For research purposes (anonymized)\n• To comply with legal obligations\n• Plant images are stored for 2 years for model improvement\n\nYou can request data deletion anytime.';
        case 'privacy_concerns': return 'Privacy Concerns';
        case 'privacy_questions': return 'For privacy-related questions or data requests:';
        case 'privacy_team': return 'Privacy Team';
        case 'data_protection_officer': return 'Data Protection Officer';
        case 'detailed_privacy': return 'Detailed Privacy';
        case 'response_time': return 'We respond to all inquiries within 48 hours.';
        case 'could_not_launch_email': return 'Could not launch email app';
        case 'could_not_open_privacy': return 'Could not open privacy page';
        default: return key;
      }
    } else {
      switch (key) {
        case 'privacy_policy': return 'رازداری کی پالیسی';
        case 'last_updated': return 'آخری بار اپ ڈیٹ کیا گیا';
        case 'green_guard_privacy': return 'گرین گارڈ رازداری کی پالیسی';
        case 'privacy_intro': return 'آپ کی پرائیویسی ہمارے لیے اہم ہے۔ یہ رازداری کی پالیسی وضاحت کرتی ہے کہ گرین گارڈ آپ کی معلومات کو کس طرح جمع کرتا ہے، استعمال کرتا ہے اور اس کی حفاظت کرتا ہے۔';
        case 'info_collect': return '1. ہم کون سی معلومات جمع کرتے ہیں';
        case 'info_collect_content': return 'a. پودوں کا ڈیٹا:\n• شناخت کے لیے پودوں کی تصاویر\n• پودوں کی صحت کی معلومات\n• دیکھ بھال کے نظام الاوقات اور تاریخ\n\nb. ڈیوائس کی معلومات:\n• ڈیوائس کی قسم اور ماڈل\n• آپریٹنگ سسٹم ورژن\n• ایپ کے استعمال کے اعدادوشمار\n\nc. ذاتی معلومات (اختیاری):\n• ای میل ایڈریس (اکاؤنٹ بنانے کے لیے)\n• صارف نام\n• مقام کی معلومات (پودوں کی زون سفارشات کے لیے)';
        case 'how_we_use': return '2. ہم آپ کی معلومات کو کیسے استعمال کرتے ہیں';
        case 'how_we_use_content': return '• بہتر پودوں کی شناخت کے لیے AI ماڈلز کو بہتر بنانا\n• ذاتی نوعیت کی دیکھ بھال کی سفارشات فراہم کرنا\n• پودوں کی دیکھ بھال کی یاد دہانیاں بھیجنا\n• ایپ کی خصوصیات اور صارف کے تجربے کو بہتر بنانا\n• پودوں کی صحت کے نمونوں پر تحقیق کرنا\n• ایپ اپ ڈیٹس اور خبروں کا ابلاغ کرنا';
        case 'data_security': return '3. ڈیٹا سیکیورٹی';
        case 'data_security_content': return 'ہم صنعت کے معیاری حفاظتی اقدامات نافذ کرتے ہیں:\n\n• پودوں کی تصاویر کے لیے اینڈ ٹو اینڈ انکرپشن\n• AWS سرورز پر محفوظ ڈیٹا اسٹوریج\n• باقاعدہ سیکیورٹی آڈٹ\n• رسائی کنٹرولز اور تصدیق\n• تحقیقی مقاصد کے لیے ڈیٹا گمنامی';
        case 'third_party': return '4. تیسرے فریق کی خدمات';
        case 'third_party_content': return 'ہم قابل اعتماد تیسرے فریق کی خدمات استعمال کرتے ہیں:\n\n• Google Firebase (تجزیات اور تصدیق)\n• AWS Cloud Services (ڈیٹا اسٹوریج)\n• TensorFlow (AI/ML پروسیسنگ)\n• Sentry (خرابی کی نگرانی)\n\nتمام تیسرے فریق ڈیٹا تحفظ کے ضوابط کی تعمیل کرتے ہیں۔';
        case 'your_rights': return '5. آپ کے حقوق';
        case 'your_rights_content': return 'آپ کو حق حاصل ہے:\n\n• اپنے ذاتی ڈیٹا تک رسائی حاصل کرنا\n• غلط معلومات کو درست کرنا\n• اپنا اکاؤنٹ اور ڈیٹا حذف کرنا\n• ڈیٹا اکٹھا کرنے سے آپٹ آؤٹ کرنا\n• اپنے پودوں کی دیکھ بھال کا ڈیٹا برآمد کرنا\n• کسی بھی وقت رضامندی واپس لینا';
        case 'children_privacy': return '6. بچوں کی پرائیویسی';
        case 'children_privacy_content': return 'گرین گارڈ 13 سال سے کم عمر بچوں کے لیے نہیں ہے۔ ہم جان بوجھ کر بچوں سے ذاتی معلومات جمع نہیں کرتے ہیں۔ اگر ہمیں ایسا ڈیٹا ملتا ہے، تو ہم اسے فوری طور پر حذف کر دیں گے۔';
        case 'data_retention': return '7. ڈیٹا برقرار رکھنا';
        case 'data_retention_content': return 'ہم آپ کا ڈیٹا برقرار رکھتے ہیں:\n\n• جب تک آپ کا اکاؤنٹ فعال ہے\n• تحقیقی مقاصد کے لیے (گمنام)\n• قانونی ذمہ داریوں کی تعمیل کے لیے\n• پودوں کی تصاویر ماڈل کی بہتری کے لیے 2 سال تک محفوظ رکھی جاتی ہیں\n\nآپ کسی بھی وقت ڈیٹا حذف کرنے کی درخواست کر سکتے ہیں۔';
        case 'privacy_concerns': return 'رازداری کے خدشات';
        case 'privacy_questions': return 'رازداری سے متعلق سوالات یا ڈیٹا کی درخواستوں کے لیے:';
        case 'privacy_team': return 'پرائیویسی ٹیم';
        case 'data_protection_officer': return 'ڈیٹا پروٹیکشن آفیسر';
        case 'detailed_privacy': return 'تفصیلی پرائیویسی';
        case 'response_time': return 'ہم 48 گھنٹوں کے اندر تمام پوچھ گچھ کا جواب دیتے ہیں۔';
        case 'could_not_launch_email': return 'ای میل ایپ نہیں کھل سکی';
        case 'could_not_open_privacy': return 'پرائیویسی صفحہ نہیں کھل سکا';
        default: return key;
      }
    }
  }

  Future<void> _launchUrl(Uri uri) async {
    if (!await launchUrl(uri)) {
      throw Exception('Could not launch $uri');
    }
  }

  Future<void> _launchEmail(String email, String subject, bool isUrdu) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': subject},
    );
    try {
      await _launchUrl(emailUri);
    } catch (e) {
    }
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
        title: Text(
          _translate('privacy_policy', isUrdu),
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${_translate('last_updated', isUrdu)}: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              _translate('green_guard_privacy', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0C5F2C),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              _translate('privacy_intro', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 30),

            // Section 1
            Text(
              _translate('info_collect', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('info_collect_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // Section 2
            Text(
              _translate('how_we_use', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('how_we_use_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // Section 3
            Text(
              _translate('data_security', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('data_security_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // Section 4
            Text(
              _translate('third_party', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('third_party_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // Section 5
            Text(
              _translate('your_rights', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('your_rights_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // Section 6
            Text(
              _translate('children_privacy', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('children_privacy_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // Section 7
            Text(
              _translate('data_retention', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('data_retention_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 30),

            // Contact Section
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FFF9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _translate('privacy_concerns', isUrdu),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0C5F2C),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _translate('privacy_questions', isUrdu),
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Privacy Team Email
                  GestureDetector(
                    onTap: () async {
                      try {
                        await _launchEmail(
                          'privacy@greenguard.com',
                          'GreenGuard Privacy Policy Inquiry',
                          isUrdu,
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_translate('could_not_launch_email', isUrdu)),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.shield_rounded,
                            color: Color(0xFF0C5F2C),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _translate('privacy_team', isUrdu),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isDark ? Colors.grey[400] : Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'privacy@greenguard.com',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Data Protection Officer Email
                  GestureDetector(
                    onTap: () async {
                      try {
                        await _launchEmail(
                          'dpo@greenguard.com',
                          'Data Protection Officer Inquiry',
                          isUrdu,
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_translate('could_not_launch_email', isUrdu)),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: Color(0xFF0C5F2C),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _translate('data_protection_officer', isUrdu),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isDark ? Colors.grey[400] : Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'dpo@greenguard.com',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Detailed Privacy Link
                  GestureDetector(
                    onTap: () async {
                      try {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PrivacyDetailsPage(),
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_translate('could_not_open_privacy', isUrdu)),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.policy_rounded,
                            color: Color(0xFF0C5F2C),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _translate('detailed_privacy', isUrdu),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isDark ? Colors.grey[400] : Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'www.greenguard.com/privacy',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: isDark ? Colors.grey[500] : Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                  Text(
                    _translate('response_time', isUrdu),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: isDark ? Colors.grey[500] : Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}