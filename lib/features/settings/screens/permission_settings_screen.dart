import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../utils/services/permission_manager.dart';
import '../../../shared/widgets/back_navigation_handler.dart';
import 'dart:io';

// অনুমতি সেটিংস স্ক্রিন - অ্যাপের অনুমতি ব্যবস্থাপনার জন্য
class PermissionSettingsScreen extends StatefulWidget {
  const PermissionSettingsScreen({super.key});

  @override
  State<PermissionSettingsScreen> createState() => _PermissionSettingsScreenState();
}

class _PermissionSettingsScreenState extends State<PermissionSettingsScreen> {
  // অনুমতির স্ট্যাটাস সংরক্ষণের জন্য ম্যাপ
  Map<String, dynamic> _permissionStatus = {};
  // লোডিং স্টেট ট্র্যাক করার জন্য
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPermissionStatus();
  }

  // অনুমতির স্ট্যাটাস লোড করার ফাংশন
  Future<void> _loadPermissionStatus() async {
    setState(() => _isLoading = true);
    try {
      final status = await PermissionManager.getPermissionStatusSummary();
      setState(() {
        _permissionStatus = status;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('অনুমতির তথ্য লোড করতে ত্রুটি: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackNavigationHandler(
      isMainScreen: false,
      child: Scaffold(
      // অ্যাপ বার - অনুমতি সেটিংস পেজের টাইটেল
      appBar: AppBar(
        title: const Text('অনুমতি সেটিংস'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      // মূল বডি - অনুমতি তালিকা এবং সেটিংস
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPermissionStatus,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // হেডার কার্ড - অ্যাপ অনুমতির বিবরণ
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.security,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'অ্যাপ অনুমতি',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'এই অ্যাপটি সঠিকভাবে কাজ করার জন্য নিম্নলিখিত অনুমতিগুলি প্রয়োজন। আপনি যেকোনো সময় এগুলি পরিবর্তন করতে পারেন।',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // অনুমতি তালিকা - প্রতিটি অনুমতির জন্য কার্ড
                  ..._permissionStatus.entries.map((entry) {
                    final permissionData = entry.value as Map<String, dynamic>;
                    return _buildPermissionCard(
                      entry.key,
                      permissionData,
                    );
                  }),

                  const SizedBox(height: 16),

                  // অ্যাকশন বাটন - দ্রুত ক্রিয়াকলাপের জন্য
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'দ্রুত ক্রিয়া',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // সব অনুমতি অনুরোধ বাটন
                          ElevatedButton.icon(
                            onPressed: () => _requestAllPermissions(),
                            icon: const Icon(Icons.check_circle),
                            label: const Text('সব অনুমতি অনুরোধ করুন'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // সিস্টেম সেটিংস খোলার বাটন
                          OutlinedButton.icon(
                            onPressed: () => openAppSettings(),
                            icon: const Icon(Icons.settings),
                            label: const Text('সিস্টেম সেটিংস খুলুন'),
                          ),
                          const SizedBox(height: 8),
                          // স্ট্যাটাস রিফ্রেশ বাটন
                          TextButton.icon(
                            onPressed: _loadPermissionStatus,
                            icon: const Icon(Icons.refresh),
                            label: const Text('স্ট্যাটাস রিফ্রেশ করুন'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // সাহায্য বিভাগ - ব্যবহারকারীর জন্য গাইড
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.help_outline,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'সাহায্য',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '• অনুমতি প্রত্যাখ্যান করলে কিছু ফিচার কাজ নাও করতে পারে\n'
                            '• আপনি যেকোনো সময় সিস্টেম সেটিংস থেকে অনুমতি পরিবর্তন করতে পারেন\n'
                            '• অ্যালার্ম এবং রিমাইন্ডারের জন্য নোটিফিকেশন অনুমতি আবশ্যক\n'
                            '• ব্যাটারি অপ্টিমাইজেশন বন্ধ করলে অ্যালার্ম আরও নির্ভরযোগ্য হবে',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }

  // অনুমতি কার্ড তৈরির ফাংশন
  Widget _buildPermissionCard(String key, Map<String, dynamic> permissionData) {
    final bool isGranted = permissionData['granted'] ?? false;
    final String name = permissionData['name'] ?? '';
    final String description = permissionData['description'] ?? '';
    final PermissionStatus status = permissionData['status'] ?? PermissionStatus.denied;

    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        // অনুমতির স্ট্যাটাস আইকন
        leading: CircleAvatar(
          backgroundColor: isGranted ? Colors.green : Colors.red,
          child: Icon(
            isGranted ? Icons.check : Icons.close,
            color: Colors.white,
          ),
        ),
        // অনুমতির নাম
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        // অনুমতির বিবরণ এবং স্ট্যাটাস
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description),
            const SizedBox(height: 4),
            Text(
              'স্ট্যাটাস: ${_getStatusText(status)}',
              style: TextStyle(
                color: isGranted ? Colors.green : Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        // অনুমতি অনুরোধ বা সেটিংস বাটন
        trailing: isGranted
            ? const Icon(Icons.check_circle, color: Colors.green)
            : IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => _requestSpecificPermission(key, name),
              ),
        isThreeLine: true,
      ),
    ),
    );
  }

  // অনুমতির স্ট্যাটাস টেক্সট পাওয়ার ফাংশন
  String _getStatusText(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'অনুমোদিত';
      case PermissionStatus.denied:
        return 'প্রত্যাখ্যাত';
      case PermissionStatus.restricted:
        return 'সীমাবদ্ধ';
      case PermissionStatus.limited:
        return 'সীমিত';
      case PermissionStatus.permanentlyDenied:
        return 'স্থায়ীভাবে প্রত্যাখ্যাত';
      default:
        return 'অজানা';
    }
  }

  // সব অনুমতি অনুরোধ করার ফাংশন
  Future<void> _requestAllPermissions() async {
    final success = await PermissionManager.requestNotificationPermission(context);
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('সব প্রয়োজনীয় অনুমতি প্রদান করা হয়েছে'),
          backgroundColor: Colors.green,
        ),
      );
    }
    await _loadPermissionStatus();
  }

  // নির্দিষ্ট অনুমতি অনুরোধ করার ফাংশন
  Future<void> _requestSpecificPermission(String key, String name) async {
    Permission? permission;
    
    // Android এর জন্য নির্দিষ্ট অনুমতি নির্ধারণ
    if (Platform.isAndroid) {
      switch (key) {
        case 'notification':
          permission = Permission.notification;
          break;
        case 'storage':
          permission = Permission.storage;
          break;
        case 'exactAlarm':
          permission = Permission.scheduleExactAlarm;
          break;
        case 'batteryOptimization':
          permission = Permission.ignoreBatteryOptimizations;
          break;
      }
    }

    if (permission != null) {
      await PermissionManager.requestSpecificPermission(context, permission, name);
      await _loadPermissionStatus();
    } else {
      // iOS বা অসমর্থিত অনুমতির জন্য অ্যাপ সেটিংস খোলা
      await openAppSettings();
    }
  }
}