import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class ChipSelector extends StatelessWidget {
  final String title;
  final List<String> items;
  final int selectedIndex;
  final Function(int) onSelected;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const ChipSelector({
    super.key,
    required this.title,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.margin,
    this.padding,
  });

  String t(BuildContext context, String text) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      return text;
    } else {
      final Map<String, String> urduTranslations = {
        'Time Frame:': 'وقت کا دورانیہ:',
        'Chart Type:': 'چارٹ کی قسم:',
        'Week': 'ہفتہ',
        'Month': 'مہینہ',
        'Year': 'سال',
        'Growth': 'نشوونما',
        'Watering': 'پانی دینا',
        'Health': 'صحت',
        'Today': 'آج',
        'Tomorrow': 'کل',
        'This Week': 'اس ہفتے',
        'This Month': 'اس مہینے',
        'All Tasks': 'تمام کام',
        'Completed': 'مکمل شدہ',
        'Pending': 'زیر التواء',
        'Overdue': 'تاخیر شدہ',
        'Plants': 'پودے',
        'Tasks': 'کام',
        'Reminders': 'یاد دہانیاں',
        'Notifications': 'اطلاعات',
        'Settings': 'ترتیبات',
        'Profile': 'پروفائل',
        'Account': 'اکاؤنٹ',
        'Security': 'سیکیورٹی',
        'Privacy': 'رازداری',
        'Help': 'مدد',
        'Support': 'سپورٹ',
        'About': 'تعارف',
        'Feedback': 'رائے',
        'Rate': 'ریٹنگ',
        'Share': 'شیئر',
      };

      return urduTranslations[text] ?? text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    final translatedTitle = t(context, title);
    final translatedItems = items.map((item) => t(context, item)).toList();

    return Container(
      margin: margin ?? EdgeInsets.zero,
      padding: padding ?? const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translatedTitle,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF0C5F2C),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: List.generate(translatedItems.length, (index) {
                final isSelected = selectedIndex == index;
                return FilterChip(
                  label: Text(
                    translatedItems[index],
                    style: TextStyle(
                      color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF0C5F2C)),
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) => onSelected(index),
                  backgroundColor: isDark ? Colors.grey[800] : Colors.grey[100],
                  selectedColor: const Color(0xFF0C5F2C),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF0C5F2C)),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: isSelected
                          ? Colors.transparent
                          : (isDark ? Colors.white54 : const Color(0xFF0C5F2C).withOpacity(0.5)),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}