import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../screens/saved_plants_screen.dart';
import 'plant_card.dart';

class PlantListSection extends StatelessWidget {
  final List<Map<String, dynamic>> savedPlants;

  const PlantListSection({
    super.key,
    required this.savedPlants,
  });

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'your_plants': return 'Your Plants';
        case 'your_plants_collection': return 'Your Plants Collection';
        case 'view_all': return 'View All';
        case 'no_plants_saved': return 'No plants saved yet';
        default: return key;
      }
    } else {
      switch (key) {
        case 'your_plants': return 'آپ کے پودے';
        case 'your_plants_collection': return 'آپ کے پودوں کا مجموعہ';
        case 'view_all': return 'سب دیکھیں';
        case 'no_plants_saved': return 'ابھی تک کوئی پودا محفوظ نہیں';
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

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2A1A) : const Color(0xFFF0FFF4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 0, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0C5F2C).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    _translate('your_plants', isUrdu),
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _translate('your_plants_collection', isUrdu),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SavedPlantsScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 6),
                        Text(
                          _translate('view_all', isUrdu),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0C5F2C),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: Color(0xFF0C5F2C),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 210,
            child: savedPlants.isEmpty
                ? Center(
              child: Text(
                _translate('no_plants_saved', isUrdu),
                style: TextStyle(fontSize: 16, color: isDark ? Colors.grey[400] : Colors.grey),
              ),
            )
                : ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: savedPlants.take(4).map((diagnosis) {
                final docId = diagnosis['id']?.toString() ?? '';
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: PlantCard(
                    diagnosis: diagnosis,
                    docId: docId,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}