import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Basic Storage System Tests', () {
    setUpAll(() async {
      // Set up SharedPreferences for testing
      SharedPreferences.setMockInitialValues({});
    });

    test('should initialize SharedPreferences', () async {
      final prefs = await SharedPreferences.getInstance();
      expect(prefs, isNotNull);
    });

    test('should store and retrieve data from SharedPreferences', () async {
      final prefs = await SharedPreferences.getInstance();
      
      // Test string storage
      await prefs.setString('test_key', 'test_value');
      final retrievedValue = prefs.getString('test_key');
      expect(retrievedValue, equals('test_value'));
      
      // Test boolean storage
      await prefs.setBool('test_bool', true);
      final retrievedBool = prefs.getBool('test_bool');
      expect(retrievedBool, isTrue);
      
      // Test integer storage
      await prefs.setInt('test_int', 42);
      final retrievedInt = prefs.getInt('test_int');
      expect(retrievedInt, equals(42));
    });

    test('should handle JSON data storage', () async {
      final prefs = await SharedPreferences.getInstance();
      
      final testData = {
        'expression': '2+2',
        'result': '4',
        'timestamp': DateTime.now().toIso8601String(),
        'name': 'Test Calculation',
        'note': 'Test Note',
        'isBookmarked': false,
      };
      
      // Convert to JSON string and store
      final jsonString = testData.toString();
      await prefs.setString('test_json', jsonString);
      
      // Retrieve and verify
      final retrievedJson = prefs.getString('test_json');
      expect(retrievedJson, isNotNull);
      expect(retrievedJson, contains('2+2'));
    });

    test('should handle list data storage', () async {
      final prefs = await SharedPreferences.getInstance();
      
      final testList = ['item1', 'item2', 'item3'];
      await prefs.setStringList('test_list', testList);
      
      final retrievedList = prefs.getStringList('test_list');
      expect(retrievedList, isNotNull);
      expect(retrievedList!.length, equals(3));
      expect(retrievedList, contains('item1'));
      expect(retrievedList, contains('item2'));
      expect(retrievedList, contains('item3'));
    });

    test('should handle data removal', () async {
      final prefs = await SharedPreferences.getInstance();
      
      // Store data
      await prefs.setString('temp_key', 'temp_value');
      expect(prefs.getString('temp_key'), equals('temp_value'));
      
      // Remove data
      await prefs.remove('temp_key');
      expect(prefs.getString('temp_key'), isNull);
    });

    test('should handle clear all data', () async {
      final prefs = await SharedPreferences.getInstance();
      
      // Store multiple items
      await prefs.setString('key1', 'value1');
      await prefs.setString('key2', 'value2');
      await prefs.setInt('key3', 123);
      
      // Verify items exist
      expect(prefs.getString('key1'), equals('value1'));
      expect(prefs.getString('key2'), equals('value2'));
      expect(prefs.getInt('key3'), equals(123));
      
      // Clear all data
      await prefs.clear();
      
      // Verify all data is cleared
      expect(prefs.getString('key1'), isNull);
      expect(prefs.getString('key2'), isNull);
      expect(prefs.getInt('key3'), isNull);
    });
  });

  group('Performance Tests', () {
    test('should handle multiple rapid operations', () async {
      final prefs = await SharedPreferences.getInstance();
      final stopwatch = Stopwatch()..start();
      
      // Perform 100 rapid write operations
      for (int i = 0; i < 100; i++) {
        await prefs.setString('rapid_test_$i', 'value_$i');
      }
      
      stopwatch.stop();
      // Performance logging for test analysis
      // debugPrint('100 rapid write operations took: ${stopwatch.elapsedMilliseconds}ms');
      
      // Verify all data was written
      for (int i = 0; i < 100; i++) {
        expect(prefs.getString('rapid_test_$i'), equals('value_$i'));
      }
      
      // Performance should be reasonable (less than 5 seconds for 100 operations)
      expect(stopwatch.elapsedMilliseconds, lessThan(5000));
    });

    test('should handle large data storage', () async {
      final prefs = await SharedPreferences.getInstance();
      
      // Create a large string (1MB)
      final largeString = 'A' * (1024 * 1024);
      
      final stopwatch = Stopwatch()..start();
      await prefs.setString('large_data', largeString);
      stopwatch.stop();
      
      // Performance logging for test analysis
      // debugPrint('Storing 1MB data took: ${stopwatch.elapsedMilliseconds}ms');
      
      // Verify data was stored correctly
      final retrievedData = prefs.getString('large_data');
      expect(retrievedData, isNotNull);
      expect(retrievedData!.length, equals(1024 * 1024));
      
      // Performance should be reasonable (less than 10 seconds for 1MB)
      expect(stopwatch.elapsedMilliseconds, lessThan(10000));
    });
  });

  group('Error Handling Tests', () {
    test('should handle null values gracefully', () async {
      final prefs = await SharedPreferences.getInstance();
      
      // Test getting non-existent keys
      expect(prefs.getString('non_existent_key'), isNull);
      expect(prefs.getInt('non_existent_int'), isNull);
      expect(prefs.getBool('non_existent_bool'), isNull);
      expect(prefs.getStringList('non_existent_list'), isNull);
    });

    test('should handle empty strings and lists', () async {
      final prefs = await SharedPreferences.getInstance();
      
      // Test empty string
      await prefs.setString('empty_string', '');
      expect(prefs.getString('empty_string'), equals(''));
      
      // Test empty list
      await prefs.setStringList('empty_list', []);
      final emptyList = prefs.getStringList('empty_list');
      expect(emptyList, isNotNull);
      expect(emptyList!.length, equals(0));
    });
  });
}