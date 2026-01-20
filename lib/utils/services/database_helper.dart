
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../features/web_reminders/models/web_reminder_model.dart'; // Import the model

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _database;

  DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'reminders.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE web_reminders(
        id TEXT PRIMARY KEY,
        url TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // ✨ Insert a reminder into the database
  Future<int> insertWebReminder(Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert('web_reminders', row);
  }

  // ✨ Get all reminders from the database
  Future<List<WebReminder>> getWebReminders() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('web_reminders', orderBy: 'createdAt DESC');

    // Convert the List<Map<String, dynamic> into a List<WebReminder>.
    return List.generate(maps.length, (i) {
      return WebReminder.fromMap(maps[i]);
    });
  }

  // ✨ Delete a reminder from the database
  Future<int> deleteWebReminder(String id) async {
    Database db = await instance.database;
    return await db.delete(
      'web_reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
