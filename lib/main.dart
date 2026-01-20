// 🚀 Main file for the Bangla AI Calculator app
// This file initializes the app and sets up the main UI

import 'dart:io';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:bangla_ai_calculator/services/update_checker.dart';
import 'package:flutter/services.dart';
import 'package:bangla_ai_calculator/features/splash/screens/splash_screen.dart';
import 'package:bangla_ai_calculator/services/update_notifier.dart';
import 'package:bangla_ai_calculator/services/update_notifier_extra.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

// 🔥 Core provider imports
import 'core/providers/calculator_display_provider.dart';
import 'core/providers/history_provider.dart';
import 'core/providers/language_provider.dart';
import 'core/providers/navigation_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/todo_provider.dart';

// 🛣️ Routing system
import 'core/routes/app_routes.dart';

// 🔧 Utility services
import 'firebase_options.dart';
import 'utils/helpers/sound_manager.dart';
import 'utils/services/alarm_service.dart';
import 'utils/services/notification_service.dart';

// 🌍 Global navigator key - for navigating from anywhere in the app
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// 📱 Main entry point of the application
/// All services are initialized here and the app is launched
///
void main() async {
  // ✅ Initialize Flutter binding - required for async operations
  WidgetsFlutterBinding.ensureInitialized();

// 🚨 Enable edge-to-edge mode (solves Android 15 warning)
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // 🎨 Set default system UI style (for edge-to-edge)
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // 📱 Try to set a high refresh rate (optional, for better performance)
  try {
    if (Platform.isAndroid) {
      await FlutterDisplayMode.setHighRefreshRate();
      debugPrint('✅ High refresh rate set successfully');
    }


  } catch (e) {
    debugPrint('❌ Failed to set high refresh rate: $e');
  }

  // Optional: If using Firebase Remote Config, initialize Firebase before init()
  await UpdateNotifierExtra.init(
    useRemoteConfig: true, // if you use Firebase Remote Config
    playStoreUrl: 'https://play.google.com/store/apps/details?id=com.niteihobe.bangla_ai_calculator',
    notificationIcon: '@mipmap/ic_launcher', // or custom mipmap name
    defaultForceUpdate: false,
  );

  await UpdateNotifier.init();
  // 💻 Initialize sqflite database factory for desktop or web
  if (kIsWeb) {
    // Use FFI web factory for the web platform
    databaseFactory = databaseFactoryFfiWeb;
  } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    // Initialize FFI for desktop platforms
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

  }

  // 🔥 Initialize Firebase - for authentication
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🔊 Initialize sound manager - for button click sounds
  final soundManager = SoundManager();
  try {
    await soundManager.initialize();
    debugPrint('✅ Sound manager initialized successfully');
  } catch (e) {
    debugPrint('❌ Sound manager initialization failed: $e');
  }

  // 🔔 Initialize notification service - for reminders
  try {
    await NotificationService.init(navigatorKey);
    debugPrint('✅ Notification service initialized successfully');
  } catch (e) {
    debugPrint('❌ Notification service initialization failed: $e');
  }

  // ⏰ Initialize alarm service - for timed alarms
  try {
    await AlarmService.init();
    debugPrint('✅ Alarm service initialized successfully');
  } catch (e) {
    debugPrint('❌ Alarm service initialization failed: $e');
  }

  // 🎨 Initialize theme provider - for dark/light mode
  final themeProvider = ThemeProvider();
  try {
    await themeProvider.initialize();
    debugPrint('✅ Theme provider initialized successfully');
  } catch (e) {
    debugPrint('❌ Theme provider initialization failed: $e');
  }

  // ✨ Provider instances
  final calculatorDisplayProvider = CalculatorDisplayProvider();
  final todoProvider = TodoProvider();
  final historyProvider = HistoryProvider();
  final languageProvider = LanguageProvider();
  final navigationProvider = NavigationProvider();

  // 🚀 Launch the application
  runApp(
    MainApp(
      soundManager: soundManager,
      themeProvider: themeProvider,
      calculatorDisplayProvider: calculatorDisplayProvider,
      todoProvider: todoProvider,
      historyProvider: historyProvider,
      languageProvider: languageProvider,
      navigationProvider: navigationProvider,
    ),
  );
}

/// 🏠 Main application widget
/// This class manages all providers and themes of the app
class MainApp extends StatefulWidget {
  final ThemeProvider themeProvider;
  final SoundManager soundManager;
  final CalculatorDisplayProvider calculatorDisplayProvider;
  final TodoProvider todoProvider;
  final HistoryProvider historyProvider;
  final LanguageProvider languageProvider;
  final NavigationProvider navigationProvider;

  const MainApp({
    super.key,
    required this.themeProvider,
    required this.soundManager,
    required this.calculatorDisplayProvider,
    required this.todoProvider,
    required this.historyProvider,
    required this.languageProvider,
    required this.navigationProvider,
  });

  @override
  State<MainApp> createState() => _MainAppState();
}

/// 📋 Main app state class
/// Manages app lifecycle and resource management
class _MainAppState extends State<MainApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // ✅ Check for update with language preference
    AppUpdateChecker.checkForUpdate(
      context, 
      isBangla: widget.languageProvider.isBangla
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.soundManager.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        widget.soundManager.resumeAll();
        debugPrint('📱 App came to the foreground - sound resumed');
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        widget.soundManager.pauseAll();
        debugPrint('📱 App state changed ($state) - sound paused');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.themeProvider),
        ChangeNotifierProvider.value(value: widget.calculatorDisplayProvider),
        ChangeNotifierProvider.value(value: widget.todoProvider),
        ChangeNotifierProvider.value(value: widget.historyProvider),
        ChangeNotifierProvider.value(value: widget.languageProvider),
        ChangeNotifierProvider.value(value: widget.navigationProvider),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, _) {
          return WillPopScope(
            onWillPop: () async {
              final shouldPop = await showDialog<bool>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text('Exit App'),
                    content: const Text('Do you want to exit the app?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('No'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Yes'),
                      ),
                    ],
                  );
                },
              );
              return shouldPop ?? false;
            },
            child: MaterialApp(
              navigatorKey: navigatorKey,
              title: languageProvider.isBangla
                  ? 'বাংলা এআই ক্যালকুলেটর'
                  : 'Bangla AI Calculator',
              theme: themeProvider.themeData,
              debugShowCheckedModeBanner: false,
              home: const SplashScreen(),
              routes: AppRoutes.routes,
              locale: languageProvider.currentLocale,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('bn', 'BD'),
                Locale('en', 'US'),
              ],
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaleFactor:
                        MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.3),
                  ),
                  child: child!,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
