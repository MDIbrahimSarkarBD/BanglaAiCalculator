import 'package:flutter/material.dart';
import '../../features/backup_center/screens/backup_center_screen.dart';
import '../../features/settings/screens/drive_manager_screen.dart';
import '../../features/welcome/screens/welcome_screen.dart';
import '../../features/calculator/screens/calculator_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/ai_integration/screens/ai_screen.dart';
import '../../features/ai_integration/screens/streaming_demo_screen.dart';
import '../../features/todo/screens/todo_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/auth/screens/profile_screen.dart';
import '../../features/settings/screens/permission_settings_screen.dart';

// previous route name
// অ্যাপ রুট ক্লাস - সমস্ত নেভিগেশন রুট ব্যবস্থাপনার জন্য
class AppRoutes {
  // রুট নামসমূহ - অ্যাপের সকল পেজের পথ নির্দেশনা
  static const String welcome = '/welcome';             // স্বাগতম পেজ
  static const String calculator = '/calculator';       // ক্যালকুলেটর পেজ
  static const String history = '/history';             // ইতিহাস পেজ
  static const String ai = '/ai';                       // এআই পেজ
  static const String streamingDemo = '/streaming-demo'; // স্ট্রিমিং ডেমো পেজ
  static const String todo = '/todo';                   // টুডু পেজ
  static const String login = '/login';                 // লগইন পেজ
  static const String signup = '/signup';               // সাইন আপ পেজ
  static const String profile = '/profile';             // প্রোফাইল পেজ
  static const String permissionSettings = '/permission-settings'; // অনুমতি সেটিংস পেজ
  static const String driveManager = '/drive-manager'; // ড্রাইভ ম্যানেজার পেজ
  static const String backup = '/backup'; // ড্রাইভ ম্যানেজার পেজ
  static const String previousRoute = '/previous-route'; // আগের পেজ


  // how to set previousRoute
  // আগের পেজ সেট করার জন্য
  static void setPreviousRoute(BuildContext context, String routeName) {
    Navigator.pushNamed(context, previousRoute, arguments: routeName);
  }

  // previousRoute কে পাওয়ার জন্য
  // আগের পেজ পাওয়ার জন্য
  static String? getPreviousRoute(BuildContext context) {
    final routeArgs = ModalRoute.of(context)?.settings.arguments as String?;
    return routeArgs;
  }

  // previousRoute has previousRoute
  // আগের পেজে আগের পেজ থাকলে সেট করার জন্য
  static void setPreviousRouteToPreviousRoute(BuildContext context) {
    final previousRoute = getPreviousRoute(context);
    if (previousRoute != null) {
      setPreviousRoute(context, previousRoute);
    }
  }

  // previousRoute curent route
  // আগের পেজে বর্তমান পেজ সেট করার জন্য
  static void setCurrentRouteToPreviousRoute(BuildContext context) {
    final previousRoute = getPreviousRoute(context);
    if (previousRoute != null) {
      Navigator.pushNamed(context, previousRoute);
    }
  }
  // boolan chek has previousRoute
  // আগের পেজে আগের পেজ থাকে কিনা চেক করার জন্য
  static bool hasPreviousRoute(BuildContext context) {
    return getPreviousRoute(context) != null;
  }

  // রুট ম্যাপ - রুট নাম এবং সংশ্লিষ্ট উইজেটের সংযোগ
  static Map<String, WidgetBuilder> get routes => {
        welcome: (context) => const WelcomeScreen(), // স্বাগতম স্ক্রিন
        calculator: (context) => const CalculatorScreen(), // ক্যালকুলেটর স্ক্রিন
        history: (context) => const HistoryScreen(), // ইতিহাস স্ক্রিন
        ai: (context) => const AIScreen(), // এআই স্ক্রিন
        streamingDemo: (context) => const StreamingDemoScreen(), // স্ট্রিমিং ডেমো স্ক্রিন
        todo: (context) => const TodoScreen(), // টুডু স্ক্রিন
        login: (context) => const LoginScreen(), // লগইন স্ক্রিন
        signup: (context) => const SignupScreen(), // সাইন আপ স্ক্রিন
        profile: (context) => const ProfileScreen(), // প্রোফাইল স্ক্রিন
        permissionSettings: (context) => const PermissionSettingsScreen(), // অনুমতি সেটিংস স্ক্রিন
        driveManager: (context) => const DriveManagerScreen(), // ড্রাইভ ম্যানেজার স্ক্রিন
        backup: (context) => const BackupCenterScreen(), // ড্রাইভ ম্যানেজার স্ক্রিন
      };
}
