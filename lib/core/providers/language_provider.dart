import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Language Provider - for managing app language
class LanguageProvider with ChangeNotifier {
  Locale _currentLocale = const Locale('en', 'US'); // Default English language
  static const String _storageKey = 'app_language'; // Storage key - for saving language

  // Constructor - loads saved language
  LanguageProvider() {
    _loadSavedLanguage();
  }

  // Getter for current locale
  Locale get currentLocale => _currentLocale;

  // Method to check if current language is Bangla
  bool get isBangla => _currentLocale.languageCode == 'bn';

  // Method to toggle between Bangla and English
  void toggleLanguage() {
    if (_currentLocale.languageCode == 'bn') {
      _currentLocale = const Locale('en', 'US'); // Set to English
    } else {
      _currentLocale = const Locale('bn', 'BD'); // Set to Bangla
    }
    _saveLanguagePreference(); // Save preference
    notifyListeners(); // Update UI
  }

  // Method to set a specific language
  void setLanguage(String languageCode) {
    String countryCode = languageCode == 'bn' ? 'BD' : 'US'; // Determine country code
    _currentLocale = Locale(languageCode, countryCode);
    _saveLanguagePreference();
    notifyListeners();
  }

  // Private method to load saved language preference
  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? languageCode = prefs.getString(_storageKey);

      if (languageCode != null) {
        String countryCode = languageCode == 'bn' ? 'BD' : 'US';
        _currentLocale = Locale(languageCode, countryCode);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading language preference: $e');
    }
  }

  // Private method to save language preference
  Future<void> _saveLanguagePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, _currentLocale.languageCode);
    } catch (e) {
      debugPrint('Error saving language preference: $e');
    }
  }

// Function to convert English numbers to Bangla and vice versa
  String convertNumbers(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const bengali = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

    if (isBangla) {
      // English to Bangla
      for (int i = 0; i < english.length; i++) {
        input = input.replaceAll(english[i], bengali[i]);
      }
    } else {
      // Bangla to English
      for (int i = 0; i < bengali.length; i++) {
        input = input.replaceAll(bengali[i], english[i]);
      }
    }
    return input;
  }
}