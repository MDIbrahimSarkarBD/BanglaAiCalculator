import 'dart:convert';

// টেবিলের নাম
final String tableBackups = 'backups';

// ডেটাবেস কলামের নামগুলো এখানে ডিফাইন করা হয়েছে
class BackupFields {
  static final List<String> values = [
    id, title, feature, category, data, createdAt
  ];

  static final String id = '_id';
  static final String title = 'title';
  static final String feature = 'feature';
  static final String category = 'category';
  static final String data = 'data';
  static final String createdAt = 'createdAt';
}

// START: পরিবর্তন করা হয়েছে
// 'BackupModel' কে 'Backup' করা হয়েছে এবং 'title' যোগ করা হয়েছে
class Backup {
  final int? id;
  final String title; // লিস্টে দেখানোর জন্য টাইটেল
  final String feature; // 'featureType' এর পরিবর্তে
  final String category;
  final String data;
  final DateTime createdAt;

  Backup({
    this.id,
    required this.title,
    required this.feature,
    required this.category,
    required this.data,
    required this.createdAt,
  });
// ================== সমাধান: এই ফ্যাক্টরি কনস্ট্রাক্টরটি যোগ করুন ==================
  factory Backup.create({
    required String featureType,
    required String category,
    required Map<String, dynamic> dataMap,
  }) {
    // ডেটা ম্যাপকে JSON স্ট্রিং-এ রূপান্তর করা
    String jsonData = jsonEncode(dataMap);

    // এক্সপ্রেশন থেকে একটি সংক্ষিপ্ত টাইটেল তৈরি করা
    String title = dataMap['expression'] ?? 'Calculation';
    if (title.length > 20) {
      title = '${title.substring(0, 20)}...';
    }

    return Backup(
      feature: featureType,
      category: category,
      title: title,
      data: jsonData,
      createdAt: DateTime.now(),
    );
  }
  // =====================================================================

// ডাটাবেসের জন্য ম্যাপে রূপান্তর
  Map<String, dynamic> toMap() {
    return {
      // এখানে 'id' এর পরিবর্তে BackupFields.id ব্যবহার করুন
      BackupFields.id: id,
      BackupFields.title: title,
      BackupFields.feature: feature,
      BackupFields.category: category,
      BackupFields.data: data,
      BackupFields.createdAt: createdAt.toIso8601String(),
    };
  }

  // ডেটাবেস থেকে পাওয়া ম্যাপ থেকে অবজেক্ট তৈরি করে
  // ডেটাবেস থেকে পাওয়া ম্যাপ থেকে অবজেক্ট তৈরি করে
  factory Backup.fromMap(Map<String, dynamic> map) {
    return Backup(
      // এখানেও 'id' এর পরিবর্তে BackupFields.id ব্যবহার করুন
      id: map[BackupFields.id],
      title: map[BackupFields.title],
      feature: map[BackupFields.feature],
      category: map[BackupFields.category],
      data: map[BackupFields.data],
      createdAt: DateTime.parse(map[BackupFields.createdAt]),
    );
  }
}
// END: পরিবর্তন

