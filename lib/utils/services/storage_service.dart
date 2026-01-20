import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// 🗄️ রোবাস্ট স্টোরেজ সার্ভিস - সম্পূর্ণ ডেটা ব্যবস্থাপনার জন্য
class StorageService {
  static StorageService? _instance;
  static Database? _database;
  static SharedPreferences? _prefs;

  // সিঙ্গেলটন প্যাটার্ন
  static StorageService get instance {
    _instance ??= StorageService._internal();
    return _instance!;
  }

  StorageService._internal();

  /// 🚀 স্টোরেজ সার্ভিস ইনিশিয়ালাইজ করা
  Future<void> initialize() async {
    if (_database != null && _prefs != null) return;
    try {
      _prefs = await SharedPreferences.getInstance();
      
      // Check if database needs to be reset due to schema issues
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, 'bangla_calculator.db');
      
      bool resetDatabase = false;
      try {
        // Try to open database first to check if it has issues
        var tempDb = await openDatabase(path, readOnly: true);
        await tempDb.close();
      } catch (e) {
        // If there's an error opening the database, reset it
        debugPrint('⚠️ Database error detected, will reset: $e');
        resetDatabase = true;
      }
      
      // Delete the database if reset is needed
      if (resetDatabase) {
        debugPrint('🔄 Resetting database to fix schema issues');
        await deleteDatabase(path);
      }
      
      await _initializeDatabase();
      debugPrint('✅ StorageService initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing StorageService: $e');
      rethrow;
    }
  }

  /// 🗃️ SQLite ডেটাবেস ইনিশিয়ালাইজ করা
  Future<void> _initializeDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'bangla_calculator.db');
    
    // Force delete the database to fix schema issues
    // try {
    //   await deleteDatabase(path);
    //   debugPrint('🔄 Database reset to fix schema issues');
    // } catch (e) {
    //   debugPrint('⚠️ Could not delete database: $e');
    // }
    
    _database = await openDatabase(
      path,
      version: 5, // ডেটাবেস ভার্সন আপডেট করা হয়েছে
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
    debugPrint('✅ Database initialized successfully');
  }

  /// 📋 ডেটাবেস টেবিল তৈরি করা
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE calculation_history (
        timestamp INTEGER PRIMARY KEY,
        expression TEXT NOT NULL,
        result TEXT NOT NULL,
        name TEXT,
        note TEXT,
        is_bookmarked INTEGER DEFAULT 0,
        reminder_time INTEGER,
        reminder_triggered INTEGER DEFAULT 0,
        is_alarm_enabled INTEGER DEFAULT 0,
        alarm_time INTEGER,
        alarm_sound_path TEXT,
        needs_sync INTEGER DEFAULT 0,
        is_backed_up INTEGER DEFAULT 0,
        created_at INTEGER,
        updated_at INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE todo_items (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        is_completed INTEGER DEFAULT 0,
        created_at INTEGER,
        updated_at INTEGER,
        priority INTEGER DEFAULT 0,
        category TEXT,
        due_date INTEGER,
        tags TEXT
      )
    ''');

    // নিচের কোডটি যোগ করুন
    await db.execute('''
      CREATE TABLE backup_metadata (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        backup_type TEXT,
        backup_path TEXT NOT NULL,
        file_size INTEGER,
        checksum TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    debugPrint('✅ Created backup_metadata table');
  }



  /// 🔄 ডেটাবেস আপগ্রেড করা
  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    debugPrint('🔄 Upgrading database from version $oldVersion to $newVersion');
    
    if (oldVersion < 4) {
      await db.execute('''CREATE TABLE calc_history_new (
        timestamp INTEGER PRIMARY KEY,
        expression TEXT NOT NULL,
        result TEXT NOT NULL,
        name TEXT,
        note TEXT,
        is_bookmarked INTEGER DEFAULT 0,
        reminder_time INTEGER,
        reminder_triggered INTEGER DEFAULT 0,
        is_alarm_enabled INTEGER DEFAULT 0,
        alarm_time INTEGER,
        alarm_sound_path TEXT,
        created_at INTEGER,
        updated_at INTEGER
      )''');
      await db.execute(
          'INSERT INTO calc_history_new(timestamp, expression, result, name, note, is_bookmarked, reminder_time, reminder_triggered, is_alarm_enabled, alarm_time, alarm_sound_path, created_at, updated_at) SELECT timestamp, expression, result, name, note, is_bookmarked, reminder_time, 0, is_alarm_enabled, alarm_time, alarm_sound_path, created_at, updated_at FROM calculation_history');
      await db.execute('DROP TABLE calculation_history');
      await db.execute('ALTER TABLE calc_history_new RENAME TO calculation_history');
      debugPrint('Database upgraded to version 4');
    }
    
    // Force recreate the table if needed
    try {
      // First try to add the columns normally
      if (oldVersion < 5) {
        try {
          // Check if needs_sync column exists
          var columns = await db.rawQuery('PRAGMA table_info(calculation_history)');
          bool needsSyncExists = columns.any((col) => col['name'] == 'needs_sync');
          bool isBackedUpExists = columns.any((col) => col['name'] == 'is_backed_up');
          
          if (!needsSyncExists) {
            await db.execute('ALTER TABLE calculation_history ADD COLUMN needs_sync INTEGER DEFAULT 0');
            debugPrint('✅ Added needs_sync column to calculation_history table');
          }
          
          if (!isBackedUpExists) {
            await db.execute('ALTER TABLE calculation_history ADD COLUMN is_backed_up INTEGER DEFAULT 0');
            debugPrint('✅ Added is_backed_up column to calculation_history table');
          }
          
          debugPrint('✅ Database upgraded to version 5 with sync and backup columns');
        } catch (e) {
          debugPrint('❌ Error adding columns: $e');
          
          // If adding columns fails, recreate the table with all columns
          debugPrint('🔄 Recreating calculation_history table with all required columns');
          
          // Backup existing data
          await db.execute('CREATE TABLE calculation_history_backup AS SELECT * FROM calculation_history');
          
          // Drop and recreate the table with all columns
          await db.execute('DROP TABLE calculation_history');
          await db.execute('''
            CREATE TABLE calculation_history (
              timestamp INTEGER PRIMARY KEY,
              expression TEXT NOT NULL,
              result TEXT NOT NULL,
              name TEXT,
              note TEXT,
              is_bookmarked INTEGER DEFAULT 0,
              reminder_time INTEGER,
              reminder_triggered INTEGER DEFAULT 0,
              is_alarm_enabled INTEGER DEFAULT 0,
              alarm_time INTEGER,
              alarm_sound_path TEXT,
              needs_sync INTEGER DEFAULT 0,
              is_backed_up INTEGER DEFAULT 0,
              created_at INTEGER,
              updated_at INTEGER
            )
          ''');
          
          // Restore data
          await db.execute('''
            INSERT INTO calculation_history(
              timestamp, expression, result, name, note, is_bookmarked, 
              reminder_time, reminder_triggered, is_alarm_enabled, alarm_time, 
              alarm_sound_path, created_at, updated_at
            ) 
            SELECT 
              timestamp, expression, result, name, note, is_bookmarked, 
              reminder_time, reminder_triggered, is_alarm_enabled, alarm_time, 
              alarm_sound_path, created_at, updated_at 
            FROM calculation_history_backup
          ''');
          
          // Drop backup table
          await db.execute('DROP TABLE calculation_history_backup');
          debugPrint('✅ Successfully recreated calculation_history table with all columns');
        }
      }
    } catch (e) {
      debugPrint('❌ Critical error during database migration: $e');
      // Last resort - delete and recreate the table (will lose data)
      try {
        await db.execute('DROP TABLE IF EXISTS calculation_history');
        await db.execute('''
          CREATE TABLE calculation_history (
            timestamp INTEGER PRIMARY KEY,
            expression TEXT NOT NULL,
            result TEXT NOT NULL,
            name TEXT,
            note TEXT,
            is_bookmarked INTEGER DEFAULT 0,
            reminder_time INTEGER,
            reminder_triggered INTEGER DEFAULT 0,
            is_alarm_enabled INTEGER DEFAULT 0,
            alarm_time INTEGER,
            alarm_sound_path TEXT,
            needs_sync INTEGER DEFAULT 0,
            is_backed_up INTEGER DEFAULT 0,
            created_at INTEGER,
            updated_at INTEGER
          )
        ''');
        debugPrint('⚠️ Created new calculation_history table (data lost)');
      } catch (e2) {
        debugPrint('❌❌ Fatal error recreating table: $e2');
      }
    }
  }

  /// 💾 SharedPreferences এ ডেটা সংরক্ষণ
  Future<bool> saveToPreferences<T>(String key, T value) async {
    try {
      if (_prefs == null) await initialize();
      if (value is String) return await _prefs!.setString(key, value);
      if (value is int) return await _prefs!.setInt(key, value);
      if (value is double) return await _prefs!.setDouble(key, value);
      if (value is bool) return await _prefs!.setBool(key, value);
      if (value is List<String>) return await _prefs!.setStringList(key, value);
      return await _prefs!.setString(key, jsonEncode(value));
    } catch (e) {
      debugPrint('❌ Error saving to preferences: $e');
      return false;
    }
  }

  /// 📖 SharedPreferences থেকে ডেটা পড়া
  T? getFromPreferences<T>(String key, {T? defaultValue}) {
    try {
      if (_prefs == null) return defaultValue;
      if (T == String) return _prefs!.getString(key) as T? ?? defaultValue;
      if (T == int) return _prefs!.getInt(key) as T? ?? defaultValue;
      if (T == double) return _prefs!.getDouble(key) as T? ?? defaultValue;
      if (T == bool) return _prefs!.getBool(key) as T? ?? defaultValue;
      final jsonString = _prefs!.getString(key);
      if (jsonString != null) return jsonDecode(jsonString) as T;
      return defaultValue;
    } catch (e) {
      debugPrint('❌ Error reading from preferences: $e');
      return defaultValue;
    }
  }

  /// 🗃️ SQLite ডেটাবেসে ডেটা সংরক্ষণ
  Future<int?> insertToDatabase(String table, Map<String, dynamic> data, {ConflictAlgorithm? conflictAlgorithm}) async {
    try {
      if (_database == null) await initialize();
      final now = DateTime.now().millisecondsSinceEpoch;
      data['created_at'] ??= now;
      data['updated_at'] = now;
      
      // Handle calculation_history table specifically for missing columns
      if (table == 'calculation_history') {
        // Add default values for potentially missing columns
        data['needs_sync'] ??= 0;
        data['is_backed_up'] ??= 0;
        
        try {
          return await _database!.insert(table, data, conflictAlgorithm: conflictAlgorithm);
        } catch (insertError) {
          debugPrint('⚠️ Insert error: $insertError');
          
          // Try to recreate the table with the correct schema
          try {
            // Create a backup of existing data
            final existingData = await _database!.query(table);
            debugPrint('📊 Backing up ${existingData.length} records');
            
            // Drop and recreate the table with correct schema
            await _database!.execute('DROP TABLE IF EXISTS $table');
            await _database!.execute('''
              CREATE TABLE $table (
                timestamp INTEGER PRIMARY KEY,
                expression TEXT NOT NULL,
                result TEXT NOT NULL,
                name TEXT,
                note TEXT,
                is_bookmarked INTEGER DEFAULT 0,
                reminder_time INTEGER,
                reminder_triggered INTEGER DEFAULT 0,
                is_alarm_enabled INTEGER DEFAULT 0,
                alarm_time INTEGER,
                alarm_sound_path TEXT,
                needs_sync INTEGER DEFAULT 0,
                is_backed_up INTEGER DEFAULT 0,
                created_at INTEGER,
                updated_at INTEGER
              )
            ''');
            
            // Restore data
            for (var record in existingData) {
              // Ensure the record has the new columns
              record['needs_sync'] ??= 0;
              record['is_backed_up'] ??= 0;
              await _database!.insert(table, record);
            }
            
            // Try the original insert again
            return await _database!.insert(table, data, conflictAlgorithm: conflictAlgorithm);
          } catch (recreateError) {
            debugPrint('❌ Failed to recreate table: $recreateError');
            
            // Last resort: delete the database and recreate it
            await _database!.close();
            final databasesPath = await getDatabasesPath();
            final path = join(databasesPath, 'bangla_calculator.db');
            await deleteDatabase(path);
            
            // Reinitialize the database
            _database = await openDatabase(
              path,
              version: 5,
              onCreate: _createDatabase,
              onUpgrade: _upgradeDatabase,
            );
            
            // Try insert one more time
            return await _database!.insert(table, data, conflictAlgorithm: conflictAlgorithm);
          }
        }
      }
      
      // For other tables, proceed normally
      return await _database!.insert(table, data, conflictAlgorithm: conflictAlgorithm);
    } catch (e) {
      debugPrint('❌ Error inserting to database: $e');
      return null;
    }
  }

  /// 📝 SQLite ডেটাবেসে ডেটা আপডেট
  Future<int?> updateInDatabase(String table, Map<String, dynamic> data, String whereClause, List<dynamic> whereArgs) async {
    try {
      if (_database == null) await initialize();
      data['updated_at'] = DateTime.now().millisecondsSinceEpoch;
      return await _database!.update(table, data, where: whereClause, whereArgs: whereArgs);
    } catch (e) {
      debugPrint('❌ Error updating database: $e');
      return null;
    }
  }

  /// 📖 SQLite ডেটাবেস থেকে ডেটা পড়া
  Future<List<Map<String, dynamic>>> queryFromDatabase(String table, {String? where, List<dynamic>? whereArgs, String? orderBy, int? limit}) async {
    try {
      if (_database == null) await initialize();
      return await _database!.query(table, where: where, whereArgs: whereArgs, orderBy: orderBy, limit: limit);
    } catch (e) {
      debugPrint('❌ Error querying database: $e');
      return [];
    }
  }

  /// 🗑️ SQLite ডেটাবেস থেকে ডেটা মুছে ফেলা
  Future<int?> deleteFromDatabase(String table, String whereClause, List<dynamic> whereArgs) async {
    try {
      if (_database == null) await initialize();
      return await _database!.delete(table, where: whereClause, whereArgs: whereArgs);
    } catch (e) {
      debugPrint('❌ Error deleting from database: $e');
      return null;
    }
  }
  
  /// 💾 সম্পূর্ণ ডেটা ব্যাকআপ তৈরি করা
  Future<bool> createFullBackup() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final backupData = <String, dynamic>{};
      if (_prefs != null) {
        backupData['preferences'] = _prefs!.getKeys().fold<Map<String, dynamic>>(
          {},
          (map, key) => map..[key] = _prefs!.get(key),
        );
      }
      if (_database != null) {
        backupData['calculation_history'] = await queryFromDatabase('calculation_history');
        backupData['todo_items'] = await queryFromDatabase('todo_items');
      }
      final backupJson = jsonEncode(backupData);
      final fileName = 'backup_$timestamp.json';
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(backupJson);
      return true;
    } catch (e) {
      debugPrint('❌ Error creating backup: $e');
      return false;
    }
  }

  /// 📊 স্টোরেজ স্ট্যাটিস্টিক্স
  Future<Map<String, dynamic>> getStorageStats() async {
    try {
      final stats = <String, dynamic>{};
      if (_database != null) {
        final historyCount = Sqflite.firstIntValue(await _database!.rawQuery('SELECT COUNT(*) FROM calculation_history'));
        final todoCount = Sqflite.firstIntValue(await _database!.rawQuery('SELECT COUNT(*) FROM todo_items'));
        stats['calculation_history_count'] = historyCount;
        stats['todo_items_count'] = todoCount;
      }
      final directory = await getApplicationDocumentsDirectory();
      final files = directory.listSync();
      stats['total_files'] = files.length;
      int totalSize = 0;
      for (final file in files) {
        if (file is File) {
          totalSize += await file.length();
        }
      }
      stats['total_size_bytes'] = totalSize;
      return stats;
    } catch (e) {
      debugPrint('❌ Error getting storage stats: $e');
      return {};
    }
  }
}
