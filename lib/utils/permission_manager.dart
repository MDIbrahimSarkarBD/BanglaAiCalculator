import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

/// Centralized permission management for the app
class PermissionManager {
  /// Request notification permission with user-friendly dialog
  static Future<bool> requestNotificationPermission(BuildContext context) async {
    // Check current permission status
    final status = await Permission.notification.status;
    
    if (status.isGranted) {
      return true;
    }
    
    // Show explanation dialog before requesting permission
    if (context.mounted) {
      final shouldRequest = await _showPermissionExplanationDialog(context);
      if (!shouldRequest) {
        return false;
      }
    }
    
    // Request permission
    final result = await Permission.notification.request();
    
    if (context.mounted) {
      if (result.isGranted) {
        _showPermissionResultDialog(context, true);
        return true;
      } else if (result.isPermanentlyDenied) {
        _showPermissionDeniedDialog(context);
        return false;
      } else {
        _showPermissionResultDialog(context, false);
        return false;
      }
    }
    
    return result.isGranted;
  }
  
  /// Check if notification permission is granted
  static Future<bool> hasNotificationPermission() async {
    if (Platform.isIOS) {
      // On iOS, we need to check differently
      return true; // iOS handles permissions differently
    }
    
    final status = await Permission.notification.status;
    return status.isGranted;
  }
  
  /// Get permission status description in Bangla
  static String getPermissionStatusDescription(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'অনুমতি প্রদান করা হয়েছে';
      case PermissionStatus.denied:
        return 'অনুমতি প্রত্যাখ্যান করা হয়েছে';
      case PermissionStatus.permanentlyDenied:
        return 'স্থায়ীভাবে প্রত্যাখ্যান করা হয়েছে';
      case PermissionStatus.restricted:
        return 'সীমাবদ্ধ';
      case PermissionStatus.limited:
        return 'সীমিত অনুমতি';
      case PermissionStatus.provisional:
        return 'অস্থায়ী অনুমতি';
    }
  }
  
  /// Show permission explanation dialog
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
          content: const Text(
            'এই অ্যাপটি আপনাকে গুরুত্বপূর্ণ রিমাইন্ডার এবং অ্যালার্ম পাঠাতে নোটিফিকেশন অনুমতি প্রয়োজন।\n\n'
            'অনুমতি প্রদান করলে আপনি:\n'
            '• ক্যালকুলেশন রিমাইন্ডার পাবেন\n'
            '• অ্যালার্ম নোটিফিকেশন পাবেন\n'
            '• গুরুত্বপূর্ণ আপডেট পাবেন',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('না, ধন্যবাদ'),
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
  
  /// Show permission result dialog
  static void _showPermissionResultDialog(BuildContext context, bool granted) {
    showDialog(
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
              Text(granted ? 'সফল!' : 'অনুমতি প্রত্যাখ্যান'),
            ],
          ),
          content: Text(
            granted
                ? 'নোটিফিকেশন অনুমতি সফলভাবে প্রদান করা হয়েছে। এখন আপনি সব ফিচার ব্যবহার করতে পারবেন।'
                : 'নোটিফিকেশন অনুমতি প্রত্যাখ্যান করা হয়েছে। কিছু ফিচার সীমিত হতে পারে।',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ঠিক আছে'),
            ),
          ],
        );
      },
    );
  }
  
  /// Show permanently denied dialog with settings option
  static void _showPermissionDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.settings, color: Colors.orange),
              SizedBox(width: 8),
              Text('সেটিংস প্রয়োজন'),
            ],
          ),
          content: const Text(
            'নোটিফিকেশন অনুমতি স্থায়ীভাবে প্রত্যাখ্যান করা হয়েছে। '
            'অনুমতি সক্রিয় করতে অ্যাপ সেটিংসে যান।',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('বাতিল'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('সেটিংস খুলুন'),
            ),
          ],
        );
      },
    );
  }
  
  /// Request specific permission with error handling
  static Future<bool> requestSpecificPermission(Permission permission) async {
    try {
      final status = await permission.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Permission request error: $e');
      return false;
    }
  }
  
  /// Check multiple permissions at once
  static Future<Map<Permission, PermissionStatus>> checkMultiplePermissions(
    List<Permission> permissions,
  ) async {
    try {
      return await permissions.request();
    } catch (e) {
      debugPrint('Multiple permissions check error: $e');
      return {};
    }
  }
}