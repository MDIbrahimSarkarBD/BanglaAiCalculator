import 'package:flutter/material.dart';
import '../routes/app_routes.dart';

/// নেভিগেশন প্রোভাইডার - ট্যাব নেভিগেশন এবং ব্যাক নেভিগেশন ট্র্যাক করার জন্য
class NavigationProvider with ChangeNotifier {
  String _currentRoute = AppRoutes.calculator; // বর্তমান রুট
  String _previousRoute = AppRoutes.calculator; // পূর্ববর্তী রুট
  int _currentTabIndex = 0; // বর্তমান ট্যাব ইনডেক্স
  int _previousTabIndex = 0; // পূর্ববর্তী ট্যাব ইনডেক্স

  // গেটার মেথডস
  String get currentRoute => _currentRoute;
  String get previousRoute => _previousRoute;
  int get currentTabIndex => _currentTabIndex;
  int get previousTabIndex => _previousTabIndex;

  /// রুট আপডেট করার মেথড
  void updateRoute(String newRoute) {
    if (_currentRoute != newRoute) {
      _previousRoute = _currentRoute;
      _currentRoute = newRoute;
      _updateTabIndex(newRoute);
      notifyListeners();
    }
  }

  /// ট্যাব ইনডেক্স আপডেট করার মেথড
  void updateTabIndex(int newIndex) {
    if (_currentTabIndex != newIndex) {
      _previousTabIndex = _currentTabIndex;
      _currentTabIndex = newIndex;
      _updateRouteFromIndex(newIndex);
      notifyListeners();
    }
  }

  /// রুট থেকে ট্যাব ইনডেক্স আপডেট করা
  void _updateTabIndex(String route) {
    switch (route) {
      case AppRoutes.calculator:
        _previousTabIndex = _currentTabIndex;
        _currentTabIndex = 0;
        break;
      case AppRoutes.history:
        _previousTabIndex = _currentTabIndex;
        _currentTabIndex = 1;
        break;
      case AppRoutes.ai:
        _previousTabIndex = _currentTabIndex;
        _currentTabIndex = 2;
        break;
      case AppRoutes.todo:
        _previousTabIndex = _currentTabIndex;
        _currentTabIndex = 3;
        break;
    }
  }

  /// ট্যাব ইনডেক্স থেকে রুট আপডেট করা
  void _updateRouteFromIndex(int index) {
    String newRoute;
    switch (index) {
      case 0:
        newRoute = AppRoutes.calculator;
        break;
      case 1:
        newRoute = AppRoutes.history;
        break;
      case 2:
        newRoute = AppRoutes.ai;
        break;
      case 3:
        newRoute = AppRoutes.todo;
        break;
      default:
        newRoute = AppRoutes.calculator;
    }
    
    if (_currentRoute != newRoute) {
      _previousRoute = _currentRoute;
      _currentRoute = newRoute;
    }
  }

  /// পূর্ববর্তী ট্যাবে ফিরে যাওয়ার রুট পাওয়া
  String getPreviousTabRoute() {
    return _previousRoute;
  }

  /// পূর্ববর্তী ট্যাব ইনডেক্স পাওয়া
  int getPreviousTabIndex() {
    return _previousTabIndex;
  }

  /// মূল ট্যাব কিনা চেক করা
  bool isMainTab(String route) {
    return route == AppRoutes.calculator ||
           route == AppRoutes.history ||
           route == AppRoutes.ai ||
           route == AppRoutes.todo;
  }

  /// ডিবাগ তথ্য প্রিন্ট করা
  void debugPrint() {
    print('NavigationProvider Debug:');
    print('Current Route: $_currentRoute (Tab: $_currentTabIndex)');
    print('Previous Route: $_previousRoute (Tab: $_previousTabIndex)');
  }
}