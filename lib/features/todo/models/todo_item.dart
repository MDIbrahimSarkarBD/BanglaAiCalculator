// টুডু আইটেম মডেল - একটি কাজের তথ্য সংরক্ষণের জন্য
class TodoItem {
  // টুডু আইটেমের ইউনিক আইডি
  String id;
  // টুডু আইটেমের শিরোনাম
  String title;
  // টুডু আইটেমের বিবরণ (ঐচ্ছিক)
  String? description;
  // টুডু আইটেম সম্পূর্ণ হয়েছে কিনা
  bool isCompleted;
  // টুডু আইটেম তৈরির তারিখ
  DateTime createdAt;
  // টুডু আইটেম আপডেটের তারিখ (ঐচ্ছিক)
  DateTime? updatedAt;

  // কনস্ট্রাক্টর - নতুন টুডু আইটেম তৈরি করার জন্য
  TodoItem({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.updatedAt,
  });

  // JSON এ রূপান্তর - ডেটা সংরক্ষণের জন্য
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // ডেটাবেসের জন্য ম্যাপ ফরম্যাটে রূপান্তর করে (SQLite এর জন্য boolean → integer)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt?.millisecondsSinceEpoch,
    };
  }

  // JSON থেকে তৈরি - সংরক্ষিত ডেটা থেকে অবজেক্স্ট তৈরি
  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      isCompleted: _parseBool(json['isCompleted']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  // ডেটাবেস ম্যাপ থেকে TodoItem অবজেক্ট তৈরি করে।
  factory TodoItem.fromMap(Map<String, dynamic> map) {
    return TodoItem(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isCompleted: (map['is_completed'] ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      updatedAt: map['updated_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updated_at'])
          : null,
    );
  }

  // বুলিয়ান ভ্যালু পার্স করার হেল্পার মেথড (integer বা boolean উভয়ই সাপোর্ট করে)
  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    return false;
  }

  // কপি তৈরি - আপডেটেড ফিল্ড সহ নতুন অবজেক্স্ট তৈরি
  TodoItem copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}