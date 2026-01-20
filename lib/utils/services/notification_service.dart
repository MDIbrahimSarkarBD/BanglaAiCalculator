import 'package:bangla_ai_calculator/core/providers/history_provider.dart';
import 'package:bangla_ai_calculator/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:bangla_ai_calculator/features/history/models/calculation_history.dart';
import 'package:logging/logging.dart';
import '../permission_manager.dart';


@pragma('vm:entry-point')
void onDidReceiveBackgroundReminderResponse(NotificationResponse response) async {
  final Logger logger = Logger('NotificationService');
  logger.info('Background reminder notification received: ${response.payload}');
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static final Logger _logger = Logger('NotificationService');
  static bool _isInitialized = false;
  static GlobalKey<NavigatorState>? _navigatorKey;

  static Future<void> init(GlobalKey<NavigatorState> navigatorKey) async {
    if (_isInitialized) return;
    
    _navigatorKey = navigatorKey;
    tzdata.initializeTimeZones();
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        _logger.info('Reminder notification tapped: ${response.payload}');
        if (response.payload != null && response.payload!.startsWith('history_item')) {
          final String timestamp = response.payload!.split('_').last;
          final context = _navigatorKey?.currentContext;
          if (context != null) {
            Provider.of<HistoryProvider>(context, listen: false).activateReminder(timestamp);
            _navigatorKey?.currentState?.pushNamed(AppRoutes.history, arguments: timestamp);
          }
        }
      },
      onDidReceiveBackgroundNotificationResponse: onDidReceiveBackgroundReminderResponse,
    );

    const AndroidNotificationChannel reminderChannel = AndroidNotificationChannel(
      'reminder_channel', // id
      'Reminder Notifications', // title
      description: 'This channel is used for calculation reminder notifications.', // description
      importance: Importance.high,
      playSound: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(reminderChannel);

    _isInitialized = true;
    _logger.info('NotificationService initialized successfully');
  }

  static Future<void> scheduleReminderNotification(CalculationEntry entry) async {
    if (!_isInitialized) {
      _logger.warning('NotificationService not initialized');
      if (!_isInitialized) {
        throw Exception('Failed to initialize NotificationService');
      }
    }

    if (entry.reminderTime == null) {
      _logger.warning('No reminder time set for entry: ${entry.expression}');
      return;
    }

    if (entry.reminderTime!.isBefore(DateTime.now())) {
      _logger.warning('Reminder time is in the past: ${entry.reminderTime}');
      throw Exception('Reminder time must be in the future');
    }

    try {
       if (tz.local.name.isEmpty) {
         final String timeZoneName = DateTime.now().timeZoneName;
         tz.setLocalLocation(tz.getLocation(timeZoneName));
       }

       final tz.TZDateTime scheduledDate = tz.TZDateTime.from(
         entry.reminderTime!,
         tz.local,
       );

       if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
         _logger.warning('Cannot schedule reminder: scheduled time is in the past');
         throw Exception('Scheduled time is in the past');
       }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'reminder_channel',
      'Reminder Notifications',
      channelDescription: 'This channel is used for calculation reminder notifications.',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

      final String title = 'Calculation Reminder: ${entry.name ?? 'Untitled'}';
      String body = 'Don\'t forget to review: ${entry.expression} = ${entry.result}';
      
      if (entry.note != null && entry.note!.isNotEmpty) {
        body = body + '\nNote: ${entry.note}';
      }

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        _generateReminderId(entry), 
        title,
        body,
        scheduledDate,
        platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'history_item_${entry.timestamp.millisecondsSinceEpoch}',
      );

      _logger.info('Reminder scheduled successfully for ${entry.name ?? entry.expression} at $scheduledDate');
    } catch (e) {
      _logger.severe('Error scheduling reminder notification: $e');
      rethrow;
    }
  }

  static Future<void> cancelReminderNotification(CalculationEntry entry) async {
    if (!_isInitialized) {
    }

    try {
      final int reminderId = _generateReminderId(entry);
      await _flutterLocalNotificationsPlugin.cancel(reminderId);
      _logger.info('Reminder cancelled for ${entry.name ?? entry.expression}');
    } catch (e) {
      _logger.severe('Error cancelling reminder notification: $e');
      rethrow;
    }
  }

  static Future<void> showImmediateNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isInitialized) {
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'reminder_channel',
      'Reminder Notifications',
      channelDescription: 'This channel is used for calculation reminder notifications.',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    try {
      await _flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        platformChannelSpecifics,
        payload: payload,
      );
      _logger.info('Immediate notification shown: $title');
    } catch (e) {
      _logger.severe('Error showing immediate notification: $e');
      rethrow;
    }
  }

  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_isInitialized) {
    }
    
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  static Future<void> cancelAllNotifications() async {
    if (!_isInitialized) {
    }
    
    await _flutterLocalNotificationsPlugin.cancelAll();
    _logger.info('All notifications cancelled');
  }

  static int _generateReminderId(CalculationEntry entry) {
    return (entry.timestamp.millisecondsSinceEpoch.toString() + '_reminder').hashCode;
  }

  static Future<bool> requestPermissions() async {
    if (!_isInitialized) {
    }

    return await PermissionManager.hasNotificationPermission();
  }
}
