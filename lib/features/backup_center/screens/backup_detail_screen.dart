import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_saver/file_saver.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../data/backup_db_helper.dart';
import '../../../../models/backup_model.dart';

// এই স্ক্রিনটি একটি নির্দিষ্ট ব্যাকআপের বিস্তারিত দেখায়
class BackupDetailScreen extends StatelessWidget {
  final Backup backup;

  // এই স্ক্রিনটি তৈরি করতে একটি 'backup' অবজেক্ট লাগবে
  const BackupDetailScreen({super.key, required this.backup});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(backup.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Feature: ${backup.feature}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Category: ${backup.category}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Created: ${DateFormat.yMMMd().add_jm().format(backup.createdAt)}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('ID: #${backup.id}', style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const Divider(height: 30),
            const Text('Backup Data (JSON):', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: SingleChildScrollView(
                  child: Text(_formatJson(backup.data)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // বাটনগুলোকে Wrap 위젯-এর মধ্যে রাখা হয়েছে
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12.0,
              runSpacing: 8.0,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _handleRestore(context),
                  icon: const Icon(Icons.restore),
                  label: const Text('Restore'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _exportBackup(context),
                  icon: const Icon(Icons.file_download),
                  label: const Text('Export'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                ),
                ElevatedButton.icon(
                  onPressed: () => _handleDelete(context),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // Helper ফাংশনগুলো নিচে যোগ করা হয়েছে

  String _formatJson(String jsonStr) {
    try {
      final decoded = jsonDecode(jsonStr);
      return const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (e) {
      return jsonStr;
    }
  }

  Map<String, dynamic> _getParsedData() {
    try {
      return jsonDecode(backup.data) as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }

  void _handleRestore(BuildContext context) {
    if (backup.feature.toLowerCase() == 'calculator') {
      final parsedData = _getParsedData();
      final expression = parsedData['expression'];
      if (expression != null) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/calculator',
              (route) => false,
          arguments: expression,
        );
      }
    }
  }

  Future<void> _handleDelete(BuildContext context) async {
    if (backup.id == null) return;
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this backup?'),
        actions: [
          TextButton(onPressed: () => navigator.pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => navigator.pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await BackupDBHelper.instance.deleteBackup(backup.id!);
      scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Backup deleted successfully')));
      navigator.pop();
    }
  }

  Future<void> _exportBackup(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      status = await Permission.storage.request();
    }

    if (status.isGranted) {
      try {
        final jsonString = const JsonEncoder.withIndent('  ').convert(backup.toMap());
        final bytes = utf8.encode(jsonString);
        final fileName = 'backup_${backup.feature}_${backup.id}.json';

        String? path = await FileSaver.instance.saveFile(
          name: fileName,
          bytes: bytes,
          ext: 'json',
          mimeType: MimeType.json,
        );

        if (path != null) {
          scaffoldMessenger.showSnackBar(SnackBar(content: Text('Backup exported to: $path')));
        }
      } catch (e) {
        scaffoldMessenger.showSnackBar(SnackBar(content: Text('Error exporting backup: $e')));
      }
    } else {
      scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Storage permission denied')));
    }
  }
}

