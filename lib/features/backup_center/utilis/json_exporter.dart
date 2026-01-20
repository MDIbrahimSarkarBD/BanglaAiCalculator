import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
 bool isExported = false;
Future<void> exportJsonString({
  required String jsonString, // Already JSON formatted string
  required String fileName,   // Example: "my_data.json"
}) async {
  try {
    // Ensure the filename has .json extension
    if (!fileName.endsWith('.json')) {
      fileName = '$fileName.json';
    }

    // Step 1: Get App Directory
    final dir = await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);

    // Step 2: Write File
    await file.writeAsString(jsonString);

    // Step 3: Share File
    await Share.shareXFiles([XFile(file.path)], text: 'Here is your exported JSON file!');
    isExported = true;
  } catch (e) {
    rethrow;
  }
}
