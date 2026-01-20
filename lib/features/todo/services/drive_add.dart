import 'dart:convert';
import 'package:flutter/material.dart';
import 'google_drive_service.dart';

class DriveService {
  final GoogleDriveService _googleDriveService = GoogleDriveService();

  /// Google এ sign in করুন এবং Drive initialize করুন
  Future<void> init() async {
    try {
      // Google Sign-In করুন Firebase দিয়ে
      final user = await _googleDriveService.signInWithGoogle();
      if (user == null) {
        throw Exception('Google Sign-In ব্যর্থ। অনুগ্রহ করে আবার চেষ্টা করুন।');
      }

      // Google Drive API initialize করুন
      final driveApi = await _googleDriveService.initializeDriveApi();
      if (driveApi == null) {
        throw Exception('Google Drive API initialize করতে ব্যর্থ');
      }
      
      debugPrint('Google Drive সফলভাবে initialize হয়েছে');
    } catch (e) {
      debugPrint('Drive Service initialize করতে সমস্যা: $e');
      rethrow;
    }
  }

  /// Todo data upload করুন Google Drive এ
  Future<String> uploadTodoData(Map<String, dynamic> todoData) async {
    try {
      final String jsonContent = jsonEncode(todoData);
      final String fileName = 'todo_backup_bac_${DateTime.now().millisecondsSinceEpoch}.json';
      
      final String fileId = await _googleDriveService.uploadFile(fileName, jsonContent);
      return fileId;
    } catch (e) {
      throw Exception('Todo data upload করতে ব্যর্থ: $e');
    }
  }

  /// Sign out করুন
  Future<void> signOut() async {
    await _googleDriveService.signOut();
  }

  /// Current user check করুন
  bool get isSignedIn => _googleDriveService.isSignedIn;
}
