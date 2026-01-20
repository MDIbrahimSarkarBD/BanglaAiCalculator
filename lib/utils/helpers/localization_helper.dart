/// সংখ্যা এবং টেক্সট স্থানীয়করণের জন্য একটি সহায়ক ক্লাস।
/// এই ক্লাসটি ইংরেজি ও বাংলা সংখ্যার মধ্যে রূপান্তর করার ফাংশন সরবরাহ করে।
class LocalizationHelper {
  // ডিজিট রূপান্তরের জন্য মেমোাইজেশন ক্যাশ।
  static final Map<String, String> _banglaConversionCache = {};
  static final Map<String, String> _englishConversionCache = {};

  /// একটি স্ট্রিংকে বাংলা সংখ্যায় রূপান্তর করে।
  /// এটি স্ট্রিংএর মধ্যে থাকা ইংরেজি সংখ্যাগুলিকে বাংলা সংখ্যায় পরিবর্তন করে।
  static String convertToBanglaDigits(String input) {
    if (_banglaConversionCache.containsKey(input)) {
      return _banglaConversionCache[input]!;
    }

    const Map<String, String> digitMap = {
      '0': '০', '1': '১', '2': '২', '3': '৩', '4': '৪',
      '5': '৫', '6': '৬', '7': '৭', '8': '৮', '9': '৯',
    };

    final result = input.split('').map((char) => digitMap[char] ?? char).join('');
    _banglaConversionCache[input] = result;
    return result;
  }

  /// একটি স্ট্রিংকে ইংরেজি সংখ্যায় রূপান্তর করে।
  /// এটি স্ট্রিংএর মধ্যে থাকা বাংলা সংখ্যাগুলিকে ইংরেজি সংখ্যায় পরিবর্তন করে।
  static String convertToEnglishDigits(String input) {
    if (_englishConversionCache.containsKey(input)) {
      return _englishConversionCache[input]!;
    }

    const Map<String, String> digitMap = {
      '০': '0', '১': '1', '২': '2', '৩': '3', '৪': '4',
      '৫': '5', '৬': '6', '৭': '7', '৮': '8', '৯': '9',
    };

    final result = input.split('').map((char) => digitMap[char] ?? char).join('');
    _englishConversionCache[input] = result;
    return result;
  }
}
