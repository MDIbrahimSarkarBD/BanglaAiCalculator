import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../services/drive_file_service.dart';
import '../services/file_picker_service.dart';

class DriveScreen extends StatefulWidget {
  const DriveScreen({super.key});

  @override
  State<DriveScreen> createState() => _DriveScreenState();
}

class _DriveScreenState extends State<DriveScreen> {
  final DriveFileService _driveService = DriveFileService();
  bool _isSignedIn = false;
  List<Map<String, dynamic>> _files = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkSignIn();
  }

  Future<void> _checkSignIn() async {
    setState(() => _isLoading = true);
    final isSignedIn = await _driveService.signIn();
    setState(() {
      _isSignedIn = isSignedIn;
      _isLoading = false;
    });
    if (isSignedIn) {
      _loadFiles();
    }
  }

  Future<void> _loadFiles() async {
    setState(() => _isLoading = true);
    final files = await _driveService.searchFiles();
    setState(() {
      _files = files;
      _isLoading = false;
    });
  }

  // ফাইল সিলেক্ট করা
  Future<void> _uploadFile() async {
    final picker = FilePickerService();
    setState(() => _isLoading = true);
    try {
      final result = await picker.pickFile();
      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('কোনো ফাইল সিলেক্ট হয়নি')));
        return;
      }

      final file = File(result['path']!);
      final fileName = result['name']!;
      final fileBytes = await file.readAsBytes();

      final fileId = await _driveService.uploadFile(fileName, fileBytes.toList());
      if (fileId != null && fileId.isNotEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ফাইল সফলভাবে আপলোড হয়েছে')));
        _loadFiles();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ফাইল আপলোড ব্যর্থ')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ফাইল আপলোড সমস্যা: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ফাইল ডাউনলোড করা
  Future<void> _downloadFile(String fileId, String fileName) async {
    try {
      setState(() => _isLoading = true);
      final fileData = await _driveService.downloadFile(fileId);
      if (fileData != null) {
        // ডাউনলোড ডিরেক্টরি নিন
        final directory = await getExternalStorageDirectory();
        if (directory != null) {
          final file = File('${directory.path}/$fileName');
          await file.writeAsBytes(fileData);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ফাইল সফলভাবে ডাউনলোড হয়েছে')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ফাইল ডাউনলোড সমস্যা: $e')),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _deleteFile(String fileId) async {
    try {
      setState(() => _isLoading = true);
      final success = await _driveService.deleteFile(fileId);
      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ফাইল সফলভাবে মুছে ফেলা হয়েছে')),
          );
          _loadFiles();
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ফাইল মুছে ফেলার সমস্যা: $e')),
      );
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _shareFile(String fileId) async {
    final parentContext = context;
    final textController = TextEditingController();

    return showDialog(
      context: parentContext,
      builder: (context) => AlertDialog(
        title: const Text('ফাইল শেয়ার করুন'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            labelText: 'ইমেইল অ্যাড্রেস',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(parentContext),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () async {
              final email = textController.text.trim();
              if (email.isNotEmpty) {
                Navigator.pop(parentContext);
                if (!mounted) return;
                setState(() => _isLoading = true);
                final success = await _driveService.shareFile(fileId, email);
                if (!mounted) return;
                setState(() => _isLoading = false);
                if (mounted) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        success ? 'ফাইল সফলভাবে শেয়ার করা হয়েছে' : 'ফাইল শেয়ার করতে সমস্যা হয়েছে',
                      ),
                    ),
                  );
                }
              }
            },
            child: const Text('শেয়ার করুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!_isSignedIn) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: _checkSignIn,
            child: const Text('Google Drive এ সাইন ইন করুন'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Drive ফাইল'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFiles,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _driveService.signOut();
              setState(() => _isSignedIn = false);
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _files.length,
        itemBuilder: (context, index) {
          final file = _files[index];
          return ListTile(
            leading: const Icon(Icons.file_present),
            title: Text(file['name'] ?? 'নাম নেই'),
            subtitle: Text('সাইজ: ${file['size'] ?? 'অজানা'}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _downloadFile(file['id'], file['name']),
                ),
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () => _shareFile(file['id']),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteFile(file['id']),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _uploadFile,
        child: const Icon(Icons.upload_file),
      ),
    );
  }
}