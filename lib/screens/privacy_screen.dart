import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenguard/screens/privacy_policy.dart';
import 'package:greenguard/screens/terms_of_service.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  String t(BuildContext context, String key) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      switch (key) {
        case 'privacySecurity': return 'Privacy & Security';
        case 'yourPrivacyMatters': return 'Your Privacy Matters';
        case 'privacyDescription': return 'We are committed to protecting your personal information and giving you control over your data.';
        case 'privacyDocuments': return 'Privacy Documents';
        case 'privacyPolicy': return 'Privacy Policy';
        case 'privacyPolicyDesc': return 'Read our complete privacy policy';
        case 'termsOfService': return 'Terms of Service';
        case 'termsOfServiceDesc': return 'App usage terms and conditions';
        case 'complianceCertifications': return 'Compliance & Certifications';
        case 'complianceDescription': return 'We comply with global data protection regulations to ensure your information is handled securely.';
        case 'gdpr': return 'GDPR Compliant';
        case 'ccpa': return 'CCPA Ready';
        case 'dataMinimization': return 'Data Minimization';
        case 'userRights': return 'User Rights';
        case 'transparency': return 'Transparency';
        case 'securityFirst': return 'Security First';
        case 'gdprDesc': return 'General Data Protection Regulation';
        case 'ccpaDesc': return 'California Consumer Privacy Act';
        case 'dataMinimizationDesc': return 'We collect only what we need';
        case 'userRightsDesc': return 'Access, delete, export your data';
        case 'transparencyDesc': return 'Clear about data usage';
        case 'securityFirstDesc': return 'Enterprise-grade protection';
        default: return key;
      }
    } else {
      switch (key) {
        case 'privacySecurity': return 'رازداری اور سیکیورٹی';
        case 'yourPrivacyMatters': return 'آپ کی پرائیویسی اہم ہے';
        case 'privacyDescription': return 'ہم آپ کی ذاتی معلومات کے تحفظ اور آپ کے ڈیٹا پر آپ کو کنٹرول دینے کے پابند ہیں۔';
        case 'privacyDocuments': return 'پرائیویسی دستاویزات';
        case 'privacyPolicy': return 'رازداری کی پالیسی';
        case 'privacyPolicyDesc': return 'ہماری مکمل رازداری کی پالیسی پڑھیں';
        case 'termsOfService': return 'سروس کی شرائط';
        case 'termsOfServiceDesc': return 'ایپ کے استعمال کی شرائط و ضوابط';
        case 'complianceCertifications': return 'تعمیل اور سرٹیفیکیشنز';
        case 'complianceDescription': return 'ہم عالمی ڈیٹا پروٹیکشن ریگولیشنز کی تعمیل کرتے ہیں تاکہ یہ یقینی بنایا جا سکے کہ آپ کی معلومات کو محفوظ طریقے سے سنبھالا جائے۔';
        case 'gdpr': return 'GDPR تعمیل';
        case 'ccpa': return 'CCPA تیار';
        case 'dataMinimization': return 'ڈیٹا کم سے کم';
        case 'userRights': return 'صارف کے حقوق';
        case 'transparency': return 'شفافیت';
        case 'securityFirst': return 'سیکیورٹی اول';
        case 'gdprDesc': return 'جنرل ڈیٹا پروٹیکشن ریگولیشن';
        case 'ccpaDesc': return 'کیلیفورنیا کنزیومر پرائیویسی ایکٹ';
        case 'dataMinimizationDesc': return 'ہم صرف ضروری ڈیٹا اکٹھا کرتے ہیں';
        case 'userRightsDesc': return 'اپنا ڈیٹا دیکھیں، حذف کریں، ایکسپورٹ کریں';
        case 'transparencyDesc': return 'ڈیٹا کے استعمال کے بارے میں واضح';
        case 'securityFirstDesc': return 'انٹرپرائز گریڈ تحفظ';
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
          t(context, 'privacySecurity'),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF0C5F2C),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Privacy Overview - Hero Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50), Color(0xFF81C784)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 3,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t(context, 'yourPrivacyMatters'),
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(context, 'privacyDescription'),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Privacy Documents Section
            Text(
              t(context, 'privacyDocuments'),
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0C5F2C),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildDocumentCard(
                    icon: Icons.privacy_tip_rounded,
                    title: t(context, 'privacyPolicy'),
                    subtitle: t(context, 'privacyPolicyDesc'),
                    color: const Color(0xFF0C5F2C),
                    iconColor: Colors.white,
                    isDark: isDark,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyPolicy(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDocumentCard(
                    icon: Icons.description_rounded,
                    title: t(context, 'termsOfService'),
                    subtitle: t(context, 'termsOfServiceDesc'),
                    color: const Color(0xFFFF8F00),
                    iconColor: Colors.white,
                    isDark: isDark,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TermsOfService(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E2A1E), const Color(0xFF0D1B0D)]
                      : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF4CAF50).withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0C5F2C),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          t(context, 'complianceCertifications'),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.5,
                        children: [
                          _buildComplianceCard(
                            icon: Icons.gavel_rounded,
                            title: t(context, 'gdpr'),
                            subtitle: t(context, 'gdprDesc'),
                            color: Colors.blue,
                            gradientColors: [Colors.blue.shade400, Colors.blue.shade700],
                            isDark: isDark,
                          ),
                          _buildComplianceCard(
                            icon: Icons.privacy_tip_rounded,
                            title: t(context, 'ccpa'),
                            subtitle: t(context, 'ccpaDesc'),
                            color: Colors.orange,
                            gradientColors: [Colors.orange.shade400, Colors.orange.shade700],
                            isDark: isDark,
                          ),
                          _buildComplianceCard(
                            icon: Icons.data_usage_rounded,
                            title: t(context, 'dataMinimization'),
                            subtitle: t(context, 'dataMinimizationDesc'),
                            color: Colors.green,
                            gradientColors: [Colors.green.shade400, const Color(0xFF0C5F2C)],
                            isDark: isDark,
                          ),
                          _buildComplianceCard(
                            icon: Icons.people_rounded,
                            title: t(context, 'userRights'),
                            subtitle: t(context, 'userRightsDesc'),
                            color: Colors.purple,
                            gradientColors: [Colors.purple.shade400, Colors.purple.shade800],
                            isDark: isDark,
                          ),
                          _buildComplianceCard(
                            icon: Icons.lightbulb_rounded,
                            title: t(context, 'transparency'),
                            subtitle: t(context, 'transparencyDesc'),
                            color: Colors.amber,
                            gradientColors: [Colors.amber.shade500, Colors.orange.shade700],
                            isDark: isDark,
                          ),
                          _buildComplianceCard(
                            icon: Icons.security_rounded,
                            title: t(context, 'securityFirst'),
                            subtitle: t(context, 'securityFirstDesc'),
                            color: Colors.teal,
                            gradientColors: [Colors.teal.shade400, Colors.teal.shade800],
                            isDark: isDark,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Info note
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C5F2C).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: const Color(0xFF0C5F2C), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t(context, 'complianceDescription'),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: isDark ? Colors.grey[400] : Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color iconColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Icon(Icons.arrow_forward, color: color, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildComplianceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required List<Color> gradientColors,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 6),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 8,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}