import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  Future<void> _launchEmail(String email, String subject) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': subject},
    );
    if (!await launchUrl(emailUri)) {
      throw Exception('Could not launch email');
    }
  }

  Future<void> _launchPhone(String phone) async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: phone,
    );
    if (!await launchUrl(phoneUri)) {
      throw Exception('Could not launch phone');
    }
  }

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'contact_us': return 'Contact Us';
        case 'we_are_here': return 'We\'re Here to Help!';
        case 'contact_team': return 'Contact our support team for any questions about GreenGuard';
        case 'contact_options': return 'Contact Options';
        case 'email_support': return 'Email Support';
        case 'email_subtitle': return 'For general inquiries';
        case 'tech_support': return 'Technical Support';
        case 'tech_subtitle': return 'For app issues & bugs';
        case 'phone_support': return 'Phone Support';
        case 'phone_subtitle': return 'Mon-Fri, 9AM-6PM EST';
        case 'our_office': return 'Our Office';
        case 'office_hours': return 'Office Hours: Monday to Friday, 9:00 AM - 6:00 PM EST';
        case 'view_faq': return 'View FAQ';
        case 'faq_coming': return 'FAQ page coming soon!';
        default: return key;
      }
    } else {
      switch (key) {
        case 'contact_us': return 'رابطہ کریں';
        case 'we_are_here': return 'ہم مدد کے لیے حاضر ہیں!';
        case 'contact_team': return 'GreenGuard کے بارے میں کسی بھی سوال کے لیے ہماری سپورٹ ٹیم سے رابطہ کریں';
        case 'contact_options': return 'رابطہ کے اختیارات';
        case 'email_support': return 'ای میل سپورٹ';
        case 'email_subtitle': return 'عام معلومات کے لیے';
        case 'tech_support': return 'تکنیکی سپورٹ';
        case 'tech_subtitle': return 'ایپ کے مسائل اور بگز کے لیے';
        case 'phone_support': return 'فون سپورٹ';
        case 'phone_subtitle': return 'پیر تا جمعہ، صبح 9 بجے تا شام 6 بجے';
        case 'our_office': return 'ہمارا دفتر';
        case 'office_hours': return 'دفتر کے اوقات: پیر تا جمعہ، صبح 9 بجے تا شام 6 بجے';
        case 'view_faq': return 'عمومی سوالات دیکھیں';
        case 'faq_coming': return 'FAQ صفحہ جلد آرہا ہے!';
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

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: Text(
          _translate('contact_us', isUrdu),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F9F0),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.contact_support_rounded,
                    size: 60,
                    color: Color(0xFF0C5F2C),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _translate('we_are_here', isUrdu),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0C5F2C),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _translate('contact_team', isUrdu),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Contact Options
            Text(
              _translate('contact_options', isUrdu),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 20),

            // Email Support
            ContactCard(
              icon: Icons.email_rounded,
              title: _translate('email_support', isUrdu),
              subtitle: _translate('email_subtitle', isUrdu),
              contact: 'support@greenguard.com',
              color: Colors.blue,
              isDark: isDark,
              isUrdu: isUrdu,
              onTap: () => _launchEmail(
                'support@greenguard.com',
                'GreenGuard Support Inquiry',
              ),
            ),

            const SizedBox(height: 15),

            // Technical Support
            ContactCard(
              icon: Icons.engineering_rounded,
              title: _translate('tech_support', isUrdu),
              subtitle: _translate('tech_subtitle', isUrdu),
              contact: 'tech@greenguard.com',
              color: Colors.orange,
              isDark: isDark,
              isUrdu: isUrdu,
              onTap: () => _launchEmail(
                'tech@greenguard.com',
                'GreenGuard Technical Issue',
              ),
            ),

            const SizedBox(height: 15),

            // Phone Support
            ContactCard(
              icon: Icons.phone_rounded,
              title: _translate('phone_support', isUrdu),
              subtitle: _translate('phone_subtitle', isUrdu),
              contact: '+1 (234) 567-890',
              color: Colors.green,
              isDark: isDark,
              isUrdu: isUrdu,
              onTap: () => _launchPhone('+1234567890'),
            ),

            const SizedBox(height: 30),

            // Office Address
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FFF9),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFF0C5F2C),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _translate('our_office', isUrdu),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0C5F2C),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'GreenGuard Headquarters',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isUrdu
                        ? '123 گرین ویلی ڈرائیو\nپلانٹ سٹی، پی سی 12345\nریاستہائے متحدہ'
                        : '123 Green Valley Drive\nPlant City, PC 12345\nUnited States',
                    style: TextStyle(
                      fontSize: 15,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _translate('office_hours', isUrdu),
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[500] : Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),


            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String contact;
  final Color color;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onTap;

  const ContactCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.contact,
    required this.color,
    required this.isDark,
    required this.isUrdu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.grey[800]! : Colors.grey[300]!),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    contact,
                    style: TextStyle(
                      fontSize: 15,
                      color: color,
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
    );
  }
}