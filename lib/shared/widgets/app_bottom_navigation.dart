import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/navigation_provider.dart';
import '../../core/routes/app_routes.dart';

// অ্যাপ বটম নেভিগেশন - মূল নেভিগেশন বার উইজেট
class AppBottomNavigation extends StatelessWidget {
  final int currentIndex; // বর্তমান সিলেক্টেড ইনডেক্স
  
  const AppBottomNavigation({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context); // ভাষা প্রোভাইডার
    final bool isBangla = languageProvider.isBangla; // বাংলা ভাষা চেক
    
    return BottomNavigationBar(
      currentIndex: currentIndex, // বর্তমান সিলেক্টেড ট্যাব
      type: BottomNavigationBarType.fixed, // ফিক্সড টাইপ নেভিগেশন
      selectedItemColor: Theme.of(context).colorScheme.primary, // সিলেক্টেড আইটেমের রং
      unselectedItemColor: Colors.grey, // আনসিলেক্টেড আইটেমের রং
      items: [
        // ক্যালকুলেটর ট্যাব
        BottomNavigationBarItem(
          icon: const Icon(Icons.calculate),
          label: isBangla ? 'ক্যালকুলেটর' : 'Calculator',
        ),
        // হিস্টোরি ট্যাব
        BottomNavigationBarItem(
          icon: const Icon(Icons.history),
          label: isBangla ? 'হিস্টোরি' : 'History',
        ),
        // এআই ট্যাব
        BottomNavigationBarItem(
          icon: const Icon(Icons.smart_toy),
          label: isBangla ? 'এআই' : 'AI',
        ),
        // টু-ডু ট্যাব
        BottomNavigationBarItem(
          icon: const Icon(Icons.checklist),
          label: isBangla ? 'টু-ডু' : 'To-Do',
        ),
      ],
      onTap: (index) {
        if (index == currentIndex) return; // একই ট্যাবে ক্লিক করলে কিছু করবে না
        
        // নেভিগেশন প্রোভাইডার আপডেট করুন
        final navigationProvider = Provider.of<NavigationProvider>(context, listen: false);
        navigationProvider.updateTabIndex(index);
        
        // ট্যাব অনুযায়ী নেভিগেশন - স্ট্যাক বজায় রাখার জন্য pushReplacementNamed ব্যবহার
        switch (index) {
          case 0:
            _navigateToTab(context, AppRoutes.calculator); // ক্যালকুলেটর পেজে যাওয়া
            break;
          case 1:
            _navigateToTab(context, AppRoutes.history); // হিস্টোরি পেজে যাওয়া
            break;
          case 2:
            _navigateToTab(context, AppRoutes.ai); // এআই পেজে যাওয়া
            break;
          case 3:
            _navigateToTab(context, AppRoutes.todo); // টু-ডু পেজে যাওয়া
            break;
        }
      },
    );
  }

  /// ট্যাব নেভিগেশন হেল্পার মেথড - সঠিক নেভিগেশন স্ট্যাক ব্যবস্থাপনার জন্য
  void _navigateToTab(BuildContext context, String route) {
    // বর্তমান রুট চেক করুন
    final currentRoute = ModalRoute.of(context)?.settings.name;
    
    // যদি একই রুটে থাকেন তাহলে কিছু করবেন না
    if (currentRoute == route) return;
    
    // মূল ট্যাবগুলির মধ্যে নেভিগেশনের জন্য pushReplacementNamed ব্যবহার করুন
    // এটি ব্যাক স্ট্যাক পরিষ্কার রাখে এবং মূল নেভিগেশন প্রবাহ বজায় রাখে
    Navigator.pushReplacementNamed(context, route);
  }
}