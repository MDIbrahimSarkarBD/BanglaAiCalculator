import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io';
import 'package:logging/logging.dart';

/// Manages all permission requests with user-friendly dialogs and feedback
class PermissionManager {
  static final Logger _logger = Logger('PermissionManager');
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = 
      FlutterLocalNotificationsPlugin();

  /// Request notification permissions with user-friendly dialog
  static Future<bool> requestNotificationPermission(BuildContext context) async {
    try {
      // Check current permission status
      final currentStatus = await _getNotificationPermissionStatus();
      
      if (currentStatus == PermissionStatus.granted) {
        return true;
      }

      // Show explanation dialog first
      if (!context.mounted) return false;
      final shouldRequest = await _showPermissionExplanationDialog(context);
      if (!shouldRequest) {
        return false;
      }

      // Request permission
      final result = await _requestNotificationPermissionInternal();
      
      // Show result feedback
      if (context.mounted) {
        await _showPermissionResultDialog(context, result);
      }
      
      return result;
    } catch (e) {
      _logger.severe('Error requesting notification permission: $e');
      if (context.mounted) {
        await _showErrorDialog(context, e.toString());
      }
      return false;
    }
  }

  /// Get current notification permission status
  static Future<PermissionStatus> _getNotificationPermissionStatus() async {
    if (Platform.isAndroid) {
      return await Permission.notification.status;
    } else {
      // For iOS, check through the notifications plugin
      final bool? result = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: false,
            badge: false,
            sound: false,
          );
      return result == true ? PermissionStatus.granted : PermissionStatus.denied;
    }
  }

  /// Internal method to request notification permission
  static Future<bool> _requestNotificationPermissionInternal() async {
    if (Platform.isAndroid) {
      // Request Android notification permission
      final status = await Permission.notification.request();
      
      // Also request exact alarm permission for Android 12+
      if (status.isGranted) {
        final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
        if (exactAlarmStatus.isDenied) {
          await Permission.scheduleExactAlarm.request();
        }
      }
      
      return status.isGranted;
    } else {
      // Request iOS notification permission
      final bool? result = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return result ?? false;
    }
  }

  /// Show explanation dialog before requesting permission
  static Future<bool> _showPermissionExplanationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.notifications, color: Colors.blue),
              SizedBox(width: 8),
              Text('নোটিফিকেশন অনুমতি'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'এই অ্যাপটি নিম্নলিখিত কারণে নোটিফিকেশন অনুমতি প্রয়োজন:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.alarm, size: 20, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(child: Text('ক্যালকুলেশন অ্যালার্ম এবং রিমাইন্ডার')),
                ],
              ),
              SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.schedule, size: 20, color: Colors.green),
                  SizedBox(width: 8),
                  Expanded(child: Text('নির্ধারিত সময়ে গুরুত্বপূর্ণ বিজ্ঞপ্তি')),
                ],
              ),
              SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.backup, size: 20, color: Colors.purple),
                  SizedBox(width: 8),
                  Expanded(child: Text('ডেটা ব্যাকআপ এবং সিঙ্ক আপডেট')),
                ],
              ),
              SizedBox(height: 16),
              Text(
                'আপনি যেকোনো সময় সেটিংস থেকে এই অনুমতি পরিবর্তন করতে পারেন।',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('পরে করব'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('অনুমতি দিন'),
            ),
          ],
        );
      },
    ) ?? false;
  }

  /// Show result dialog after permission request
  static Future<void> _showPermissionResultDialog(BuildContext context, bool granted) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                granted ? Icons.check_circle : Icons.error,
                color: granted ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(granted ? 'অনুমতি প্রদান সফল' : 'অনুমতি প্রত্যাখ্যাত'),
            ],
          ),
          content: Text(
            granted
                ? 'নোটিফিকেশন অনুমতি সফলভাবে প্রদান করা হয়েছে। এখন আপনি অ্যালার্ম এবং রিমাইন্ডার ব্যবহার করতে পারবেন।'
                : 'নোটিফিকেশন অনুমতি প্রত্যাখ্যাত হয়েছে। অ্যালার্ম এবং রিমাইন্ডার কাজ নাও করতে পারে। আপনি সেটিংস থেকে পরে এই অনুমতি দিতে পারেন।',
          ),
          actions: [
            if (!granted)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  openAppSettings();
                },
                child: const Text('সেটিংস খুলুন'),
              ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ঠিক আছে'),
            ),
          ],
        );
      },
    );
  }

  /// Show error dialog
  static Future<void> _showErrorDialog(BuildContext context, String error) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error, color: Colors.red),
              SizedBox(width: 8),
              Text('ত্রুটি'),
            ],
          ),
          content: Text('অনুমতি অনুরোধে ত্রুটি: $error'),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ঠিক আছে'),
            ),
          ],
        );
      },
    );
  }

  /// Check if all required permissions are granted
  static Future<bool> hasAllRequiredPermissions() async {
    try {
      if (Platform.isAndroid) {
        final notificationStatus = await Permission.notification.status;
        final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
        
        return notificationStatus.isGranted && 
               (exactAlarmStatus.isGranted || exactAlarmStatus.isLimited);
      } else {
        // For iOS, permissions are handled during initialization
        return true;
      }
    } catch (e) {
      _logger.severe('Error checking permissions: $e');
      return false;
    }
  }

  /// Get permission status summary for UI display
  static Future<Map<String, dynamic>> getPermissionStatusSummary() async {
    try {
      if (Platform.isAndroid) {
        final notificationStatus = await Permission.notification.status;
        final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
        final batteryOptimizationStatus = await Permission.ignoreBatteryOptimizations.status;
        
        return {
          'notification': {
            'status': notificationStatus,
            'granted': notificationStatus.isGranted,
            'name': 'নোটিফিকেশন',
            'description': 'অ্যালার্ম এবং রিমাইন্ডার পাঠানোর জন্য প্রয়োজন',
          },
          'exactAlarm': {
            'status': exactAlarmStatus,
            'granted': exactAlarmStatus.isGranted || exactAlarmStatus.isLimited,
            'name': 'সঠিক অ্যালার্ম',
            'description': 'নির্দিষ্ট সময়ে অ্যালার্ম বাজানোর জন্য প্রয়োজন',
          },
          'batteryOptimization': {
            'status': batteryOptimizationStatus,
            'granted': batteryOptimizationStatus.isGranted,
            'name': 'ব্যাটারি অপ্টিমাইজেশন',
            'description': 'ব্যাকগ্রাউন্ডে অ্যালার্ম কাজ করার জন্য প্রয়োজন',
          },
        };
      } else {
        return {
          'notification': {
            'status': PermissionStatus.granted,
            'granted': true,
            'name': 'নোটিফিকেশন',
            'description': 'iOS-এ স্বয়ংক্রিয়ভাবে পরিচালিত',
          },
        };
      }
    } catch (e) {
      _logger.severe('Error getting permission status summary: $e');
      return {};
    }
  }

  /// Request specific permission with user feedback
  static Future<bool> requestSpecificPermission(
    BuildContext context, 
    Permission permission, 
    String permissionName,
  ) async {
    try {
      final status = await permission.request();
      
      // Check if context is still mounted before using it
      if (!context.mounted) return status.isGranted;
      
      if (status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$permissionName অনুমতি প্রদান করা হয়েছে'),
            backgroundColor: Colors.green,
          ),
        );
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$permissionName অনুমতি প্রত্যাখ্যাত'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'সেটিংস',
              onPressed: () => openAppSettings(),
            ),
          ),
        );
        return false;
      }
    } catch (e) {
      _logger.severe('Error requesting $permissionName permission: $e');
      
      // Check if context is still mounted before using it
      if (!context.mounted) return false;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$permissionName অনুমতি অনুরোধে ত্রুটি'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }
}