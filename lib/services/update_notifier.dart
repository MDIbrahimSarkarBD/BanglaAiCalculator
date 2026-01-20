import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class UpdateNotifier {
  static final _notifications = FlutterLocalNotificationsPlugin();
  static const _lastCheckKey = 'last_update_check';

  /// Initialize notification plugin
  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings =
    InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _notifications.initialize(initSettings,
        onDidReceiveNotificationResponse: (details) async {
          // User taps the notification
          _performUpdate();
        });
  }

  /// Daily check for update
  static Future<void> checkForUpdate() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCheck = prefs.getString(_lastCheckKey);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (lastCheck == today) return; // already checked today

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        _showNotification();
      }
      await prefs.setString(_lastCheckKey, today);
    } catch (e) {
      debugPrint("Update check failed: $e");
    }
  }

  /// Show system notification
  static Future<void> _showNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'update_channel',
      'App Updates',
      channelDescription: 'Notifications for app updates',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );
    const iosDetails = DarwinNotificationDetails();
    const platformDetails =
    NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      0,
      "New Version Available 🚀",
      "Tap to update the app to the latest version",
      platformDetails,
      payload: 'update',
    );
  }

  /// Perform in-app update
  static Future<void> _performUpdate() async {
    try {
      await InAppUpdate.performImmediateUpdate();
    } catch (e) {
      debugPrint("Update failed: $e");
    }
  }
}
