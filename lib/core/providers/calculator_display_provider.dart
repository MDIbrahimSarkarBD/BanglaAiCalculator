import 'package:flutter/foundation.dart';

// একটি একক হিস্টোরি আইটেমের গঠন ধরে রাখার জন্য একটি ক্লাস।
class CalculationHistoryList {
  final int id; // আইডি প্রোভাইডার থেকে আসবে
  final String name;
  final String expression; // যেমন, "2+2"
  final String result; // যেমন, "4"
  final DateTime timestamp; // গণনার সময়, প্রোভাইডার থেকে আসবে

  CalculationHistoryList({
    required this.id, // কনস্ট্রাক্টরে আইডি প্রয়োজন
    this.name = '',
    required this.expression,
    required this.result,
    required this.timestamp, // কনস্ট্রাক্টরে টাইমস্ট্যাম্প প্রয়োজন
  });


}

class CalculatorDisplayProvider extends ChangeNotifier {
  String _displayText = '';

  // এটি একটি কাস্টম টাইপের তালিকা।
  final List<CalculationHistoryList> _history = [];
  int _nextId = 1; // স্বতন্ত্র আইডি তৈরির জন্য একটি কাউন্টার, যা ১ থেকে শুরু হবে।

  // ব্যক্তিগত প্রোপার্টি অ্যাক্সেস করার জন্য পাবলিক গেটার।
  String get displayText => _displayText;

  List<CalculationHistoryList> get history => List.unmodifiable(_history); // একটি অপরিবর্তনযোগ্য তালিকা রিটার্ন করুন

  /// বর্তমান ডিসপ্লে টেক্সট সেট করে।
  set displayText(String value) {
    _displayText = value;
    notifyListeners();
  }
  // get show single item of date
  /// একটি নির্দিষ্ট তারিখের জন্য হিস্টোরি আইটেমগুলি ফিল্টার করে রিটার্ন করে।
  List<CalculationHistoryList> getHistoryByDate(DateTime date) {
    return _history.where((entry) {
      final entryDate = DateTime(entry.timestamp.year, entry.timestamp.month, entry.timestamp.day);
      return entryDate.isAtSameMomentAs(date);
    }).toList();
  }

  /// একটি সম্পন্ন গণনাকে একটি স্বতন্ত্র, স্বয়ংক্রিয়-ক্রমবর্ধমান আইডি সহ হিস্টোরি তালিকায় যুক্ত করে।
  void addToHistory(String expression, String result) {
    // যখন একটি গণনা সম্পন্ন হয়, তখন আমরা একটি নতুন হিস্টোরি এন্ট্রি তৈরি করি।
    final historyEntry = CalculationHistoryList(
      id: _nextId++,
      // বর্তমান আইডি বরাদ্দ করুন এবং পরবর্তীটির জন্য এটি ১ বৃদ্ধি করুন।
      name: _displayText,
      expression: expression,
      result: result,
      timestamp: DateTime.now(), // তৈরির সঠিক সময় রেকর্ড করুন।
    );

    // নতুন এন্ট্রি প্রথমে রাখার জন্য তালিকার শুরুতে যুক্ত করুন।
    _history.insert(0, historyEntry);
    notifyListeners();
  }

  String? getLastHistory() {
    // তালিকাটি খালি কিনা তা পরীক্ষা করুন
    if (_history.isNotEmpty) {
      // যদি খালি না থাকে, তাহলে শেষ আইটেমটি রিটার্ন করুন
      return _history.first.expression;
    }
    // যদি তালিকাটি খালি থাকে, তাহলে null রিটার্ন করুন
    return null;
  }


  /// সম্পূর্ণ গণনার হিস্টোরি মুছে ফেলে এবং আইডি কাউন্টার রিসেট করে।
  void clearHistory() {
    _history.clear();
    _nextId = 1; // হিস্টোরি মুছে ফেলার সময় আইডি কাউন্টার ১-এ রিসেট করুন।
    notifyListeners();
  }
}