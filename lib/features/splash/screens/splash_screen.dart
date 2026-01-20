
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import '../../calculator/screens/calculator_screen.dart';
import '../../welcome/screens/welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() {
    Timer(const Duration(seconds: 3), () async {
      if (!mounted) return;
      // Check first launch status
      final prefs = await SharedPreferences.getInstance();
      bool isFirstLaunch = prefs.getBool('first_launch') ?? true;

      if (isFirstLaunch) {
        // First launch - show WelcomeScreen and set flag
        await prefs.setBool('first_launch', false);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
        );
      } else {
        // Subsequent launches - go to CalculatorScreen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const CalculatorScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text(
              'বাংলা এআই ক্যালকুলেটর',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
