import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/weather_service.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class CitySelector {
  static void show(
      BuildContext context,
      WeatherProvider weatherProvider,
      ) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    String t(String key) {
      if (!isUrdu) {
        switch (key) {
          case 'selectYourCity': return 'Select Your City';
          case 'weatherUpdatedFor': return 'Weather updated for';
          default: return key;
        }
      } else {
        switch (key) {
          case 'selectYourCity': return 'اپنا شہر منتخب کریں';
          case 'weatherUpdatedFor': return 'کے لیے موسم اپ ڈیٹ کر دیا گیا';
          default: return key;
        }
      }
    }

    final List<Map<String, dynamic>> cities = [
      {'name': 'Karachi', 'nameUr': 'کراچی', 'icon': Icons.beach_access, 'color': Colors.orange},
      {'name': 'Lahore', 'nameUr': 'لاہور', 'icon': Icons.location_city, 'color': Colors.green},
      {'name': 'Islamabad', 'nameUr': 'اسلام آباد', 'icon': Icons.landscape, 'color': Colors.blue},
      {'name': 'Rawalpindi', 'nameUr': 'راولپنڈی', 'icon': Icons.location_city, 'color': Colors.purple},
      {'name': 'Faisalabad', 'nameUr': 'فیصل آباد', 'icon': Icons.factory, 'color': Colors.brown},
      {'name': 'Multan', 'nameUr': 'ملتان', 'icon': Icons.terrain, 'color': Colors.amber},
      {'name': 'Hyderabad', 'nameUr': 'حیدرآباد', 'icon': Icons.waves, 'color': Colors.cyan},
      {'name': 'Peshawar', 'nameUr': 'پشاور', 'icon': Icons.landscape, 'color': Colors.teal},
      {'name': 'Quetta', 'nameUr': 'کوئٹہ', 'icon': Icons.landscape, 'color': Colors.indigo},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 500,
        child: Column(
          children: [
            // Drag handle
            Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C5F2C).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.location_city_rounded,
                    color: Color(0xFF0C5F2C),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  t('selectYourCity'),
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // City List
            Expanded(
              child: ListView.builder(
                itemCount: cities.length,
                itemBuilder: (context, index) {
                  final city = cities[index];
                  final displayName = isUrdu ? city['nameUr'] : city['name'];
                  final isSelected = city['name'] == weatherProvider.selectedCity;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF0C5F2C).withOpacity(0.1)
                          : isDark
                          ? Colors.grey[900]
                          : Colors.grey[50],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF0C5F2C)
                            : isDark
                            ? Colors.grey[800]!
                            : Colors.grey[200]!,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: city['color'].withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          city['icon'],
                          color: city['color'],
                          size: 24,
                        ),
                      ),
                      title: Text(
                        displayName,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      trailing: isSelected
                          ? Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFF0C5F2C),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      )
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        weatherProvider.changeCity(city['name']);

                        final snackbarMessage = isUrdu
                            ? '${city['nameUr']} ${t('weatherUpdatedFor')}'
                            : '${t('weatherUpdatedFor')} ${city['name']}';

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.location_on, color: Colors.white, size: 18),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(snackbarMessage),
                                ),
                              ],
                            ),
                            backgroundColor: const Color(0xFF0C5F2C),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}