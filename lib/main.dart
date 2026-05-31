import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:background_fetch/background_fetch.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:greenguard/services/network_service.dart';
import 'package:greenguard/services/weather_service.dart';
import 'package:greenguard/services/notification_service.dart';
import 'package:greenguard/services/background_service.dart' as bg;

import 'package:greenguard/providers/profile_provider.dart';
import 'package:greenguard/providers/task_provider.dart';
import 'package:greenguard/providers/theme_provider.dart';
import 'package:greenguard/providers/locale_provider.dart';

import 'package:greenguard/theme/app_theme.dart';

import 'package:greenguard/screens/home_screen.dart';
import 'package:greenguard/screens/login_screen.dart';
import 'package:greenguard/screens/signup_screen.dart';
import 'package:greenguard/screens/splash_screen.dart';
import 'package:greenguard/screens/onboarding_screen1.dart';
import 'package:greenguard/screens/onboarding_screen2.dart';
import 'package:greenguard/screens/onboarding_screen3.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // FIREBASE INIT
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyB-iqr-XZVsW929PNvKHEEv2Z3KMmU4VK4",
        appId: "1:81945026806:android:ba4eab993b6b750d028cd7",
        messagingSenderId: "81945026806",
        projectId: "greenguard-2025",
        storageBucket: "greenguard-2025.firebasestorage.app",
      ),
    );

    debugPrint("✅ Firebase initialized");
  } catch (e) {
    debugPrint("❌ Firebase Init Error: $e");
  }

  // NOTIFICATION SERVICE
  try {
    await NotificationService.initialize();
    debugPrint("✅ Notification initialized");
  } catch (e) {
    debugPrint("❌ Notification Error: $e");
  }

  // NETWORK SERVICE
  try {
    final networkService = NetworkService();

    networkService.startListening();

    await networkService.checkNow();

    debugPrint("✅ Network Service initialized");
  } catch (e) {
    debugPrint("❌ Network Service Error: $e");
  }

  // BACKGROUND FETCH
  try {
    BackgroundFetch.registerHeadlessTask(bg.callbackDispatcher);

    await BackgroundFetch.configure(
      BackgroundFetchConfig(
        minimumFetchInterval: 15,
        stopOnTerminate: false,
        enableHeadless: true,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresStorageNotLow: false,
        requiresDeviceIdle: false,
        requiredNetworkType: NetworkType.ANY,
      ),
          (String taskId) async {
        debugPrint('🔔 Background Fetch Event: $taskId');

        await bg.executeBackgroundTask();

        BackgroundFetch.finish(taskId);
      },
          (String taskId) async {
        debugPrint('⏰ Background Fetch Timeout: $taskId');

        BackgroundFetch.finish(taskId);
      },
    );

    debugPrint("✅ Background Fetch Configured");
  } catch (e) {
    debugPrint("❌ Background Fetch Error: $e");
  }

  runApp(const MyRootApp());
}

class MyRootApp extends StatelessWidget {
  const MyRootApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherProvider()..loadSavedCity(),
        ),

        ChangeNotifierProvider(
          create: (_) => ProfileProvider(),
        ),

        ChangeNotifierProvider(
          create: (_) => TaskProvider(),
        ),

        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),

        ChangeNotifierProvider(
          create: (_) => LocaleProvider(),
        ),
      ],
      child: const MyApp(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'GreenGuard',

          locale: localeProvider.locale,

          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,

          themeMode: themeProvider.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,

          home: FirebaseAuth.instance.currentUser != null
              ? const HomeScreen()
              : const SplashScreen(),

          routes: {
            '/onboarding1': (context) => const OnboardingScreen1(),

            '/onboarding2': (context) => const OnboardingScreen2(),

            '/onboarding3': (context) => const OnboardingScreen3(),

            '/login': (context) => const LoginScreen(),

            '/signup': (context) => const SignupScreen(),

            '/home': (context) => const HomeScreen(),
          },
        );
      },
    );
  }
}