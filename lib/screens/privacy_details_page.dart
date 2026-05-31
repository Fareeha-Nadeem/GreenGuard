import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';

class PrivacyDetailsPage extends StatelessWidget {
  const PrivacyDetailsPage({super.key});

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'detailed_privacy_info': return 'Detailed Privacy Information';
        case 'detailed_privacy_protection': return 'Detailed Privacy & Data Protection';
        case 'complete_transparency': return 'Complete transparency about how we protect your data';
        case 'data_collection_details': return 'Data Collection Details';
        case 'plant_images': return 'Plant Images';
        case 'plant_images_desc': return 'Images are processed locally when possible and only sent to our servers for AI analysis. We never share your plant photos with third parties.';
        case 'location_data': return 'Location Data';
        case 'location_data_desc': return 'Used only for plant zone recommendations. You can disable location services anytime in app settings.';
        case 'usage_analytics': return 'Usage Analytics';
        case 'usage_analytics_desc': return 'Anonymous data helps us improve app performance. No personal information is included in analytics.';
        case 'security_measures': return 'Security Measures';
        case 'end_to_end_encryption': return 'End-to-End Encryption';
        case 'regular_security_audits': return 'Regular Security Audits';
        case 'access_controls': return 'Access Controls';
        case 'data_anonymization': return 'Data Anonymization';
        case 'your_privacy_controls': return 'Your Privacy Controls';
        case 'download_your_data': return 'Download Your Data';
        case 'delete_account': return 'Delete Account';
        case 'adjust_privacy_settings': return 'Adjust Privacy Settings';
        case 'opt_out_analytics': return 'Opt-Out of Analytics';
        case 'controls_available': return 'All controls are available in the app settings under "Privacy & Security"';
        case 'compliance_certifications': return 'Compliance & Certifications';
        case 'gdpr_compliant': return 'GDPR Compliant';
        case 'ccpa_ready': return 'CCPA Ready';
        case 'iso_certified': return 'ISO 27001 Certified';
        case 'third_party_audits': return 'Regular Third-Party Audits';
        case 'transparent_practices': return 'Transparent Data Practices';
        case 'footer_note': return 'This document is updated regularly to reflect our latest privacy practices.';
        default: return key;
      }
    } else {
      switch (key) {
        case 'detailed_privacy_info': return 'تفصیلی پرائیویسی معلومات';
        case 'detailed_privacy_protection': return 'تفصیلی پرائیویسی اور ڈیٹا تحفظ';
        case 'complete_transparency': return 'آپ کے ڈیٹا کے تحفظ کے بارے میں مکمل شفافیت';
        case 'data_collection_details': return 'ڈیٹا اکٹھا کرنے کی تفصیلات';
        case 'plant_images': return 'پودوں کی تصاویر';
        case 'plant_images_desc': return 'تصاویر مقامی طور پر پروسیس کی جاتی ہیں اور صرف AI تجزیہ کے لیے ہمارے سرورز کو بھیجی جاتی ہیں۔ ہم آپ کے پودوں کی تصاویر کبھی بھی تیسرے فریق کے ساتھ شیئر نہیں کرتے۔';
        case 'location_data': return 'مقام کی معلومات';
        case 'location_data_desc': return 'صرف پودوں کی زون سفارشات کے لیے استعمال کیا جاتا ہے۔ آپ کسی بھی وقت ایپ کی ترتیبات میں مقام کی خدمات کو غیر فعال کر سکتے ہیں۔';
        case 'usage_analytics': return 'استعمال کے اعداد و شمار';
        case 'usage_analytics_desc': return 'گمنام ڈیٹا ایپ کی کارکردگی کو بہتر بنانے میں ہماری مدد کرتا ہے۔ تجزیات میں کوئی ذاتی معلومات شامل نہیں ہے۔';
        case 'security_measures': return 'حفاظتی اقدامات';
        case 'end_to_end_encryption': return 'اینڈ ٹو اینڈ انکرپشن';
        case 'regular_security_audits': return 'باقاعدہ سیکیورٹی آڈٹ';
        case 'access_controls': return 'رسائی کنٹرولز';
        case 'data_anonymization': return 'ڈیٹا گمنامی';
        case 'your_privacy_controls': return 'آپ کے پرائیویسی کنٹرولز';
        case 'download_your_data': return 'اپنا ڈیٹا ڈاؤن لوڈ کریں';
        case 'delete_account': return 'اکاؤنٹ حذف کریں';
        case 'adjust_privacy_settings': return 'پرائیویسی ترتیبات ایڈجسٹ کریں';
        case 'opt_out_analytics': return 'تجزیات سے آپٹ آؤٹ کریں';
        case 'controls_available': return 'تمام کنٹرولز ایپ کی ترتیبات میں "پرائیویسی اور سیکیورٹی" کے تحت دستیاب ہیں';
        case 'compliance_certifications': return 'تعمیل اور سرٹیفیکیشنز';
        case 'gdpr_compliant': return 'GDPR کے مطابق';
        case 'ccpa_ready': return 'CCPA کے لیے تیار';
        case 'iso_certified': return 'ISO 27001 مصدقہ';
        case 'third_party_audits': return 'باقاعدہ تیسرے فریق کے آڈٹ';
        case 'transparent_practices': return 'شفاف ڈیٹا طریقے';
        case 'footer_note': return 'یہ دستاویز ہماری تازہ ترین پرائیویسی طریقوں کی عکاسی کرنے کے لیے باقاعدگی سے اپ ڈیٹ کی جاتی ہے۔';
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
          _translate('detailed_privacy_info', isUrdu),
          style: const TextStyle(
            fontSize: 20,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F9F0),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.security_rounded,
                    size: 50,
                    color: Color(0xFF0C5F2C),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _translate('detailed_privacy_protection', isUrdu),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0C5F2C),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _translate('complete_transparency', isUrdu),
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Data Collection Details
            Text(
              _translate('data_collection_details', isUrdu),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 15),
            _buildInfoCard(
              _translate('plant_images', isUrdu),
              _translate('plant_images_desc', isUrdu),
              isDark,
            ),
            const SizedBox(height: 10),
            _buildInfoCard(
              _translate('location_data', isUrdu),
              _translate('location_data_desc', isUrdu),
              isDark,
            ),
            const SizedBox(height: 10),
            _buildInfoCard(
              _translate('usage_analytics', isUrdu),
              _translate('usage_analytics_desc', isUrdu),
              isDark,
            ),

            const SizedBox(height: 30),

            // Security Measures
            Text(
              _translate('security_measures', isUrdu),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 15),
            _buildSecurityItem(_translate('end_to_end_encryption', isUrdu), Icons.lock_rounded, isDark),
            _buildSecurityItem(_translate('regular_security_audits', isUrdu), Icons.security_update_good_rounded, isDark),
            _buildSecurityItem(_translate('access_controls', isUrdu), Icons.admin_panel_settings_rounded, isDark),
            _buildSecurityItem(_translate('data_anonymization', isUrdu), Icons.visibility_off_rounded, isDark),

            const SizedBox(height: 30),

            // Your Controls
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
                  Text(
                    _translate('your_privacy_controls', isUrdu),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0C5F2C),
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildControlItem(_translate('download_your_data', isUrdu), Icons.download_rounded, isDark),
                  _buildControlItem(_translate('delete_account', isUrdu), Icons.delete_forever_rounded, isDark),
                  _buildControlItem(_translate('adjust_privacy_settings', isUrdu), Icons.settings_rounded, isDark),
                  _buildControlItem(_translate('opt_out_analytics', isUrdu), Icons.analytics_rounded, isDark),

                  const SizedBox(height: 20),
                  Text(
                    _translate('controls_available', isUrdu),
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Compliance
            Text(
              _translate('compliance_certifications', isUrdu),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              '• ${_translate('gdpr_compliant', isUrdu)}\n'
                  '• ${_translate('ccpa_ready', isUrdu)}\n'
                  '• ${_translate('iso_certified', isUrdu)}\n'
                  '• ${_translate('third_party_audits', isUrdu)}\n'
                  '• ${_translate('transparent_practices', isUrdu)}',
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 40),

            // Footer Note
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F9F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.info_rounded,
                    color: Color(0xFF0C5F2C),
                    size: 30,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _translate('footer_note', isUrdu),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String content, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? Colors.grey[800]! : Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0C5F2C),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityItem(String text, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF0C5F2C),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlItem(String text, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF0C5F2C),
              size: 22,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: isDark ? Colors.grey[500] : Colors.grey,
            size: 24,
          ),
        ],
      ),
    );
  }
}