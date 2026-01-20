import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:bangla_ai_calculator/utils/permission_manager.dart';
import 'package:bangla_ai_calculator/features/settings/screens/permission_settings_screen.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  group('Permission Manager Tests', () {
    test('should provide status description in Bangla', () {
      const status = PermissionStatus.granted;
      final description = PermissionManager.getPermissionStatusDescription(status);
      expect(description, isNotEmpty);
      expect(description, contains('অনুমতি'));
    });

    test('should provide different descriptions for different statuses', () {
      final grantedDesc = PermissionManager.getPermissionStatusDescription(PermissionStatus.granted);
      final deniedDesc = PermissionManager.getPermissionStatusDescription(PermissionStatus.denied);
      final permanentlyDeniedDesc = PermissionManager.getPermissionStatusDescription(PermissionStatus.permanentlyDenied);
      
      expect(grantedDesc, contains('প্রদান'));
      expect(deniedDesc, contains('প্রত্যাখ্যান'));
      expect(permanentlyDeniedDesc, contains('স্থায়ীভাবে'));
    });

    test('should handle all permission status types', () {
      final statuses = [
        PermissionStatus.granted,
        PermissionStatus.denied,
        PermissionStatus.permanentlyDenied,
        PermissionStatus.restricted,
        PermissionStatus.limited,
        PermissionStatus.provisional,
      ];
      
      for (final status in statuses) {
        final description = PermissionManager.getPermissionStatusDescription(status);
        expect(description, isNotEmpty);
      }
    });
  });

  group('Permission Settings Screen Tests', () {
    testWidgets('should render permission settings screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PermissionSettingsScreen(),
        ),
      );

      expect(find.text('অনুমতি সেটিংস'), findsOneWidget);
    });

    testWidgets('should build without errors', (WidgetTester tester) async {
      // Simple smoke test to ensure the widget can be constructed
      expect(() => const PermissionSettingsScreen(), returnsNormally);
    });
  });
}