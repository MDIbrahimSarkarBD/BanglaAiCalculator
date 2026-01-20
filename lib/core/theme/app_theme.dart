import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// থিম প্রকার - হালকা, গাঢ়, এবং কাস্টম থিম
enum ThemeType { light, dark, custom }

// অ্যাপ থিম ক্লাস - অ্যাপের সামগ্রিক থিম ব্যবস্থাপনার জন্য
class AppTheme with ChangeNotifier {
  // SharedPreferences কী সমূহ - ডেটা সংরক্ষণের জন্য
  static const String _themeKey = 'theme_key';
  static const String _primaryColorKey = 'primary_color_key';
  static const String _accentColorKey = 'accent_color_key';
  
  // প্রাইভেট ভেরিয়েবল সমূহ - থিম সেটিংস সংরক্ষণের জন্য
  ThemeType _themeType = ThemeType.light;
  Color _primaryColor = Colors.blue;
  Color _accentColor = Colors.blueAccent;
  bool _showNotePopupOnSave = false;

  // গেটার মেথড সমূহ - থিম ডেটা অ্যাক্সেসের জন্য
  ThemeType get themeType => _themeType;
  Color get primaryColor => _primaryColor;
  Color get accentColor => _accentColor;
  bool get showNotePopupOnSave => _showNotePopupOnSave;

  // SharedPreferences থেকে থিম সেটিংস লোড করা
  Future<void> loadThemeFromPrefs() async {
    // সাদা স্ক্রিন সমস্যা ডিবাগ করার জন্য সাময়িকভাবে প্রিফারেন্স লোডিং বন্ধ
    _themeType = ThemeType.light;
    _primaryColor = Colors.blue;
    _accentColor = Colors.blueAccent;
    notifyListeners();
  }

  // SharedPreferences এ থিম সেটিংস সংরক্ষণ করা
  Future<void> _saveThemeToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, _themeType.index);
    await prefs.setInt(_primaryColorKey, _primaryColor.toARGB32());
    await prefs.setInt(_accentColorKey, _accentColor.toARGB32());
  }

  // থিম প্রকার সেট করা (হালকা, গাঢ়, কাস্টম)
  void setThemeType(ThemeType type) {
    _themeType = type;
    _saveThemeToPrefs();
    notifyListeners();
  }

  // কাস্টম থিম রঙ সেট করা
  void setCustomColors({Color? primaryColor, Color? accentColor}) {
    if (primaryColor != null) {
      _primaryColor = primaryColor;
    }
    if (accentColor != null) {
      _accentColor = accentColor;
    }
    _saveThemeToPrefs();
    notifyListeners();
  }

  // নোট সেভ করার সময় পপআপ দেখানোর সেটিং
  void setShowNotePopupOnSave(bool value) {
    _showNotePopupOnSave = value;
    _saveThemeToPrefs();
    notifyListeners();
  }

  // বর্তমান থিম ডেটা পাওয়া
  ThemeData getThemeData() {
    switch (_themeType) {
      case ThemeType.light:
        return _getLightTheme();
      case ThemeType.dark:
        return _getDarkTheme();
      case ThemeType.custom:
        return _getCustomTheme();
    }
  }

  // হালকা থিম কনফিগারেশন
  ThemeData _getLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: Colors.blue,
      colorScheme: ColorScheme.light(
        primary: Colors.blue,
        secondary: Colors.blueAccent,
      ),
      // BanglaFont সঠিকভাবে লোড না হওয়া পর্যন্ত সিস্টেম ফন্ট ব্যবহার
      // fontFamily: 'BanglaFont',
    );
  }

  // গাঢ় থিম কনফিগারেশন
  ThemeData _getDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: Colors.indigo,
      colorScheme: ColorScheme.dark(
        primary: Colors.indigo,
        secondary: Colors.indigoAccent,
      ),
      // BanglaFont সঠিকভাবে লোড না হওয়া পর্যন্ত সিস্টেম ফন্ট ব্যবহার
      // fontFamily: 'BanglaFont',
    );
  }

  // কাস্টম থিম কনফিগারেশন
  ThemeData _getCustomTheme() {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: _primaryColor,
      colorScheme: ColorScheme.light(
        primary: _primaryColor,
        secondary: _accentColor,
      ),
      // BanglaFont সঠিকভাবে লোড না হওয়া পর্যন্ত সিস্টেম ফন্ট ব্যবহার
      // fontFamily: 'BanglaFont',
    );
  }
}