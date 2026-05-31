import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/locale_provider.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.icon
  });

  String t(BuildContext context, String text) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      return text;
    } else {
      final Map<String, String> urduTranslations = {
        'Sign In': 'سائن ان کریں',
        'Sign Up': 'سائن اپ کریں',
        'Login': 'لاگ ان کریں',
        'Register': 'رجسٹر کریں',
        'Continue': 'جاری رکھیں',
        'Cancel': 'منسوخ کریں',
        'Save': 'محفوظ کریں',
        'Delete': 'حذف کریں',
        'Edit': 'ترمیم کریں',
        'Update': 'اپ ڈیٹ کریں',
        'Add': 'شامل کریں',
        'Remove': 'ہٹا دیں',
        'Submit': 'جمع کروائیں',
        'Reset': 'ری سیٹ کریں',
        'Retry': 'دوبارہ کوشش کریں',
        'Back': 'واپس جائیں',
        'Next': 'اگلا',
        'Done': 'مکمل',
        'Close': 'بند کریں',
        'OK': 'ٹھیک ہے',
        'Yes': 'ہاں',
        'No': 'نہیں',
        'Confirm': 'تصدیق کریں',
        'Skip': 'چھوڑ دیں',
        'Learn More': 'مزید جانیں',
        'Get Started': 'شروع کریں',
        'Scan Now': 'ابھی اسکین کریں',
        'Upload Image': 'تصویر اپ لوڈ کریں',
        'Take Photo': 'تصویر لیں',
        'Choose from Gallery': 'گیلری سے منتخب کریں',
        'Share': 'شیئر کریں',
        'Download': 'ڈاؤن لوڈ کریں',
        'Export': 'ایکسپورٹ کریں',
        'Import': 'امپورٹ کریں',
        'Refresh': 'ریفریش کریں',
        'Search': 'تلاش کریں',
        'Filter': 'فلٹر کریں',
        'Sort': 'ترتیب دیں',
        'View All': 'سب دیکھیں',
        'See More': 'مزید دیکھیں',
        'Show Less': 'کم دکھائیں',
        'Expand': 'توسیع کریں',
        'Collapse': 'سکیڑیں',
        'Settings': 'ترتیبات',
        'Profile': 'پروفائل',
        'Help': 'مدد',
        'Support': 'سپورٹ',
        'Feedback': 'رائے دیں',
        'Rate Us': 'ہمیں ریٹ کریں',
        'Contact Us': 'ہم سے رابطہ کریں',
        'About': 'تعارف',
        'Logout': 'لاگ آؤٹ',
        'Sign Out': 'سائن آؤٹ',
      };

      return urduTranslations[text] ?? text;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
        label: Text(t(context, text)),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    } else {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
        label: Text(t(context, text)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }
  }
}