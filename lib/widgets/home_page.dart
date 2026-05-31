import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/weather_service.dart';
import '../services/saved_plants_service.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/profile_provider.dart';
import 'weather/weather_section.dart';
import 'profile/profile_header.dart';
import 'actions/plant_scan_card.dart';
import 'actions/quick_actions_section.dart';
import 'plants/plant_list_section.dart';
import '../screens/my_plants_gallery.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final weatherProvider = Provider.of<WeatherProvider>(context);
    Provider.of<ProfileProvider>(context);
    Provider.of<LocaleProvider>(context);

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: SavedPlantsService.getSavedPlantsStream(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final savedPlants = snapshot.data!;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProfileHeader(),
                const SizedBox(height: 25),
                const QuickActionsSection(),
                const SizedBox(height: 15),
                const PlantScanCard(),
                const SizedBox(height: 25),
                PlantListSection(
                  savedPlants: savedPlants,
                ),
                const SizedBox(height: 20),

                MyPlantsGallery(),

                const SizedBox(height: 20),
                WeatherSection(
                  weatherProvider: weatherProvider,
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        );
      },
    );
  }
}