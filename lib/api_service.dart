// // 🌐 API সেবা ক্লাস - ডেটাবেস অপারেশনের জন্য
// // এই ফাইলে বাহ্যিক API এর সাথে যোগাযোগের জন্য প্রয়োজনীয় ফাংশন রয়েছে
//
// import 'dart:convert';
// import 'dart:io';
// import 'package:http/http.dart' as http;
// import 'package:logging/logging.dart';
//
// /// 🔑 API কনফিগারেশন - নিরাপত্তার জন্য environment variable ব্যবহার করুন
// class ApiConfig {
//   // 🔐 API কী - উৎপাদন পরিবেশে environment variable থেকে নিন
//   static const String _apiKey = '123456789ABCDEF';
//
//   // 🌍 বেস URL - API এর মূল ঠিকানা
//   static const String _baseUrl = 'https://niteihobe.com/databaseapi/api.php';
//
//   // ⏱️ টাইমআউট কনফিগারেশন
//   static const Duration requestTimeout = Duration(seconds: 30);
//   static const Duration connectionTimeout = Duration(seconds: 15);
//
//   // Getter methods
//   static String get apiKey => _apiKey;
//   static String get baseUrl => _baseUrl;
// }
//
// /// 🏗️ API সেবা ক্লাস - সুসংগঠিত API অপারেশনের জন্য
// class ApiService {
//   // 📝 লগিং সিস্টেম
//   static final Logger _logger = Logger('ApiService');
//
//   // 🌐 HTTP ক্লায়েন্ট - সিঙ্গেল ইনস্ট্যান্স প্যাটার্ন
//   static http.Client? _httpClient;
//
//   /// HTTP ক্লায়েন্ট ইনিশিয়ালাইজ করা
//   static http.Client get _client {
//     _httpClient ??= http.Client();
//     return _httpClient!;
//   }
//
//   /// 🧹 রিসোর্স পরিষ্কার করা
//   static void dispose() {
//     _httpClient?.close();
//     _httpClient = null;
//     _logger.info('ApiService disposed');
//   }
//
//   /// 📤 ব্যবহারকারী যোগ করার অপ্টিমাইজড মেথড
//   /// [name] ব্যবহারকারীর নাম (প্রয়োজনীয়)
//   /// Returns: সফলতার বার্তা বা ত্রুটির বিবরণ
//   static Future<ApiResponse<String>> addUser(String name) async {
//     // 🔍 ইনপুট যাচাইকরণ
//     if (name.trim().isEmpty) {
//       return ApiResponse.error('ব্যবহারকারীর নাম খালি হতে পারে না');
//     }
//
//     try {
//       _logger.info('Adding user: $name');
//
//       // 📦 রিকোয়েস্ট ডেটা প্রস্তুত করা
//       final requestBody = jsonEncode({
//         'name': name.trim(),
//         'timestamp': DateTime.now().toIso8601String(),
//       });
//
//       // 🌐 API কল করা
//       final response = await _client.post(
//         Uri.parse('${ApiConfig.baseUrl}?action=insert'),
//         headers: _buildHeaders(),
//         body: requestBody,
//       ).timeout(ApiConfig.requestTimeout);
//
//       // 📊 রেসপন্স প্রসেসিং
//       return _handleAddUserResponse(response);
//
//     } on SocketException {
//       _logger.severe('Network connection failed');
//       return ApiResponse.error('ইন্টারনেট সংযোগ নেই। দয়া করে আবার চেষ্টা করুন।');
//     } on TimeoutException {
//       _logger.severe('Request timeout');
//       return ApiResponse.error('রিকোয়েস্ট টাইমআউট। দয়া করে আবার চেষ্টা করুন।');
//     } catch (e) {
//       _logger.severe('Error adding user: $e');
//       return ApiResponse.error('ত্রুটি: $e');
//     }
//   }
//
//   /// 📥 ব্যবহারকারীদের তালিকা পাওয়ার অপ্টিমাইজড মেথড
//   /// Returns: ব্যবহারকারীদের তালিকা বা ত্রুটির বিবরণ
//   static Future<ApiResponse<List<dynamic>>> getUsers() async {
//     try {
//       _logger.info('Fetching users list');
//
//       // 🌐 API কল করা
//       final response = await _client.get(
//         Uri.parse('${ApiConfig.baseUrl}?action=read'),
//         headers: _buildHeaders(),
//       ).timeout(ApiConfig.requestTimeout);
//
//       // 📊 রেসপন্স প্রসেসিং
//       return _handleGetUsersResponse(response);
//
//     } on SocketException {
//       _logger.severe('Network connection failed');
//       return ApiResponse.error('ইন্টারনেট সংযোগ নেই। দয়া করে আবার চেষ্টা করুন।');
//     } on TimeoutException {
//       _logger.severe('Request timeout');
//       return ApiResponse.error('রিকোয়েস্ট টাইমআউট। দয়া করে আবার চেষ্টা করুন।');
//     } catch (e) {
//       _logger.severe('Error fetching users: $e');
//       return ApiResponse.error('ত্রুটি: $e');
//     }
//   }
//
//   /// 🔧 HTTP হেডার তৈরি করা
//   static Map<String, String> _buildHeaders() {
//     return {
//       'Content-Type': 'application/json; charset=utf-8',
//       'Accept': 'application/json',
//       'x-api-key': ApiConfig.apiKey,
//       'User-Agent': 'BanglaAICalculator/1.0',
//       'Cache-Control': 'no-cache',
//     };
//   }
//
//   /// 📤 ব্যবহারকারী যোগ করার রেসপন্স হ্যান্ডলিং
//   static ApiResponse<String> _handleAddUserResponse(http.Response response) {
//     if (response.statusCode == 200) {
//       try {
//         final data = jsonDecode(response.body);
//
//         if (data['success'] == true) {
//           final message = 'ব্যবহারকারী সফলভাবে যোগ করা হয়েছে! ID: ${data['insertId']}';
//           _logger.info(message);
//           return ApiResponse.success(message);
//         } else {
//           final errorMsg = 'ত্রুটি: ${data['error'] ?? 'অজানা ত্রুটি'}';
//           _logger.warning(errorMsg);
//           return ApiResponse.error(errorMsg);
//         }
//       } catch (e) {
//         _logger.severe('Error parsing add user response: $e');
//         return ApiResponse.error('রেসপন্স পার্স করতে ত্রুটি: $e');
//       }
//     } else {
//       final errorMsg = 'HTTP ত্রুটি: ${response.statusCode}';
//       _logger.warning(errorMsg);
//       return ApiResponse.error(errorMsg);
//     }
//   }
//
//   /// 📥 ব্যবহারকারী তালিকার রেসপন্স হ্যান্ডলিং
//   static ApiResponse<List<dynamic>> _handleGetUsersResponse(http.Response response) {
//     if (response.statusCode == 200) {
//       try {
//         final data = jsonDecode(response.body);
//
//         if (data is List) {
//           _logger.info('Successfully fetched ${data.length} users');
//           return ApiResponse.success(data);
//         } else {
//           final errorMsg = 'অপ্রত্যাশিত রেসপন্স: ${data['error'] ?? 'অজানা ত্রুটি'}';
//           _logger.warning(errorMsg);
//           return ApiResponse.error(errorMsg);
//         }
//       } catch (e) {
//         _logger.severe('Error parsing get users response: $e');
//         return ApiResponse.error('রেসপন্স পার্স করতে ত্রুটি: $e');
//       }
//     } else {
//       final errorMsg = 'HTTP ত্রুটি: ${response.statusCode}';
//       _logger.warning(errorMsg);
//       return ApiResponse.error(errorMsg);
//     }
//   }
//
//   /// 🔄 নেটওয়ার্ক সংযোগ পরীক্ষা করা
//   static Future<bool> checkNetworkConnection() async {
//     try {
//       final result = await InternetAddress.lookup('google.com')
//           .timeout(ApiConfig.connectionTimeout);
//       return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
//     } catch (e) {
//       _logger.warning('Network check failed: $e');
//       return false;
//     }
//   }
//
//   /// 🏥 API স্বাস্থ্য পরীক্ষা
//   static Future<ApiResponse<bool>> healthCheck() async {
//     try {
//       final response = await _client.get(
//         Uri.parse('${ApiConfig.baseUrl}?action=health'),
//         headers: _buildHeaders(),
//       ).timeout(ApiConfig.connectionTimeout);
//
//       if (response.statusCode == 200) {
//         _logger.info('API health check passed');
//         return ApiResponse.success(true);
//       } else {
//         _logger.warning('API health check failed: ${response.statusCode}');
//         return ApiResponse.error('API স্বাস্থ্য পরীক্ষা ব্যর্থ');
//       }
//     } catch (e) {
//       _logger.severe('Health check error: $e');
//       return ApiResponse.error('স্বাস্থ্য পরীক্ষা ত্রুটি: $e');
//     }
//   }
// }
//
// /// 📊 API রেসপন্স মডেল - টাইপ সেফটির জন্য
// class ApiResponse<T> {
//   final bool isSuccess;
//   final T? data;
//   final String? error;
//   final DateTime timestamp;
//
//   ApiResponse._({
//     required this.isSuccess,
//     this.data,
//     this.error,
//   }) : timestamp = DateTime.now();
//
//   /// ✅ সফল রেসপন্স তৈরি করা
//   factory ApiResponse.success(T data) {
//     return ApiResponse._(
//       isSuccess: true,
//       data: data,
//     );
//   }
//
//   /// ❌ ত্রুটিযুক্ত রেসপন্স তৈরি করা
//   factory ApiResponse.error(String error) {
//     return ApiResponse._(
//       isSuccess: false,
//       error: error,
//     );
//   }
//
//   @override
//   String toString() {
//     return 'ApiResponse(isSuccess: $isSuccess, data: $data, error: $error, timestamp: $timestamp)';
//   }
// }
