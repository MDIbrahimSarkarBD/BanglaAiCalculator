
import 'package:flutter/material.dart';
import 'package:googleapis/drive/v3.dart' as gdrive;
import 'package:intl/intl.dart';

import '../../todo/services/google_drive_service.dart';

/// A screen to display files stored in the Google Drive appDataFolder.
class DriveManagerScreen extends StatefulWidget {
  const DriveManagerScreen({super.key});

  @override
  State<DriveManagerScreen> createState() => _DriveManagerScreenState();
}

class _DriveManagerScreenState extends State<DriveManagerScreen> {
  late final GoogleDriveService _driveService;
  Future<List<gdrive.File>>? _filesFuture;

  @override
  void initState() {
    super.initState();
    _driveService = GoogleDriveService();
    _filesFuture = _fetchFiles();
  }

  Future<List<gdrive.File>> _fetchFiles() async {
    try {
      // The searchFiles method in the service will handle its own initialization.
      return await _driveService.searchFiles(folderId: 'appDataFolder');
    } catch (e) {
      debugPrint('Error fetching files: \$e');
      // Return an empty list or handle the error as needed.
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Drive Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _filesFuture = _fetchFiles();
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<List<gdrive.File>>(
        future: _filesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: \${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No files found in appDataFolder.'));
          }

          final files = snapshot.data!;
          return ListView.builder(
            itemCount: files.length,
            itemBuilder: (context, index) {
              final file = files[index];
              final modifiedTime = file.modifiedTime;
              final formattedDate = modifiedTime != null
                  ? DateFormat.yMMMd().add_jms().format(modifiedTime.toLocal())
                  : 'Unknown';

              return ListTile(
                title: Text(file.name ?? 'Unnamed File'),
                subtitle: Text('Modified: \$formattedDate'),
                leading: const Icon(Icons.insert_drive_file),
                // You can add more actions here, like delete or download.
              );
            },
          );
        },
      ),
    );
  }
}
