import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import 'contact_page.dart';

class TermsOfService extends StatelessWidget {
  const TermsOfService({super.key});

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'terms_of_service': return 'Terms of Service';
        case 'last_updated': return 'Last Updated';
        case 'green_guard_terms': return 'GreenGuard Terms of Service';
        case 'terms_intro': return 'Welcome to GreenGuard! By accessing or using our plant care application, you agree to be bound by these Terms of Service.';
        case 'acceptance_of_terms': return '1. Acceptance of Terms';
        case 'acceptance_content': return 'By downloading, installing, or using GreenGuard, you acknowledge that you have read, understood, and agree to be bound by these Terms. If you do not agree, please do not use our application.';
        case 'description_of_service': return '2. Description of Service';
        case 'description_content': return 'GreenGuard is an AI-powered plant care assistant that provides plant identification, disease detection, personalized care recommendations, and growth tracking features.';
        case 'user_responsibilities': return '3. User Responsibilities';
        case 'user_responsibilities_content': return '• Provide accurate plant information\n• Use the app for personal, non-commercial purposes\n• Do not misuse the AI features\n• Respect community guidelines\n• Keep your account credentials secure';
        case 'contact_us': return 'Contact Us';
        case 'questions_about_terms': return 'For questions about these Terms, contact us at:';
        case 'email_support': return 'Email Support';
        case 'contact_page': return 'Contact Page';
        case 'phone_support': return 'Phone Support';
        case 'could_not_launch_email': return 'Could not launch email app';
        case 'could_not_open_contact': return 'Could not open contact page';
        case 'could_not_launch_phone': return 'Could not launch phone dialer';
        default: return key;
      }
    } else {
      switch (key) {
        case 'terms_of_service': return 'خدمات کی شرائط';
        case 'last_updated': return 'آخری بار اپ ڈیٹ کیا گیا';
        case 'green_guard_terms': return 'گرین گارڈ خدمات کی شرائط';
        case 'terms_intro': return 'گرین گارڈ میں خوش آمدید! ہمارے پودوں کی دیکھ بھال کی ایپلیکیشن تک رسائی یا استعمال کرکے، آپ خدمات کی ان شرائط کے پابند ہونے پر متفق ہیں۔';
        case 'acceptance_of_terms': return '1. شرائط کی قبولیت';
        case 'acceptance_content': return 'گرین گارڈ کو ڈاؤن لوڈ، انسٹال، یا استعمال کرکے، آپ تسلیم کرتے ہیں کہ آپ نے ان شرائط کو پڑھا، سمجھا، اور ان کے پابند ہونے پر متفق ہیں۔ اگر آپ متفق نہیں ہیں، تو براہ کرم ہماری ایپلیکیشن استعمال نہ کریں۔';
        case 'description_of_service': return '2. سروس کی تفصیل';
        case 'description_content': return 'گرین گارڈ ایک AI سے چلنے والا پودوں کی دیکھ بھال کا معاون ہے جو پودوں کی شناخت، بیماری کا پتہ لگانے، ذاتی نوعیت کی دیکھ بھال کی سفارشات، اور نشوونما سے متعلق خصوصیات فراہم کرتا ہے۔';
        case 'user_responsibilities': return '3. صارف کی ذمہ داریاں';
        case 'user_responsibilities_content': return '• درست پودوں کی معلومات فراہم کریں\n• ذاتی، غیر تجارتی مقاصد کے لیے ایپ استعمال کریں\n• AI خصوصیات کا غلط استعمال نہ کریں\n• کمیونٹی کے رہنما اصولوں کا احترام کریں\n• اپنے اکاؤنٹ کی اسناد کو محفوظ رکھیں';
        case 'contact_us': return 'ہم سے رابطہ کریں';
        case 'questions_about_terms': return 'ان شرائط کے بارے میں سوالات کے لیے، ہم سے رابطہ کریں:';
        case 'email_support': return 'ای میل سپورٹ';
        case 'contact_page': return 'رابطہ صفحہ';
        case 'phone_support': return 'فون سپورٹ';
        case 'could_not_launch_email': return 'ای میل ایپ نہیں کھل سکی';
        case 'could_not_open_contact': return 'رابطہ صفحہ نہیں کھل سکا';
        case 'could_not_launch_phone': return 'فون ڈائلر نہیں کھل سکا';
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

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    await _launchUrl(uri);
  }

  Future<void> _launchPhone(String phoneNumber) async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await _launchUrl(phoneUri);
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
          _translate('terms_of_service', isUrdu),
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
              _translate('green_guard_terms', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0C5F2C),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              _translate('terms_intro', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 30),

            // Section 1
            Text(
              _translate('acceptance_of_terms', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('acceptance_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // Section 2
            Text(
              _translate('description_of_service', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('description_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // Section 3
            Text(
              _translate('user_responsibilities', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _translate('user_responsibilities_content', isUrdu),
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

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
                    _translate('contact_us', isUrdu),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0C5F2C),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _translate('questions_about_terms', isUrdu),
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Email Support
                  GestureDetector(
                    onTap: () async {
                      try {
                        await _launchEmail(
                          'support@greenguard.com',
                          'GreenGuard Terms of Service Inquiry',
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
                            Icons.email_rounded,
                            color: Color(0xFF0C5F2C),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _translate('email_support', isUrdu),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isDark ? Colors.grey[400] : Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'support@greenguard.com',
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

                  const SizedBox(height: 12),

                  // Contact Page
                  GestureDetector(
                    onTap: () async {
                      try {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ContactPage(),
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_translate('could_not_open_contact', isUrdu)),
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
                            Icons.contact_page_rounded,
                            color: Color(0xFF0C5F2C),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _translate('contact_page', isUrdu),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isDark ? Colors.grey[400] : Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'www.greenguard.com/contact',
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

                  const SizedBox(height: 12),

                  // Phone Support
                  GestureDetector(
                    onTap: () async {
                      try {
                        await _launchPhone('+1 (234) 567-890');
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_translate('could_not_launch_phone', isUrdu)),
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
                            Icons.phone_rounded,
                            color: Color(0xFF0C5F2C),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _translate('phone_support', isUrdu),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isDark ? Colors.grey[400] : Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '+1 (234) 567-890',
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