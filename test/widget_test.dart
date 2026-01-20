// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:bangla_ai_calculator/core/providers/calculator_display_provider.dart';
import 'package:bangla_ai_calculator/core/providers/history_provider.dart';
import 'package:bangla_ai_calculator/core/providers/language_provider.dart';
import 'package:bangla_ai_calculator/core/providers/navigation_provider.dart';
import 'package:bangla_ai_calculator/core/providers/todo_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bangla_ai_calculator/core/providers/theme_provider.dart';
import 'package:bangla_ai_calculator/utils/helpers/sound_manager.dart';
import 'package:bangla_ai_calculator/main.dart';

void main() {
  testWidgets('App loads without errors', (WidgetTester tester) async {
    // Create test dependencies
    final themeProvider = ThemeProvider();
    final soundManager = SoundManager();
    final calculatorDisplayProvider = CalculatorDisplayProvider();
    final todoProvider = TodoProvider();
    final historyProvider = HistoryProvider();
    final languageProvider = LanguageProvider();
    final navigationProvider = NavigationProvider();

    // Build our app and trigger a frame.
    await tester.pumpWidget(MainApp(
      themeProvider: themeProvider,
      soundManager: soundManager,
      calculatorDisplayProvider: calculatorDisplayProvider,
      todoProvider: todoProvider,
      historyProvider: historyProvider,
      languageProvider: languageProvider,
      navigationProvider: navigationProvider,
    ));

    // The splash screen has a 3-second timer. We need to advance the timer
    // in the test to make sure it completes.
    await tester.pumpAndSettle(const Duration(seconds: 3));


    // Verify that the app loads without throwing errors
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
