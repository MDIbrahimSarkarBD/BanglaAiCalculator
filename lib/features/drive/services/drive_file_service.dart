import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../todo/services/google_drive_service.dart';

/// ড্রাইভ ফাইল সার্ভিস - Google Drive এর ফাইল ব্যবস্থাপনার জন্য
class DriveFileService {
  final GoogleDriveService _driveService = GoogleDriveService();

  /// Google Drive এ সাইন ইন করুন
  Future<bool> signIn() async {
    try {
      final user = await _driveService.signInWithGoogle();
      return user != null;
    } catch (e) {
      debugPrint('সাইন ইন সমস্যা: $e');
      return false;
    }
  }

  /// ফাইল আপলোড করুন
  Future<String?> uploadFile(String fileName, List<int> fileData, {String? folderId}) async {
    try {
      // ফাইল আপলোড করুন
      final fileContent = String.fromCharCodes(fileData);
      final fileId = await _driveService.uploadFile(fileName, fileContent);
      
      // ফোল্ডারে মুভ করুন যদি folderId দেওয়া থাকে
      if (folderId != null && fileId.isNotEmpty) {
        await _driveService.updateFileMetadata(fileId);
      }
      
      return fileId.isNotEmpty ? fileId : null;
    } catch (e) {
      debugPrint('ফাইল আপলোড সমস্যা: $e');
      return null;
    }
  }

  /// ফাইল ডাউনলোড করুন
  Future<Uint8List?> downloadFile(String fileId) async {
    try {
      final data = await _driveService.downloadFile(fileId);
      return data != null ? Uint8List.fromList(data) : null;
    } catch (e) {
      debugPrint('ফাইল ডাউনলোড সমস্যা: $e');
      return null;
    }
  }

  /// ফাইল খুঁজুন
  Future<List<Map<String, dynamic>>> searchFiles({
    String? fileName,
    String? mimeType,
    String? folderId,
  }) async {
    try {
      final files = await _driveService.searchFiles(
        fileName: fileName,
        mimeType: mimeType,
        folderId: folderId,
      );
      
      return files.map((file) => {
        'id': file.id,
        'name': file.name,
        'mimeType': file.mimeType,
        'size': file.size,
        'createdTime': file.createdTime?.toIso8601String(),
        'modifiedTime': file.modifiedTime?.toIso8601String(),
        'webViewLink': file.webViewLink,
      }).toList();
    } catch (e) {
      debugPrint('ফাইল খোঁজার সমস্যা: $e');
      return [];
    }
  }

  /// ফাইল শেয়ার করুন
  Future<bool> shareFile(String fileId, String email) async {
    try {
      return await _driveService.shareFile(fileId, email);
    } catch (e) {
      debugPrint('ফাইল শেয়ার সমস্যা: $e');
      return false;
    }
  }

  /// ফাইল মুছে ফেলুন
  Future<bool> deleteFile(String fileId, {bool permanently = false}) async {
    try {
      return await _driveService.deleteFile(fileId, permanently: permanently);
    } catch (e) {
      debugPrint('ফাইল মুছে ফেলার সমস্যা: $e');
      return false;
    }
  }

  /// নতুন ফোল্ডার তৈরি করুন
  Future<String?> createFolder(String folderName, {String? parentFolderId}) async {
    try {
      return await _driveService.createFolder(folderName, parentFolderId: parentFolderId);
    } catch (e) {
      debugPrint('ফোল্ডার তৈরি সমস্যা: $e');
      return null;
    }
  }

  /// সাইন আউট করুন
  Future<void> signOut() async {
    try {
      await _driveService.signOut();
    } catch (e) {
      debugPrint('সাইন আউট সমস্যা: $e');
    }
  }
}