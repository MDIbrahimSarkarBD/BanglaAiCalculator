import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:bangla_ai_calculator/features/history/models/calculation_history.dart';
import 'package:logging/logging.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';


@pragma('vm:entry-point')
void onDidReceiveBackgroundNotificationResponse(NotificationResponse response) async {
  final Logger logger = Logger('AlarmService');
  logger.info('Background notification received: ${response.payload}');
  if (response.payload != null) {
    // Handle notification tap
    AlarmService._playAlarmSound(response.payload);
  }
}

class AlarmService {
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static final Logger _logger = Logger('AlarmService');
  static const String _scheduledAlarmsKey = 'scheduled_alarms';

  static Future<void> init() async {
    try {
      // Initialize timezone data
      tzdata.initializeTimeZones();
      
      // Set local timezone
      final String timeZoneName = DateTime.now().timeZoneName;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      
      // Request permissions first
      await _requestPermissions();
      
      final AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      final DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      final InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) async {
          if (response.payload != null) {
            AlarmService._playAlarmSound(response.payload);
          }
        },
        onDidReceiveBackgroundNotificationResponse: onDidReceiveBackgroundNotificationResponse,
      );

      // Create notification channels for different types
      await _createNotificationChannels();
      
      // Restore scheduled alarms after app restart
      await _restoreScheduledAlarms();
      
      _logger.info('AlarmService initialized successfully');
    } catch (e) {
      _logger.severe('Error initializing AlarmService: $e');
    }
  }

  static Future<void> scheduleAlarm(CalculationEntry entry) async {
    try {
      if (!entry.isAlarmEnabled || entry.alarmTime == null) {
        _logger.warning('Alarm not enabled or time not set for entry: ${entry.expression}');
        return;
      }

      // Validate alarm time is in the future
      if (entry.alarmTime!.isBefore(DateTime.now())) {
        _logger.warning('Alarm time is in the past: ${entry.alarmTime}');
        throw Exception('Alarm time must be in the future');
      }

      // Check permissions before scheduling
      if (!await _hasRequiredPermissions()) {
        _logger.warning('Missing required permissions for alarm scheduling');
        throw Exception('Missing required permissions');
      }

      // Convert to timezone-aware datetime
      final tz.TZDateTime scheduledDate = tz.TZDateTime.from(
        entry.alarmTime!,
        tz.local,
      );

      final int notificationId = entry.hashCode;

      final AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'alarm_channel',
        'Alarm Notifications',
        channelDescription: 'Critical alarm notifications for calculation reminders.',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]),
        sound: entry.alarmSoundPath != null && entry.alarmSoundPath!.isNotEmpty
            ? RawResourceAndroidNotificationSound(entry.alarmSoundPath!.split('/').last.split('.').first)
            : const RawResourceAndroidNotificationSound('alarm_notification-1'),
        
      // fullScreenIntent removed to comply with Google Play Store policy
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
      );

      final DarwinNotificationDetails iOSPlatformChannelSpecifics =
          DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: entry.alarmSoundPath?.split('/').last ?? './sounds/alarm_notification-1.mp3',
        categoryIdentifier: 'ALARM_CATEGORY',
        interruptionLevel: InterruptionLevel.critical,
      );

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics,
      );

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        notificationId,
        'Alarm: ${entry.name ?? 'Calculation Reminder'}',
        'Time to review your calculation: ${entry.expression} = ${entry.result}',
        scheduledDate,
        platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: jsonEncode({'alarmId': entry.hashCode, 'soundPath': entry.alarmSoundPath}),
      );

      // Save scheduled alarm for persistence
      await _saveScheduledAlarm(entry);
      
      _logger.info('Alarm scheduled successfully for ${entry.expression} at $scheduledDate');
    } catch (e) {
      _logger.severe('Error scheduling alarm: $e');
      rethrow;
    }
  }

  static Future<void> cancelAlarm(int id) async {
    try {
      await _flutterLocalNotificationsPlugin.cancel(id);
      await _removeScheduledAlarm(id);
      _logger.info('Alarm cancelled successfully: $id');
    } catch (e) {
      _logger.severe('Error cancelling alarm: $e');
    }
  }

  static Future<void> _playAlarmSound(String? payload) async {
    try {
      if (payload != null && payload.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(payload);
        final String? soundPath = data['soundPath'];
        
        if (soundPath != null && soundPath.isNotEmpty) {
          // Ensure the sound path starts with sounds/ if it doesn't already
          String assetPath = soundPath;
          if (!assetPath.startsWith('sounds/')) {
            assetPath = 'sounds/$assetPath';
          }
          await _audioPlayer.play(AssetSource(assetPath));
        } else {
          // Play default alarm sound
          await _audioPlayer.play(AssetSource('sounds/alarm_notification-1.mp3'));
        }
      } else {
        // Play default alarm sound when no payload
        await _audioPlayer.play(AssetSource('sounds/alarm_notification-1.mp3'));
      }
    } catch (e) {
      _logger.severe('Error playing alarm sound: $e');
      // Fallback to system notification sound
    }
  }

  static Future<void> stopAlarmSound() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      _logger.severe('Error stopping alarm sound: $e');
    }
  }

  // Permission handling methods
  /// Request necessary permissions for alarms and notifications
  /// For UI-based permission requests, use PermissionManager.requestNotificationPermission(context)
  static Future<void> _requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        // Request notification permission
        if (await Permission.notification.isDenied) {
          await Permission.notification.request();
        }
        
        // Request exact alarm permission (Android 12+)
        if (await Permission.scheduleExactAlarm.isDenied) {
          await Permission.scheduleExactAlarm.request();
        }
        
        // Request other permissions
        // await Permission.ignoreBatteryOptimizations.request();
      }
    } catch (e) {
      _logger.severe('Error requesting permissions: $e');
    }
  }

  static Future<bool> _hasRequiredPermissions() async {
    try {
      if (Platform.isAndroid) {
        final notificationStatus = await Permission.notification.status;
        final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
        // final batteryOptimizationStatus = await Permission.ignoreBatteryOptimizations.status;
        
        return notificationStatus.isGranted && 
               (exactAlarmStatus.isGranted || exactAlarmStatus.isLimited); 
               // && batteryOptimizationStatus.isGranted;
      }
      return true; // iOS permissions are handled during initialization
    } catch (e) {
      _logger.severe('Error checking permissions: $e');
      return false;
    }
  }

  // Notification channel creation
  static Future<void> _createNotificationChannels() async {
    try {
      if (Platform.isAndroid) {
        const AndroidNotificationChannel alarmChannel = AndroidNotificationChannel(
          'alarm_channel',
          'Alarm Notifications',
          description: 'Critical alarm notifications for calculation reminders.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );

        const AndroidNotificationChannel reminderChannel = AndroidNotificationChannel(
          'reminder_channel',
          'Reminder Notifications',
          description: 'Gentle reminder notifications for calculations.',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );

        await _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(alarmChannel);

        await _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(reminderChannel);
      }
    } catch (e) {
      _logger.severe('Error creating notification channels: $e');
    }
  }

  // Alarm persistence methods
  static Future<void> _saveScheduledAlarm(CalculationEntry entry) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> scheduledAlarms = prefs.getStringList(_scheduledAlarmsKey) ?? [];
      
      final alarmData = {
        'id': entry.hashCode,
        'expression': entry.expression,
        'result': entry.result,
        'name': entry.name,
        'alarmTime': entry.alarmTime?.toIso8601String(),
        'alarmSoundPath': entry.alarmSoundPath,
        'isAlarmEnabled': entry.isAlarmEnabled,
      };
      
      // Remove existing entry if present
      scheduledAlarms.removeWhere((alarm) {
        final data = jsonDecode(alarm);
        return data['id'] == entry.hashCode;
      });
      
      // Add new entry
      scheduledAlarms.add(jsonEncode(alarmData));
      await prefs.setStringList(_scheduledAlarmsKey, scheduledAlarms);
    } catch (e) {
      _logger.severe('Error saving scheduled alarm: $e');
    }
  }

  static Future<void> _removeScheduledAlarm(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> scheduledAlarms = prefs.getStringList(_scheduledAlarmsKey) ?? [];
      
      scheduledAlarms.removeWhere((alarm) {
        final data = jsonDecode(alarm);
        return data['id'] == id;
      });
      
      await prefs.setStringList(_scheduledAlarmsKey, scheduledAlarms);
    } catch (e) {
      _logger.severe('Error removing scheduled alarm: $e');
    }
  }

  static Future<void> _restoreScheduledAlarms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> scheduledAlarms = prefs.getStringList(_scheduledAlarmsKey) ?? [];
      
      for (final alarmString in scheduledAlarms) {
        final alarmData = jsonDecode(alarmString);
        final alarmTime = DateTime.parse(alarmData['alarmTime']);
        
        // Only restore future alarms
        if (alarmTime.isAfter(DateTime.now())) {
          final entry = CalculationEntry(
            expression: alarmData['expression'],
            result: alarmData['result'],
            timestamp: DateTime.now(),
            name: alarmData['name'],
            alarmTime: alarmTime,
            alarmSoundPath: alarmData['alarmSoundPath'],
            isAlarmEnabled: alarmData['isAlarmEnabled'] ?? false,
          );
          
          await scheduleAlarm(entry);
        } else {
          // Remove expired alarms
          await _removeScheduledAlarm(alarmData['id']);
        }
      }
      
      _logger.info('Restored ${scheduledAlarms.length} scheduled alarms');
    } catch (e) {
      _logger.severe('Error restoring scheduled alarms: $e');
    }
  }

  // Get all pending notifications
  static Future<List<PendingNotificationRequest>> getPendingAlarms() async {
    try {
      return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
    } catch (e) {
      _logger.severe('Error getting pending alarms: $e');
      return [];
    }
  }

  // Cancel all alarms
  static Future<void> cancelAllAlarms() async {
    try {
      await _flutterLocalNotificationsPlugin.cancelAll();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_scheduledAlarmsKey);
      _logger.info('All alarms cancelled');
    } catch (e) {
      _logger.severe('Error cancelling all alarms: $e');
    }
  }
}
