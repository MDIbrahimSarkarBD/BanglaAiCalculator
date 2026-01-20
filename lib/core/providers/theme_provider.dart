import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// থিম প্রোভাইডার - অ্যাপের থিম ব্যবস্থাপনার জন্য
class ThemeProvider extends ChangeNotifier {
  final AppTheme _appTheme = AppTheme(); // অ্যাপ থিম ইনস্ট্যান্স
  
  // গেটার মেথডসমূহ - থিম ডেটা অ্যাক্সেসের জন্য
  ThemeData get themeData => _appTheme.getThemeData(); // বর্তমান থিম ডেটা
  ThemeType get themeType => _appTheme.themeType; // থিম প্রকার
  Color get primaryColor => _appTheme.primaryColor; // প্রাথমিক রং
  Color get accentColor => _appTheme.accentColor; // অ্যাকসেন্ট রং

  // ডার্ক মোড চেক করার গেটার
  bool get isDarkMode => _appTheme.themeType == ThemeType.dark;

  // নৎপপআপ দেখানোর সেটিং গেটার
  bool get showNotePopupOnSave => _appTheme.showNotePopupOnSave;

  // প্রোভাইডার ইনিশিয়ালাইজ করার মেথড
  Future<void> initialize() async {
    await _appTheme.loadThemeFromPrefs(); // সংরক্ষিত থিম লোড করা
  }
  
  // থিম প্রকার সেট করার মেথড
  void setThemeType(ThemeType type) {
    _appTheme.setThemeType(type);
    notifyListeners(); // UI আপডেট
  }
  
  // কাস্টম রং সেট করার মেথড
  void setCustomColors({Color? primaryColor, Color? accentColor}) {
    _appTheme.setCustomColors(
      primaryColor: primaryColor,
      accentColor: accentColor,
    );
    notifyListeners();
  }

  // থিম টগল করার মেথড (হালকা/গাঢ়)
  void toggleTheme() {
    if (_appTheme.themeType == ThemeType.light) {
      setThemeType(ThemeType.dark); // গাঢ় থিম সেট করা
    } else {
      setThemeType(ThemeType.light); // হালকা থিম সেট করা
    }
  }

  // নৎপপআপ সেটিং আপডেট করার মেথড
  void setShowNotePopupOnSave(bool value) {
    _appTheme.setShowNotePopupOnSave(value);
    notifyListeners();
  }
}