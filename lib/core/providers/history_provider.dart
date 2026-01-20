import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../../features/history/models/calculation_history.dart';
import '../../utils/services/notification_service.dart';
import '../../utils/services/storage_service.dart';

/// 🗄️ উন্নত হিস্টরি প্রোভাইডার - রোবাস্ট স্টোরেজ সহ ক্যালকুলেশন ইতিহাস ব্যবস্থাপনার জন্য
class HistoryProvider with ChangeNotifier {
  CalculationHistory _history = CalculationHistory();
  static const String _storageKey = 'calculation_history';
  static const String _tableName = 'calculation_history';
  bool _isLoading = false;
  String? _lastError;
  final StorageService _storageService = StorageService.instance;

  /// কনস্ট্রাক্টর - স্টোরেজ থেকে ডেটা লোড করে
  HistoryProvider() {
    _initializeStorage();
  }

  /// 🚀 স্টোরেজ সিস্টেম ইনিশিয়ালাইজ করা
  Future<void> _initializeStorage() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _storageService.initialize();
      await _loadFromEnhancedStorage();
    } catch (e) {
      _lastError = 'Storage initialization failed: $e';
      debugPrint('❌ $_lastError');
      await _loadFromStorage(); // Fallback
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ------------------- Getters ------------------- //
  List<CalculationEntry> get entries => _history.entries;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  List<CalculationEntry> getTodayEntries() => _history.getTodayEntries();
  List<CalculationEntry> getThisWeekEntries() => _history.getThisWeekEntries();
  List<CalculationEntry> getThisMonthEntries() => _history.getThisMonthEntries();
  List<CalculationEntry> getBookmarkedEntries() => _history.getBookmarkedEntries();

  // ------------------- CRUD Operations ------------------- //

  /// 📝 ইতিহাসে ক্যালকুলেশন যোগ করার উন্নত মেথড
  Future<void> addCalculation(String expression, String result, {String? name, String? note}) async {
    final entry = CalculationEntry(
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
      name: name,
      note: note,
    );
    _history.entries.insert(0, entry);
    await _saveToEnhancedStorage(entry);
    notifyListeners();
  }

  /// 🗑️ সম্পূর্ণ ইতিহাস মুছে ফেলার উন্নত মেথড
  Future<void> clearHistory() async {
    _history.entries.clear();
    await _storageService.deleteFromDatabase(_tableName, '1=1', []);
    await _saveToStorage(); // Clear fallback storage as well
    notifyListeners();
  }

  /// 🗑️ নির্দিষ্ট এন্ট্রি মুছে ফেলার উন্নত মেথড
  Future<void> removeEntry(CalculationEntry entry) async {
    final index = _history.entries.indexWhere((e) => e.timestamp == entry.timestamp);
    if (index != -1) {
      _history.entries.removeAt(index);
      await _storageService.deleteFromDatabase(_tableName, 'timestamp = ?', [entry.timestamp.millisecondsSinceEpoch]);
      await _saveToStorage();
      notifyListeners();
    }
  }

  /// 🔖 বুকমার্ক স্টেটাস টগল করার মেথড
  Future<void> toggleBookmark(CalculationEntry entry) async {
    final index = _history.entries.indexWhere((e) => e.timestamp == entry.timestamp);
    if (index != -1) {
      final updatedEntry = entry.copyWith(isBookmarked: !entry.isBookmarked);
      _history.entries[index] = updatedEntry;
      await _updateEntryInDb(updatedEntry);
      notifyListeners();
    }
  }

  /// ⏰ এন্ট্রির জন্য রিমাইন্ডার সেট করার মেথড
  Future<void> setReminder(CalculationEntry entry, DateTime reminderTime) async {
    final index = _history.entries.indexWhere((e) => e.timestamp == entry.timestamp);
    if (index != -1) {
      final updatedEntry = entry.copyWith(reminderTime: reminderTime, reminderTriggered: false);
      _history.entries[index] = updatedEntry;
      await NotificationService.scheduleReminderNotification(updatedEntry);
      await _updateEntryInDb(updatedEntry);
      notifyListeners();
    }
  }

  /// ⏰ এন্ট্রির রিমাইন্ডার মুছে ফেলার মেথড
  Future<void> clearReminder(CalculationEntry entry) async {
    final index = _history.entries.indexWhere((e) => e.timestamp == entry.timestamp);
    if (index != -1) {
      await NotificationService.cancelReminderNotification(entry);
      final updatedEntry = entry.copyWith(reminderTime: null, reminderTriggered: false);
      _history.entries[index] = updatedEntry;
      await _updateEntryInDb(updatedEntry);
      notifyListeners();
    }
  }

  /// 🔔 একটি নির্দিষ্ট এন্ট্রিকে অ্যাক্টিভেট করে
  Future<void> activateReminder(String timestamp) async {
    final int time = int.parse(timestamp);
    final index = _history.entries.indexWhere((entry) => entry.timestamp.millisecondsSinceEpoch == time);

    if (index != -1) {
      final updatedEntry = _history.entries[index].copyWith(reminderTriggered: true);
      _history.entries[index] = updatedEntry;
      await _updateEntryInDb(updatedEntry);
      notifyListeners();
    }
  }

  // updateEntry(updatedEntry)
  /// 📝 এন্ট্রি আপডেট করার মেথড
  Future<void> updateEntry(CalculationEntry updatedEntry) async {
    final index = _history.entries.indexWhere((e) => e.timestamp == updatedEntry.timestamp);
    if (index != -1) {
      _history.entries[index] = updatedEntry;
      await _updateEntryInDb(updatedEntry);
      notifyListeners();
    }
  }

  /// 📝 এন্ট্রির নাম আপডেট করার মেথড
  Future<void> updateEntryName(CalculationEntry entry, String name, bool isBangla) async {
    final index = _history.entries.indexWhere((e) => e.timestamp == entry.timestamp);
    if (index != -1) {
      final updatedEntry = entry.copyWith(name: name);
      _history.entries[index] = updatedEntry;
      await _updateEntryInDb(updatedEntry);
      notifyListeners();
    }
  }

  /// 📝 এন্ট্রির নোট আপডেট করার মেথড
  Future<void> updateEntryNote(CalculationEntry entry, String note, bool isBangla) async {
    final index = _history.entries.indexWhere((e) => e.timestamp == entry.timestamp);
    if (index != -1) {
      final updatedEntry = entry.copyWith(note: note);
      _history.entries[index] = updatedEntry;
      await _updateEntryInDb(updatedEntry);
      notifyListeners();
    }
  }

  // entry needsSync to true if it is backed up
  Future<void> setEntryNeedsSync(CalculationEntry entry, bool needsSync) async {
    final index = _history.entries.indexWhere((e) => e.timestamp == entry.timestamp);
    if (index != -1) {
      final updatedEntry = entry.copyWith(needsSync: needsSync);
      _history.entries[index] = updatedEntry;
      await _updateEntryInDb(updatedEntry);
      notifyListeners();
    }
  }

  // ------------------- Storage Methods ------------------- //

  /// 🗃️ উন্নত স্টোরেজ থেকে ডেটা লোড করা
  Future<void> _loadFromEnhancedStorage() async {
    final data = await _storageService.queryFromDatabase(_tableName, orderBy: 'timestamp DESC');
    _history.entries = data.map((item) => CalculationEntry.fromMap(item)).toList();
  }

  /// 💾 ডেটাবেসে একটি এন্ট্রি আপডেট বা ইনসার্ট করা
  Future<void> _updateEntryInDb(CalculationEntry entry) async {
    await _storageService.insertToDatabase(_tableName, entry.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    await _saveToStorage(); // SharedPreferences-এ ও সেভ করা
  }

  /// 💾 উন্নত স্টোরেজে একটি নতুন এন্ট্রি সংরক্ষণ করা
  Future<void> _saveToEnhancedStorage(CalculationEntry entry) async {
    await _storageService.insertToDatabase(_tableName, entry.toMap());
    await _saveToStorage();
  }

  /// 💾 SharedPreferences থেকে ডেটা লোড করা (ফলব্যাক)
  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_storageKey);
    if (historyJson != null) {
      final List<dynamic> decoded = jsonDecode(historyJson);
      _history = CalculationHistory.fromJson(decoded);
    }
  }

  /// 💾 SharedPreferences-এ ডেটা সংরক্ষণ করা (ফলব্যাক)
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = jsonEncode(_history.toJson());
    await prefs.setString(_storageKey, historyJson);
  }

  /// 🔄 ডেটা consistency যাচাই এবং সংশোধন
  Future<void> validateDataConsistency() async {
    try {
      final dbData = await _storageService.queryFromDatabase(_tableName, orderBy: 'timestamp DESC');
      final dbEntries = dbData.map((item) => CalculationEntry.fromMap(item)).toList();

      if (!listEquals(_history.entries, dbEntries)) {
        debugPrint('⚠️ Data inconsistency detected. Syncing from database...');
        _history.entries = dbEntries;
        await _saveToStorage();
        notifyListeners();
        debugPrint('✅ Data consistency restored');
      }
    } catch (e) {
      debugPrint('❌ Error validating data consistency: $e');
    }
  }
}
