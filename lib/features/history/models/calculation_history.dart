import 'package:intl/intl.dart';

// একটি একক গণনার এন্ট্রি উপস্থাপন করে।
class CalculationEntry {
  final String expression; // গণনার এক্সপ্রেশন (যেমন: "2+2")
  final String result; // গণনার ফলাফল (যেমন: "4")
  final DateTime timestamp; // গণনাটি কখন করা হয়েছিল তার টাইমস্ট্যাম্প
  String? name; // গণনার জন্য একটি ঐচ্ছিক নাম
  String? note; // গণনার জন্য একটি ঐচ্ছিক নোট
  bool isBookmarked; // এন্ট্রিটি বুকমার্ক করা হয়েছে কিনা
  DateTime? reminderTime; // রিমাইন্ডারের জন্য সময়
  bool reminderTriggered; // রিমাইন্ডারটি অ্যাক্টিভ হয়েছে কিনা
  bool isAlarmEnabled; // অ্যালার্ম সক্রিয় করা হয়েছে কিনা
  DateTime? alarmTime; // অ্যালার্মের জন্য সময়
  String? alarmSoundPath; // অ্যালার্মের জন্য সাউন্ড ফাইলের পাথ
  bool needsSync; // ডাটাবেসে সিঙ্ক্রোনাইজ করা লাগবে কিনা
  bool isBackedUp; // এন্ট্রিটি ডাটাবেসে ব্যাকআপ করা হয়েছে কিনা

  // CalculationEntry ক্লাসের কনস্ট্রাক্টর।
  CalculationEntry({
    required this.expression,
    required this.result,
    required this.timestamp,
    this.name,
    this.note,
    this.isBookmarked = false,
    this.reminderTime,
    this.reminderTriggered = false,
    this.isAlarmEnabled = false,
    this.alarmTime,
    this.alarmSoundPath,
    this.needsSync = false,
    this.isBackedUp = false,
  });

  // একটি বিদ্যমান এন্ট্রির অনুলিপি তৈরি করে এবং নির্দিষ্ট ফিল্ড আপডেট করে।
  CalculationEntry copyWith({
    String? expression,
    String? result,
    DateTime? timestamp,
    String? name,
    String? note,
    bool? isBookmarked,
    DateTime? reminderTime,
    bool? reminderTriggered,
    bool? isAlarmEnabled,
    DateTime? alarmTime,
    String? alarmSoundPath,
    bool? needsSync,
    bool? isBackedUp,
  }) {
    return CalculationEntry(
      expression: expression ?? this.expression,
      result: result ?? this.result,
      timestamp: timestamp ?? this.timestamp,
      name: name ?? this.name,
      note: note ?? this.note,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      reminderTime: reminderTime ?? this.reminderTime,
      reminderTriggered: reminderTriggered ?? this.reminderTriggered,
      isAlarmEnabled: isAlarmEnabled ?? this.isAlarmEnabled,
      alarmTime: alarmTime ?? this.alarmTime,
      alarmSoundPath: alarmSoundPath ?? this.alarmSoundPath,
      needsSync: needsSync ?? this.needsSync,
      isBackedUp: isBackedUp ?? this.isBackedUp,
    );
  }

  // স্টোরেজের জন্য JSON ফরম্যাটে রূপান্তর করে।
  Map<String, dynamic> toJson() {
    return {
      'expression': expression,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
      'name': name,
      'note': note,
      'isBookmarked': isBookmarked,
      'reminderTime': reminderTime?.toIso8601String(),
      'reminderTriggered': reminderTriggered,
      'isAlarmEnabled': isAlarmEnabled,
      'alarmTime': alarmTime?.toIso8601String(),
      'alarmSoundPath': alarmSoundPath,
      'needsSync': needsSync,
      'isBackedUp': isBackedUp,
    };
  }

  // ডেটাবেসের জন্য ম্যাপ ফরম্যাটে রূপান্তর করে (SQLite এর জন্য boolean → integer)
  Map<String, dynamic> toMap() {
    return {
      'expression': expression,
      'result': result,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'name': name,
      'note': note,
      'is_bookmarked': isBookmarked ? 1 : 0,
      'reminder_time': reminderTime?.millisecondsSinceEpoch,
      'reminder_triggered': reminderTriggered ? 1 : 0,
      'is_alarm_enabled': isAlarmEnabled ? 1 : 0,
      'alarm_time': alarmTime?.millisecondsSinceEpoch,
      'alarm_sound_path': alarmSoundPath,
      'needs_sync': needsSync ? 1 : 0,
      'is_backed_up': isBackedUp ? 1 : 0,
    };
  }

  // JSON থেকে CalculationEntry অবজেক্ট তৈরি করে।
  factory CalculationEntry.fromJson(Map<String, dynamic> json) {
    return CalculationEntry(
      expression: json['expression'],
      result: json['result'],
      timestamp: DateTime.parse(json['timestamp']),
      name: json['name'],
      note: json['note'],
      isBookmarked: _parseBool(json['isBookmarked']),
      reminderTime: json['reminderTime'] != null
          ? DateTime.parse(json['reminderTime'])
          : null,
      reminderTriggered: _parseBool(json['reminderTriggered']),
      isAlarmEnabled: _parseBool(json['isAlarmEnabled']),
      alarmTime:
      json['alarmTime'] != null ? DateTime.parse(json['alarmTime']) : null,
      alarmSoundPath: json['alarmSoundPath'],
      needsSync: _parseBool(json['needsSync']),
      isBackedUp: _parseBool(json['isBackedUp']),
    );
  }

  // ডেটাবেস ম্যাপ থেকে CalculationEntry অবজেক্ট তৈরি করে।
  factory CalculationEntry.fromMap(Map<String, dynamic> map) {
    return CalculationEntry(
      expression: map['expression'],
      result: map['result'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      name: map['name'],
      note: map['note'],
      isBookmarked: (map['is_bookmarked'] ?? 0) == 1,
      reminderTime: map['reminder_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['reminder_time'])
          : null,
      reminderTriggered: (map['reminder_triggered'] ?? 0) == 1,
      isAlarmEnabled: (map['is_alarm_enabled'] ?? 0) == 1,
      alarmTime: map['alarm_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['alarm_time'])
          : null,
      alarmSoundPath: map['alarm_sound_path'],
      needsSync: (map['needs_sync'] ?? 0) == 1,
      isBackedUp: (map['is_backed_up'] ?? 0) == 1,
    );
  }

  // বুলিয়ান ভ্যালু পার্স করার হেল্পার মেথড (integer বা boolean উভয়ই সাপোর্ট করে)
  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    return false;
  }

  // ফরম্যাট করা তারিখ এবং সময় প্রদান করে।
  String get formattedDate {
    return DateFormat('yyyy-MM-dd HH:mm').format(timestamp);
  }
}

// গণনার ইতিহাস পরিচালনা করে।
class CalculationHistory {
  List<CalculationEntry> entries = []; // গণনার এন্ট্রিগুলির তালিকা

  // CalculationHistory ক্লাসের কনস্ট্রাক্টর।
  CalculationHistory();

  // ইতিহাসে একটি নতুন গণনা যোগ করে।
  void addCalculation(String expression, String result,
      {String? name, String? note, bool isSynced = false}) {
    final entry = CalculationEntry(
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
      name: name,
      note: note,
      needsSync: isSynced,
      isBackedUp: false,
    );
    entries.add(entry);
  }

  // ইনডেক্স দ্বারা একটি এন্ট্রি মুছে ফেলে।
  void deleteEntry(int index) {
    if (index >= 0 && index < entries.length) {
      entries.removeAt(index);
    }
  }

  // একটি এন্ট্রি আপডেট করে (নাম, নোট, বুকমার্ক স্থিতি)।
  void updateEntry(int index,
      {String? name, String? note, bool? isBookmarked}) {
    if (index >= 0 && index < entries.length) {
      final entry = entries[index];
      entry.name = name ?? entry.name;
      entry.note = note ?? entry.note;
      if (isBookmarked != null) {
        entry.isBookmarked = isBookmarked;
      }
    }
  }

  // শুধুমাত্র বুকমার্ক করা এন্ট্রিগুলি প্রদান করে।
  List<CalculationEntry> getBookmarkedEntries() {
    // বুকমার্ক করা এন্ট্রিগুলো ফিল্টার করে এবং সেগুলোকে বিপরীত ক্রমে প্রদান করে। [2, 6]
    return entries
        .where((entry) => entry.isBookmarked)
        .toList()
        .reversed
        .toList();
  }

  // আজকের দিনের এন্ট্রিগুলি প্রদান করে।
  List<CalculationEntry> getTodayEntries() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return entries.where((entry) {
      final entryDate =
      DateTime(
          entry.timestamp.year, entry.timestamp.month, entry.timestamp.day);
      return entryDate.isAtSameMomentAs(today);
    }).toList();
  }

  // এই সপ্তাহের এন্ট্রিগুলি প্রদান করে।
  List<CalculationEntry> getThisWeekEntries() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startDate = DateTime(
        startOfWeek.year, startOfWeek.month, startOfWeek.day);

    return entries.where((entry) {
      return entry.timestamp.isAfter(startDate) ||
          entry.timestamp.isAtSameMomentAs(startDate);
    }).toList();
  }

  // এই মাসের এন্ট্রিগুলি প্রদান করে।
  List<CalculationEntry> getThisMonthEntries() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    return entries.where((entry) {
      return entry.timestamp.isAfter(startOfMonth) ||
          entry.timestamp.isAtSameMomentAs(startOfMonth);
    }).toList();
  }

  // স্টোরেজের জন্য ফরম্যাটে তালিকা রূপান্তর করে।
  List<Map<String, dynamic>> toJson() {
    return entries.map((entry) => entry.toJson()).toList();
  }

  // JSON থেকে CalculationHistory অবজেক্ট তৈরি করে।
  factory CalculationHistory.fromJson(List<dynamic> json) {
    final history = CalculationHistory();
    history.entries =
        json.map((item) => CalculationEntry.fromJson(item)).toList();
    return history;
  }
}