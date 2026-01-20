import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/navigation_provider.dart';
import '../../core/routes/app_routes.dart';

/// ব্যাক নেভিগেশন হ্যান্ডলার - সামঞ্জস্যপূর্ণ ব্যাক নেভিগেশন আচরণের জন্য
class BackNavigationHandler extends StatelessWidget {
  final Widget child;
  final bool isMainScreen; // মূল স্ক্রিন কিনা (ক্যালকুলেটর, হিস্টোরি, এআই, টুডু)
  final bool showExitConfirmation; // অ্যাপ থেকে বের হওয়ার সময় নিশ্চিতকরণ দেখাবে কিনা
  final VoidCallback? onBackPressed; // কাস্টম ব্যাক প্রেস হ্যান্ডলার
  final String? customBackRoute; // কাস্টম ব্যাক রুট
  
  const BackNavigationHandler({
    super.key,
    required this.child,
    this.isMainScreen = false,
    this.showExitConfirmation = false,
    this.onBackPressed,
    this.customBackRoute,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // কাস্টম হ্যান্ডলিং এর জন্য false
      onPopInvoked: (didPop) async {
        // didPop false হলেই আমাদের custom handler চালাতে হবে
        if (!didPop) {
          await _handleBackNavigation(context);
        }
      },
      child: child,
    );
  }

  /// ব্যাক নেভিগেশন হ্যান্ডল করার মূল ফাংশন
  Future<void> _handleBackNavigation(BuildContext context) async {
    // কাস্টম ব্যাক প্রেস হ্যান্ডলার থাকলে তা চালান
    if (onBackPressed != null) {
      onBackPressed!();
      return;
    }

    // কাস্টম ব্যাক রুট থাকলে সেখানে যান
    if (customBackRoute != null) {
      Navigator.pushReplacementNamed(context, customBackRoute!);
      return;
    }

    // মূল স্ক্রিনে থাকলে এবং এক্সিট কনফার্মেশন চালু থাকলে
    if (isMainScreen && showExitConfirmation) {
      final shouldExit = await _showExitConfirmationDialog(context);
      if (shouldExit) {
        SystemNavigator.pop(); // অ্যাপ বন্ধ করুন
      }
      return;
    }

    // মূল স্ক্রিনে থাকলে স্মার্ট ব্যাক নেভিগেশন
    if (isMainScreen) {
      final navigationProvider = Provider.of<NavigationProvider>(context, listen: false);
      final currentRoute = ModalRoute.of(context)?.settings.name;
      final previousRoute = navigationProvider.getPreviousTabRoute();
      
      // যদি পূর্ববর্তী রুট আছে এবং বর্তমান রুট থেকে আলাদা হয়
      if (previousRoute != currentRoute && 
          navigationProvider.isMainTab(previousRoute)) {
        // পূর্ববর্তী ট্যাবে ফিরে যান
        navigationProvider.updateRoute(previousRoute);
        Navigator.pushReplacementNamed(context, previousRoute);
        return;
      }
      
      // যদি ক্যালকুলেটরে না থাকেন তাহলে ক্যালকুলেটরে যান
      if (currentRoute != AppRoutes.calculator) {
        navigationProvider.updateRoute(AppRoutes.calculator);
        Navigator.pushReplacementNamed(context, AppRoutes.calculator);
      } else {
        // ক্যালকুলেটরে থাকলে এক্সিট কনফার্মেশন দেখান
        final shouldExit = await _showExitConfirmationDialog(context);
        if (shouldExit) {
          SystemNavigator.pop();
        }
      }
      return;
    }

    // সাধারণ ব্যাক নেভিগেশন
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      // যদি পপ করা না যায় তাহলে ক্যালকুলেটরে যান
      final navigationProvider = Provider.of<NavigationProvider>(context, listen: false);
      navigationProvider.updateRoute(AppRoutes.calculator);
      Navigator.pushReplacementNamed(context, AppRoutes.calculator);
    }
  }

  /// অ্যাপ থেকে বের হওয়ার নিশ্চিতকরণ ডায়ালগ
  Future<bool> _showExitConfirmationDialog(BuildContext context) async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final bool isBangla = languageProvider.isBangla;

    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            isBangla ? 'অ্যাপ বন্ধ করুন' : 'Exit App',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          content: Text(
            isBangla 
              ? 'আপনি কি সত্যিই অ্যাপ থেকে বের হতে চান?' 
              : 'Do you really want to exit the app?',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                isBangla ? 'না' : 'No',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                isBangla ? 'হ্যাঁ' : 'Yes',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        );
      },
    ) ?? false;
  }
}

/// ব্যাক নেভিগেশন হেল্পার ক্লাস - সাধারণ নেভিগেশন ফাংশনের জন্য
class BackNavigationHelper {
  /// নিরাপদ ব্যাক নেভিগেশন - স্ট্যাক চেক করে
  static void safeGoBack(BuildContext context, {String? fallbackRoute}) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(
        context, 
        fallbackRoute ?? AppRoutes.calculator,
      );
    }
  }

  /// মূল স্ক্রিনে নেভিগেট করুন
  static void goToMainScreen(BuildContext context, String route) {
    Navigator.pushReplacementNamed(context, route);
  }

  /// নতুন স্ক্রিনে নেভিগেট করুন (স্ট্যাকে রাখুন)
  static void navigateToScreen(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }

  /// স্ক্রিন রিপ্লেস করুন
  static void replaceScreen(BuildContext context, String route) {
    Navigator.pushReplacementNamed(context, route);
  }

  /// সমস্ত স্ক্রিন ক্লিয়ার করে নতুন স্ক্রিনে যান
  static void clearAndNavigate(BuildContext context, String route) {
    Navigator.pushNamedAndRemoveUntil(
      context, 
      route, 
      (Route<dynamic> route) => false,
    );
  }
}