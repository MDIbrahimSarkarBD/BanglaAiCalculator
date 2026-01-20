import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class UpdateNotificationService {
  static final _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  /// Initialize notification plugin
  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings =
    InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _flutterLocalNotificationsPlugin.initialize(initSettings);
  }

  /// Show update notification
  static Future<void> showUpdateNotification({
    required String title,
    required String body,
    VoidCallback? onTap,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'update_channel', // channel id
      'App Updates', // channel name
      channelDescription: 'Notifications for app updates',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails();

    const platformDetails =
    NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _flutterLocalNotificationsPlugin.show(
      0, // notification id
      title,
      body,
      platformDetails,
      payload: 'update', // optional payload
    );
  }
}
