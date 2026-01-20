import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// এআই সেবা ক্লাস - OpenAI API এর সাথে যোগাযোগের জন্য
class AIService {
  static const String _baseUrl = 'https://api.openai.com/v1'; // OpenAI API বেস URL
  String? _apiKey; // API কী সংরক্ষণের জন্য

  // কনস্ট্রাক্টর - API কী লোড করে
  AIService() {
    _loadApiKey();
  }

  // SharedPreferences থেকে API কী লোড করা
  Future<void> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString('openai_api_key');
  }

  // API কী কনফিগার করা আছে কিনা চেক করা
  bool get isConfigured => _apiKey != null && _apiKey!.isNotEmpty;

  // সাধারণ বার্তা পাঠানো
  Future<String> sendMessage(String message, {bool isBangla = false}) async {
    if (!isConfigured) {
      throw Exception(isBangla 
          ? 'API কী কনফিগার করা হয়নি'
          : 'API key not configured');
    }

    try {
      // API রিকোয়েস্ট তৈরি করা
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo', // ব্যবহৃত মডেল
          'messages': [
            {
              'role': 'system',
              'content': isBangla
                  ? 'আপনি একটি সহায়ক AI সহকারী। বাংলায় উত্তর দিন।'
                  : 'You are a helpful AI assistant. Respond in English.',
            },
            {
              'role': 'user',
              'content': message,
            },
          ],
          'max_tokens': 500, // সর্বোচ্চ টোকেন সংখ্যার সংখ্যা
          'temperature': 0.7, // উত্তরের সৃজনশীলতার মাত্রা
        }),
      );

      // রেসপন্স চেক করা
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        throw Exception(isBangla 
            ? 'API ত্রুটি: ${response.statusCode}'
            : 'API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception(isBangla 
          ? 'নেটওয়ার্ক ত্রুটি: $e'
          : 'Network error: $e');
    }
  }

  // গণিত সমস্যা সমাধান করা
  Future<String> solveMathProblem(String problem, {bool isBangla = false}) async {
    if (!isConfigured) {
      throw Exception(isBangla 
          ? 'API কী কনফিগার করা হয়নি'
          : 'API key not configured');
    }

    try {
      // গণিত-নির্দিষ্ট প্রম্পট তৈরি করা
      final systemPrompt = isBangla
          ? '''আপনি একটি গণিত বিশেষজ্ঞ AI সহকারী। 
নিম্নলিখিত নিয়ম অনুসরণ করুন:
1. গণিত সমস্যার ধাপে ধাপে সমাধান দিন
2. প্রতিটি ধাপ স্পষ্টভাবে ব্যাখ্যা করুন
3. চূড়ান্ত উত্তর স্পষ্টভাবে উল্লেখ করুন
4. বাংলায় উত্তর দিন'''
          : '''You are a math expert AI assistant.
Follow these rules:
1. Provide step-by-step solutions to math problems
2. Explain each step clearly
3. Clearly state the final answer
4. Respond in English''';

      // API রিকোয়েস্ট পাঠানো
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': systemPrompt,
            },
            {
              'role': 'user',
              'content': problem,
            },
          ],
          'max_tokens': 800, // গণিত সমাধানের জন্য বেশি টোকেন
          'temperature': 0.3, // গণিতের জন্য কম সৃজনশীলতা (বেশি নির্ভুলতা)
        }),
      );

      // রেসপন্স প্রসেসিং
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        throw Exception(isBangla 
            ? 'API ত্রুটি: ${response.statusCode}'
            : 'API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception(isBangla 
          ? 'নেটওয়ার্ক ত্রুটি: $e'
          : 'Network error: $e');
    }
  }

  // টেক্সট অনুবাদ করা (ইংরেজি থেকে বাংলা)
  Future<String> translateText(String text, {String fromLang = 'en', String toLang = 'bn'}) async {
    if (!isConfigured) {
      throw Exception('API key not configured');
    }

    try {
      // অনুবাদ প্রম্পট তৈরি করা
      final prompt = '''Translate the following text from ${fromLang == 'en' ? 'English' : 'Bengali'} to ${toLang == 'bn' ? 'Bengali' : 'English'}:

"$text"

Provide only the translation, no additional text.''';

      // API রিকোয়েস্ট পাঠানো
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a professional translator. Provide accurate translations.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 300,
          'temperature': 0.3, // অনুবাদের জন্য কম সৃজনশীলতা
        }),
      );

      // রেসপন্স প্রসেসিং
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        throw Exception('Translation API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Translation error: $e');
    }
  }

  // API কী আপডেট করা
  Future<void> updateApiKey(String newApiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('openai_api_key', newApiKey);
    _apiKey = newApiKey;
  }

  // API কী সরানো
  Future<void> clearApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('openai_api_key');
    _apiKey = null;
  }

  // API কী যাচাই করা
  Future<bool> validateApiKey(String apiKey) async {
    try {
      // টেস্ট রিকোয়েস্ট পাঠানো
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': 'Hello',
            },
          ],
          'max_tokens': 5,
        }),
      );

      // API কী বৈধ কিনা চেক করা
      return response.statusCode == 200;
    } catch (e) {
      return false; // ত্রুটি হলে API কী অবৈধ
    }
  }

  // ব্যবহারের পরিসংখ্যান পাওয়া (যদি API সাপোর্ট করে)
  Future<Map<String, dynamic>?> getUsageStats() async {
    if (!isConfigured) return null;

    try {
      // ব্যবহারের তথ্য API কল (যদি উপলব্ধ থাকে)
      final response = await http.get(
        Uri.parse('$_baseUrl/usage'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      // ত্রুটি হলে null রিটার্ন করা
      return null;
    }
    return null;
  }
}