import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  // Track current language code for display
  String _currentLanguageCode = 'en';

  Locale get locale => _locale;
  String get currentLanguageCode => _currentLanguageCode;

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('app_language');
    if (savedLanguage != null) {
      _locale = Locale(savedLanguage);
      _currentLanguageCode = savedLanguage;
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    _locale = newLocale;
    _currentLanguageCode = newLocale.languageCode;

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', newLocale.languageCode);

    notifyListeners();
  }

  // Helper method to get display language name
  String getDisplayLanguage() {
    return _currentLanguageCode == 'en' ? 'English' : 'Urdu';
  }
}