import 'package:bangla_ai_calculator/features/backup_center/screens/feature_backup_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/backup_db_helper.dart';
import '../../../models/backup_model.dart';
// ================== সমাধান: এই ইম্পোর্টগুলো যোগ করুন ==================
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:permission_handler/permission_handler.dart';

import '../utilis/json_exporter.dart';
// =================================================================

// এই স্ক্রিনটি এখন একটি পূর্ণাঙ্গ ব্যাকআপ কেন্দ্র, যা কোনো প্যারামিটার ছাড়াই কাজ করে
class BackupCenterScreen extends StatefulWidget {
  const BackupCenterScreen({super.key});

  @override
  State<BackupCenterScreen> createState() => _BackupCenterScreenState();
}

class _BackupCenterScreenState extends State<BackupCenterScreen> {
  late Future<Map<String, Map<String, int>>> _countsFuture;
  // সকল ব্যাকআপ ধারণ করার জন্য একটি Future ভেরিয়েবল
  late Future<List<Backup>> _backupsFuture;
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFeature; // ফিচার অনুযায়ী ফিল্টার করার জন্য

  @override
  void initState() {
    super.initState();
    _loadBackupCounts();
  }
  void _loadBackupCounts() {
    setState(() {
      _countsFuture = BackupDBHelper.instance.getBackupCountsByFeatureAndCategory();
    });
  }
  // ডাটাবেস থেকে সকল ব্যাকআপ লোড করার ফাংশন
  // void _loadBackups() {
  //   setState(() {
  //     _backupsFuture = BackupDBHelper.instance.getAllBackups();
  //     _searchController.clear();
  //     _selectedFeature = null;
  //   });
  // }

  // সার্চ এবং ফিল্টার করার ফাংশন
  void _filterAndSearchBackups() {
    setState(() {
      _backupsFuture = BackupDBHelper.instance.searchBackups(
        _searchController.text,
        feature: _selectedFeature,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text('Backup Center'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios), // You can use any icon
          tooltip: 'Back',
          onPressed: () {
            // This is the action that takes the user back
            // বাটন চাপলে WillPopScope-এর মতোই লজিক ব্যবহার করা হচ্ছে
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              // যদি পেছনে যাওয়ার কোনো স্ক্রিন না থাকে, ক্যালকুলেটর স্ক্রিনে যাও
              Navigator.pushReplacementNamed(context, AppRoutes.calculator);
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBackupCounts,
          ),
        ],
      ),
      // ================== সম্পূর্ণ নতুন UI/UX প্রয়োগ করা হয়েছে ==================
      body: FutureBuilder<Map<String, Map<String, int>>>(
        future: _countsFuture,
        builder: (context, snapshot) {
          // ডেটা লোড হওয়ার সময় বা কোনো ব্যাকআপ না থাকলে ডেমো UI দেখানো হবে
          if (snapshot.connectionState == ConnectionState.waiting ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            // যদি কোনো ত্রুটি থাকে, তবে ত্রুটি দেখান
            if (snapshot.hasError) {
              return Center(child: Text('Error loading backups: ${snapshot.error}'));
            }
            // ডেমো UI
            return _buildDemoUI(snapshot.connectionState == ConnectionState.waiting);
          }

          // যখন ডেটা সফলভাবে লোড হবে
          final counts = snapshot.data!;
          final features = counts.keys.toList();

          return RefreshIndicator(
            onRefresh: () async {
              _loadBackupCounts();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(12.0),
              itemCount: features.length,
              itemBuilder: (context, index) {
                final feature = features[index];
                final categories = counts[feature]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ফিচারের শিরোনাম
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
                      child: Text(
                        feature.toUpperCase(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    // ক্যাটাগরির জন্য গ্রিড ভিউ
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // প্রতি সারিতে ২টি কার্ড
                        crossAxisSpacing: 12.0,
                        mainAxisSpacing: 12.0,
                        childAspectRatio: 0.9, // কার্ডের উচ্চতা ও প্রস্থের অনুপাত
                      ),
                      itemCount: categories.length,
                      itemBuilder: (context, catIndex) {
                        final category = categories.keys.elementAt(catIndex);
                        final count = categories[category]!;
                        return _buildCategoryCard(feature, category, count);
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                );
              },
            ),
          );
        },
      ),
      // ===================================================================
      // ================== নতুন কোড যোগ শুরু ==================
      floatingActionButton: FloatingActionButton(
        onPressed: _showImportExportOptions,
        tooltip: 'Import/Export Backups',
        child: const Icon(Icons.import_export),
      ),
      // ================== নতুন কোড যোগ শেষ ==================
    );
  }

  // ================== নতুন ফাংশন যোগ শুরু ==================

  /// Import/Export অপশন দেখানোর জন্য একটি BottomSheet দেখায়
  void _showImportExportOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Export All Backups'),
              onTap: () {
                Navigator.pop(context); // BottomSheet বন্ধ করুন
                _exportAllBackups();
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_upload),
              title: const Text('Import from File'),
              onTap: () {
                Navigator.pop(context); // BottomSheet বন্ধ করুন
                _importBackups();
              },
            ),
          ],
        );
      },
    );
  }
  /// একটি নির্দিষ্ট ক্যাটাগরির জন্য কার্ড তৈরি করে
  Widget _buildCategoryCard(String feature, String category, int count) {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FeatureBackupListScreen(
              featureName: feature,
              categoryName: category,
            ),
          ),
        );
        _loadBackupCounts(); // ফিরে আসার পর তালিকা রিফ্রেশ
      },
      borderRadius: BorderRadius.circular(15.0),
      child: Card(
        elevation: 4.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(_getIconForFeature(feature), size: 48, color: Theme.of(context).primaryColor),
              const SizedBox(height: 12),
              Text(
                category,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                '$count Items',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// কোনো ডেটা না থাকলে বা লোড হওয়ার সময় দেখানোর জন্য ডেমো UI
  Widget _buildDemoUI(bool isLoading) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return const Center(
      child: Opacity(
        opacity: 0.7,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text('No Backups Found', style: TextStyle(fontSize: 18, color: Colors.grey)),
            SizedBox(height: 8),
            Text(
              'Create backups from History or other features.',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// সব ব্যাকআপ একটি JSON ফাইলে এক্সপোর্ট করে
  /// সব ব্যাকআপ একটি JSON ফাইলে এক্সপোর্ট করে
  Future<void> _exportAllBackups() async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);

      final jsonString = await BackupDBHelper.instance.exportAllBackupsAsJson();


      final bytes = utf8.encode(jsonString);
      // ================== সমাধান: ফাইলের নামে প্রিফিক্স যোগ করা হয়েছে ==================
      final fileName = '_bac_bangla_ai_calculator_backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';
      // ========================================================================

      // ফাইল সেভ করার জন্য file_saver প্যাকেজ ব্যবহার করা হচ্ছে
      await FileSaver.instance.saveFile(
        name: jsonString,
        bytes: bytes,
        ext: 'json',
        mimeType: MimeType.json,
      );

// Convert the JSON string to a Map first check
      // Check if the JSON string is valid

     var result = await exportJsonString(
        jsonString: jsonString,
        fileName: fileName
      );
     if (isExported == true){
      scaffoldMessenger.showSnackBar(

      const SnackBar(content: Text('All backups exported successfully!')));

    }

  }

  /// একটি JSON ফাইল থেকে ব্যাকআপ ইম্পোর্ট করে
  Future<void> _importBackups() async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      // ফাইল পিকার ব্যবহার করে ব্যবহারকারীকে একটি JSON ফাইল সিলেক্ট করতে বলা হচ্ছে
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );


      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final fileName = result.files.single.name;


        // ================== সমাধান: নতুন শর্ত যোগ করা হয়েছে ==================
        // ফাইলের নামে '_bac_' প্রিফিক্স আছে কিনা তা চেক করুন
        if (!fileName.startsWith('_bac_')) {

          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text('Invalid file. Please select a valid backup file generated by this app.'),
              backgroundColor: Colors.red,
            ),
          );
          return; // ফাইলটি অবৈধ হলে ফাংশন থেকে বের হয়ে যান
        }
        // =================================================================

        final jsonString = await file.readAsString();
        final count = await BackupDBHelper.instance.importBackupsFromJson(jsonString);

        if (count > 0) {
          scaffoldMessenger.showSnackBar(
              SnackBar(content: Text('$count backups imported successfully!')));
          _loadBackupCounts(); // তালিকা রিফ্রেশ করুন
        } else {
          scaffoldMessenger.showSnackBar(
              const SnackBar(content: Text('No new backups were imported.')));
        }
      } else {
        // ব্যবহারকারী ফাইল সিলেক্ট না করলে
        scaffoldMessenger.showSnackBar(
            const SnackBar(content: Text('No file selected.')));
      }
    } catch (e) {
      scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Error importing backups: $e')));
    }
  }
  // ================== নতুন ফাংশন যোগ শেষ ==================
  // ফিচারের জন্য আইকন রিটার্ন করার একটি helper ফাংশন
  IconData _getIconForFeature(String feature) {
    switch (feature.toLowerCase()) {
      case 'calculator':
        return Icons.calculate;
      case 'converter':
        return Icons.swap_horiz;
      case 'todo':
        return Icons.check_box;
      default:
        return Icons.backup;
    }
  }
}
