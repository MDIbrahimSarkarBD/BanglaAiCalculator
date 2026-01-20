import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../utils/permission_manager.dart';

// স্বাগতম স্ক্রিন - অ্যাপের প্রথম পেজ যেখানে ব্যবহারকারী অ্যাপে প্রবেশ করে
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // মূল বডি - গ্রেডিয়েন্ট ব্যাকগ্রাউন্ড সহ
      body: Container(
        decoration: BoxDecoration(
          // গ্রেডিয়েন্ট ব্যাকগ্রাউন্ড - উপর থেকে নিচে রঙের পরিবর্তন
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.primary.withAlpha((255 * 0.7).round()),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // অ্যাপ লোগো - ক্যালকুলেটর আইকন
                Icon(
                  Icons.calculate_rounded,
                  size: 100,
                  color: Colors.white,
                ),
                const SizedBox(height: 24),
                
                // অ্যাপ টাইটেল - মূল নাম
                Text(
                  'বাংলা এআই ক্যালকুলেটর',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                
                // অ্যাপ সাবটাইটেল - বিবরণ
                Text(
                  'আপনার স্মার্ট ক্যালকুলেটর সমাধান',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withAlpha((255 * 0.9).round()),
                  ),
                ),
                const SizedBox(height: 64),
                
                // শুরু করুন বাটন - মূল ক্যালকুলেটরে যাওয়ার জন্য
                ElevatedButton(
                  onPressed: () async {
                    try {
                      // সেবাগুলি ইনিশিয়ালাইজ হওয়ার জন্য অল্প বিলম্ব
                      await Future.delayed(const Duration(milliseconds: 500));
                      
                      // এগিয়ে যাওয়ার আগে নোটিফিকেশন অনুমতি চাওয়া
                      await PermissionManager.requestNotificationPermission(context);
                    } catch (e) {
                      debugPrint('Permission request failed: $e');
                      // যেভাবেই হোক এগিয়ে যাওয়া - অনুমতি পরে চাওয়া যাবে
                    }
                    
                    // কনটেক্সট এখনও মাউন্ট আছে কিনা চেক করা
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, AppRoutes.calculator);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'শুরু করুন',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),
                
                // লগইন/সাইন আপ অপশন - ব্যবহারকারী অ্যাকাউন্ট ব্যবস্থাপনার জন্য
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // লগইন বাটন
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.login);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('লগইন'),
                    ),
                    // বিভাজক
                    const Text(
                      '|',
                      style: TextStyle(color: Colors.white),
                    ),
                    // সাইন আপ বাটন
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.signup);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('সাইন আপ'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}