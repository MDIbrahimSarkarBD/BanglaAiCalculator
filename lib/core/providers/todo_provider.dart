import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../features/todo/models/todo_item.dart';
import '../../features/todo/services/google_drive_service.dart';
import '../../utils/services/storage_service.dart';

// 🗄️ উন্নত টুডু প্রোভাইডার - রোবাস্ট স্টোরেজ সহ টুডু তালিকা ব্যবস্থাপনার জন্য
class TodoProvider with ChangeNotifier {
  final List<TodoItem> _todos = []; // টুডু আইটেমের তালিকা
  final GoogleDriveService _driveService = GoogleDriveService(); // গুগল ড্রাইভ সেবা
  static const String _tableName = 'todo_items'; // ডেটাবেস টেবিল নাম
  bool _isSyncing = false; // সিঙ্ক অবস্থা
  bool _isLoading = false; // লোডিং স্টেট - ডেটা লোড হচ্ছে কিনা
  String? _lastError; // শেষ ত্রুটির বার্তা
  DateTime? _lastSynced; // শেষ সিঙ্কের সময়
  final StorageService _storageService = StorageService.instance;

  // কনস্ট্রাক্টর - স্টোরেজ থেকে ডেটা লোড করে
  TodoProvider() {
    _initializeStorage();
  }


  // গেটার মেথডসমূহ - ডেটা অ্যাক্সেসের জন্য
  List<TodoItem> get todos => List.unmodifiable(_todos); // সকল টুডু আইটেম
  bool get isSyncing => _isSyncing; // সিঙ্ক হচ্ছে কিনা
  bool get isLoading => _isLoading; // লোডিং স্টেট
  String? get lastError => _lastError; // শেষ ত্রুটির বার্তা
  DateTime? get lastSynced => _lastSynced; // শেষ সিঙ্কের সময়

  // 🔧 স্টোরেজ ইনিশিয়ালাইজেশন - উন্নত স্টোরেজ সিস্টেম সেটআপ
  Future<void> _initializeStorage() async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      await _storageService.initialize();
      await _loadFromEnhancedStorage();
    } catch (e) {
      _lastError = 'স্টোরেজ ইনিশিয়ালাইজেশন ব্যর্থ: $e';
      // ফলব্যাক - পুরাতন স্টোরেজ সিস্টেম ব্যবহার
      await _loadFromStorage();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // নতুন টুডু আইটেম যোগ করার মেথড
  Future<void> addTodo(TodoItem todo) async {
    _todos.add(todo);
    await _storageService.insertToDatabase(_tableName, todo.toMap());
    await _saveToStorage();
    notifyListeners();
  }

  // বিদ্যমান টুডু আইটেম আপডেট করার মেথড
  Future<void> updateTodo(String id, TodoItem updatedTodo) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index] = updatedTodo;
      await _storageService.updateInDatabase(_tableName, updatedTodo.toMap(), 'id = ?', [id]);
      await _saveToStorage();
      notifyListeners();
    }
  }

  // টুডু আইটেমের সম্পূর্ণতার অবস্থা টগল করার মেথড
  Future<void> toggleTodoStatus(String id) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      final todo = _todos[index];
      final updatedTodo = todo.copyWith(
        isCompleted: !todo.isCompleted,
        updatedAt: DateTime.now(),
      );
      _todos[index] = updatedTodo;
      await _storageService.updateInDatabase(_tableName, updatedTodo.toMap(), 'id = ?', [id]);
      await _saveToStorage();
      notifyListeners();
    }
  }

  // টুডু আইটেম মুছে ফেলার মেথড
  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((todo) => todo.id == id);
    await _storageService.deleteFromDatabase(_tableName, 'id = ?', [id]);
    await _saveToStorage();
    notifyListeners();
  }

  // সকল টুডু মুছে ফেলার মেথড
  Future<void> clearTodos() async {
    _todos.clear();
    await _storageService.deleteFromDatabase(_tableName, '1=1', []);
    await _saveToStorage();
    notifyListeners();
  }

  // গুগল ড্রাইভের সাথে সিঙ্ক করার মেথড
  Future<bool> syncWithGoogleDrive() async {
    if (_isSyncing) return false;

    _isSyncing = true;
    _lastError = null;
    notifyListeners();

    try {
      final isSignedIn = await _driveService.checkSignInStatus();
      if (!isSignedIn) {
        final account = await _driveService.signIn();
        if (account == null) {
          _lastError = 'সাইন-ইন বাতিল করা হয়েছে';
          _isSyncing = false;
          notifyListeners();
          return false;
        }
      }

      final success = await _driveService.uploadTodos(_todos);
      if (success) {
        _lastSynced = DateTime.now();
      } else {
        _lastError = 'টুডু আপলোড করতে ব্যর্থ';
      }

      _isSyncing = false;
      notifyListeners();
      return success;
    } catch (e) {
      _lastError = 'সিঙ্ক ব্যর্থ: $e';
      _isSyncing = false;
      notifyListeners();
      return false;
    }
  }

  // উন্নত স্টোরেজ থেকে ডেটা লোড করা
  Future<void> _loadFromEnhancedStorage() async {
    try {
      final data = await _storageService.queryFromDatabase(_tableName);
      _todos.clear();
      for (final item in data) {
        _todos.add(TodoItem.fromMap(item));
      }
      if (_todos.isEmpty) {
        await _migrateFromSharedPreferences();
      }
    } catch (e) {
      throw Exception('উন্নত স্টোরেজ থেকে লোড ব্যর্থ: $e');
    }
  }

  // SharedPreferences থেকে ডেটা মাইগ্রেট করা
  Future<void> _migrateFromSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todosJson = prefs.getString('todos');
      if (todosJson != null) {
        final List<dynamic> todosList = json.decode(todosJson);
        for (final todoJson in todosList) {
          final todo = TodoItem.fromJson(todoJson);
          _todos.add(todo);
          await _storageService.insertToDatabase(_tableName, todo.toMap());
        }
        await prefs.remove('todos');
      }
    } catch (e) {
      debugPrint('মাইগ্রেশন ব্যর্থ: $e');
    }
  }

  // পুরাতন স্টোরেজ থেকে লোড করা (ফলব্যাক)
  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todosJson = prefs.getString('todos');
      if (todosJson != null) {
        final List<dynamic> todosList = json.decode(todosJson);
        _todos.clear();
        for (final todoJson in todosList) {
          _todos.add(TodoItem.fromJson(todoJson));
        }
      }
    } catch (e) {
      debugPrint('পুরাতন স্টোরেজ থেকে লোড ব্যর্থ: $e');
    }
  }

  // পুরাতন স্টোরেজে সংরক্ষণ করা (ফলব্যাক)
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todosJson = json.encode(_todos.map((todo) => todo.toJson()).toList());
      await prefs.setString('todos', todosJson);
    } catch (e) {
      debugPrint('পুরাতন স্টোরেজে সংরক্ষণ ব্যর্থ: $e');
    }
  }


  // ✨ New function to load data and seed if necessary
  Future<void> loadAndSeedDatabase() async {
    // First, load existing todos from the database
    // await loadTodosFromDb(); // Assuming you have a function like this

    // Now, check if the list is empty AFTER loading
    if (_todos.isEmpty) {
      // If it's still empty, it means the database was empty.
      // Now we can safely add dummy data.
      addTodo(
        TodoItem(id: '1', title: 'গণিতের হোমওয়ার্ক', createdAt: DateTime.now()),
      );
      addTodo(
        TodoItem(id: '2', title: 'বাজার করা', createdAt: DateTime.now()),
      );
    }
  }

}
