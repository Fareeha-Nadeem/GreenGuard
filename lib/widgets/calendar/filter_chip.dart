import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class FilterChips extends StatelessWidget {
  final List<String> filters;
  final String selectedFilter;
  final Function(String) onFilterSelected;

  const FilterChips({
    super.key,
    required this.filters,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  String _translateFilter(String filter, bool isUrdu) {
    if (!isUrdu) {
      return filter;
    } else {
      switch (filter) {
        case 'All':
          return 'سب';
        case '💧 Watering':
          return '💧 پانی دینا';
        case '🌱 Fertilizing':
          return '🌱 کھاد ڈالنا';
        case '✂️ Pruning':
          return '✂️ کٹائی';
        case '🏺 Repotting':
          return '🏺 گملہ تبدیل کرنا';
        case '🐛 Pest Control':
          return '🐛 کیڑوں کا کنٹرول';
        default:
          return filter;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedFilter == filter;

          Color getChipColor() {
            if (filter == 'All') return const Color(0xFF2E7D32);
            switch (filter) {
              case '💧 Watering': return Colors.blue;
              case '🌱 Fertilizing': return Colors.green;
              case '✂️ Pruning': return Colors.orange;
              case '🏺 Repotting': return Colors.purple;
              case '🐛 Pest Control': return Colors.red;
              default: return Colors.teal;
            }
          }

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FilterChip(
              label: Text(
                _translateFilter(filter, isUrdu),
                style: TextStyle(
                  color: isSelected ? Colors.white : getChipColor(),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => onFilterSelected(filter),
              backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              selectedColor: getChipColor(),
              checkmarkColor: Colors.white,
              shape: StadiumBorder(
                side: BorderSide(
                  color: isSelected ? Colors.transparent : getChipColor().withOpacity(0.5),
                  width: 1.2,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          );
        },
      ),
    );
  }
}