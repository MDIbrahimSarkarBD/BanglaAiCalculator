import 'dart:io';
import 'package:bangla_ai_calculator/features/backup_center/model/backup_file_model.dart' ;
import 'package:path_provider/path_provider.dart';
import 'package:bangla_ai_calculator/features/backup_center/data/backup_save_for_export_data.dart';


Future<void> exportJsonWithTrack({
  required String jsonString,
  required String fileName,
}) async {
  if (!fileName.endsWith('.json')) {
    fileName = '$fileName.json';
  }

  final dir = await getApplicationDocumentsDirectory();
  final filePath = '${dir.path}/$fileName';
  final file = File(filePath);

  await file.writeAsString(jsonString);

  final model = BackupFileModel(
    fileName: fileName,
    filePath: filePath,
    createdAt: DateTime.now().toString(),
  );

  await BackupSaveExportData.instance.insertExportBackupFile(model);
}
