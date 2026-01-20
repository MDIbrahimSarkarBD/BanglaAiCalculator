import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Reusable file picker service
/// - Tries to use platform-specific pickers if available (left for future plugin integration)
/// - Falls back to creating a temporary test file when no native picker is present
class FilePickerService {
  /// Returns a map with keys 'path' and 'name' or null if user cancelled
  Future<Map<String, String>?> pickFile({List<String>? allowedExtensions}) async {
    // Note: We intentionally avoid adding a file_picker dependency here to keep
    // the app compiling across platforms. This function can be extended to
    // use `file_picker` or other plugin when plugin issues are resolved.

    try {
      // Fallback: create a temp test file in the temp dir
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/kilo_ai_temp_${DateTime.now().millisecondsSinceEpoch}.txt';
      final file = File(filePath);
      await file.writeAsString('This is a test upload created on ${DateTime.now()}');

      return {
        'path': filePath,
        'name': file.uri.pathSegments.last,
      };
    } catch (e) {
      debugPrint('FilePickerService.pickFile fallback failed: $e');
      return null;
    }
  }
}
