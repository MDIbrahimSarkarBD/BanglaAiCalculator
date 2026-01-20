
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionManager {
  static Future<void> requestNotificationPermission(BuildContext context) async {
    final status = await Permission.notification.request();
    if (status.isDenied || status.isPermanentlyDenied) {
      // Show a dialog to explain why the permission is needed
      await showDialog(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('Notification Permission'),
          content: const Text('This app needs notification permission to show you important updates.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Open Settings'),
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      );
    }
  }
}
