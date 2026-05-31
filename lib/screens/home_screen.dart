import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../services/weather_service.dart';
import '../providers/profile_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/home_page.dart';
import '../widgets/scan/scan_page.dart';
import '../widgets/navigation/sidebar_drawer.dart';
import '../widgets/navigation/bottom_nav_bar.dart';
import '../screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FirebaseService _firebaseService = FirebaseService();

  final List<Map<String, dynamic>> _samplePlants = [
    {
      'name': 'Rose',
      'type': 'Flowering',
      'care': 'Water: Tomorrow\nLight: Full Sun\nFertilizer: Weekly',
      'lastWatered': '2 days ago',
      'health': '95%',
      'color': Colors.red,
      'image': 'https://images.unsplash.com/photo-1518536064595-56d43c8c0cf2?w=400&h=300&fit=crop',
    },
    {
      'name': 'Aloe Vera',
      'type': 'Healthy',
      'care': 'Water: Weekly\nLight: Indirect\nFertilizer: Monthly',
      'lastWatered': '4 days ago',
      'health': '100%',
      'color': Colors.green,
      'image': 'https://images.unsplash.com/photo-1598880940080-ff9a29891b85?w=400&h=300&fit=crop',
    },
    {
      'name': 'Snake Plant',
      'type': 'Low Maintenance',
      'care': 'Water: 2 Weeks\nLight: Low\nFertilizer: Rarely',
      'lastWatered': '10 days ago',
      'health': '90%',
      'color': Colors.blue,
      'image': 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=400&h=300&fit=crop',
    },
    {
      'name': 'Basil',
      'type': 'Herb',
      'care': 'Water: Every 2 Days\nLight: Full Sun\nFertilizer: Bi-weekly',
      'lastWatered': 'Yesterday',
      'health': '88%',
      'color': Colors.purple,
      'image': 'https://images.unsplash.com/photo-1553531889-e5867f664769?w=400&h=300&fit=crop',
    },
    {
      'name': 'Lavender',
      'type': 'Aromatic',
      'care': 'Water: Weekly\nLight: Full Sun\nFertilizer: Monthly',
      'lastWatered': '3 days ago',
      'health': '92%',
      'color': Colors.purpleAccent,
      'image': 'https://images.unsplash.com/photo-1562547256-2c5ee93b60b7?w=400&h=300&fit=crop',
    },
    {
      'name': 'Fern',
      'type': 'Indoor',
      'care': 'Water: Every 3 Days\nLight: Shade\nFertilizer: Bi-weekly',
      'lastWatered': 'Yesterday',
      'health': '85%',
      'color': Colors.greenAccent,
      'image': 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=400&h=300&fit=crop',
    },
    {
      'name': 'Cactus',
      'type': 'Desert',
      'care': 'Water: Monthly\nLight: Direct Sun\nFertilizer: Rarely',
      'lastWatered': '15 days ago',
      'health': '98%',
      'color': Colors.orange,
      'image': 'https://images.unsplash.com/photo-1518621715565-ef6b532c0342?w=400&h=300&fit=crop',
    },
    {
      'name': 'Orchid',
      'type': 'Exotic',
      'care': 'Water: Weekly\nLight: Indirect\nFertilizer: Special',
      'lastWatered': '5 days ago',
      'health': '87%',
      'color': Colors.pink,
      'image': 'https://images.unsplash.com/photo-1516048015710-7a3b4c86be43?w=400&h=300&fit=crop',
    },
    {
      'name': 'Mint',
      'type': 'Herb',
      'care': 'Water: Daily\nLight: Partial\nFertilizer: Monthly',
      'lastWatered': 'Today',
      'health': '96%',
      'color': Colors.lightGreen,
      'image': 'https://images.unsplash.com/photo-1598880940080-ff9a29891b85?w=400&h=300&fit=crop',
    },
    {
      'name': 'Jade Plant',
      'type': 'Succulent',
      'care': 'Water: 2 Weeks\nLight: Bright\nFertilizer: Quarterly',
      'lastWatered': '12 days ago',
      'health': '93%',
      'color': Colors.teal,
      'image': 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=400&h=300&fit=crop',
    },
  ];

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'green_guard': return 'GreenGuard';
        case 'logout_failed': return 'Logout failed';
        default: return key;
      }
    } else {
      switch (key) {
        case 'green_guard': return 'گرین گارڈ';
        case 'logout_failed': return 'لاگ آؤٹ ناکام';
        default: return key;
      }
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      await Provider.of<ProfileProvider>(
        context,
        listen: false,
      ).forceReload();
    });
  }

  Future<void> _logout() async {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    try {
      await _firebaseService.signOut();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
              (route) => false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_translate('logout_failed', isUrdu)}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: Text(
          _translate('green_guard', isUrdu),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF0C5F2C),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: Colors.white,
            ),
            onPressed: () {
              themeProvider.toggleTheme();
            },
          ),
        ],
      ),
      drawer: SidebarDrawer(
        onPageChange: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        onLogout: _logout,
        plants: _samplePlants,
      ),
      body: _getCurrentPage(weatherProvider),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _getCurrentPage(WeatherProvider weatherProvider) {
    switch (_currentIndex) {
      case 0:
        return const HomePage();
      case 1:
        return const ScanPage();
      case 2:
        return const ProfileScreen();
      default:
        return const HomePage();
    }
  }
}