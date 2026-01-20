import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../data/backup_db_helper.dart';
import '../../../models/backup_model.dart';
import 'backup_detail_screen.dart';

class FeatureBackupListScreen extends StatefulWidget {
  final String featureName;
  final String categoryName;

  // সমাধান: Key এখন একটি সুপার প্যারামিটার
  const FeatureBackupListScreen({
    super.key,
    required this.featureName,
    required this.categoryName,
  });

  @override
  State<FeatureBackupListScreen> createState() => _FeatureBackupListScreenState();
}

class _FeatureBackupListScreenState extends State<FeatureBackupListScreen> {
  // সমাধান: FutureBuilder-এর সাথে মিল রেখে টাইপ ঠিক করা হয়েছে
  late Future<List<Backup>> _backupsFuture;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  // ব্যাকআপ লোড করার জন্য একটি আলাদা ফাংশন তৈরি করা হয়েছে
  void _loadBackups() {
    setState(() {
      _backupsFuture = BackupDBHelper.instance.getBackupsByFeature(widget.featureName);
    });
  }

  // সার্চ করার জন্য ফাংশন
  void _searchBackups(String query) {
    // এই স্ক্রিনে সার্চ কার্যকারিতা এখন আর প্রয়োজন নেই,
    // কারণ এটি একটি নির্দিষ্ট ক্যাটাগরির ব্যাকআপ দেখায়।
    // তবে ভবিষ্যতে প্রয়োজন হলে এটি যোগ করা যেতে পারে।
    // বর্তমানে এটি নিষ্ক্রিয় রাখা হলো।
    if(query.isEmpty) {
      _loadBackups();
    }
    // সার্চের জন্য আলাদা মেথড তৈরি করতে হবে যা ক্যাটাগরিও ফিল্টার করে
  }


  Future<void> _deleteBackup(int id) async {
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this backup?'),
        actions: [
          TextButton(
            onPressed: () => navigator.pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => navigator.pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await BackupDBHelper.instance.deleteBackup(id);
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Backup deleted successfully')),
      );
      _loadBackups();
    }
  }

  // // ডিলিট করার জন্য ফাংশন
  // Future<void> _deleteBackup(int id) async {
  //   final navigator = Navigator.of(context);
  //   final scaffoldMessenger = ScaffoldMessenger.of(context);
  //
  //   // সমাধান: ডিলিট করার আগে কনফার্মেশন ডায়ালগ
  //   final confirm = await showDialog<bool>(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Confirm Deletion'),
  //       content: const Text('Are you sure you want to delete this backup?'),
  //       actions: [
  //         TextButton(
  //           onPressed: () => navigator.pop(false),
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () => navigator.pop(true),
  //           style: TextButton.styleFrom(foregroundColor: Colors.red),
  //           child: const Text('Delete'),
  //         ),
  //       ],
  //     ),
  //   );
  //
  //   if (confirm == true) {
  //     await BackupDBHelper.instance.deleteBackup(id);
  //     scaffoldMessenger.showSnackBar(
  //       const SnackBar(content: Text('Backup deleted successfully')),
  //     );
  //     // তালিকা রিফ্রেশ করা
  //     _searchBackups(_searchController.text);
  //   }
  // }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.featureName} - ${widget.categoryName}'),
      ),
      body: FutureBuilder<List<Backup>>(
        future: _backupsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No backups found in this category.'));
          } else {
            final backups = snapshot.data!;
            return ListView.builder(
              itemCount: backups.length,
              itemBuilder: (context, index) {
                final backup = backups[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(backup.title),
                    subtitle: Text(
                      DateFormat.yMMMd().add_jm().format(backup.createdAt),
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BackupDetailScreen(backup: backup),
                        ),
                      );
                      _loadBackups();
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => _deleteBackup(backup.id!),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

}