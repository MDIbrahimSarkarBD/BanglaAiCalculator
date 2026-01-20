import 'package:flutter/material.dart';
import 'package:googleapis/drive/v3.dart' as gdrive;
import 'package:intl/intl.dart';
import 'package:bangla_ai_calculator/features/todo/services/drive_add.dart';

class DriveManagerScreen extends StatefulWidget {
  const DriveManagerScreen({super.key});

  @override
  State<DriveManagerScreen> createState() => _DriveManagerScreenState();
}

class _DriveManagerScreenState extends State<DriveManagerScreen> {
  // final DriveActions _driveActions = DriveActions();
  late Future<List<gdrive.File>> _backupFilesFuture;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _refreshFileList();
  }

  void _refreshFileList() {
    setState(() {
      // _backupFilesFuture = _driveActions.listBackupFiles();
    });
  }


  Future<void> _deleteFile(String fileId, String fileName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Backup'),
        content: Text('Are you sure you want to delete \'$fileName\'?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      // final success = await _driveActions.deleteBackupFile(fileId);
      setState(() => _isLoading = false);

      // if (mounted) {
      //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      //     content: Text(success ? 'File deleted successfully.' : 'Failed to delete file.'),
      //   ));
      //   if (success) _refreshFileList();
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Drive Backups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshFileList,
            tooltip: 'Refresh List',
          ),
        ],
      ),
      body: Stack(
        children: [
          FutureBuilder<List<gdrive.File>>(
            future: _backupFilesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No backup files found.'));
              }

              final files = snapshot.data!;
              return ListView.builder(
                itemCount: files.length,
                itemBuilder: (context, index) {
                  final file = files[index];
                  final createdTime = file.createdTime != null
                      ? DateFormat.yMMMd().add_jms().format(file.createdTime!)
                      : 'N/A';
                  final fileSize = file.size != null
                      ? '${(int.parse(file.size!) / 1024).toStringAsFixed(2)} KB'
                      : 'N/A';

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.description),
                      title: Text(file.name ?? 'No Name'),
                      subtitle: Text('Created: $createdTime\nSize: $fileSize'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _deleteFile(file.id!, file.name ?? 'file'),
                        tooltip: 'Delete Backup',
                      ),
                    ),
                  );
                },
              );
            },
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}


