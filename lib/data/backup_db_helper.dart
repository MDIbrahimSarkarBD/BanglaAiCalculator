import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import '../models/backup_model.dart'; // এখানে 'Backup' ক্লাস এবং 'BackupFields' ক্লাস আছে

class BackupDBHelper {
  static final BackupDBHelper instance = BackupDBHelper._init();
  static Database? _database;
  final String _tableName = 'backups';


  BackupDBHelper._init();

// ফিচার এবং ক্যাটাগরি অনুযায়ী ব্যাকআপ সংখ্যা গণনা করে
  Future<Map<String, Map<String, int>>> getBackupCountsByFeatureAndCategory() async {
    final db = await instance.database;
    final result = await db.rawQuery(
        'SELECT ${BackupFields.feature}, ${BackupFields.category}, COUNT(*) as count FROM $_tableName GROUP BY ${BackupFields.feature}, ${BackupFields.category}');

    Map<String, Map<String, int>> counts = {};
    for (var row in result) {
      String feature = row[BackupFields.feature] as String;
      String category = row[BackupFields.category] as String;
      int count = row['count'] as int;

      counts.putIfAbsent(feature, () => {});
      counts[feature]![category] = count;
    }
    return counts;
  }


  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('backup.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE $tableBackups (
      ${BackupFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${BackupFields.title} TEXT NOT NULL,
      ${BackupFields.feature} TEXT NOT NULL,
      ${BackupFields.category} TEXT NOT NULL,
      ${BackupFields.data} TEXT NOT NULL,
      ${BackupFields.createdAt} TEXT NOT NULL
    )
    ''');
  }

  // ডেটাবেস থেকে ব্যাকআপ আইটেমগুলো নিয়ে আসে, ফিল্টারিং সহ
  Future<List<Backup>> getBackups(
      {String feature = 'All', String category = 'All'}) async {
    final db = await instance.database;
    String? whereClause;
    List<dynamic>? whereArgs;

    if (feature != 'All' && category != 'All') {
      whereClause = '${BackupFields.feature} = ? AND ${BackupFields.category} = ?';
      whereArgs = [feature, category];
    } else if (feature != 'All') {
      whereClause = '${BackupFields.feature} = ?';
      whereArgs = [feature];
    } else if (category != 'All') {
      whereClause = '${BackupFields.category} = ?';
      whereArgs = [category];
    }

    final maps = await db.query(
      tableBackups,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: '${BackupFields.createdAt} DESC',
    );

    return List.generate(maps.length, (i) {
      return Backup.fromMap(maps[i]);
    });
  }

  // একটি ব্যাকআপ ডেটাবেসে যোগ করে
  Future<int> insertBackup(Backup backup) async {
    final db = await instance.database;
    return await db.insert(tableBackups, backup.toMap());
  }

  // সব ব্যাকআপ নিয়ে আসে
  Future<List<Backup>> getAllBackups() async {
    final db = await instance.database;
    final maps = await db.query(tableBackups, orderBy: '${BackupFields.createdAt} DESC');
    return maps.map((json) => Backup.fromMap(json)).toList();
  }

  // ফিচার অনুযায়ী ব্যাকআপের সংখ্যা গণনা করে
  Future<Map<String, int>> getBackupCountsByFeature() async {
    final db = await instance.database;
    final result = await db.rawQuery(
        'SELECT ${BackupFields.feature}, COUNT(*) as count FROM $tableBackups GROUP BY ${BackupFields.feature}');
    return {
      for (var e in result) e[BackupFields.feature] as String: e['count'] as int
    };
  }

  // একটি ব্যাকআপ আপডেট করে
  Future<int> updateBackup(Backup backup) async {
    final db = await instance.database;
    return await db.update(
      tableBackups,
      backup.toMap(),
      where: '${BackupFields.id} = ?',
      whereArgs: [backup.id],
    );
  }

  // একটি ব্যাকআপ ডিলিট করে
  Future<int> deleteBackup(int id) async {
    final db = await instance.database;
    return await db.delete(
      tableBackups,
      where: '${BackupFields.id} = ?',
      whereArgs: [id],
    );
  }

  // সব ব্যাকআপ JSON স্ট্রিং হিসেবে এক্সপোর্ট করে
  Future<String> exportAllBackupsAsJson() async {
    final backups = await getAllBackups();
    final backupMaps = backups.map((backup) => backup.toMap()).toList();
    return jsonEncode(backupMaps);
  }

  // JSON স্ট্রিং থেকে ব্যাকআপ ইম্পোর্ট করে
  // JSON স্ট্রিং থেকে ব্যাকআপ ইম্পোর্ট করে
  Future<int> importBackupsFromJson(String jsonString) async {
    final db = await instance.database;
    final List<dynamic> backupsJson = json.decode(jsonString);
    if (backupsJson.isEmpty) {
      return 0;
    }

    int importedCount = 0;

    // একটি ট্রানজ্যাকশনের মধ্যে ব্যাচ অপারেশন চালানো ভালো অভ্যাস
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var backupJson in backupsJson) {
        // নিশ্চিত করুন যে backupJson একটি ম্যাপ
        if (backupJson is Map<String, dynamic>) {
          final backup = Backup.fromMap(backupJson);

          // ConflictAlgorithm.replace ব্যবহার করে ডুপ্লিকেট _id হ্যান্ডেল করুন
          // যদি একই _id পাওয়া যায়, তবে পুরনো রেকর্ডটি নতুন রেকর্ড দিয়ে প্রতিস্থাপিত হবে
          batch.insert(
            _tableName,
            // আপনার টেবিলের নাম `_tableName` বা `tableBackups` হতে পারে
            backup.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      // ব্যাচ কমিট করুন এবং ফলাফলের সংখ্যা গণনা করুন
      final results = await batch.commit(noResult: false);
      importedCount = results
          .where((result) => result is int && result > 0)
          .length;

    });

    return importedCount;
  }

  // একটি নির্দিষ্ট ফিচার অনুযায়ী সব ব্যাকআপ পাওয়ার জন্য
  Future<List<Backup>> getBackupsByFeature(String feature) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'feature = ?',
      whereArgs: [feature],
      orderBy: 'createdAt DESC', // নতুন ব্যাকআপগুলো উপরে দেখানোর জন্য
    );

    return List.generate(maps.length, (i) {
      return Backup.fromMap(maps[i]);
    });
  }

  // একটি নির্দিষ্ট কোয়েরি দিয়ে ব্যাকআপ খোঁজার জন্য
  Future<List<Backup>> searchBackups(String query, {String? feature}) async {
    final db = await instance.database;

    String whereClause = "title LIKE ? OR data LIKE ?";
    List<dynamic> whereArgs = ['%$query%', '%$query%'];

    if (feature != null) {
      whereClause += " AND feature = ?";
      whereArgs.add(feature);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return Backup.fromMap(maps[i]);
    });
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
