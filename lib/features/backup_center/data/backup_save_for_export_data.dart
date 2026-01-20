import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../model/backup_file_model.dart';

class BackupSaveExportData {
  static final BackupSaveExportData instance = BackupSaveExportData._init();
  static Database? _database;

  BackupSaveExportData._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('backup_save_export_file_manager.db');
    return _database!;

  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }
// _createDB
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE backup_save_export_file_manager(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        backupID INTEGER,
        fileName TEXT,
        filePath TEXT,
        createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }


  Future<int> insertExportBackupFile(BackupFileModel backupFileModel) async {
    final db = await instance.database;
    return await db.insert('backup_save_export_file_manager', backupFileModel.backupFileToMap());
  }

  Future<List<BackupFileModel>> getExportBackupFiles() async {
    final db = await instance.database;

    final result = await db.query('backup_save_export_file_manager');

    return result.map((map) => BackupFileModel.fromMap(map)).toList();
  }

  // json return
  Future<String> getExportBackupFilesJson() async {
    final backupFiles = await getExportBackupFiles();
    return backupFiles.map((backupFile) => backupFile.backupFileToMap()).toList().toString();
  }

}