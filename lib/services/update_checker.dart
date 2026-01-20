import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

class AppUpdateChecker {
  /// 🔍 Checks if an update is available
  static Future<void> checkForUpdate(BuildContext context, {bool isBangla = false}) async {
    try {
      final AppUpdateInfo info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        // ✅ Show update dialog
        if (context.mounted) {
          _showUpdateDialog(context, isBangla);
        }
      }
    } catch (e) {
      debugPrint("⚠️ Update check failed: $e");
    }
  }

  /// 📢 Custom popup widget
  static void _showUpdateDialog(BuildContext context, bool isBangla) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(isBangla ? "নতুন সংস্করণ উপলব্ধ 🚀" : "New Version Available 🚀"),
        content: Text(
          isBangla 
              ? "প্লে স্টোরে অ্যাপটির একটি নতুন সংস্করণ উপলব্ধ।\nআপনি কি এখন আপডেট করতে চান?"
              : "A new version of this app is available on Play Store.\nWould you like to update now?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isBangla ? "পরে" : "Later"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await InAppUpdate.performImmediateUpdate();
              } catch (e) {
                debugPrint("Update failed: $e");
              }
            },
            child: Text(isBangla ? "এখন আপডেট করুন" : "Update Now"),
          ),
        ],
      ),
    );
  }
}
