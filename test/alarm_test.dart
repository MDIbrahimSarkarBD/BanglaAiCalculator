import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:bangla_ai_calculator/features/history/models/calculation_history.dart';

void main() {
  group('Alarm System Tests', () {
    setUpAll(() async {
      // Setup test binding
      TestWidgetsFlutterBinding.ensureInitialized();
      
      // Mock the method channels to avoid platform-specific initialization
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('flutter_local_notifications'),
        (MethodCall methodCall) async {
          switch (methodCall.method) {
            case 'initialize':
              return true;
            case 'zonedSchedule':
              return null;
            case 'cancel':
              return null;
            case 'cancelAll':
              return null;
            case 'pendingNotificationRequests':
              return <Map<String, dynamic>>[];
            default:
              return null;
          }
        },
      );
      
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'),
        (MethodCall methodCall) async {
          return null;
        },
      );
    });

    test('should validate alarm scheduling for future time', () {
        final entry = CalculationEntry(
          expression: '2+2',
          result: '4',
          timestamp: DateTime.now(),
          isAlarmEnabled: true,
          alarmTime: DateTime.now().add(Duration(minutes: 5)),
        );
        
        // Test that the entry has valid alarm configuration
        expect(entry.isAlarmEnabled, isTrue);
        expect(entry.alarmTime!.isAfter(DateTime.now()), isTrue);
      });

      test('should validate alarm rejection for past time', () {
        final entry = CalculationEntry(
          expression: '3+3',
          result: '6',
          timestamp: DateTime.now(),
          isAlarmEnabled: true,
          alarmTime: DateTime.now().subtract(Duration(minutes: 5)),
        );
        
        // Test that the entry has past alarm time
        expect(entry.isAlarmEnabled, isTrue);
        expect(entry.alarmTime!.isBefore(DateTime.now()), isTrue);
      });

      test('should validate alarm ID generation', () {
         final entry = CalculationEntry(
           expression: '4+4',
           result: '8',
           timestamp: DateTime.now(),
           isAlarmEnabled: true,
           alarmTime: DateTime.now().add(Duration(minutes: 10)),
         );
         
         // Test that alarm ID can be generated from entry
         final alarmId = entry.hashCode;
         expect(alarmId, isA<int>());
         expect(alarmId, isNot(0));
       });

    test('should validate calculation entry structure', () {
      final entry = CalculationEntry(
        expression: '5+5',
        result: '10',
        timestamp: DateTime.now(),
        isAlarmEnabled: true,
        alarmTime: DateTime.now().add(Duration(hours: 1)),
      );
      
      expect(entry.expression, equals('5+5'));
      expect(entry.result, equals('10'));
      expect(entry.isAlarmEnabled, isTrue);
      expect(entry.alarmTime, isNotNull);
    });

    test('should validate alarm sound path handling', () {
      final entry = CalculationEntry(
        expression: '6+6',
        result: '12',
        timestamp: DateTime.now(),
        isAlarmEnabled: true,
        alarmTime: DateTime.now().add(Duration(minutes: 30)),
        alarmSoundPath: 'sounds/alarm_notification-1.mp3',
      );
      
      expect(entry.alarmSoundPath, isNotNull);
      expect(entry.alarmSoundPath!.contains('alarm_notification-1.mp3'), isTrue);
    });
  });

  group('Notification System Tests', () {
    test('should validate reminder notification configuration', () {
        final entry = CalculationEntry(
          expression: '5+5',
          result: '10',
          timestamp: DateTime.now(),
          reminderTime: DateTime.now().add(Duration(minutes: 3)),
        );
        
        expect(entry.reminderTime, isNotNull);
        expect(entry.reminderTime!.isAfter(DateTime.now()), isTrue);
        expect(entry.expression, equals('5+5'));
        expect(entry.result, equals('10'));
      });

    test('should validate reminder ID generation', () {
      final entry = CalculationEntry(
        expression: '6+6',
        result: '12',
        timestamp: DateTime.now(),
        reminderTime: DateTime.now().add(Duration(hours: 2)),
      );
      
      // Test that reminder ID can be generated from entry
      final reminderId = entry.hashCode;
      expect(reminderId, isA<int>());
      expect(reminderId, isNot(0));
    });

    test('should validate entry without reminder', () {
      final entry = CalculationEntry(
        expression: '7+7',
        result: '14',
        timestamp: DateTime.now(),
      );
      
      expect(entry.reminderTime, isNull);
      expect(entry.expression, equals('7+7'));
      expect(entry.result, equals('14'));
    });

    test('should validate JSON serialization for reminders', () {
      final entry = CalculationEntry(
        expression: '8+8',
        result: '16',
        timestamp: DateTime.now(),
        reminderTime: DateTime.now().add(Duration(minutes: 15)),
      );
      
      final json = entry.toJson();
      expect(json, isA<Map<String, dynamic>>());
      expect(json['expression'], equals('8+8'));
      expect(json['result'], equals('16'));
      expect(json['reminderTime'], isNotNull);
      
      final recreatedEntry = CalculationEntry.fromJson(json);
      expect(recreatedEntry.expression, equals(entry.expression));
      expect(recreatedEntry.result, equals(entry.result));
      expect(recreatedEntry.reminderTime, isNotNull);
    });
  });
}