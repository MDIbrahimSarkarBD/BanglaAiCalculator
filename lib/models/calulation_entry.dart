// ফাইল: lib/models/calculation_entry.dart

class CalculationEntry {
  // ... (অন্যান্য প্রপার্টি)
  final bool isBookmarked;
  final bool isBackedUp;
  final bool needsSync; // নতুন প্রপার্টি যোগ করা হয়েছে

  CalculationEntry({
    // ... (অন্যান্য প্যারামিটার)
    this.isBookmarked = false,
    this.isBackedUp = false,
    this.needsSync = false, // ডিফল্ট মান false
  });

  // copyWith মেথড আপডেট করুন
  CalculationEntry copyWith({
    // ... (অন্যান্য প্যারামিটার)
    bool? isBookmarked,
    bool? isBackedUp,
    bool? needsSync, // নতুন প্যারামিটার
  }) {
    return CalculationEntry(
      // ... (অন্যান্য অ্যাসাইনমেন্ট)
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isBackedUp: isBackedUp ?? this.isBackedUp,
      needsSync: needsSync ?? this.needsSync, // নতুন অ্যাসাইনমেন্ট
    );
  }

  // toMap মেথড আপডেট করুন
  Map<String, dynamic> toMap() {
    return {
      // ... (অন্যান্য কী-ভ্যালু)
      'isBookmarked': isBookmarked,
      'isBackedUp': isBackedUp,
      'needsSync': needsSync, // নতুন কী-ভ্যালু
    };
  }

  // fromMap ফ্যাক্টরি কনস্ট্রাক্টর আপডেট করুন
  factory CalculationEntry.fromMap(Map<String, dynamic> map) {
    return CalculationEntry(
      // ... (অন্যান্য অ্যাসাইনমেন্ট)
      isBookmarked: map['isBookmarked'] ?? false,
      isBackedUp: map['isBackedUp'] ?? false,
      needsSync: map['needsSync'] ?? false, // নতুন অ্যাসাইনমেন্ট
    );
  }
}
