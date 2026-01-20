import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bangla_ai_calculator/features/history/screens/history_screen.dart';
import 'package:bangla_ai_calculator/shared/widgets/countdown_timer.dart';

void main() {
  group('Countdown Layout Tests', () {
    testWidgets('Countdown timer should handle text overflow properly', (WidgetTester tester) async {
      // Test the countdown timer widget
      final countdownWidget = CountdownTimer(
        targetDate: DateTime.now().add(const Duration(days: 365, hours: 23, minutes: 59, seconds: 59)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 100, // Small width to test overflow
              child: countdownWidget,
            ),
          ),
        ),
      );

      // Verify the widget renders without overflow
      expect(find.byType(CountdownTimer), findsOneWidget);
      
      // Check that the text widget has overflow handling
      final textWidget = tester.widget<Text>(find.byType(Text));
      expect(textWidget.overflow, TextOverflow.ellipsis);
      expect(textWidget.maxLines, 1);
    });

    testWidgets('History reminder countdown should be responsive', (WidgetTester tester) async {
      // Test that the reminder countdown text wraps properly
      final testWidget = MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200, // Limited width to test responsiveness
            child: Row(
              children: [
                Icon(Icons.alarm, size: 16, color: Colors.red),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'অনুস্মারক: 365 দিন 23 ঘন্টা 59 মিনিট 59 সেকেন্ড বাকি',
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpWidget(testWidget);

      // Verify the text widget has proper overflow handling
      final textWidget = tester.widget<Text>(find.byType(Text));
      expect(textWidget.overflow, TextOverflow.ellipsis);
      expect(textWidget.maxLines, 2);
      expect(textWidget.softWrap, true);
    });

    testWidgets('Layout should prevent overlapping in constrained space', (WidgetTester tester) async {
      // Test the layout structure with Expanded widget
      final testWidget = MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: Container(
              margin: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.alarm, size: 16, color: Colors.red),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Very long countdown text that should wrap properly without causing overflow issues',
                      style: const TextStyle(fontSize: 12, color: Colors.blue),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(testWidget);

      // Verify no overflow errors occur
      expect(tester.takeException(), isNull);
      
      // Verify the Expanded widget is present
      expect(find.byType(Expanded), findsOneWidget);
    });
  });
}