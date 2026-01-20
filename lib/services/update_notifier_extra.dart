// lib/services/update_notifier_extra.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

// Optional Firebase: only import if you added firebase_remote_config
// import 'package:firebase_remote_config/firebase_remote_config.dart';

class UpdateNotifierExtra {
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  static const _lastCheckKey = 'last_update_check';
  static const _channelId = 'update_channel';
  static const _channelName = 'App Updates';
  static const _channelDesc = 'Notifications about new app versions';

  /// Configuration options for the notifier
  final bool useRemoteConfig; // fetch version from Firebase Remote Config
  final String? playStoreUrl; // fallback url to open on manual redirect
  final AndroidInitializationSettings? androidInitSettings;
  final DarwinInitializationSettings? iosInitSettings;
  final String notificationIcon; // resource name in mipmap (without extension)
  final bool defaultForceUpdate; // if Remote Config not used, default force setting

  UpdateNotifierExtra._internal({
    required this.useRemoteConfig,
    required this.playStoreUrl,
    required this.androidInitSettings,
    required this.iosInitSettings,
    required this.notificationIcon,
    required this.defaultForceUpdate,
  });

  static UpdateNotifierExtra? _instance;

  /// Initialize singleton instance and notification plugin
  /// [useRemoteConfig] - set true if you will use Firebase Remote Config
  /// [playStoreUrl] - your Play Store link (eg. 'https://play.google.com/store/apps/details?id=com.example.app')
  /// [notificationIcon] - icon name from android/app/src/main/res/mipmap-*/ (e.g. 'ic_stat_myicon') OR use '@mipmap/ic_launcher'
  /// [defaultForceUpdate] - fallback force-update behavior if remote config not available
  static Future<void> init({
    bool useRemoteConfig = false,
    String? playStoreUrl,
    String notificationIcon = '@mipmap/ic_launcher',
    bool defaultForceUpdate = false,
  }) async {
    if (_instance != null) return;
    final androidInit = AndroidInitializationSettings(notificationIcon);
    final iosInit = DarwinInitializationSettings();

    _instance = UpdateNotifierExtra._internal(
      useRemoteConfig: useRemoteConfig,
      playStoreUrl: playStoreUrl,
      androidInitSettings: androidInit,
      iosInitSettings: iosInit,
      notificationIcon: notificationIcon,
      defaultForceUpdate: defaultForceUpdate,
    );

    final initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) async {
        // user tapped notification -> perform update action
        final payload = details.payload;
        await _onNotificationTap(payload);
      },
    );

    // create channel on Android
    if (Platform.isAndroid) {
      final androidChannel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.max,
      );
      await _notifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(androidChannel);
    }

    // Optional: initialize Firebase Remote Config here (if useRemoteConfig)
    // if (useRemoteConfig) {
    //   await Firebase.initializeApp();
    //   // get RemoteConfig instance and set defaults if needed
    // }

    debugPrint('UpdateNotifierExtra initialized (useRemoteConfig=$useRemoteConfig)');
  }

  /// Daily check entrypoint (call from initState)
  /// It will check once per day (SharedPreferences) and if update available, show system notification.
  static Future<void> checkForUpdateDaily({required BuildContext context}) async {
    if (_instance == null) {
      throw Exception('UpdateNotifierExtra.init() must be called before checkForUpdateDaily()');
    }

    final prefs = await SharedPreferences.getInstance();
    final lastCheck = prefs.getString(_lastCheckKey);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (lastCheck == today) return; // already checked today

    try {
      // Determine latest version and force flag
      final currentInfo = await PackageInfo.fromPlatform();
      final currentVersion = currentInfo.version; // ex: "1.2.3"
      final currentBuild = currentInfo.buildNumber; // ex: "3"

      // Get latest info
      final remote = await _fetchLatestVersionInfo();

      final latestVersion = remote['version'] as String?;
      final forceUpdate = remote['force'] as bool? ?? _instance!.defaultForceUpdate;

      debugPrint('Current: $currentVersion($currentBuild), Latest: $latestVersion, force=$forceUpdate');

      // compare semver or simple string compare (you can customize)
      if (latestVersion != null && _isNewerVersion(latestVersion, currentVersion)) {
        // show notification with payload indicating whether it's force update or flexible
        final payload = forceUpdate ? 'force' : 'flexible';
        await _showNotification(
          title: 'New Version Available 🚀',
          body: 'Tap to update to v$latestVersion',
          payload: payload,
        );
      }

    } catch (e) {
      debugPrint('Update check failed: $e');
    } finally {
      await prefs.setString(_lastCheckKey, today);
    }
  }

  /// PRIVATE — fetch latest version info
  /// If useRemoteConfig is true, tries Firebase Remote Config keys:
  ///   'latest_version' (string) and 'force_update' (bool)
  /// Otherwise returns a fallback or null.
  static Future<Map<String, Object?>> _fetchLatestVersionInfo() async {
    if (_instance == null) return {};
    // If user opted to use Firebase Remote Config:
    if (_instance!.useRemoteConfig) {
      try {
        // Uncomment and use if you added firebase_remote_config
        // final rc = FirebaseRemoteConfig.instance;
        // await rc.fetchAndActivate();
        // final latest = rc.getString('latest_version'); // e.g. "1.2.3"
        // final force = rc.getBool('force_update');
        // return {'version': latest, 'force': force};

        // NOTE: the Firebase code is commented to avoid compile errors if firebase not added.
        // If you added firebase_remote_config, uncomment above and remove the fallback below.
      } catch (e) {
        debugPrint('Remote Config fetch failed: $e');
      }
    }

    // FALLBACK: Try Play Store scraping or use _instance!.playStoreUrl to fetch metadata
    // Here we provide a simple fallback: return null version (no action).
    // You can implement an API endpoint that returns {"version":"1.2.3","force":false}
    // and call it here via http.
    return {'version': null, 'force': _instance!.defaultForceUpdate};
  }

  /// PRIVATE — simple semver comparison (major.minor.patch)
  /// returns true if latest > current (naive compare)
  static bool _isNewerVersion(String latest, String current) {
    try {
      final ls = latest.split('.').map((s) => int.tryParse(s) ?? 0).toList();
      final cs = current.split('.').map((s) => int.tryParse(s) ?? 0).toList();
      final len = [ls.length, cs.length].reduce((a, b) => a > b ? a : b);
      for (var i = 0; i < len; i++) {
        final lv = i < ls.length ? ls[i] : 0;
        final cv = i < cs.length ? cs[i] : 0;
        if (lv > cv) return true;
        if (lv < cv) return false;
      }
      return false;
    } catch (e) {
      return latest != current;
    }
  }

  /// PRIVATE — show system notification
  static Future<void> _showNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      styleInformation: const DefaultStyleInformation(true, true),
    );

    final iosDetails = const DarwinNotificationDetails();

    final platform = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(1001, title, body, platform, payload: payload);
  }

  /// PRIVATE — what to do when user taps the notification
  static Future<void> _onNotificationTap(String? payload) async {
    // payload can be 'force' or 'flexible'
    debugPrint('Notification tapped payload=$payload');
    try {
      if (payload == 'force') {
        // Force immediate update (try)
        await InAppUpdate.performImmediateUpdate();
      } else {
        // flexible flow: start flexible update, then complete it
        try {
          await InAppUpdate.startFlexibleUpdate();
          // you might want to show a dialog prompting the user to restart after download
          // After flexible download completes, call completeFlexibleUpdate()
          await InAppUpdate.completeFlexibleUpdate();
        } catch (e) {
          // If flexible fails, fallback to immediate
          debugPrint('Flexible update failed, falling back to immediate: $e');
          await InAppUpdate.performImmediateUpdate();
        }
      }
    } catch (e) {
      debugPrint('Update perform failed: $e');
      // Optionally: open Play Store link if provided
      if (_instance != null && _instance!.playStoreUrl != null) {
        _openPlayStore(_instance!.playStoreUrl!);
      }
    }
  }

  static Future<void> _openPlayStore(String url) async {
    // Use url_launcher in your project to implement this
    // Example (uncomment if you added url_launcher):
    // final uri = Uri.parse(url);
    // if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
    debugPrint('Please open Play Store: $url');
  }
}
