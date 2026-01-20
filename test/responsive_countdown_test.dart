import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bangla_ai_calculator/shared/widgets/countdown_timer.dart';

void main() {
  group('Responsive Countdown Layout Tests', () {
    
    // Test different screen sizes
    final List<Size> testSizes = [
      const Size(320, 568), // iPhone SE (small screen)
      const Size(375, 667), // iPhone 8 (medium screen)
      const Size(414, 896), // iPhone 11 Pro Max (large screen)
      const Size(768, 1024), // iPad (tablet)
      const Size(1920, 1080), // Desktop
    ];

    for (final size in testSizes) {
      testWidgets('Countdown should be responsive on ${size.width}x${size.height}', (WidgetTester tester) async {
        // Set the screen size
        await tester.binding.setSurfaceSize(size);
        
        // Create a test widget with countdown in constrained space
        final testWidget = MaterialApp(
          home: Scaffold(
            body: Container(
              width: size.width * 0.8, // Use 80% of screen width
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Test Calculation Entry',
                        style: TextStyle(fontSize: 18),
                      ),
                      const Text(
                        'Result: 42',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      // Countdown row with responsive layout
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pumpWidget(testWidget);

        // Verify no overflow errors
        expect(tester.takeException(), isNull);
        
        // Verify the Expanded widget is present
        expect(find.byType(Expanded), findsOneWidget);
        
        // Verify the text widget has proper overflow handling
        final textWidget = tester.widget<Text>(find.text('অনুস্মারক: 365 দিন 23 ঘন্টা 59 মিনিট 59 সেকেন্ড বাকি'));
        expect(textWidget.overflow, TextOverflow.ellipsis);
        expect(textWidget.maxLines, 2);
        expect(textWidget.softWrap, true);
      });
    }

    testWidgets('Countdown timer widget should be responsive', (WidgetTester tester) async {
      for (final size in testSizes) {
        await tester.binding.setSurfaceSize(size);
        
        final countdownWidget = MaterialApp(
          home: Scaffold(
            body: Container(
              width: size.width * 0.3, // Very constrained space
              child: CountdownTimer(
                targetDate: DateTime.now().add(const Duration(days: 999, hours: 23, minutes: 59, seconds: 59)),
              ),
            ),
          ),
        );

        await tester.pumpWidget(countdownWidget);
        await tester.pump(); // Allow the timer to update

        // Verify no overflow errors
        expect(tester.takeException(), isNull);
        
        // Verify the countdown timer is present
        expect(find.byType(CountdownTimer), findsOneWidget);
      }
    });

    testWidgets('Layout should handle orientation changes', (WidgetTester tester) async {
      // Test portrait orientation
      await tester.binding.setSurfaceSize(const Size(375, 667));
      
      final testWidget = MaterialApp(
        home: Scaffold(
          body: Container(
            padding: const EdgeInsets.all(16),
            child: Container(
              margin: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.alarm, size: 16, color: Colors.red),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Reminder: 365 days 23 hours 59 minutes 59 seconds remaining',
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
      expect(tester.takeException(), isNull);

      // Test landscape orientation
      await tester.binding.setSurfaceSize(const Size(667, 375));
      await tester.pumpWidget(testWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Very long countdown text should be handled gracefully', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(200, 400)); // Very narrow screen
      
      final testWidget = MaterialApp(
        home: Scaffold(
          body: Container(
            width: 150, // Very constrained width
            child: Container(
              margin: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.alarm, size: 16, color: Colors.red),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'অনুস্মারক: ৯৯৯ দিন ২৩ ঘন্টা ৫৯ মিনিট ৫৯ সেকেন্ড বাকি এবং আরও অনেক কিছু',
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

      // Verify no overflow errors even with very long text
      expect(tester.takeException(), isNull);
      
      // Verify the text is properly constrained
      final textWidget = tester.widget<Text>(find.byType(Text).last);
      expect(textWidget.overflow, TextOverflow.ellipsis);
      expect(textWidget.maxLines, 2);
    });
  });
}